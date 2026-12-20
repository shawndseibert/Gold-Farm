-- Gild/Prices.lua
local _, ns = ...

local SCAN_CHUNK = 1500
local SCAN_COOLDOWN = 15 * 60
local SCAN_WAIT = 120
local LAST_SCAN_CVAR = "gildLastScan"
local FULL_SCAN_FLOOR = 10000
local STABLE_SECONDS = 2
local RECENT_SCAN_SECONDS = SCAN_WAIT
local POLL_SECONDS = 0.5

local scan = {
    active = false,
    waiting = false,
    requested = false,
    updateSeen = false,
    incomplete = false,
    index = 0,
    total = 0,
    lastTotal = 0,
    lastCount = -1,
    stableAt = 0,
    listings = 0,
    token = 0,
    buckets = {},
    watched = {},
    classes = {},
    playerName = "",
}

local function AsNumber(value)
    if type(value) == "number" then
        return value
    end
    return tonumber(value) or 0
end

function ns:MarketData()
    local db = self.db
    if not db.markets then
        db.markets = {}
    end
    local key = (self.profile and self.profile.marketKey) or "unknown"
    local market = db.markets[key]
    if not market then
        market = { scannedAt = 0, items = {} }
        db.markets[key] = market
    end
    if not market.items then
        market.items = {}
    end
    return market
end

function ns:ItemPrice(itemID)
    local market = self:MarketData()
    return market.items[itemID]
end

function ns:VendorPrice(itemID)
    local _, _, _, _, _, _, _, _, _, _, sellPrice = C_Item.GetItemInfo(itemID)
    return sellPrice or 0
end

function ns:NetAHPrice(itemID)
    local row = self:ItemPrice(itemID)
    local unit = 0
    if row then
        unit = row.sell or row.market or row.median or 0
    end
    if unit > 0 then
        return math.floor(unit * (1 - ns.AH_CUT)), "ah"
    end
    local vendor = self:VendorPrice(itemID)
    if vendor > 0 then
        return vendor, "vendor"
    end
    return 0, "none"
end

-- Session haul uses the better of vendor and the auction price after the cut.
-- A listing under vendor is not the soon sale.
function ns:HaulUnitPrice(itemID)
    local auction, source = self:NetAHPrice(itemID)
    local vendor = self:VendorPrice(itemID)
    if source == "ah" and vendor > auction then
        return vendor, "vendor"
    end
    return auction, source
end

function ns:CollectWatchedItems()
    local watched = scan.watched
    wipe(watched)
    local catalog = self:CatalogItemIDs()
    for itemID in pairs(catalog) do
        watched[itemID] = true
        C_Item.RequestLoadItemDataByID(itemID)
    end

    for bag = Enum.BagIndex.Backpack, Enum.BagIndex.ReagentBag do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local itemID = C_Container.GetContainerItemID(bag, slot)
            if itemID then
                watched[itemID] = true
                C_Item.RequestLoadItemDataByID(itemID)
            end
        end
    end
    local loot = self.db and self.db.session and self.db.session.loot
    if loot then
        for itemID in pairs(loot) do
            watched[itemID] = true
            C_Item.RequestLoadItemDataByID(itemID)
        end
    end
    return watched
end

function ns:InitScanSession()
    if not C_CVar.GetCVar(LAST_SCAN_CVAR) then
        C_CVar.RegisterCVar(LAST_SCAN_CVAR, "0")
    end
end

local function LastFullScanTime()
    local last = tonumber(C_CVar.GetCVar(LAST_SCAN_CVAR)) or 0
    local ahdb = tonumber(C_CVar.GetCVar("ahdbLastScan")) or 0
    if ahdb > last then
        return ahdb
    end
    return last
end

function ns:ScanCooldownLeft()
    return math.max(0, SCAN_COOLDOWN - (GetServerTime() - LastFullScanTime()))
end

function ns:IsScanning()
    return scan.waiting or scan.active
end

function ns:ScanAgeText()
    if self:IsScanning() then
        if scan.active and scan.total > 0 then
            return string.format("Reading auctions %d / %d", scan.index, scan.total)
        end
        return "Waiting for auction scan data..."
    end
    local market = self:MarketData()
    if not market.scannedAt or market.scannedAt == 0 then
        return "No auction scan yet"
    end
    local age = math.max(0, GetServerTime() - market.scannedAt)
    local text
    if age < 60 then
        text = "Scan just now"
    elseif age < 3600 then
        text = string.format("Scan %dm ago", math.floor(age / 60))
    else
        text = string.format("Scan %dh ago", math.floor(age / 3600))
    end
    if market.listings and market.listings > 0 then
        text = text .. string.format(" · %d listings", market.listings)
    end
    if market.complete == false then
        return text .. " · partial list"
    end
    return text
