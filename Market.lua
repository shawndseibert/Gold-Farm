-- Auction value, sale speed, and buy-and-flip checks.
-- A scan sees asking prices and listed quantity. It does not see completed sales.
-- After a second full scan, a drop in listed quantity is only a lower bound on turnover,
-- because new listings can arrive in the same window.
local _, ns = ...

local HISTORY_KEEP = 6
local HISTORY_MIN_SECONDS = 10 * 60
local FLIP_BUY_RATIO = 0.80
local FLIP_MIN_LISTINGS = 6
local FLIP_MIN_PROFIT = 2000
local FLIP_SPEND_RATIO = 0.40
local FLIP_RESERVE = 5000

local function SortedStacks(stacks)
    local copy = {}
    for i = 1, #stacks do
        copy[i] = stacks[i]
    end
    table.sort(copy, function(a, b)
        if a.unit == b.unit then
            return a.count < b.count
        end
        return a.unit < b.unit
    end)
    return copy
end

local function MedianUnits(stacks)
    local units = {}
    for i = 1, #stacks do
        units[i] = stacks[i].unit
    end
    local n = #units
    if n == 0 then
        return 0
    end
    table.sort(units)
    local mid = math.floor((n + 1) / 2)
    if n % 2 == 1 then
        return units[mid]
    end
    return math.floor((units[mid] + units[mid + 1]) / 2)
end

-- Quantity-weighted average of the cheapest 30% of listed units.
-- One cheap troll listing and a wall of overpriced stock both pull a raw average around.
local function CheapMarket(stacks, qty)
    if qty <= 0 or #stacks == 0 then
        return 0
    end
    local ordered = SortedStacks(stacks)
    local need = math.max(1, math.floor(qty * 0.30))
    local taken = 0
    local copper = 0
    for i = 1, #ordered do
        local take = math.min(ordered[i].count, need - taken)
        copper = copper + (take * ordered[i].unit)
        taken = taken + take
        if taken >= need then
            break
        end
    end
    if taken <= 0 then
        return 0
    end
    return math.floor(copper / taken)
end

