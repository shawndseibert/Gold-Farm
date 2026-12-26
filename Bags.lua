-- Flashes bag items while a merchant or the auction house is open.
-- Gold means sell on the auction house. Red means vendor.
local _, ns = ...

local marksReady = false
local itemsReady = false
local tooltipReady = false
local markRefreshQueued = false
local markErrorPrinted = false

-- Bag buttons keep bag ids as secure-attribute strings. Slot ids are numbers.
local function SlotNumber(value)
    if value == nil then
        return nil
    end
    if issecretvalue and issecretvalue(value) then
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

local function PlainItemID(value)
    if value == nil then
        return nil
    end
    if issecretvalue and issecretvalue(value) then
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

local function PlainFlag(value)
    if value == nil then
        return false
    end
    if issecretvalue and issecretvalue(value) then
        return false
    end
    return value and true or false
end

local function SlotItemID(bag, slot, info)
    local itemID = PlainItemID(info and info.itemID)
    if itemID then
        return itemID
    end
    itemID = PlainItemID(C_Container.GetContainerItemID(bag, slot))
    if itemID then
        return itemID
    end
    local link = info and info.hyperlink
    if type(link) ~= "string" or (issecretvalue and issecretvalue(link)) then
        link = C_Container.GetContainerItemLink(bag, slot)
    end
    if type(link) ~= "string" or (issecretvalue and issecretvalue(link)) then
        return nil
    end
    return tonumber(link:match("item:(%d+)"))
end

local function SlotIsQuest(bag, slot, itemID)
    local quest = C_Container.GetContainerItemQuestInfo(bag, slot)
    if quest and PlainFlag(quest.isQuestItem) then
        return true
    end
    local classID = select(6, C_Item.GetItemInfoInstant(itemID))
    if classID == nil then
        classID = select(12, C_Item.GetItemInfo(itemID))
    end
    return classID == Enum.ItemClass.Questitem or classID == Enum.ItemClass.Key
end

local function SlotIsBound(info)
    return PlainFlag(info and info.isBound)
end

function ns:SaleWindowOpen()
    if ns.merchantOpen or ns.ahOpen then
        return true
    end
    if MerchantFrame and (MerchantFrame:IsShown() or MerchantFrame:IsVisible()) then
        ns.merchantOpen = true
        return true
    end
    if AuctionHouseFrame and (AuctionHouseFrame:IsShown() or AuctionHouseFrame:IsVisible()) then
        ns.ahOpen = true
        return true
    end
    return false
end

-- "vendor" when the vendor is the better sale, or the item is bound and the vendor will buy it.
-- "sell" when the item is unbound and the auction house pays more after the cut.
function ns:BagSlotSaleKind(bag, slot)
    bag = SlotNumber(bag)
    slot = SlotNumber(slot)
    if bag == nil or slot == nil then
        return nil
    end
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if info and issecrettable and issecrettable(info) then
        info = nil
    end
    if not info and not PlainItemID(C_Container.GetContainerItemID(bag, slot)) then
        return nil
    end
    local itemID = SlotItemID(bag, slot, info)
    if not itemID or SlotIsQuest(bag, slot, itemID) then
        return nil
    end
    local vendor = self:VendorPrice(itemID)
    if vendor <= 0 then
        C_Item.RequestLoadItemDataByID(itemID)
    end
    if SlotIsBound(info) then
        if info and PlainFlag(info.hasNoValue) then
            return nil
        end
        if vendor > 0 then
            return "vendor"
        end
        return nil
    end
    if info and PlainFlag(info.hasNoValue) and vendor <= 0 then
        local auction, source = self:NetAHPrice(itemID)
        if source == "ah" and auction > 0 then
            return "sell"
        end
        return nil
    end
    if self:ShouldVendor(itemID) then
        return "vendor"
    end
    local auction, source = self:NetAHPrice(itemID)
    if source == "ah" and auction > vendor then
        return "sell"
    end
    return nil
end

function ns:BagSlotShouldVendor(bag, slot)
    return self:BagSlotSaleKind(bag, slot) == "vendor"
end