end

local function RefreshScanUI()
    if ns.UI and ns.UI.frame and ns.UI.frame:IsShown() then
        ns.UI:Refresh()
    end
end

local function StopScan()
    scan.active = false
    scan.waiting = false
    scan.requested = false
    scan.updateSeen = false
    scan.index = 0
    scan.total = 0
    scan.lastCount = -1
    scan.stableAt = 0
    scan.token = scan.token + 1
    wipe(scan.buckets)
    wipe(scan.classes)
end

local function ItemClassID(itemID)
    local cached = scan.classes[itemID]
    if cached ~= nil then
        return cached
    end
    local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(itemID)
    scan.classes[itemID] = classID or false
    return scan.classes[itemID]
end

local function ShouldPrice(itemID)
    if scan.watched[itemID] then
        return true
    end
    local classID = ItemClassID(itemID)
    return classID == Enum.ItemClass.Tradegoods
        or classID == Enum.ItemClass.Consumable
        or classID == Enum.ItemClass.Reagent
        or classID == Enum.ItemClass.Weapon
        or classID == Enum.ItemClass.Armor
end

local function FinishScan()
    local market = ns:MarketData()
    local previous = {}
    for itemID, row in pairs(market.items) do
        previous[itemID] = row
    end
    local previousAt = market.scannedAt or 0
    local previousComplete = market.complete
    wipe(market.items)
    local priced = 0
    for itemID, bucket in pairs(scan.buckets) do
        market.items[itemID] = ns:SummarizeBucket(bucket)
        priced = priced + 1
    end
    market.scannedAt = GetServerTime()
    market.listings = scan.listings
    market.complete = scan.listings >= FULL_SCAN_FLOOR
    if previousComplete then
        ns:ApplyMarketHistory(market, previous, previousAt, market.complete)
    end
    local listings = scan.listings
    local complete = market.complete
    scan.lastTotal = scan.total
    scan.incomplete = not complete
    StopScan()
    ns.scanVisitDone = complete
    ns:FindFlips()
    if complete then
        ns:Print(string.format("Auction scan finished: %d listings, %d items priced.", listings, priced))
    else
        ns:Print(string.format(
            "Auction scan read only %d listings, %d items priced. Waiting in case the full list is still arriving.",
            listings,
            priced
        ))
    end
    RefreshScanUI()
end

local function ProcessChunk()
    if not scan.active then
        return
    end
    if not ns.ahOpen then
        ns:CancelScan("Auction house closed before the scan finished.")
        return
    end

    local last = math.min(scan.total - 1, scan.index + SCAN_CHUNK - 1)
    for i = scan.index, last do
        local _, _, count, _, _, _, _, _, _, buyoutPrice, _, _, _, owner, _, _, itemID = C_AuctionHouse.GetReplicateItemInfo(i)
        count = AsNumber(count)
        buyoutPrice = AsNumber(buyoutPrice)
        if itemID then
            scan.listings = scan.listings + 1
        end
        if itemID and count > 0 and buyoutPrice > 0 and ShouldPrice(itemID) then
            local unit = math.floor(buyoutPrice / count)
            local bucket = scan.buckets[itemID]
            if not bucket then
                bucket = { min = unit, qty = 0, listings = 0, stacks = {} }
                scan.buckets[itemID] = bucket
            end
            if unit < bucket.min then
                bucket.min = unit
            end
            bucket.qty = bucket.qty + count
            bucket.listings = bucket.listings + 1
            bucket.stacks[#bucket.stacks + 1] = {
                unit = unit,
                count = count,
                own = owner ~= nil and owner == scan.playerName,
            }
        end
    end
    scan.index = last + 1
    RefreshScanUI()
    if scan.index >= scan.total then
        FinishScan()
        return
    end
    C_Timer.After(0, ProcessChunk)
end

local function BeginRead()
    local total = C_AuctionHouse.GetNumReplicateItems() or 0
    if total <= 0 then
        return false
    end
    scan.waiting = false
    scan.active = true
    scan.total = total
    scan.index = 0
    scan.listings = 0
    scan.playerName = UnitName("player") or ""
    wipe(scan.buckets)
    wipe(scan.classes)
    ns:Print(string.format("Reading %d auction listings...", total))
    RefreshScanUI()
    ProcessChunk()
    return true
end

