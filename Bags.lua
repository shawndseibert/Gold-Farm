-- Flashes bag items at a merchant or the auction house, optionally everywhere.
-- Gold means sell on the auction house. Red means vendor.
local addonName, ns = ...

local tooltipReady = false
local markRefreshQueued = false
local lastError
local announced = false

-- Both numeric IDs and numeric strings occur on bag widgets.
local function SlotNumber(value)
    if ns:IsSecret(value) then
        return nil
    end
    if type(value) == "number" then
        return value
    end
    if type(value) == "string" then
        return tonumber(value)
    end
    return nil
end

local function SlotIDs(button)
    if not button then
        return nil, nil
    end
    local slot = nil
    if button.GetID then
        slot = SlotNumber(button:GetID())
    end
    local bag = nil
    -- Bagnon stores the bag on GetBag. Blizzard bags use GetBagID.
    if button.GetBag then
        bag = SlotNumber(button:GetBag())
    end
    if bag == nil and button.GetSlotAndBagID then
        local slotID, bagID = button:GetSlotAndBagID()
        slot = slot or SlotNumber(slotID)
        bag = SlotNumber(bagID)
    end
    if bag == nil and button.GetBagID then
        bag = SlotNumber(button:GetBagID())
    end
    if bag == nil then
        bag = SlotNumber(button.bagID) or SlotNumber(button.bag)
    end
    if bag == nil and button.GetAttribute then
        bag = SlotNumber(button:GetAttribute("bagid"))
    end
    return bag, slot
end

local function SlotItemID(bag, slot, info)
    local itemID = SlotNumber(info and info.itemID)
    if itemID then
        return itemID
    end
    itemID = SlotNumber(C_Container.GetContainerItemID(bag, slot))
    if itemID then
        return itemID
    end
    local link = info and info.hyperlink
    if ns:IsSecret(link) or type(link) ~= "string" then
        link = C_Container.GetContainerItemLink(bag, slot)
    end
    if ns:IsSecret(link) or type(link) ~= "string" then
        return nil
    end
    return tonumber(link:match("item:(%d+)"))
end

function ns:SaleWindowOpen()
    -- Core seeds these at login. A closing frame may still be shown during its close event.
    return self.merchantOpen or self.ahOpen
end

local function HighlightsEnabled()
    return ns.db and ns.db.bagHighlights
end

local function ShowAway()
    return ns.db and ns.db.bagHighlightsAway
end

local function ShouldHighlight()
    return HighlightsEnabled() and (ns:SaleWindowOpen() or ShowAway())
end

local function IgnoreTable()
    if not ns.db then
        return nil
    end
    if type(ns.db.ignoredItems) ~= "table" then
        ns.db.ignoredItems = {}
    end
    return ns.db.ignoredItems
end

local function IgnoredEntry(itemID)
    local list = IgnoreTable()
    if not list or not itemID then
        return nil
    end
    local value = list[itemID]
    if value == nil then
        value = list[tostring(itemID)]
    end
    return value
end

function ns:IsBagItemIgnored(itemID)
    itemID = SlotNumber(itemID)
    return IgnoredEntry(itemID) ~= nil
end

local function ItemName(itemID)
    local name = C_Item.GetItemNameByID(itemID)
    if ns:IsSecret(name) or type(name) ~= "string" or name == "" then
        C_Item.RequestLoadItemDataByID(itemID)
        local stored = IgnoredEntry(itemID)
        if type(stored) == "string" and stored ~= "" then
            return stored
        end
        return "Item " .. itemID
    end
    return name
end

local function IgnoredCount()
    local list = IgnoreTable()
    local count = 0
    if not list then
        return 0
    end
    for _ in pairs(list) do
        count = count + 1
    end
    return count
end