local function EnsureFlash(button)
    if button.GildSaleWash and button.GildSaleBorder then
        return button.GildSaleWash, button.GildSaleBorder, button.GildSaleFlash
    end
    local wash = button:CreateTexture(nil, "OVERLAY", nil, 6)
    wash:SetColorTexture(1, 1, 1, 0.45)
    wash:SetAllPoints(button)
    wash:Hide()
    button.GildSaleWash = wash

    local border = button:CreateTexture(nil, "OVERLAY", nil, 7)
    border:SetTexture("interface\\buttons\\ui-actionbutton-border")
    border:SetBlendMode("ADD")
    border:SetSize(62, 62)
    border:SetPoint("CENTER", button, "CENTER", 0, 0)
    border:Hide()
    button.GildSaleBorder = border

    local flash = button:CreateAnimationGroup()
    flash:SetLooping("BOUNCE")
    local washAlpha = flash:CreateAnimation("Alpha")
    washAlpha:SetTarget(wash)
    washAlpha:SetFromAlpha(0.25)
    washAlpha:SetToAlpha(0.7)
    washAlpha:SetDuration(0.4)
    washAlpha:SetOrder(1)
    local borderAlpha = flash:CreateAnimation("Alpha")
    borderAlpha:SetTarget(border)
    borderAlpha:SetFromAlpha(0.45)
    borderAlpha:SetToAlpha(1)
    borderAlpha:SetDuration(0.4)
    borderAlpha:SetOrder(1)
    button.GildSaleFlash = flash
    return wash, border, flash
end

local function HideFlash(button)
    if not button then
        return
    end
    if button.GildSaleFlash then
        button.GildSaleFlash:Stop()
    end
    if button.GildSaleGlow then
        button.GildSaleGlow:SetAlpha(1)
        button.GildSaleGlow:Hide()
    end
    if button.GildSaleWash then
        button.GildSaleWash:SetAlpha(1)
        button.GildSaleWash:Hide()
    end
    if button.GildSaleBorder then
        button.GildSaleBorder:SetAlpha(1)
        button.GildSaleBorder:Hide()
    end
    if button.GildVendorMark then
        button.GildVendorMark:Hide()
    end
    if button.GildVendorGlow then
        button.GildVendorGlow:Hide()
    end
end

local function ShowFlash(button, red, green, blue)
    local wash, border, flash = EnsureFlash(button)
    wash:SetColorTexture(red, green, blue, 0.45)
    border:SetVertexColor(red, green, blue)
    wash:Show()
    border:Show()
    if flash and not flash:IsPlaying() then
        flash:Play()
    end
end

function ns:MarkBagButton(button)
    if not button then
        return
    end
    local ok, err = pcall(function()
        if not ns:SaleWindowOpen() then
            HideFlash(button)
            return
        end
        local bag, slot = SlotIDs(button)
        local kind = ns:BagSlotSaleKind(bag, slot)
        if kind == "sell" then
            ShowFlash(button, 1, 0.82, 0.15)
        elseif kind == "vendor" then
            ShowFlash(button, 1, 0.12, 0.08)
        else
            HideFlash(button)
        end
    end)
    if not ok and not markErrorPrinted then
        markErrorPrinted = true
        ns:Print("bag flash failed: " .. tostring(err))
    end
end

local function MarkFrame(frame)
    if not frame then
        return
    end
    local marked = false
    if frame.EnumerateValidItems then
        for _, button in frame:EnumerateValidItems() do
            marked = true
            ns:MarkBagButton(button)
        end
    end
    if not marked and frame.Items then
        for _, button in ipairs(frame.Items) do
            ns:MarkBagButton(button)
        end
    end
end

local function EachOpenBagFrame(callback)
    local seen = {}
    local function consider(frame)
        if frame and not seen[frame] and frame.IsShown and frame:IsShown() then
            seen[frame] = true
            callback(frame)
        end
    end
    if ContainerFrameUtil_EnumerateContainerFrames then
        for _, frame in ContainerFrameUtil_EnumerateContainerFrames() do
            consider(frame)
        end
    end
    consider(ContainerFrameCombinedBags)
    local count = NUM_CONTAINER_FRAMES or 13
    for i = 1, count do
        consider(_G["ContainerFrame" .. i])
    end
end

-- Bagnon replaces the Blizzard bag buttons. Its inventory frame is BagBrotherInventory1.
local bagnonHooked = false

local function HookBagnonButton(button)
    if bagnonHooked or not button or not hooksecurefunc then
        return
    end
    local class = getmetatable(button)
    while class do
        if rawget(class, "Update") then
            hooksecurefunc(class, "Update", function(updated)
                ns:MarkBagButton(updated)
            end)
            bagnonHooked = true
            return
        end
        class = class.__super
    end
end

