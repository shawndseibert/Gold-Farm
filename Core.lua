-- Gild/Core.lua
local addonName, ns = ...

ns.name = addonName
ns.version = C_AddOns.GetAddOnMetadata(addonName, "Version") or "dev"
ns.ahOpen = false
ns.merchantOpen = false
ns.mailOpen = false

local defaults = {
    enabled = true,
    autoScan = true,
    bagHighlights = true,
    bagHighlightsAway = false,
    ignoredItems = {},
    markets = {},
    ledger = {},
    npcTypes = {},
    session = {},
    collapsed = false,
    shown = false,
}

local function ApplyDefaults(target, source)
    for key, value in pairs(source) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then
                target[key] = {}
            end
            ApplyDefaults(target[key], value)
        elseif target[key] == nil then
            target[key] = value
        end
    end
    return target
end

local events = CreateFrame("Frame")
local handlers = {}

function ns:RegisterEvent(event, handler)
    handlers[event] = handler
    events:RegisterEvent(event)
end

events:SetScript("OnEvent", function(_, event, ...)
    local handler = handlers[event]
    if handler then
        handler(...)
    end
end)

function ns:Print(...)
    print("|cffd4af37Gold Farm|r:", ...)
end

local function RefreshIfShown()
    ns:RefreshInfoBar()
    if not ns.UI then
        return
    end
    if ns.UI.frame and ns.UI.frame:IsShown() then
        ns.UI:Refresh()
    elseif ns.UI.widget and ns.UI.widget:IsShown() then
        ns.UI:RefreshWidget()
    end
end

-- Bag, loot, and money fire often. Rebuild only the session numbers, not the full farm rank.
local function RefreshSessionLive()
    ns:RefreshInfoBar()
    if not ns.UI then
        return
    end
    if ns.UI.frame and ns.UI.frame:IsShown() then
        ns.UI:RefreshLive()
    elseif ns.UI.widget and ns.UI.widget:IsShown() then
        ns.UI:RefreshWidget()
    end
end

ns:RegisterEvent("ADDON_LOADED", function(loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    GildDB = ApplyDefaults(GildDB or {}, defaults)
    ns.db = GildDB
    ns:CreateScanFrame()
    events:UnregisterEvent("ADDON_LOADED")
end)

ns:RegisterEvent("PLAYER_LOGIN", function()
    ns:ReadProfile()
    ns:CatalogItemIDs()
    ns:InitScanSession()
    ns:HookAHDB()
    ns:StartSession()
    ns:DropNames()
    ns:InitBagMarks()
    if MerchantFrame and MerchantFrame:IsShown() then
        ns.merchantOpen = true
    end
    if AuctionHouseFrame and AuctionHouseFrame:IsShown() then
        ns.ahOpen = true
    end
    ns:QueueBagMarks()
    if ns.db.enabled then
        ns.UI:RestoreOnLogin()
        ns:ShowLauncher()
        if ns:HasAHDB() then
            ns:Print("loaded. Open it from OneForAll, the minimap AddOns menu, or /gf. Opening the auction house uses the AHDB scan.")
        else
            ns:Print("loaded. Open it from OneForAll, the minimap AddOns menu, or /gf. Opening the auction house starts a scan.")
        end
    end
end)

ns:RegisterEvent("AUCTION_HOUSE_SHOW", function()
    ns.ahOpen = true
    ns.scanVisitDone = false
    ns:QueueBagMarks()
    RefreshIfShown()
    if ns.db.autoScan ~= false then
        C_Timer.After(0.4, function()
            if ns.ahOpen and not ns.scanVisitDone then
                ns:StartScan(true)
            end
        end)
    end
    C_Timer.After(1.2, function()
        if ns.ahOpen then
            ns:QueryListedAuctions()
        end
    end)
end)

ns:RegisterEvent("AUCTION_HOUSE_CLOSED", function()
    ns.ahOpen = false
    ns:RefreshBagMarks()
    ns:CancelScan("Auction house closed before the scan finished.")
    RefreshIfShown()
end)

ns:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE", function()
    ns:OnReplicateList()
end)

ns:RegisterEvent("OWNED_AUCTIONS_UPDATED", function()
    ns:ReadListedAuctions()
    RefreshIfShown()
end)

ns:RegisterEvent("MAIL_SHOW", function()
    ns.mailOpen = true
    local canCheck, secondsUntilAllowed = C_Mail.CanCheckInbox()
    if canCheck then
        CheckInbox()
    else
        C_Timer.After(secondsUntilAllowed or 1, function()
            if ns.mailOpen and C_Mail.CanCheckInbox() then
                CheckInbox()
            end
        end)
    end
    ns:ReadMailbox()
    RefreshIfShown()
end)