function ns:ToggleBagIgnore(itemID)
    itemID = SlotNumber(itemID)
    local list = IgnoreTable()
    if not itemID or not list then
        return
    end
    if IgnoredEntry(itemID) ~= nil then
        list[itemID] = nil
        list[tostring(itemID)] = nil
        ns:Print("stopped ignoring " .. ItemName(itemID) .. ".")
    else
        list[itemID] = ItemName(itemID)
        list[tostring(itemID)] = nil
        ns:Print("ignoring " .. list[itemID] .. ". Ctrl-Right-Click it again to stop.")
    end
    ns:RefreshBagMarks()
end

-- "vendor" when the vendor is the better sale, or the item is bound and the vendor will buy it.
-- "sell" when the item is unbound and the auction house pays more after the cut.
function ns:BagSlotSaleKind(bag, slot)
    bag = SlotNumber(bag)
    slot = SlotNumber(slot)
    if not bag or bag < Enum.BagIndex.Backpack or bag > Enum.BagIndex.ReagentBag or not slot or slot < 1 then
        return nil
    end
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if ns:IsSecret(info) or not info or (issecrettable and issecrettable(info)) then
        return nil
    end
    if ns:IsSecret(info.isBound) or ns:IsSecret(info.hasNoValue) then
        return nil
    end
    local itemID = SlotItemID(bag, slot, info)
    if not itemID then
        return nil
    end
    if self:IsBagItemIgnored(itemID) then
        return nil
    end
    local quest = C_Container.GetContainerItemQuestInfo(bag, slot)
    if ns:IsSecret(quest) or (quest and (ns:IsSecret(quest.isQuestItem) or quest.isQuestItem)) then
        return nil
    end
    local _, _, _, _, _, _, _, _, _, _, vendor, classID = C_Item.GetItemInfo(itemID)
    if ns:IsSecret(vendor) or ns:IsSecret(classID) then
        return nil
    end
    if not vendor or not classID then
        C_Item.RequestLoadItemDataByID(itemID)
        return nil
    end
    if classID == Enum.ItemClass.Questitem or classID == Enum.ItemClass.Key then
        return nil
    end
    if info.isBound then
        if not info.hasNoValue and vendor > 0 then
            return "vendor", itemID, true
        end
        return nil
    end
    local auction, source = self:NetAHPrice(itemID)
    if source == "ah" then
        if auction > vendor then
            return "sell", itemID
        elseif vendor > 0 and not info.hasNoValue then
            return "vendor", itemID
        end
    end
    return nil
end

function ns:BagSlotShouldVendor(bag, slot)
    return self:BagSlotSaleKind(bag, slot) == "vendor"
end

-- Own the textures, not Bagnon's quality border or Blizzard's new-item flash.
local overlays = {}
local pass = 0

local function CreateOverlay(button)
    local wash = button:CreateTexture(nil, "OVERLAY", nil, 6)
    wash:SetAllPoints(button)
    wash:Hide()

    local border = button:CreateTexture(nil, "OVERLAY", nil, 7)
    border:SetTexture("interface\\buttons\\ui-actionbutton-border")
    border:SetBlendMode("ADD")
    border:SetSize(62, 62)
    border:SetPoint("CENTER", button, "CENTER", 0, 0)
    border:Hide()
    local overlay = { wash = wash, border = border }
    overlays[button] = overlay
    return overlay
end

local function CreateFlash(button, overlay)
    local flash = button:CreateAnimationGroup()
    flash:SetLooping("BOUNCE")
    local washAlpha = flash:CreateAnimation("Alpha")
    assert(washAlpha:SetTarget(overlay.wash), "could not target bag wash")
    washAlpha:SetFromAlpha(0.25)
    washAlpha:SetToAlpha(0.7)
    washAlpha:SetDuration(0.4)
    washAlpha:SetOrder(1)
    local borderAlpha = flash:CreateAnimation("Alpha")
    assert(borderAlpha:SetTarget(overlay.border), "could not target bag border")
    borderAlpha:SetFromAlpha(0.45)
    borderAlpha:SetToAlpha(1)
    borderAlpha:SetDuration(0.4)
    borderAlpha:SetOrder(1)
    return flash
end