local function MarkBagnonBags()
    for i = 1, 4 do
        local frame = _G["BagBrotherInventory" .. i]
        local group = frame and frame.ItemGroup
        if frame and frame.IsShown and frame:IsShown() and group then
            if group.byBag then
                for bag, slots in pairs(group.byBag) do
                    local bagID = SlotNumber(bag)
                    for slot, button in pairs(slots) do
                        local slotID = SlotNumber(slot)
                        if button and button.IsShown and button:IsShown() and bagID and slotID then
                            HookBagnonButton(button)
                            local kind = ns:BagSlotSaleKind(bagID, slotID)
                            if ns:SaleWindowOpen() and kind == "sell" then
                                ShowFlash(button, 1, 0.82, 0.15)
                            elseif ns:SaleWindowOpen() and kind == "vendor" then
                                ShowFlash(button, 1, 0.12, 0.08)
                            else
                                HideFlash(button)
                            end
                        end
                    end
                end
            elseif group.buttons then
                for _, button in ipairs(group.buttons) do
                    if button and button.IsShown and button:IsShown() then
                        HookBagnonButton(button)
                        ns:MarkBagButton(button)
                    end
                end
            end
        end
    end
end

local saleAnnounced = false

local function CountSaleSlots()
    local sell, vendor = 0, 0
    for bag = Enum.BagIndex.Backpack, Enum.BagIndex.ReagentBag do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local kind = ns:BagSlotSaleKind(bag, slot)
            if kind == "sell" then
                sell = sell + 1
            elseif kind == "vendor" then
                vendor = vendor + 1
            end
        end
    end
    return sell, vendor
end

local function AnnounceSaleMarks()
    if not ns:SaleWindowOpen() then
        saleAnnounced = false
        return
    end
    if saleAnnounced then
        return
    end
    saleAnnounced = true
    local sell, vendor = CountSaleSlots()
    ns:Print(sell .. " bag slots to sell, " .. vendor .. " to vendor.")
end

function ns:RefreshBagMarks()
    self:InitBagMarks()
    EachOpenBagFrame(MarkFrame)
    MarkBagnonBags()
    AnnounceSaleMarks()
end

function ns:QueueBagMarks()
    if markRefreshQueued then
        return
    end
    markRefreshQueued = true
    local ok, err = pcall(self.RefreshBagMarks, self)
    if not ok and not markErrorPrinted then
        markErrorPrinted = true
        ns:Print("bag flash failed: " .. tostring(err))
    end
    C_Timer.After(0.25, function()
        pcall(ns.RefreshBagMarks, ns)
    end)
    C_Timer.After(0.7, function()
        markRefreshQueued = false
        pcall(ns.RefreshBagMarks, ns)
    end)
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

local function TooltipBagSlot(tooltip)
    if not tooltip or not tooltip.GetOwner then
        return nil, nil
    end
    local owner = tooltip:GetOwner()
    if not owner then
        return nil, nil
    end
    return SlotIDs(owner)
end

local function AddSaleTooltip(tooltip)
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then
        return
    end
    local bag, slot = TooltipBagSlot(tooltip)
    local itemID = TooltipItemID(tooltip)
    local kind = nil
    local bound = false
    if bag and slot then
        kind = ns:BagSlotSaleKind(bag, slot)
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info and issecrettable and issecrettable(info) then
            info = nil
        end
        bound = SlotIsBound(info)
        itemID = itemID or SlotItemID(bag, slot, info)
    elseif itemID and ns:ShouldVendor(itemID) then
        kind = "vendor"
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

function ns:InitBagMarks()
    if not marksReady and ContainerFrameItemButtonMixin and hooksecurefunc then
        hooksecurefunc(ContainerFrameItemButtonMixin, "UpdateJunkItem", function(button)
            ns:MarkBagButton(button)
        end)
        marksReady = true
    end
    if not itemsReady and hooksecurefunc then
        if ContainerFrameMixin then
            hooksecurefunc(ContainerFrameMixin, "UpdateItems", function(frame)
                MarkFrame(frame)
            end)
        end
        if ContainerFrameCombinedBags and ContainerFrameCombinedBags.UpdateItems then
            hooksecurefunc(ContainerFrameCombinedBags, "UpdateItems", function(frame)
                MarkFrame(frame)
            end)
        end
        itemsReady = true
    end
    if not tooltipReady and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
            AddSaleTooltip(tooltip)
        end)
        tooltipReady = true
    end
end
