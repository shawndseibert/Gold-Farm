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

-- Farm ranking mixes the scan median with the sell-soon wall.
-- Median resists a one-scan spike. If the wall crashes under that mix, follow the crash.
-- A sell-soon spike above the mix is not chased.
function ns:FarmGrossPrice(itemID)
    local row = self:ItemPrice(itemID)
    if not row then
        return 0
    end
    local sell = row.sell or row.market or 0
    local median = row.median or row.market or 0
    if sell <= 0 and median <= 0 then
        return 0
    end
    if sell <= 0 then
        return median
    end
    if median <= 0 then
        return sell
    end
    local mixed = math.floor((median * 0.60) + (sell * 0.40) + 0.5)
    if sell < mixed then
        return sell
    end
    return mixed
end

function ns:FarmUnitPrice(itemID)
    local gross = self:FarmGrossPrice(itemID)
    local vendor = self:VendorPrice(itemID)
    if gross > 0 then
        local auction = math.floor(gross * (1 - ns.AH_CUT))
        if vendor > auction then
            return vendor, "vendor"
        end
        return auction, "ah"
    end
    if vendor > 0 then
        return vendor, "vendor"
    end
    return 0, "none"
end

-- True when a vendor sale pays at least as much as the auction sell-soon price after the cut.
-- An item with no auction price on the last scan stays unmarked.
function ns:ShouldVendor(itemID)
    if not itemID then
        return false
    end
    local vendor = self:VendorPrice(itemID)
    if vendor <= 0 then
        C_Item.RequestLoadItemDataByID(itemID)
        return false
    end
    local row = self:ItemPrice(itemID)
    if not row then
        return false
    end
    local unit = row.sell or row.market or row.median or 0
    if unit <= 0 then
        return false
    end
    local auction = math.floor(unit * (1 - ns.AH_CUT))
    return auction <= vendor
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
        last = ahdb
    end
    local oneForAll = type(OneForAllDB) == "table" and tonumber(OneForAllDB.ahScanLast) or 0
    if oneForAll > last then
        last = oneForAll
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
        if self:HasAHDB() then
            return "Waiting for AHDB auction scan..."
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
    elseif market.source == "ahdb" then
        text = text .. " · AHDB prices"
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
    scan.fromAHDB = false
    scan.expectAHDB = false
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
    market.source = scan.fromAHDB and "ahdb" or "scan"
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
        if scan.fromAHDB then
            ns:Print(string.format("Priced from the AHDB scan: %d listings, %d items.", listings, priced))
        else
            ns:Print(string.format("Auction scan finished: %d listings, %d items priced.", listings, priced))
        end
    else
        ns:Print(string.format(
            "Auction scan read only %d listings, %d items priced. Waiting in case the full list is still arriving.",
            listings,
            priced
        ))
    end
    RefreshScanUI()
    if ns.RefreshBagMarks then
        ns:RefreshBagMarks()
    end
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

local function AHDB()
    local adb = AuctionDB
    if type(adb) ~= "table" or type(adb.Listen) ~= "function" then
        return nil
    end
    return adb
end

function ns:HasAHDB()
    return AHDB() ~= nil
end

local function AHDBHouse(adb)
    if adb.house then
        return adb.house
    end
    if type(adb.ViewHouse) == "function" then
        local ok, house = pcall(adb.ViewHouse, adb)
        if ok and house then
            return house
        end
    end
    if type(adb.PlayerHouse) == "function" then
        local ok, house = pcall(adb.PlayerHouse, adb)
        if ok and house then
            return house
        end
    end
    return nil
end

local function AHDBAutoScan(adb)
    return adb and adb.db and adb.db.autoScan ~= false and not IsShiftKeyDown()
end

local function AHDBCanScan(adb)
    if not adb or type(adb.CanScan) ~= "function" then
        return false
    end
    local ok, can = pcall(adb.CanScan, adb)
    return ok and can and true or false
end

