-- Session gold for the current play stretch.
-- A logout longer than 4 hours starts a new session. Farm ranking does not read this.
local _, ns = ...

local RESET_SECONDS = 4 * 60 * 60
local TRADE_ORDER = { "skinning", "fishing", "herbalism", "mining", "cloth", "loot" }
local TRADE_LABEL = {
    skinning = "Skinning",
    fishing = "Fishing",
    herbalism = "Herbalism",
    mining = "Mining",
    cloth = "Cloth",
    loot = "Other loot",
}

local tradeByItem
local subclassTrade
local subclassReady = false
local bagSnap = {}
local merchantOpen = false
local lastMoney = 0
local moneyLootAt = 0
local repairAt = 0
local auctionBuyAt = 0
local auctionFeeAt = 0
local questAt = 0
local loginAt = 0
local pendingLoot = {}

local function Now()
    return GetServerTime()
end

local function Session()
    local db = ns.db
    if not db.session then
        db.session = {}
    end
    local session = db.session
    session.loot = session.loot or {}
    session.trades = session.trades or {}
    return session
end

local function BuildTradeMap()
    if tradeByItem then
        return tradeByItem
    end
    tradeByItem = {}
    for i = 1, #ns.CATALOG do
        local entry = ns.CATALOG[i]
        local trade = "loot"
        if entry.kind == "fish" then
            trade = "fishing"
        elseif entry.kind == "farm" then
            trade = "cloth"
        elseif entry.skillLine == ns.SKILL.SKINNING then
            trade = "skinning"
        elseif entry.skillLine == ns.SKILL.HERBALISM then
            trade = "herbalism"
        elseif entry.skillLine == ns.SKILL.MINING then
            trade = "mining"
        end
        local items = entry.items or {}
        for j = 1, #items do
            tradeByItem[items[j].id] = trade
        end
    end
    return tradeByItem
end

local function SubclassKey(classID, subClassID)
    return (classID * 1000) + subClassID
end

local function LearnSubclasses()
    if subclassReady and subclassTrade then
        return subclassTrade
    end
    local votes = {}
    local learned = 0
    local expected = 0
    local map = BuildTradeMap()
    for itemID, trade in pairs(map) do
        expected = expected + 1
        C_Item.RequestLoadItemDataByID(itemID)
        local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
        if classID ~= nil and subClassID ~= nil then
            local key = SubclassKey(classID, subClassID)
            votes[key] = votes[key] or {}
            votes[key][trade] = true
            learned = learned + 1
        end
    end
    subclassTrade = {}
    for key, trades in pairs(votes) do
        local only = nil
        local count = 0
        for trade in pairs(trades) do
            only = trade
            count = count + 1
        end
        if count == 1 then
            subclassTrade[key] = only
        end
    end
    -- A partial item cache used to mark learning done, so later fish and leather stayed Other loot.
    subclassReady = expected > 0 and learned == expected
    return subclassTrade
end

local function TradeFor(itemID)
    local mapped = BuildTradeMap()[itemID]
    if mapped then
        return mapped
    end
    if ns.FISH_CATCH and ns.FISH_CATCH[itemID] then
        return "fishing"
    end
    LearnSubclasses()
    if not subclassReady then
        return "loot"
    end
    local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
    if classID ~= nil and subClassID ~= nil then
        local trade = subclassTrade[SubclassKey(classID, subClassID)]
        if trade and trade ~= "fishing" then
            return trade
        end
    end
    return "loot"
end

local function UnitValue(itemID)
    local copper = ns:NetAHPrice(itemID)
    return copper or 0
end

local function ForEachBagSlot(callback)
    for bag = Enum.BagIndex.Backpack, Enum.BagIndex.ReagentBag do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            callback(bag, slot)
        end
    end
end

local function SnapshotBags()
    wipe(bagSnap)
    ForEachBagSlot(function(bag, slot)
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info and info.itemID then
            bagSnap[info.itemID] = (bagSnap[info.itemID] or 0) + (info.stackCount or 0)
        end
    end)
