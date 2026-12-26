-- Gild/Advisor.lua
local _, ns = ...

local ranked = {}
local bagTip = nil
local grindEntries = {}
local shownPool = {}

-- Bind types that cannot be sold or vendored for gold.
local SKIP_BIND = {
    [Enum.ItemBind.OnAcquire] = true,
    [Enum.ItemBind.Quest] = true,
    [Enum.ItemBind.ToWoWAccount] = true,
    [Enum.ItemBind.ToBnetAccount] = true,
    [Enum.ItemBind.ToBnetAccountUntilEquipped] = true,
}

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
    -- A kill farm more than 2 levels above the player is not a farm they can run.
    if entry.kill and entry.mobMin and (profile.level or 1) + 2 < entry.mobMin then
        return false
    end
    return true
end

local BASE_RUN_SPEED = 7

function ns:FarmPace(entry, pace)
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

local function LootReady(itemID)
    local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(itemID)
    if classID == Enum.ItemClass.Questitem or classID == Enum.ItemClass.Key then
        return false
    end
    local name, _, _, _, _, _, _, _, _, _, _, _, _, bindType = C_Item.GetItemInfo(itemID)
    if name then
        if bindType and SKIP_BIND[bindType] then
            return false
        end
        return true
    end
    C_Item.RequestLoadItemDataByID(itemID)
    local row = ns:ItemPrice(itemID)
    if row and ((row.sell or 0) > 0 or (row.median or 0) > 0 or (row.market or 0) > 0) then
        return true
    end
    return false
end

local function AddScore(entry, row, farmPace, copper, priced, missing, source, sale, shown)
    local unit, unitSource = ns:FarmUnitPrice(row.id)
    local price = ns:ItemPrice(row.id)
    local hourly = ns:HourlyYield(entry, row, farmPace)
    local speed = 1
    if unitSource == "ah" then
        speed = ns:SaleSpeed(price, hourly)
        source = "ah"
    end
    if unit > 0 and hourly > 0 then
        local value = unit * hourly * speed
        copper = copper + value
        priced = priced + 1
        if speed < sale then
            sale = speed
        end
        shown[#shown + 1] = {
            id = row.id,
            rate = row.rate,
            loot = row.loot,
            hourly = hourly,
            value = value,
        }
    else
        missing = missing + 1
    end
    return copper, priced, missing, source, sale
end

local function TopShown(shown)
    table.sort(shown, function(a, b)
        if a.value == b.value then
            return a.id < b.id
        end
        return a.value > b.value
    end)
    local top = {}
    local limit = math.min(2, #shown)
    for i = 1, limit do
        top[i] = shown[i]
    end
    return top
end

local function ScoreEntry(entry, pace)
    local copper = 0
    local priced = 0
    local missing = 0
    local source = "vendor"
    local sale = 1
    local items = entry.items
    if entry.grind then
        local view = ns:GrindView(entry)
        items = view and view.items or {}
    end
    local farmPace = ns:FarmPace(entry, pace)
    wipe(shownPool)
    for i = 1, #items do
        local row = items[i]
        if not row.loot or LootReady(row.id) then
            copper, priced, missing, source, sale = AddScore(entry, row, farmPace, copper, priced, missing, source, sale, shownPool)
        end
    end
    if entry.kill and not entry.grind then
        local extras = ns.LOOT and ns.LOOT[entry.id]
        if extras then
            for i = 1, #extras do
                local row = extras[i]
                if LootReady(row.id) then
                    copper, priced, missing, source, sale = AddScore(entry, {
                        id = row.id,
                        rate = row.rate,
                        loot = true,
                    }, farmPace, copper, priced, missing, source, sale, shownPool)
                end
            end
        end
    end
    return math.floor(copper), priced, missing, source, sale, TopShown(shownPool)
end

local function GrindEntry(mapID, grind)
    local entry = grindEntries[mapID]
    if not entry then
        entry = {
            id = grind.id,
            kind = "farm",
            title = "Grind " .. grind.zone,
            zone = grind.zone,
            minLevel = grind.minLevel,
            kill = true,
            grind = true,
            mapID = mapID,
            items = {},
        }
        grindEntries[mapID] = entry
    end
    return entry
end

function ns:BuildAdvice()
    local profile = self:ReadProfile()
    local pace = self:ClassPace()
    wipe(ranked)
    self:FindFlips()

    for i = 1, #ns.CATALOG do
        local entry = ns.CATALOG[i]
        if Eligible(entry, profile) then
            local gph, priced, missing, source, sale, shown = ScoreEntry(entry, pace)
            if priced > 0 then
                ranked[#ranked + 1] = {
                    entry = entry,
                    gph = gph,
                    source = source,
                    missing = missing,
                    sale = sale,
                    shown = shown,
                }
            end
        end
    end

    if ns.GRINDS then
        for mapID, grind in pairs(ns.GRINDS) do
            if profile.level >= (grind.minLevel or 1) then
                local entry = GrindEntry(mapID, grind)
                if ns:GrindView(entry) then
                    local gph, priced, missing, source, sale, shown = ScoreEntry(entry, pace)
                    if priced > 0 then
                        ranked[#ranked + 1] = {
                            entry = entry,
                            gph = gph,
                            source = source,
                            missing = missing,
                            sale = sale,
                            shown = shown,
                        }
                    end
                end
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
    local vendorStacks = 0
    local vendorCopper = 0

    for bag = Enum.BagIndex.Backpack, Enum.BagIndex.ReagentBag do
        local slots = ns:SafeNumber(C_Container.GetContainerNumSlots(bag)) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local itemID = info and info.itemID
            local bound = info and info.isBound
            if info and not ns:IsSecret(itemID) and itemID and not ns:IsBagItemIgnored(itemID) then
                local count = ns:SafeNumber(info.stackCount) or 1
                local vendor = self:VendorPrice(info.itemID) * count
                if self:BagSlotShouldVendor(bag, slot) then
                    vendorStacks = vendorStacks + 1
                    vendorCopper = vendorCopper + vendor
                elseif ns:IsSecret(bound) or not bound then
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
    end

    if extra <= 0 and vendorStacks <= 0 then
        return nil
    end

    local name = bestID and (C_Item.GetItemInfo(bestID) or ("item " .. tostring(bestID))) or nil
    return {
        extra = extra,
        stacks = stacks,
        bestName = name,
        bestExtra = bestExtra,
        vendorStacks = vendorStacks,
        vendorCopper = vendorCopper,
    }
end

function ns:MoneyText(copper)
    copper = math.floor(copper or 0)
    return C_CurrencyInfo.GetCoinTextureString(copper, 12)
end