local function ImportAHDBScan(e)
    if not e or not e.n or e.n <= 0 then
        return false
    end
    if not ns.ahOpen then
        return false
    end
    ns:CollectWatchedItems()
    scan.waiting = false
    scan.active = true
    scan.fromAHDB = true
    scan.total = e.n
    scan.index = 0
    scan.listings = 0
    scan.playerName = UnitName("player") or ""
    wipe(scan.buckets)
    wipe(scan.classes)
    ns:Print(string.format("Reading AHDB scan: %d listings...", e.n))
    RefreshScanUI()

    local token = scan.token
    local function step()
        if not scan.active or scan.token ~= token then
            return
        end
        if not ns.ahOpen then
            ns:CancelScan("Auction house closed before the scan finished.")
            return
        end
        local last = math.min(e.n, scan.index + SCAN_CHUNK)
        for k = scan.index + 1, last do
            local itemID = e.item and e.item[k]
            local count = AsNumber(e.count and e.count[k])
            local buyoutPrice = AsNumber(e.buyout and e.buyout[k])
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
                    own = e.mine and e.mine[k] and true or false,
                }
            end
        end
        scan.index = last
        RefreshScanUI()
        if scan.index >= e.n then
            FinishScan()
            return
        end
        C_Timer.After(0, step)
    end
    step()
    return true
end

local function HasFreshFullMarket()
    local market = ns:MarketData()
    return market.complete
        and (market.listings or 0) >= FULL_SCAN_FLOOR
        and market.scannedAt
        and (GetServerTime() - market.scannedAt) < SCAN_COOLDOWN
end

local function ImportAHDBPrices()
    local adb = AHDB()
    if not adb or type(adb.LastPrice) ~= "function" then
        return false
    end
    local house = AHDBHouse(adb)
    if not house then
        return false
    end
    ns:CollectWatchedItems()
    local market = ns:MarketData()
    local previous = {}
    for itemID, row in pairs(market.items) do
        previous[itemID] = row
    end
    local previousAt = market.scannedAt or 0
    local previousComplete = market.complete
    local incoming = {}
    local priced = 0
    local newest = 0
    for itemID in pairs(scan.watched) do
        local ok, point = pcall(adb.LastPrice, adb, itemID, house)
        if ok and point and point[2] and point[2] > 0 then
            local minU = point[2]
            local median = point[3] or minU
            local qty = point[4] or 0
            incoming[itemID] = {
                min = minU,
                median = median,
                market = median,
                sell = minU,
                qty = qty,
                listings = 0,
                buyLimit = 0,
                buyQty = 0,
                buyCost = 0,
            }
            priced = priced + 1
            if point[1] and point[1] > newest then
                newest = point[1]
            end
        end
    end
    if priced <= 0 then
        return false
    end
    wipe(market.items)
    for itemID, row in pairs(incoming) do
        market.items[itemID] = row
    end
    market.scannedAt = newest > 0 and newest or GetServerTime()
    market.listings = 0
    market.complete = true
    market.source = "ahdb"
    if previousComplete then
        ns:ApplyMarketHistory(market, previous, previousAt, market.complete)
    end
    ns.scanVisitDone = true
    ns:FindFlips()
    ns:Print(string.format("Using AHDB prices for %d items. Flip depth needs a live AHDB scan.", priced))
    RefreshScanUI()
    if ns.RefreshBagMarks then
        ns:RefreshBagMarks()
    end
    return true
end

function ns:HookAHDB()
    local adb = AHDB()
    if not adb or self.ahdbHooked then
        return
    end
    self.ahdbHooked = true
    local ok, err = pcall(adb.Listen, adb, "SCAN_DATA", function(_, e)
        if not ns.ahOpen or scan.active then
            return
        end
        scan.waiting = false
        scan.token = scan.token + 1
        ImportAHDBScan(e)
    end)
    if not ok then
        self.ahdbHooked = false
        self:Print("Could not listen to AHDB scan data: " .. tostring(err))
    end
end