end

local function SoldSinceSnapshot()
    local sold = {}
    local now = {}
    ForEachBagSlot(function(bag, slot)
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info and info.itemID then
            now[info.itemID] = (now[info.itemID] or 0) + (info.stackCount or 0)
        end
    end)
    for itemID, count in pairs(bagSnap) do
        local left = now[itemID] or 0
        if count > left then
            sold[itemID] = count - left
        end
    end
    return sold
end

local function AddLoot(itemID, qty)
    if not itemID or qty <= 0 then
        return
    end
    C_Item.RequestLoadItemDataByID(itemID)
    local session = Session()
    local row = session.loot[itemID]
    if not row then
        row = { qty = 0, trade = TradeFor(itemID) }
        session.loot[itemID] = row
    end
    row.qty = (row.qty or 0) + qty
    row.trade = row.trade or TradeFor(itemID)
end

local function FlushPending()
    local still = {}
    for i = 1, #pendingLoot do
        local entry = pendingLoot[i]
        local name = C_Item.GetItemInfo(entry.itemID)
        if name then
            AddLoot(entry.itemID, entry.qty)
        else
            still[#still + 1] = entry
        end
    end
    pendingLoot = still
end

function ns:StartSession()
    local session = Session()
    local now = Now()
    local lastLogout = session.lastLogout or 0
    local stale = lastLogout > 0 and (now - lastLogout) > RESET_SECONDS
    if not session.startedAt or stale then
        wipe(session)
        session.startedAt = now
        session.startMoney = GetMoney() or 0
        session.played = 0
        session.loot = {}
        session.coin = 0
        session.quest = 0
        session.other = 0
        session.repair = 0
        session.buy = 0
        session.ahBuy = 0
        session.ahFee = 0
    end
    session.lastLogout = nil
    loginAt = now
    lastMoney = GetMoney() or 0
    SnapshotBags()
end

function ns:MarkSessionLogout()
    local session = Session()
    local now = Now()
    if loginAt > 0 then
        session.played = (session.played or 0) + math.max(0, now - loginAt)
        loginAt = 0
    end
    session.lastLogout = now
end

function ns:SessionSummary()
    FlushPending()
    local session = Session()
    local trades = {}
    for i = 1, #TRADE_ORDER do
        local key = TRADE_ORDER[i]
        trades[key] = { key = key, label = TRADE_LABEL[key], qty = 0, copper = 0 }
    end

    local haul = 0
    local picks = {}
    for itemID, row in pairs(session.loot or {}) do
        local tradeKey = TradeFor(itemID)
        row.trade = tradeKey
        local trade = trades[tradeKey] or trades.loot
        local qty = row.qty or 0
        local unit = UnitValue(itemID)
        local value = qty * unit
        trade.qty = trade.qty + qty
        trade.copper = trade.copper + value
        haul = haul + value
        if qty > 0 then
            picks[#picks + 1] = { id = itemID, qty = qty, copper = value, unit = unit }
        end
    end
    table.sort(picks, function(a, b)
        if a.copper ~= b.copper then
            return a.copper > b.copper
        end
        if a.qty ~= b.qty then
            return a.qty > b.qty
        end
        return a.id < b.id
    end)
    local top = {}
    for i = 1, math.min(3, #picks) do
        top[i] = picks[i]
    end

    local coin = session.coin or 0
    local quest = session.quest or 0
    local other = session.other or 0
    local repair = session.repair or 0
    local buy = session.buy or 0
    local ahBuy = session.ahBuy or 0
    local ahFee = session.ahFee or 0
    local spent = repair + buy + ahBuy + ahFee
    local gained = haul + coin + quest + other
    local net = gained - spent

    local played = session.played or 0
    if loginAt > 0 then
        played = played + math.max(0, Now() - loginAt)
    end
    local hours = played / 3600
    local perHour = 0
    if played >= 60 then
        perHour = math.floor(net / hours)
    end

    local cash = (GetMoney() or 0) - (session.startMoney or 0)
    local rows = {}
    for i = 1, #TRADE_ORDER do
        rows[i] = trades[TRADE_ORDER[i]]
    end

    return {
        startedAt = session.startedAt or Now(),
        played = played,
        haul = haul,
        coin = coin,
        quest = quest,
        other = other,
        repair = repair,
        buy = buy,
        ahBuy = ahBuy,
        ahFee = ahFee,
        spent = spent,
        gained = gained,
        net = net,
        perHour = perHour,
        cash = cash,
        trades = rows,
        top = top,
    }
end

function ns:OnSessionLoot(text, guid)
    if guid and guid ~= "" and guid ~= UnitGUID("player") then
        return
    end
    local itemID = tonumber(text and text:match("item:(%d+)"))
    if not itemID then
        return
    end
    local qty = tonumber(text:match("|h|rx(%d+)")) or tonumber(text:match("x(%d+)%s*$")) or 1
    local name = C_Item.GetItemInfo(itemID)
    if not name then
        C_Item.RequestLoadItemDataByID(itemID)
        pendingLoot[#pendingLoot + 1] = { itemID = itemID, qty = qty }
        return
    end
    AddLoot(itemID, qty)
end

function ns:OnSessionMoneyChat()
    moneyLootAt = GetTime()
end

function ns:OnSessionMoney()
    local session = Session()
    local money = GetMoney() or 0
    local delta = money - lastMoney
    lastMoney = money
    if delta == 0 then
        return
    end

    local t = GetTime()
    if delta > 0 and (t - moneyLootAt) <= 1.5 then
        session.coin = (session.coin or 0) + delta
        return
    end
    if delta > 0 and (t - questAt) <= 1.5 then
        return
    end
    if delta < 0 and (t - auctionBuyAt) <= 2 then
        session.ahBuy = (session.ahBuy or 0) + (-delta)
        return
    end
    if delta < 0 and (t - auctionFeeAt) <= 2 then
        session.ahFee = (session.ahFee or 0) + (-delta)
        return
    end
    if merchantOpen and delta < 0 and (t - repairAt) <= 1.5 then
        session.repair = (session.repair or 0) + (-delta)
        return
    end
    if merchantOpen and delta < 0 then
        session.buy = (session.buy or 0) + (-delta)
        SnapshotBags()
        return
    end
    if merchantOpen and delta > 0 then
        local sold = SoldSinceSnapshot()
        local otherValue = 0
        local sessionSold = false
        local loot = session.loot or {}
        for itemID, qty in pairs(sold) do
            if loot[itemID] and (loot[itemID].qty or 0) > 0 then
                sessionSold = true
            else
                otherValue = otherValue + (qty * (ns:VendorPrice(itemID) or 0))
            end
        end
        if otherValue > 0 then
            session.other = (session.other or 0) + otherValue
        elseif not sessionSold then
            session.other = (session.other or 0) + delta
        end
        SnapshotBags()
        return
    end
    if delta > 0 and not ns.mailOpen then
        session.other = (session.other or 0) + delta
    end
end

function ns:OnSessionQuest(moneyReward)
    moneyReward = tonumber(moneyReward) or 0
    if moneyReward > 0 then
        local session = Session()
        session.quest = (session.quest or 0) + moneyReward
        questAt = GetTime()
    end
end

function ns:OnSessionMerchant(open)
    merchantOpen = open and true or false
    SnapshotBags()
end

function ns:OnSessionRepair()
    repairAt = GetTime()
end

function ns:OnSessionAuctionBuy()
    auctionBuyAt = GetTime()
end

function ns:OnSessionAuctionFee()
    auctionFeeAt = GetTime()
end

function ns:OnSessionItemInfo()
    if not subclassReady then
        subclassTrade = nil
    end
    FlushPending()
    local session = Session()
    for itemID, row in pairs(session.loot or {}) do
        row.trade = TradeFor(itemID)
    end
end

function ns:SessionTradeOrder()
    return TRADE_ORDER, TRADE_LABEL
end