local function ClearUnused()
    for _, overlay in pairs(overlays) do
        if overlay.pass and overlay.pass ~= pass then
            overlay.pass = nil
            overlay.wash:Hide()
            overlay.border:Hide()
            if overlay.flash then
                overlay.flash:Stop()
            end
        end
    end
end

local function ReportError(err)
    local message = ns:IsSecret(err) and "restricted bag data" or tostring(err)
    if lastError ~= message then
        lastError = message
        ns:Print("bag flash failed: " .. message)
    end
end

local function PaintButton(button, counts)
    local bag, slot = SlotIDs(button)
    local kind = ns:BagSlotSaleKind(bag, slot)
    if not kind then
        return
    end
    local overlay = overlays[button] or CreateOverlay(button)
    overlay.pass = pass
    local green, blue = 0.82, 0.15
    if kind == "vendor" then
        green, blue = 0.12, 0.08
    end
    overlay.wash:SetColorTexture(1, green, blue, 0.55)
    overlay.border:SetVertexColor(1, green, blue)
    overlay.wash:Show()
    overlay.border:Show()
    if not overlay.wash:IsVisible() or not overlay.border:IsVisible() then
        return
    end
    counts[kind] = counts[kind] + 1
    -- Leave a static mark if the client refuses animation setup.
    if overlay.flash == nil then
        overlay.flash = false
        overlay.flash = CreateFlash(button, overlay)
    end
    if overlay.flash then
        if not overlay.flash:IsPlaying() then
            overlay.flash:Play()
        end
        if overlay.flash:IsPlaying() then
            counts.playing = counts.playing + 1
        end
    else
        counts.errors = counts.errors + 1
    end
end

local function VisitButton(button, counts)
    if not button or not button:IsVisible() then
        return
    end
    counts.visible = counts.visible + 1
    local ok, err = pcall(PaintButton, button, counts)
    if not ok then
        counts.errors = counts.errors + 1
        ReportError(err)
    end
end

local function BagnonInventory()
    local frames = Bagnon and Bagnon.Frames
    if frames and frames.Get then
        -- Before first open the registry returns a descriptor, not a frame.
        local frame = frames:Get("inventory")
        if frame and frame.IsVisible then
            return frame
        end
    end
    return _G.BagnonInventory1
end

local function MarkBlizzardFrame(frame, counts)
    if not frame or not frame:IsVisible() then
        return
    end
    if frame.EnumerateValidItems then
        for _, button in frame:EnumerateValidItems() do
            VisitButton(button, counts)
        end
    elseif frame.Items then
        for _, button in ipairs(frame.Items) do
            VisitButton(button, counts)
        end
    end
end

local function PaintInventory(counts)
    local frame = BagnonInventory()
    if frame and frame:IsVisible() then
        counts.provider = "Bagnon"
        if frame.IsCached and frame:IsCached() then
            counts.provider = "Bagnon (offline character)"
            return
        end
        -- Layout rebuilds buttons from the active filter. byBag includes unused slots.
        local group = frame.ItemGroup
        if group and group.buttons then
            for _, button in ipairs(group.buttons) do
                VisitButton(button, counts)
            end
        end
        return
    end
    counts.provider = "Blizzard"
    if ContainerFrameUtil_EnumerateContainerFrames then
        for _, container in ContainerFrameUtil_EnumerateContainerFrames() do
            MarkBlizzardFrame(container, counts)
        end
    else
        MarkBlizzardFrame(ContainerFrameCombinedBags, counts)
        for i = 1, NUM_CONTAINER_FRAMES or 13 do
            MarkBlizzardFrame(_G["ContainerFrame" .. i], counts)
        end
    end
end