ns:RegisterEvent("MAIL_INBOX_UPDATE", function()
    ns:ReadMailbox()
    RefreshIfShown()
end)

ns:RegisterEvent("MAIL_CLOSED", function()
    ns.mailOpen = false
    RefreshIfShown()
end)

ns:RegisterEvent("BAG_UPDATE_DELAYED", function()
    RefreshSessionLive()
    ns:QueueBagMarks()
end)

ns:RegisterEvent("BAG_OPEN", function()
    ns:QueueBagMarks()
end)

ns:RegisterEvent("BAG_NEW_ITEMS_UPDATED", function()
    ns:QueueBagMarks()
end)

ns:RegisterEvent("PLAYER_REGEN_ENABLED", function()
    ns:InitBagMarks()
    ns:QueueBagMarks()
    RefreshIfShown()
end)

ns:RegisterEvent("PLAYER_TARGET_CHANGED", function()
    if ns:RememberTargetType() then
        RefreshIfShown()
    end
end)

ns:RegisterEvent("PLAYER_LOGOUT", function()
    ns:MarkSessionLogout()
end)

ns:RegisterEvent("PLAYER_LEAVING_WORLD", function()
    ns:MarkSessionLogout()
end)

ns:RegisterEvent("CHAT_MSG_LOOT", function(text, _, _, _, _, _, _, _, _, _, _, guid)
    ns:OnSessionLoot(text, guid)
    RefreshSessionLive()
end)

ns:RegisterEvent("CHAT_MSG_MONEY", function()
    ns:OnSessionMoneyChat()
end)

ns:RegisterEvent("PLAYER_MONEY", function()
    ns:OnSessionMoney()
    RefreshSessionLive()
end)

ns:RegisterEvent("QUEST_TURNED_IN", function(_, _, moneyReward)
    ns:OnSessionQuest(moneyReward)
    RefreshSessionLive()
end)

ns:RegisterEvent("MERCHANT_SHOW", function()
    ns.merchantOpen = true
    ns:QueueBagMarks()
    ns:OnSessionMerchant(true)
end)

ns:RegisterEvent("MERCHANT_CLOSED", function()
    ns.merchantOpen = false
    ns:RefreshBagMarks()
    ns:OnSessionMerchant(false)
end)

ns:RegisterEvent("UPDATE_INVENTORY_DURABILITY", function()
    ns:OnSessionRepair()
    RefreshSessionLive()
end)

ns:RegisterEvent("AUCTION_HOUSE_PURCHASE_COMPLETED", function()
    ns:OnSessionAuctionBuy()
    RefreshSessionLive()
end)

ns:RegisterEvent("AUCTION_HOUSE_AUCTION_CREATED", function()
    ns:OnSessionAuctionFee()
    RefreshSessionLive()
end)

local farmRefreshQueued = false

local function QueueFarmRefresh()
    if farmRefreshQueued then
        return
    end
    farmRefreshQueued = true
    C_Timer.After(0.25, function()
        farmRefreshQueued = false
        RefreshIfShown()
    end)
end

ns:RegisterEvent("GET_ITEM_INFO_RECEIVED", function(itemID, success)
    ns:OnSessionItemInfo()
    RefreshSessionLive()
    ns:QueueBagMarks()
    if success and itemID and ns:CatalogItemIDs()[itemID] then
        QueueFarmRefresh()
    end
end)

SLASH_GILD1 = "/gf"
SLASH_GILD2 = "/goldfarm"
SLASH_GILD3 = "/gild"
SlashCmdList["GILD"] = function(msg)
    local command = (msg or ""):match("^(%S*)") or ""
    command = command:lower()

    if command == "" then
        ns.UI:Toggle()
    elseif command == "bags" then
        ns:RefreshBagMarks(true)
    elseif command == "scan" then
        ns:StartScan()
        ns.UI:Show()
    elseif command == "show" then
        ns.UI:Show()
    elseif command == "go" then
        ns.UI:Show()
        local advice = ns.UI.selected or (ns.advice and ns.advice[1])
        if advice then
            ns:TakeMeThere(advice.entry)
        end
    elseif command == "coin" then
        ns.UI:ResetCoinPosition()
        ns.UI:ShowCoin()
        ns:Print("gold coin moved back to the right edge.")
    elseif command == "ahf" or command == "flip" then
        ns.UI:ShowTab("ahf")
    elseif command == "session" or command == "details" then
        ns.UI:ShowTab("session")
    elseif command == "settings" or command == "config" then
        ns.UI:ShowTab("settings")
    elseif command == "mini" or command == "widget" then
        ns.UI:Collapse()
    else
        ns:Print("commands: /gf, /gf bags, /gf scan, /gf go, /gf coin, /gf ahf, /gf session, /gf settings, /gf mini")
    end
end
