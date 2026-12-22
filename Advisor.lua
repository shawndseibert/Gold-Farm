-- Gild/Advisor.lua
local _, ns = ...

local ranked = {}
local bagTip = nil

local function Eligible(entry, profile)
    if profile.level < (entry.minLevel or 1) then
        return false
    end
    if entry.profession == "Fishing" then
        local rank = profile.fishingRank or ns:ProfessionRankByName("Fishing")
        if rank < (entry.minSkill or 1) then
            return false
        end
    elseif entry.profession then
        local rank = ns:ProfessionRankByName(entry.profession)
        if rank < (entry.minSkill or 1) then
            return false
        end
    elseif entry.skillLine then
        local rank = ns:ProfessionRank(entry.skillLine)
        if rank < (entry.minSkill or 1) then
            return false
        end
    end
    return true
end

local BASE_RUN_SPEED = 7

local function FarmPace(entry, pace)
    if entry.kind == "fish" then
        return 1
    end
    if not entry.kill then
        return pace
    end

    local profile = ns.profile or ns:ReadProfile()
    local factor = pace
    local level = profile.level or 1
    if entry.mobMin and level + 2 < entry.mobMin then
        factor = factor * 0.70
    elseif entry.mobMax and level >= entry.mobMax + 4 then
        factor = factor * 1.10
    end

    if profile.specRole == "DAMAGER" then
        factor = factor * 1.05
    elseif profile.specRole == "HEALER" then
        factor = factor * 0.94
    end

    local runSpeed = profile.runSpeed or 0
    if runSpeed > BASE_RUN_SPEED then
        local speedFactor = runSpeed / BASE_RUN_SPEED
        if speedFactor > 1.08 then
            speedFactor = 1.08
        end
        factor = factor * speedFactor
    end
    return factor
end

local function ScoreEntry(entry, pace)
    local copper = 0
    local priced = 0
    local missing = 0
    local source = "vendor"
    local sale = 1
    local farmPace = FarmPace(entry, pace)
    for i = 1, #entry.items do
        local row = entry.items[i]
        local unit, unitSource = ns:NetAHPrice(row.id)
        local price = ns:ItemPrice(row.id)
        local hourly = ns:HourlyYield(entry, row, farmPace)
        local speed = 1
        if unitSource == "ah" then
            speed = ns:SaleSpeed(price, hourly)
            source = "ah"
        end
        if unit > 0 then
            copper = copper + (unit * hourly * speed)
            priced = priced + 1
            if speed < sale then
                sale = speed
            end
        else
            missing = missing + 1
        end
    end
    return math.floor(copper), priced, missing, source, sale
end

function ns:BuildAdvice()
    local profile = self:ReadProfile()
    local pace = self:ClassPace()
    wipe(ranked)
    self:FindFlips()

    for i = 1, #ns.CATALOG do
        local entry = ns.CATALOG[i]
        if Eligible(entry, profile) then
            local gph, priced, missing, source, sale = ScoreEntry(entry, pace)
            if priced > 0 then
                ranked[#ranked + 1] = {
                    entry = entry,
                    gph = gph,
                    source = source,
                    missing = missing,
                    sale = sale,
                }
            end
        end
    end

    table.sort(ranked, function(a, b)
        if a.gph == b.gph then
            return a.entry.title < b.entry.title
        end
        return a.gph > b.gph
    end)

    bagTip = self:BagAdvice()
    self.advice = ranked
    self.bagTip = bagTip
    return ranked, bagTip
end

function ns:BagAdvice()
    local extra = 0
    local stacks = 0
    local bestID, bestExtra = nil, 0

    for bag = Enum.BagIndex.Backpack, Enum.BagIndex.ReagentBag do
        local slots = ns:SafeNumber(C_Container.GetContainerNumSlots(bag)) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local itemID = info and info.itemID
            local bound = info and info.isBound
            if info and not ns:IsSecret(itemID) and itemID and (ns:IsSecret(bound) or not bound) then
                local count = ns:SafeNumber(info.stackCount) or 1
                local vendor = self:VendorPrice(info.itemID) * count
                local ah = select(1, self:NetAHPrice(info.itemID)) * count
                local gain = ah - vendor
                if gain > 0 then
                    extra = extra + gain
                    stacks = stacks + 1
                    if gain > bestExtra then
                        bestExtra = gain
                        bestID = info.itemID
                    end
                end
            end
        end
    end

    if extra <= 0 then
        return nil
    end

    local name = C_Item.GetItemInfo(bestID) or ("item " .. tostring(bestID))
    return {
        extra = extra,
        stacks = stacks,
        bestName = name,
        bestExtra = bestExtra,
    }
end

function ns:MoneyText(copper)
    copper = math.floor(copper or 0)
    return C_CurrencyInfo.GetCoinTextureString(copper, 12)
end