local function ScanLooksRecent()
    return (GetServerTime() - LastFullScanTime()) < RECENT_SCAN_SECONDS
end

local function CanAcceptCount(count)
    if count <= 0 then
        return false
    end
    if scan.requested and not scan.updateSeen then
        return false
    end
    -- Forever full scans are far larger than a leftover page. Keep waiting while one is in flight.
    if (scan.requested or ScanLooksRecent()) and count < FULL_SCAN_FLOOR then
        return false
    end
    return true
end

local function PollForList(token)
    if scan.token ~= token or not scan.waiting or scan.active or not ns.ahOpen then
        return
    end
    local count = C_AuctionHouse.GetNumReplicateItems() or 0
    if count ~= scan.lastCount then
        scan.lastCount = count
        scan.stableAt = GetTime()
    elseif CanAcceptCount(count) and scan.stableAt > 0 and (GetTime() - scan.stableAt) >= STABLE_SECONDS then
        BeginRead()
        return
    end
    C_Timer.After(POLL_SECONDS, function()
        PollForList(token)
    end)
end

local function ArmWait(token)
    scan.lastCount = -1
    scan.stableAt = 0
    PollForList(token)
    C_Timer.After(SCAN_WAIT, function()
        if scan.waiting and scan.token == token then
            local count = C_AuctionHouse.GetNumReplicateItems() or 0
            if count > 0 then
                BeginRead()
                return
            end
            if scan.requested and scan.previousCVar then
                C_CVar.SetCVar(LAST_SCAN_CVAR, scan.previousCVar)
            end
            local remain = ns:ScanCooldownLeft()
            StopScan()
            if remain > 0 then
                ns:Print(string.format(
                    "No auction list arrived. Next full scan in %d min %02d s.",
                    math.floor(remain / 60),
                    remain % 60
                ))
            else
                ns:Print("No auction scan data arrived. The house may still be busy. Try again in a moment.")
            end
            RefreshScanUI()
        end
    end)
end

function ns:CancelScan(message)
    if not self:IsScanning() then
        return
    end
    StopScan()
    if message then
        self:Print(message)
    end
    RefreshScanUI()
end

function ns:StartScan(auto)
    if self:IsScanning() then
        if not auto then
            self:Print("A scan is already running.")
        end
        return
    end
    if not self.ahOpen then
        if not auto then
            self:Print("Open the auction house, then type /gf scan.")
        end
        return
    end

    self:ReadProfile()
    self:CollectWatchedItems()

    local left = self:ScanCooldownLeft()
    if left > 0 then
        -- A full scan may already be running, or a leftover list may still be loading.
        -- Do not read a short count while that list can still grow.
        scan.waiting = true
        scan.requested = false
        scan.updateSeen = false
        scan.token = scan.token + 1
        local token = scan.token
        self:Print("Waiting for the full auction list...")
        RefreshScanUI()
        ArmWait(token)
        return
    end
    if not C_AuctionHouse.IsThrottledMessageSystemReady() then
        self:Print("The auction house is busy. Wait a moment and scan again.")
        if auto then
            C_Timer.After(2, function()
                if ns.ahOpen and not ns:IsScanning() and not ns.scanVisitDone then
                    ns:StartScan(true)
                end
            end)
        end
        return
    end

    scan.waiting = true
    scan.requested = true
    scan.updateSeen = false
    scan.token = scan.token + 1
    local token = scan.token
    local previous = C_CVar.GetCVar(LAST_SCAN_CVAR) or "0"
    C_CVar.SetCVar(LAST_SCAN_CVAR, tostring(GetServerTime()))
    C_AuctionHouse.ReplicateItems()
    scan.previousCVar = previous
    self:Print("Scanning the auction house...")
    RefreshScanUI()
    ArmWait(token)
end

function ns:OnReplicateList()
    if not self.ahOpen then
        return
    end
    local count = C_AuctionHouse.GetNumReplicateItems() or 0
    if scan.waiting and not scan.active then
        scan.updateSeen = true
        scan.lastCount = count
        scan.stableAt = GetTime()
        if count > scan.lastTotal then
            scan.lastTotal = count
        end
        return
    end
    -- A short read can finish before the full Forever list arrives. Read again if it grows.
    if scan.incomplete and not scan.active and not scan.waiting and count >= FULL_SCAN_FLOOR and count > (scan.lastTotal or 0) then
        self:CollectWatchedItems()
        BeginRead()
    end
end

function ns:CreateScanFrame()
    -- Scan reading uses C_Timer chunks, so no OnUpdate frame is required.
end