function ns:RefreshBagMarks(diagnostic)
    self:HookBagIgnoreClicks()
    pass = pass + 1
    local atVendorOrAH = self:SaleWindowOpen()
    if not atVendorOrAH then
        announced = false
    end
    if not ShouldHighlight() then
        announced = false
        lastError = nil
        ClearUnused()
        if diagnostic then
            if HighlightsEnabled() then
                self:Print("Highlights are set to vendors and the auction house only. Change this in your bag settings.")
            else
                self:Print("Sale highlights are off. Enable them in your bag settings.")
            end
        end
        return
    end
    if InCombatLockdown() then
        ClearUnused()
        if diagnostic then
            self:Print("Bag marks will refresh after combat.")
        end
        return
    end
    local counts = { visible = 0, sell = 0, vendor = 0, playing = 0, errors = 0 }
    local ok, err = pcall(PaintInventory, counts)
    ClearUnused()
    if not ok then
        ReportError(err)
        return
    end
    if diagnostic or (atVendorOrAH and not announced and counts.visible > 0) then
        announced = atVendorOrAH and counts.visible > 0
        self:Print(string.format("%s %s: %d visible slots, %d gold (AH), %d red (vendor), %d flashing, %d ignored, %d errors.",
            self.version or addonName, counts.provider, counts.visible, counts.sell, counts.vendor, counts.playing, IgnoredCount(), counts.errors))
    end
end

local function RefreshAfterLayout()
    markRefreshQueued = false
    ns:RefreshBagMarks()
end

function ns:QueueBagMarks()
    ns:HookBagIgnoreClicks()
    if markRefreshQueued or not ShouldHighlight() then
        return
    end
    markRefreshQueued = true
    -- Bagnon calls Update before showing a button and adding it to the layout.
    C_Timer.After(0.08, RefreshAfterLayout)
end

local function ToggleHighlights()
    ns.db.bagHighlights = not HighlightsEnabled()
    ns:RefreshBagMarks()
end

local function ToggleAway()
    ns.db.bagHighlightsAway = not ShowAway()
    ns:RefreshBagMarks()
end

local function StopIgnoring(itemID)
    ns:ToggleBagIgnore(itemID)
end