local function WaitForAHDB(token, auto)
    if scan.token ~= token or not scan.waiting or scan.active or not ns.ahOpen then
        return
    end
    local adb = AHDB()
    if adb and adb.scanState then
        scan.ahdbIdleAt = nil
        C_Timer.After(POLL_SECONDS, function()
            WaitForAHDB(token, auto)
        end)
        return
    end
    -- SCAN_DATA fires just after AHDB clears scanState. Give that listing snapshot a moment before walking the list ourselves.
    if not scan.ahdbIdleAt then
        scan.ahdbIdleAt = GetTime()
        C_Timer.After(POLL_SECONDS, function()
            WaitForAHDB(token, auto)
        end)
        return
    end
    if (GetTime() - scan.ahdbIdleAt) < 0.2 then
        C_Timer.After(POLL_SECONDS, function()
            WaitForAHDB(token, auto)
        end)
        return
    end
    local count = C_AuctionHouse.GetNumReplicateItems() or 0
    if count >= FULL_SCAN_FLOOR then
        BeginRead()
        return
    end
    -- AHDB starts its scan on AH open. Keep waiting a moment so a saved price import does not skip the live list.
    if scan.expectAHDB and (GetTime() - (scan.ahdbWaitAt or 0)) < 4 then
        C_Timer.After(POLL_SECONDS, function()
            WaitForAHDB(token, auto)
        end)
        return
    end
    if HasFreshFullMarket() then
        ns.scanVisitDone = true
        StopScan()
        RefreshScanUI()
        return
    end
    if ImportAHDBPrices() then
        StopScan()
        return
    end
    if scan.expectAHDB then
        C_Timer.After(POLL_SECONDS, function()
            WaitForAHDB(token, auto)
        end)
        return
    end
    if not auto then
        ns:Print("AHDB has no scan yet. Open the auction house and let AHDB finish its scan.")
    end
    StopScan()
    RefreshScanUI()
end

local function StartAHDBWait(auto, message)
    scan.waiting = true
    scan.requested = false
    scan.updateSeen = false
    scan.expectAHDB = true
    scan.ahdbWaitAt = GetTime()
    scan.token = scan.token + 1
    local token = scan.token
    ns:Print(message)
    RefreshScanUI()
    WaitForAHDB(token, auto)
    C_Timer.After(SCAN_WAIT, function()
        if scan.waiting and scan.token == token and not scan.active then
            local count = C_AuctionHouse.GetNumReplicateItems() or 0
            if count >= FULL_SCAN_FLOOR then
                BeginRead()
                return
            end
            if HasFreshFullMarket() then
                ns.scanVisitDone = true
                StopScan()
                RefreshScanUI()
                return
            end
            if ImportAHDBPrices() then
                StopScan()
                return
            end
            StopScan()
            ns:Print("AHDB scan did not finish in time.")
            RefreshScanUI()
        end
    end)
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
    self:HookAHDB()

    -- Forever allows one full ReplicateItems scan per client session window.
    -- When AHDB is loaded, let it own that scan and reuse its result.
    if self:HasAHDB() then
        local adb = AHDB()
        local count = C_AuctionHouse.GetNumReplicateItems() or 0
        if adb and adb.scanState then
            StartAHDBWait(auto, "Waiting for the AHDB auction scan...")
            return
        end
        if AHDBAutoScan(adb) and AHDBCanScan(adb) then
            StartAHDBWait(auto, "Waiting for AHDB to scan the auction house...")
            return
        end
        if not auto and AHDBCanScan(adb) and type(adb.Scan) == "function" then
            local ok, err = pcall(adb.Scan, adb)
            if not ok then
                self:Print("AHDB could not start a scan: " .. tostring(err))
            else
                StartAHDBWait(false, "Asked AHDB to scan the auction house...")
                return
            end
        end
        if count >= FULL_SCAN_FLOOR then
            scan.waiting = true
            scan.requested = false
            scan.updateSeen = true
            scan.token = scan.token + 1
            local token = scan.token
            self:Print("Reading the auction list AHDB already loaded...")
            RefreshScanUI()
            ArmWait(token)
            return
        end
        if HasFreshFullMarket() then
            ns.scanVisitDone = true
            return
        end
        if ImportAHDBPrices() then
            return
        end
        if AHDBAutoScan(adb) then
            if not auto then
                self:Print("AHDB has no scan yet. Open the auction house and let AHDB finish its scan.")
            end
            return
        end
        -- AHDB is loaded with auto scan off, so Gold Farm can still run its own scan.
    end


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