-- Price a seller must match to be bought soon. Skip a 1-2 unit undercut that sits
-- far below the rest of the market; that listing is a snipe, not the sell price.
local function FastSell(stacks, market)
    local ordered = SortedStacks(stacks)
    for i = 1, #ordered do
        local stack = ordered[i]
        local thin = stack.count <= 2
        local isolated = market > 0 and stack.unit < math.floor(market * 0.75)
        if not (thin and isolated and i < #ordered) then
            if market > 0 and stack.unit > market then
                return market
            end
            return stack.unit
        end
    end
    return market
end

local function BuyDepth(stacks, buyLimit)
    local qty = 0
    local cost = 0
    for i = 1, #stacks do
        local stack = stacks[i]
        if not stack.own and stack.unit > 0 and stack.unit <= buyLimit then
            qty = qty + stack.count
            cost = cost + (stack.unit * stack.count)
        end
    end
    return qty, cost
end

function ns:SummarizeBucket(bucket)
    local stacks = bucket.stacks or {}
    local qty = bucket.qty or 0
    local market = CheapMarket(stacks, qty)
    local sell = FastSell(stacks, market)
    -- Buy against the price that sells soon. A high cheap-30% average can sit far above the wall buyers actually pay.
    local buyLimit = sell > 0 and math.floor(sell * FLIP_BUY_RATIO) or 0
    local buyQty, buyCost = BuyDepth(stacks, buyLimit)
    return {
        min = bucket.min or 0,
        median = MedianUnits(stacks),
        market = market,
        sell = sell,
        qty = qty,
        listings = bucket.listings or 0,
        buyLimit = buyLimit,
        buyQty = buyQty,
        buyCost = buyCost,
    }
end

local function PushHistory(market, itemID, row, scannedAt)
    market.history = market.history or {}
    local list = market.history[itemID]
    if not list then
        list = {}
        market.history[itemID] = list
    end
    list[#list + 1] = {
        at = scannedAt,
        qty = row.qty,
        min = row.min,
        market = row.market,
        listings = row.listings,
    }
    while #list > HISTORY_KEEP do
        table.remove(list, 1)
    end
end

function ns:ApplyMarketHistory(market, previous, previousAt, complete)
    if not complete or not previousAt or previousAt <= 0 then
        return
    end
    local scannedAt = market.scannedAt or 0
    local elapsed = scannedAt - previousAt
    if elapsed < HISTORY_MIN_SECONDS then
        return
    end
    local hours = elapsed / 3600
    for itemID, row in pairs(market.items) do
        local prev = previous[itemID]
        if prev and prev.qty then
            local drop = prev.qty - (row.qty or 0)
            if drop > 0 then
                row.soldPerHour = math.floor((drop / hours) + 0.5)
            else
                row.soldPerHour = 0
            end
            row.prevMarket = prev.market or prev.median or 0
            row.prevQty = prev.qty
        end
        PushHistory(market, itemID, row, scannedAt)
    end
end

function ns:SaleSpeed(row, hourly)
    if not row then
        return 0.35
    end
    -- Listing count is supply. It only proves the item is on the house, not that it sells.
    local listings = row.listings or 0
    local qty = row.qty or 0
    local sale = 0.40
    if listings >= 4 then
        sale = 0.55
    end
    if listings >= 12 then
        sale = 0.68
    end

    local sold = row.soldPerHour
    hourly = hourly or 0
    if sold ~= nil then
        if sold <= 0 then
            sale = math.min(sale, 0.42)
        elseif hourly > 0 then
            if sold >= hourly then
                sale = 0.92
            elseif sold >= hourly * 0.25 then
                sale = 0.75
            else
                sale = 0.50
            end
        elseif sold > 0 then
            sale = math.max(sale, 0.70)
        end
        if sold > 0 and qty > sold * 8 then
            sale = sale * 0.80
        end
    elseif qty > 400 and listings >= 40 then
        sale = math.min(sale, 0.62)
    end

    if sale > 1 then
        sale = 1
    end
    return sale
end

function ns:SaleSpeedText(row, hourly)
    local sale = self:SaleSpeed(row, hourly)
    if sale >= 0.85 then
        return "sells quickly"
    elseif sale >= 0.60 then
        return "sells steadily"
    elseif sale >= 0.40 then
        return "sells slowly"
    end
    return "may sit unsold"
end

local function DurationIndex()
    local duration = tonumber(C_CVar.GetCVar("auctionHouseDurationDropdown")) or 2
    if duration < 1 or duration > 3 then
        return 2
    end
    return duration
end

local function SaleRate(row)
    local sold = row.soldPerHour or 0
    local qty = row.qty or 0
    if sold > 0 and qty > 0 then
        local rate = (sold / qty) * 4
        if rate > 0.85 then
            rate = 0.85
        end
        if rate < 0.08 then
            rate = 0.08
        end
        return rate
    end
    if (row.listings or 0) >= 20 and qty >= 80 then
        return 0.35
    end
    if (row.listings or 0) >= 8 then
        return 0.18
    end
    return 0.08
end

local function DepositFor(itemID, quantity)
    C_Item.RequestLoadItemDataByID(itemID)
    local deposit = C_AuctionHouse.CalculateCommodityDeposit(itemID, DurationIndex(), quantity)
    if deposit and deposit > 0 then
        return deposit
    end
    return nil
end

local function MarketFalling(row)
    local prev = row.prevMarket or 0
    local now = row.market or 0
    if prev <= 0 or now <= 0 then
        return false
    end
    if now >= math.floor(prev * 0.80) then
        return false
    end
    return (row.qty or 0) > (row.prevQty or 0)
end

function ns:FindFlips()
    local market = self:MarketData()
    local flips = {}
    local money = GetMoney() or 0
    local budget = math.floor(money * FLIP_SPEND_RATIO)
    if money > FLIP_RESERVE then
        budget = math.min(budget, money - FLIP_RESERVE)
    end
    if budget < 100 or market.complete == false then
        market.flips = flips
        self.flips = flips
        return flips
    end

    for itemID, row in pairs(market.items) do
        local sell = row.sell or 0
        local buyQty = row.buyQty or 0
        local buyCost = row.buyCost or 0
        local buyLimit = sell > 0 and math.floor(sell * FLIP_BUY_RATIO) or 0
        local staleBuyLine = row.buyLimit and row.buyLimit > buyLimit
        if sell > 0 and buyLimit > 0 and buyQty > 0 and buyCost > 0 and not staleBuyLine and (row.listings or 0) >= FLIP_MIN_LISTINGS and not MarketFalling(row) then
            local sale = self:SaleSpeed(row, 0)
            local vendor = self:VendorPrice(itemID)
            local liquidEnough = sale >= 0.45
            local vendorOk = vendor <= 0 or sell >= vendor * 2
            if liquidEnough and vendorOk then
                local unitBuy = math.max(1, math.floor(buyCost / buyQty))
                local affordable = math.floor(budget / unitBuy)
                local qty = math.min(buyQty, affordable)
                if qty >= 1 and unitBuy <= buyLimit then
                    local spend = unitBuy * qty
                    local resell = math.floor(sell * (1 - ns.AH_CUT))
                    local gross = (resell - unitBuy) * qty
                    local deposit = DepositFor(itemID, qty) or 0
                    local rate = SaleRate(row)
                    local lostDeposit = math.floor(deposit * math.max(0, (1 / rate) - 1))
                    local profit = gross - lostDeposit
                    if profit >= FLIP_MIN_PROFIT and resell > unitBuy then
                        flips[#flips + 1] = {
                            itemID = itemID,
                            qty = qty,
                            unitBuy = unitBuy,
                            spend = spend,
                            resell = resell,
                            profit = profit,
                            sell = sell,
                            market = row.market or 0,
                            listings = row.listings or 0,
                            listed = row.qty or 0,
                            soldPerHour = row.soldPerHour,
                            sale = sale,
                            saleText = self:SaleSpeedText(row, 0),
                        }
                    end
                end
            end
        end
    end

    table.sort(flips, function(a, b)
        if a.profit == b.profit then
            return a.itemID < b.itemID
        end
        return a.profit > b.profit
    end)
    while #flips > 20 do
        flips[#flips] = nil
    end
    market.flips = flips
    self.flips = flips
    return flips
end

function ns:FlipTurnoverText(flip)
    local sold = flip and flip.soldPerHour
    if sold and sold > 0 then
        return string.format("at least %d/hr left listings", sold)
    end
    return "sell time unknown"
end

function ns:BestFlip()
    local flips = self.flips
    if not flips then
        flips = self:FindFlips()
    end
    return flips[1]
end