local function HighlightMenu(_, root)
    root:CreateTitle("Gold Farm")
    root:CreateCheckbox("Show sale highlights", HighlightsEnabled, ToggleHighlights)
    local away = root:CreateCheckbox("Also show away from vendors and the AH", ShowAway, ToggleAway)
    away:SetEnabled(HighlightsEnabled)
    root:CreateDivider()
    local ignored = root:CreateButton("Ignored items")
    local list = IgnoreTable()
    local rows = {}
    if list then
        for key, value in pairs(list) do
            local itemID = SlotNumber(key) or tonumber(key)
            if itemID then
                rows[#rows + 1] = { id = itemID, name = ItemName(itemID) }
            end
        end
    end
    table.sort(rows, function(a, b)
        return a.name < b.name
    end)
    if #rows == 0 then
        local empty = ignored:CreateButton("None. Ctrl-Right-Click a bag item.")
        empty:SetEnabled(false)
    else
        for i = 1, #rows do
            ignored:CreateButton("Stop ignoring " .. rows[i].name, StopIgnoring, rows[i].id)
        end
    end
end

local function OpenHighlightMenu(button)
    GameTooltip:Hide()
    MenuUtil.CreateContextMenu(button, HighlightMenu)
end

local function ShowSettingsTip(button)
    GameTooltip:SetOwner(button, "ANCHOR_LEFT")
    GameTooltip:SetText("Gold Farm: Sale highlights", 1, 0.82, 0.15)
    GameTooltip:AddLine("Gold: Auction house    Red: Vendor", 1, 1, 1)
    GameTooltip:AddLine("Ctrl-Right-Click a bag item to ignore it.", 0.82, 0.78, 0.66, true)
    GameTooltip:Show()
end

local function HideSettingsTip()
    GameTooltip:Hide()
end

local settingsButtons = {}
local bagnonMenu
local backpackMenuReady = false

-- Bagnon lays out these 20px buttons before positioning the title and search field.
local function InventorySettingsButton(frame)
    local button = settingsButtons[frame]
    if not button and not InCombatLockdown() then
        button = CreateFrame("Button", nil, frame, "BagnonButtonTemplate")
        button.Icon:SetAtlas("gear", false)
        button.Icon:SetSize(18, 18)
        button.Icon:SetPoint("CENTER", button, "CENTER", 0, 0)
        button:SetScript("OnEnter", ShowSettingsTip)
        button:SetScript("OnLeave", HideSettingsTip)
        button:SetScript("OnClick", OpenHighlightMenu)
        settingsButtons[frame] = button
    end
    return button
end

local function AddBackpackSettings(owner, root)
    if owner and owner.GetID and owner:GetID() == Enum.BagIndex.Backpack then
        root:CreateDivider()
        HighlightMenu(owner, root)
    end
end

local function InitBagSettings()
    local menu = Bagnon and Bagnon.Inventory and Bagnon.Inventory.MenuButtons
    if menu then
        if bagnonMenu ~= menu then
            table.insert(menu, InventorySettingsButton)
            bagnonMenu = menu
        end
        local frame = BagnonInventory()
        if frame and frame:IsVisible() and not settingsButtons[frame] and frame.Layout then
            frame:Layout()
        end
    end
    if not backpackMenuReady and Menu and Menu.ModifyMenu then
        Menu.ModifyMenu("MENU_CONTAINER_FRAME", AddBackpackSettings)
        backpackMenuReady = true
    end
end

local function TooltipItemID(tooltip)
    if not tooltip or not tooltip.GetItem then
        return nil
    end
    local _, link, itemID = tooltip:GetItem()
    itemID = ns:SafeNumber(itemID)
    if itemID then
        return itemID
    end
    if ns:IsSecret(link) or type(link) ~= "string" then
        return nil
    end
    return tonumber(link:match("item:(%d+)"))
end

local function AddSaleTooltip(tooltip)
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then
        return
    end
    local owner = tooltip.GetOwner and tooltip:GetOwner()
    if owner and owner.GetBag and owner.IsCached and owner:IsCached() then
        return
    end
    local bag, slot = SlotIDs(owner)
    local kind, itemID, bound
    if bag and slot then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if not ns:IsSecret(info) and info and not (issecrettable and issecrettable(info)) then
            itemID = SlotItemID(bag, slot, info)
        end
        if itemID and ns:IsBagItemIgnored(itemID) then
            tooltip:AddLine(" ")
            tooltip:AddLine("Gold Farm is ignoring this item.", 0.82, 0.78, 0.66, true)
            tooltip:AddLine("Ctrl-Right-Click to stop ignoring it.", 0.82, 0.78, 0.66, true)
            tooltip:Show()
            return
        end
        kind, itemID, bound = ns:BagSlotSaleKind(bag, slot)
    else
        itemID = TooltipItemID(tooltip)
        if itemID and ns:IsBagItemIgnored(itemID) then
            return
        end
        if itemID and ns:ShouldVendor(itemID) then
            kind = "vendor"
        end
    end
    if bag and slot and itemID then
        tooltip:AddLine(" ")
        if kind == "sell" then
            local auction = ns:NetAHPrice(itemID)
            tooltip:AddLine("Sell this on the auction house.", 1, 0.82, 0.15, true)
            tooltip:AddLine("Auction pays " .. ns:MoneyText(auction) .. " each after the cut.", 0.82, 0.78, 0.66, true)
        elseif kind == "vendor" and bound then
            tooltip:AddLine("Vendor this. It is bound to you and cannot be auctioned.", 1, 0.25, 0.18, true)
            tooltip:AddLine("Vendor pays " .. ns:MoneyText(ns:VendorPrice(itemID)) .. " each.", 0.82, 0.78, 0.66, true)
        elseif kind == "vendor" then
            tooltip:AddLine("Vendor this. The auction house pays no more after the cut.", 1, 0.25, 0.18, true)
            tooltip:AddLine("Vendor pays " .. ns:MoneyText(ns:VendorPrice(itemID)) .. " each.", 0.82, 0.78, 0.66, true)
        end
        tooltip:AddLine("Ctrl-Right-Click to ignore this item.", 0.82, 0.78, 0.66, true)
        tooltip:Show()
        return
    end
    if not kind or not itemID then
        return
    end
    tooltip:AddLine(" ")
    if kind == "sell" then
        local auction = ns:NetAHPrice(itemID)
        tooltip:AddLine("Sell this on the auction house.", 1, 0.82, 0.15, true)
        tooltip:AddLine("Auction pays " .. ns:MoneyText(auction) .. " each after the cut.", 0.82, 0.78, 0.66, true)
    elseif bound then
        tooltip:AddLine("Vendor this. It is bound to you and cannot be auctioned.", 1, 0.25, 0.18, true)
        tooltip:AddLine("Vendor pays " .. ns:MoneyText(ns:VendorPrice(itemID)) .. " each.", 0.82, 0.78, 0.66, true)
    else
        tooltip:AddLine("Vendor this. The auction house pays no more after the cut.", 1, 0.25, 0.18, true)
        tooltip:AddLine("Vendor pays " .. ns:MoneyText(ns:VendorPrice(itemID)) .. " each.", 0.82, 0.78, 0.66, true)
    end
    tooltip:Show()
end

local hookedClicks = {}

local function OnBagItemClick(button, mouseButton)
    if mouseButton ~= "RightButton" then
        return
    end
    if not IsControlKeyDown() or IsShiftKeyDown() or IsAltKeyDown() then
        return
    end
    if button.IsCached and button:IsCached() then
        return
    end
    local bag, slot = SlotIDs(button)
    if not bag or not slot then
        return
    end
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if ns:IsSecret(info) or not info or (issecrettable and issecrettable(info)) then
        return
    end
    local itemID = SlotItemID(bag, slot, info)
    if itemID then
        ns:ToggleBagIgnore(itemID)
    end
end

local function HookClick(button)
    if not button or hookedClicks[button] or InCombatLockdown() or not button.HookScript then
        return
    end
    button:HookScript("OnClick", OnBagItemClick)
    hookedClicks[button] = true
end

local function HookBlizzardFrame(frame)
    if not frame then
        return
    end
    if frame.EnumerateValidItems then
        for _, button in frame:EnumerateValidItems() do
            HookClick(button)
        end
    elseif frame.Items then
        for _, button in ipairs(frame.Items) do
            HookClick(button)
        end
    end
end

function ns:HookBagIgnoreClicks()
    if InCombatLockdown() then
        return
    end
    local frame = BagnonInventory()
    if frame and frame:IsVisible() then
        if frame.IsCached and frame:IsCached() then
            return
        end
        local group = frame.ItemGroup
        if group and group.buttons then
            for _, button in ipairs(group.buttons) do
                HookClick(button)
            end
        end
        return
    end
    if ContainerFrameUtil_EnumerateContainerFrames then
        for _, container in ContainerFrameUtil_EnumerateContainerFrames() do
            HookBlizzardFrame(container)
        end
    else
        HookBlizzardFrame(ContainerFrameCombinedBags)
        for i = 1, NUM_CONTAINER_FRAMES or 13 do
            HookBlizzardFrame(_G["ContainerFrame" .. i])
        end
    end
end

local hooked = {}

local function AfterBagUpdate()
    ns:QueueBagMarks()
end

local function HookUpdate(target, method)
    if target and not hooked[target] and type(target[method]) == "function" then
        hooksecurefunc(target, method, AfterBagUpdate)
        hooked[target] = true
    end
end

function ns:InitBagMarks()
    if not InCombatLockdown() then
        -- ContainerItem:Update calls its superclass Item:Update even on copied button methods.
        if Bagnon then
            HookUpdate(Bagnon.Item, "Update")
            HookUpdate(Bagnon.Frames, "Show")
        end
        HookUpdate(ContainerFrameCombinedBags, "UpdateItems")
        for i = 1, NUM_CONTAINER_FRAMES or 13 do
            HookUpdate(_G["ContainerFrame" .. i], "UpdateItems")
        end
        InitBagSettings()
        self:HookBagIgnoreClicks()
    end
    if not tooltipReady and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
            AddSaleTooltip(tooltip)
        end)
        tooltipReady = true
    end
end
