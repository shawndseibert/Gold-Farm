-- Gild/UI.lua
local _, ns = ...

local WIDTH, HEIGHT = 400, 950
local ROW_H = 48
local ROW_TOP = 568
local LEDGER_TOP = 736
local LEDGER_ROWS = 10
local MOB_ROWS = 5
local MOB_H = 26

local function InCombat()
    return InCombatLockdown and InCombatLockdown() or false
end

local function MakeFont(parent, template, size)
    local fs = parent:CreateFontString(nil, "OVERLAY", template)
    if size then
        local font, _, flags = fs:GetFont()
        fs:SetFont(font, size, flags)
    end
    return fs
end

local function PaintBackdrop(frame, r, g, b, a)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(r, g, b, a)
    frame:SetBackdropBorderColor(0.72, 0.55, 0.22, 0.9)
end

local UI = {}
ns.UI = UI

local function BeginMove(frame)
    if not InCombat() then
        frame:StartMoving()
    end
end

local function EndMove(frame)
    frame:StopMovingOrSizing()
    UI:SavePosition()
end

local function ItemIcon(itemID)
    if not itemID then
        return nil
    end
    C_Item.RequestLoadItemDataByID(itemID)
    return C_Item.GetItemIconByID(itemID)
end

local function ShowItemTooltip(owner, itemID)
    if not itemID then
        return
    end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(itemID)
    GameTooltip:Show()
end

local function ItemLink(itemID)
    if not itemID then
        return nil
    end
    C_Item.RequestLoadItemDataByID(itemID)
    local _, link = C_Item.GetItemInfo(itemID)
    return link
end

local function PasteItemLink(itemID)
    local link = ItemLink(itemID)
    if not link then
        ns:Print("That item is still loading. Shift-click it again in a moment.")
        return false
    end
    if HandleModifiedItemClick and HandleModifiedItemClick(link) then
        return true
    end
    if ChatFrameUtil and ChatFrameUtil.InsertLink and ChatFrameUtil.InsertLink(link) then
        return true
    end
    if ChatFrameUtil and ChatFrameUtil.OpenChat then
        ChatFrameUtil.OpenChat("")
        if ChatFrameUtil.InsertLink(link) then
            return true
        end
    end
    ns:Print("Open chat, or the Auction House Buy tab, then shift-click the item.")
    return false
end

local function ShiftClickItem(itemID)
    if not itemID or not IsModifiedClick or not IsModifiedClick("CHATLINK") then
        return false
    end
    PasteItemLink(itemID)
    return true
end

local function MakeItemButton(parent, size)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(size, size)
    button:EnableMouse(true)
    button:RegisterForClicks("LeftButtonUp")
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    button.icon = icon
    button:SetScript("OnEnter", function(self)
        ShowItemTooltip(self, self.itemID)
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function(self)
        ShiftClickItem(self.itemID)
    end)
    return button
end

local function SetMobModel(model, npcID)
    if not npcID then
        model:ClearModel()
        model:Hide()
        return
    end
    model:Show()
    model:SetCreature(npcID)
    model:SetPortraitZoom(0.72)
    model:SetRotation(0, false)
end

local function SetItemButton(button, itemID)
    button.itemID = itemID
    local icon = ItemIcon(itemID)
    if icon then
        button.icon:SetTexture(icon)
        button:Show()
    else
        button.icon:SetTexture(nil)
        button:Hide()
    end
end

local function EnableDrag(target, mover)
    target:EnableMouse(true)
    target:RegisterForDrag("LeftButton")
    target:SetScript("OnDragStart", function()
        BeginMove(mover)
    end)
    target:SetScript("OnDragStop", function()
        EndMove(mover)
    end)
end

function UI:SavePosition()
    local db = ns.db
    if not db or not self.frame then
        return
    end
    local point, _, relPoint, x, y = self.frame:GetPoint(1)
    if not point then
        return
    end
    db.point = point
    db.relPoint = relPoint
    db.x = x
    db.y = y
end

function UI:RestorePosition()
    local db = ns.db
    self.frame:ClearAllPoints()
    if db.point then
        self.frame:SetPoint(db.point, UIParent, db.relPoint or db.point, db.x or 0, db.y or 0)
    else
        self.frame:SetPoint("CENTER", UIParent, "CENTER", 280, 40)
    end
end

function UI:Create()
    if self.frame then
        return
    end

    local frame = CreateFrame("Frame", "GildFrame", UIParent, "BackdropTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    EnableDrag(frame, frame)
    PaintBackdrop(frame, 0.055, 0.048, 0.038, 0.97)
    tinsert(UISpecialFrames, "GildFrame")

    local banner = frame:CreateTexture(nil, "ARTWORK")
    banner:SetPoint("TOPLEFT", 1, -1)
    banner:SetPoint("TOPRIGHT", -1, -1)
    banner:SetHeight(66)
    banner:SetColorTexture(0.09, 0.07, 0.045, 1)

    local bannerShine = frame:CreateTexture(nil, "ARTWORK", nil, 1)
    bannerShine:SetPoint("TOPLEFT", banner, "TOPLEFT")
    bannerShine:SetPoint("TOPRIGHT", banner, "TOPRIGHT")
    bannerShine:SetHeight(16)
    bannerShine:SetColorTexture(1, 0.84, 0.42, 0.07)

    local bannerLine = frame:CreateTexture(nil, "ARTWORK", nil, 2)
    bannerLine:SetPoint("BOTTOMLEFT", banner, "BOTTOMLEFT", 10, 0)
    bannerLine:SetPoint("BOTTOMRIGHT", banner, "BOTTOMRIGHT", -10, 0)
    bannerLine:SetHeight(1)
    bannerLine:SetColorTexture(0.72, 0.52, 0.16, 0.85)

    local ring = frame:CreateTexture(nil, "OVERLAY")
    ring:SetSize(42, 42)
    ring:SetPoint("TOPLEFT", 14, -12)
    ring:SetAtlas("communities-ring-gold")

    local icon = frame:CreateTexture(nil, "OVERLAY", nil, 1)
    icon:SetSize(22, 22)
    icon:SetPoint("CENTER", ring, "CENTER")
    icon:SetAtlas("coin-gold-20x20")

    local title = MakeFont(frame, "GameFontNormalLarge", 18)
    title:SetPoint("TOPLEFT", ring, "TOPRIGHT", 8, -4)
    title:SetText("Gold Farm")
    title:SetTextColor(0.96, 0.84, 0.42)

    local subtitle = MakeFont(frame, "GameFontNormalSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    subtitle:SetText("FOREVER COMPANION")
    subtitle:SetTextColor(0.72, 0.62, 0.38)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -8, -8)
    close:SetScript("OnClick", function()
        frame:Hide()
    end)
    close:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Close")
        GameTooltip:Show()
    end)
    close:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local identity = MakeFont(frame, "GameFontHighlightSmall")
    identity:SetPoint("TOPLEFT", 18, -78)
    identity:SetPoint("TOPRIGHT", -18, -78)
    identity:SetJustifyH("LEFT")
    identity:SetTextColor(0.70, 0.68, 0.62)

    local function MakeTab(label, tabID)
        local tab = CreateFrame("Button", nil, frame)
        tab:SetSize(54, 20)
        tab.tabID = tabID
        local text = MakeFont(tab, "GameFontNormalSmall")
        text:SetPoint("CENTER", 0, 1)
        text:SetText(label)
        tab.label = text
        local line = tab:CreateTexture(nil, "ARTWORK")
        line:SetHeight(2)
        line:SetPoint("BOTTOMLEFT", 6, 0)
        line:SetPoint("BOTTOMRIGHT", -6, 0)
        line:SetColorTexture(0.83, 0.69, 0.35, 1)
        tab.line = line
        tab:SetScript("OnClick", function()
            UI.tab = tabID
            UI:Refresh()
        end)
        tab:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            if tabID == "ahf" then
                GameTooltip:SetText("Auction House Flip")
            else
                GameTooltip:SetText("Farm")
            end
            GameTooltip:Show()
            UI:PaintTabs()
        end)
        tab:SetScript("OnLeave", function()
            GameTooltip:Hide()
            UI:PaintTabs()
        end)
        return tab
    end

    local farmTab = MakeTab("Farm", "farm")
    farmTab:SetPoint("TOPLEFT", 16, -96)
    local ahfTab = MakeTab("AHF", "ahf")
    ahfTab:SetPoint("LEFT", farmTab, "RIGHT", 6, 0)

    local hero = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    hero:SetPoint("TOPLEFT", 14, -126)
    hero:SetPoint("TOPRIGHT", -14, -126)
    hero:SetHeight(424)
    PaintBackdrop(hero, 0.10, 0.09, 0.07, 0.95)
    hero:SetBackdropBorderColor(0.83, 0.69, 0.35, 0.85)
    EnableDrag(hero, frame)

    local kicker = MakeFont(hero, "GameFontNormalSmall")
    kicker:SetPoint("TOPLEFT", 12, -10)
    kicker:SetText("DO THIS NOW")
    kicker:SetTextColor(0.83, 0.69, 0.35)

    local heroTitle = MakeFont(hero, "GameFontNormalLarge")
    heroTitle:SetPoint("TOPLEFT", 12, -28)
    heroTitle:SetPoint("RIGHT", -12, 0)
    heroTitle:SetJustifyH("LEFT")
    heroTitle:SetTextColor(0.96, 0.94, 0.88)

    local heroZone = MakeFont(hero, "GameFontHighlight")
    heroZone:SetPoint("TOPLEFT", heroTitle, "BOTTOMLEFT", 0, -4)
    heroZone:SetTextColor(0.72, 0.72, 0.70)

    local heroGold = MakeFont(hero, "GameFontNormalLarge")
    heroGold:SetPoint("BOTTOMLEFT", 12, 46)
    heroGold:SetPoint("RIGHT", -136, 46)
    heroGold:SetTextColor(0.98, 0.86, 0.42)

    local heroWhy = MakeFont(hero, "GameFontDisableSmall")
    heroWhy:SetPoint("BOTTOMLEFT", 12, 8)
    heroWhy:SetPoint("RIGHT", -136, 8)
    heroWhy:SetHeight(32)
    heroWhy:SetJustifyH("LEFT")
    heroWhy:SetJustifyV("BOTTOM")
    heroWhy:SetWordWrap(true)

    local itemButtons = {}
    for i = 1, 2 do
        local button = MakeItemButton(hero, 36)
        button:SetPoint("TOPLEFT", 12 + ((i - 1) * 168), -66)
        EnableDrag(button, frame)
        local name = MakeFont(hero, "GameFontHighlightSmall")
        name:SetPoint("LEFT", button, "RIGHT", 6, 6)
        if i == 1 then
            name:SetPoint("RIGHT", hero, "LEFT", 176, 0)
        else
            name:SetPoint("RIGHT", hero, "RIGHT", -12, 0)
        end
        name:SetJustifyH("LEFT")
        local detail = MakeFont(hero, "GameFontDisableSmall")
        detail:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
        detail:SetPoint("RIGHT", name, "RIGHT", 0, 0)
        detail:SetJustifyH("LEFT")
        button.name = name
        button.detail = detail
        itemButtons[i] = button
    end

    local heroDrop = MakeFont(hero, "GameFontHighlightSmall")
    heroDrop:SetPoint("TOPLEFT", 12, -108)
    heroDrop:SetPoint("TOPRIGHT", -12, -108)
    heroDrop:SetJustifyH("LEFT")
    heroDrop:SetJustifyV("TOP")
    heroDrop:SetWordWrap(true)
    heroDrop:SetSpacing(2)
    heroDrop:SetTextColor(0.90, 0.86, 0.74)

    local mobRows = {}
    for i = 1, MOB_ROWS do
        local row = CreateFrame("Frame", nil, hero)
        row:SetHeight(MOB_H)
        row:SetPoint("TOPLEFT", 10, -124 - ((i - 1) * MOB_H))
        row:SetPoint("TOPRIGHT", -10, -124 - ((i - 1) * MOB_H))
        EnableDrag(row, frame)

        local model = CreateFrame("PlayerModel", nil, row)
        model:SetSize(24, 24)
        model:SetPoint("LEFT", 2, 0)
        model:EnableMouse(false)
        row.model = model

        local name = MakeFont(row, "GameFontHighlightSmall")
        name:SetPoint("LEFT", model, "RIGHT", 6, 0)
        name:SetWidth(132)
        name:SetJustifyH("LEFT")
        row.name = name

        local drops = {}
        for d = 1, 2 do
            local button = MakeItemButton(row, 18)
            button:SetPoint("LEFT", name, "RIGHT", 4 + ((d - 1) * 88), 0)
            EnableDrag(button, frame)
            local label = MakeFont(row, "GameFontDisableSmall")
            label:SetPoint("LEFT", button, "RIGHT", 3, 0)
            label:SetWidth(64)
            label:SetJustifyH("LEFT")
            button.label = label
            drops[d] = button
        end
        row.drops = drops
        row:Hide()
        mobRows[i] = row
    end

    local heroSteps = MakeFont(hero, "GameFontHighlightSmall")
    heroSteps:SetPoint("TOPLEFT", 12, -268)
    heroSteps:SetPoint("BOTTOMRIGHT", -12, 84)
    heroSteps:SetJustifyH("LEFT")
    heroSteps:SetJustifyV("TOP")
    heroSteps:SetWordWrap(true)
    heroSteps:SetSpacing(2)
    heroSteps:SetTextColor(0.82, 0.82, 0.78)

    local goBtn = CreateFrame("Button", nil, hero, "UIPanelButtonTemplate")
    goBtn:SetSize(118, 22)
    goBtn:SetPoint("BOTTOMRIGHT", -10, 8)
    goBtn:SetText("Take me there")
    goBtn:SetScript("OnClick", function()
        local advice = UI.selected or (ns.advice and ns.advice[1])
        if advice then
            ns:TakeMeThere(advice.entry)
        end
    end)

    local rows = {}
    for i = 1, 3 do
        local row = CreateFrame("Button", nil, frame, "BackdropTemplate")
        row:SetHeight(ROW_H)
        row:SetPoint("TOPLEFT", 14, -ROW_TOP - ((i - 1) * (ROW_H + 6)))
        row:SetPoint("TOPRIGHT", -14, -ROW_TOP - ((i - 1) * (ROW_H + 6)))
        PaintBackdrop(row, 0.09, 0.09, 0.10, 0.92)
        row:SetBackdropBorderColor(0.28, 0.28, 0.30, 0.9)
        EnableDrag(row, frame)
        row:SetScript("OnClick", function(self)
            if self.advice then
                UI.selected = self.advice
                UI:Refresh()
            end
        end)

        row.rank = MakeFont(row, "GameFontNormal")
        row.rank:SetPoint("LEFT", 10, 0)
        row.rank:SetTextColor(0.83, 0.69, 0.35)

        row.item = MakeItemButton(row, 28)
        row.item:SetPoint("LEFT", 28, 0)
        row.item:SetScript("OnClick", function(self)
            if ShiftClickItem(self.itemID) then
                return
            end
            if row.advice then
                UI.selected = row.advice
                UI:Refresh()
            end
        end)

        row.title = MakeFont(row, "GameFontHighlight")
        row.title:SetPoint("TOPLEFT", 62, -8)
        row.title:SetPoint("RIGHT", -90, 0)
        row.title:SetJustifyH("LEFT")

        row.zone = MakeFont(row, "GameFontDisableSmall")
        row.zone:SetPoint("BOTTOMLEFT", 62, 8)
        row.zone:SetJustifyH("LEFT")

        row.gold = MakeFont(row, "GameFontNormal")
        row.gold:SetPoint("RIGHT", -10, 0)
        row.gold:SetTextColor(0.93, 0.82, 0.48)

        rows[i] = row
    end

    local ledger = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    ledger:SetPoint("TOPLEFT", 14, -LEDGER_TOP)
    ledger:SetPoint("TOPRIGHT", -14, -LEDGER_TOP)
    ledger:SetHeight(172)
    PaintBackdrop(ledger, 0.08, 0.08, 0.09, 0.94)
    ledger:SetBackdropBorderColor(0.28, 0.28, 0.30, 0.9)
    EnableDrag(ledger, frame)

    local ledgerRows = {}
    for i = 1, LEDGER_ROWS do
        local label = MakeFont(ledger, "GameFontDisableSmall")
        label:SetPoint("TOPLEFT", 10, -8 - ((i - 1) * 16))
        label:SetWidth(130)
        label:SetJustifyH("LEFT")

        local value = MakeFont(ledger, "GameFontHighlightSmall")
        value:SetPoint("TOPLEFT", 146, -8 - ((i - 1) * 16))
        value:SetPoint("RIGHT", -10, 0)
        value:SetJustifyH("LEFT")
        value:SetTextColor(0.86, 0.84, 0.76)

        ledgerRows[i] = { label = label, value = value }
    end

    local status = MakeFont(frame, "GameFontDisableSmall")
    status:SetPoint("BOTTOMLEFT", 16, 18)
    status:SetJustifyH("LEFT")

    local scanBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    scanBtn:SetSize(108, 22)
    scanBtn:SetPoint("BOTTOMRIGHT", -14, 14)
    scanBtn:SetText("Scan AH")
    scanBtn:SetScript("OnClick", function()
        ns:StartScan()
    end)

    local flipPage = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    flipPage:SetPoint("TOPLEFT", 14, -126)
    flipPage:SetPoint("TOPRIGHT", -14, -126)
    flipPage:SetPoint("BOTTOMLEFT", 14, 42)
    flipPage:SetPoint("BOTTOMRIGHT", -14, 42)
    PaintBackdrop(flipPage, 0.08, 0.07, 0.05, 0.96)
    flipPage:SetBackdropBorderColor(0.83, 0.69, 0.35, 0.85)
    EnableDrag(flipPage, frame)
    flipPage:Hide()

    local flipKicker = MakeFont(flipPage, "GameFontNormalSmall")
    flipKicker:SetPoint("TOPLEFT", 14, -12)
    flipKicker:SetText("AHF")
    flipKicker:SetTextColor(0.83, 0.69, 0.35)

    local flipTitle = MakeFont(flipPage, "GameFontNormalLarge")
    flipTitle:SetPoint("TOPLEFT", 14, -28)
    flipTitle:SetText("Auction House Flip")
    flipTitle:SetTextColor(0.96, 0.94, 0.88)

    local flipNote = MakeFont(flipPage, "GameFontDisableSmall")
    flipNote:SetPoint("TOPLEFT", 14, -52)
    flipNote:SetPoint("TOPRIGHT", -14, -52)
    flipNote:SetJustifyH("LEFT")
    flipNote:SetWordWrap(true)
    flipNote:SetText("Buys at or under 80% of the sell-soon price, resells at that price after the 5% cut, and subtracts deposit risk. Scroll for more.")

    local flipEmpty = MakeFont(flipPage, "GameFontHighlightSmall")
    flipEmpty:SetPoint("TOPLEFT", 14, -112)
    flipEmpty:SetPoint("TOPRIGHT", -14, -112)
    flipEmpty:SetJustifyH("LEFT")
    flipEmpty:SetWordWrap(true)
    flipEmpty:SetTextColor(0.82, 0.78, 0.66)

    local flipScroll = CreateFrame("ScrollFrame", "GildFlipScroll", flipPage, "UIPanelScrollFrameTemplate")
    flipScroll:SetPoint("TOPLEFT", 8, -108)
    flipScroll:SetPoint("BOTTOMRIGHT", -28, 10)
    flipScroll:EnableMouseWheel(true)

    local flipChild = CreateFrame("Frame", nil, flipScroll)
    flipChild:SetSize(330, 1)
    flipScroll:SetScrollChild(flipChild)

    local flipRows = {}
    for i = 1, 20 do
        local row = CreateFrame("Button", nil, flipChild, "BackdropTemplate")
        row:SetHeight(96)
        row:SetPoint("TOPLEFT", 0, -((i - 1) * 102))
        row:SetPoint("TOPRIGHT", 0, -((i - 1) * 102))
        PaintBackdrop(row, 0.11, 0.10, 0.08, 0.95)
        row:SetBackdropBorderColor(0.32, 0.28, 0.18, 0.9)
        EnableDrag(row, frame)
        row:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(0.83, 0.69, 0.35, 0.95)
            if self.itemID then
                ShowItemTooltip(self, self.itemID)
            end
        end)
        row:SetScript("OnLeave", function(self)
            self:SetBackdropBorderColor(0.32, 0.28, 0.18, 0.9)
            GameTooltip:Hide()
        end)
        row:RegisterForClicks("LeftButtonUp")
        row:SetScript("OnClick", function(self)
            ShiftClickItem(self.itemID)
        end)

        local icon = MakeItemButton(row, 36)
        icon:SetPoint("TOPLEFT", 10, -12)
        EnableDrag(icon, frame)
        row.icon = icon

        local name = MakeFont(row, "GameFontHighlight")
        name:SetPoint("TOPLEFT", 54, -10)
        name:SetPoint("RIGHT", -118, 0)
        name:SetJustifyH("LEFT")
        name:SetWordWrap(false)
        row.name = name

        local profit = MakeFont(row, "GameFontNormal")
        profit:SetPoint("TOPRIGHT", -10, -10)
        profit:SetJustifyH("RIGHT")
        profit:SetTextColor(0.93, 0.82, 0.48)
        row.profit = profit

        local buy = MakeFont(row, "GameFontHighlightSmall")
        buy:SetPoint("TOPLEFT", 54, -32)
        buy:SetPoint("RIGHT", -10, 0)
        buy:SetJustifyH("LEFT")
        buy:SetWordWrap(false)
        row.buy = buy

        local sell = MakeFont(row, "GameFontDisableSmall")
        sell:SetPoint("TOPLEFT", 54, -50)
        sell:SetPoint("RIGHT", -10, 0)
        sell:SetJustifyH("LEFT")
        sell:SetWordWrap(false)
        row.sell = sell

        local listed = MakeFont(row, "GameFontDisableSmall")
        listed:SetPoint("TOPLEFT", 54, -68)
        listed:SetPoint("RIGHT", -10, 0)
        listed:SetJustifyH("LEFT")
        listed:SetWordWrap(false)
        row.listed = listed

        row:Hide()
        flipRows[i] = row
    end

    self.frame = frame
    self.identity = identity
    self.farmTab = farmTab
    self.ahfTab = ahfTab
    self.hero = hero
    self.ledger = ledger
    self.flipPage = flipPage
    self.flipNote = flipNote
    self.flipEmpty = flipEmpty
    self.flipScroll = flipScroll
    self.flipChild = flipChild
    self.flipRows = flipRows
    self.tab = self.tab or "farm"
    self.heroTitle = heroTitle
    self.heroZone = heroZone
    self.heroGold = heroGold
    self.heroWhy = heroWhy
    self.heroDrop = heroDrop
    self.heroSteps = heroSteps
    self.itemButtons = itemButtons
    self.mobRows = mobRows
    self.goBtn = goBtn
    self.rows = rows
    self.ledgerRows = ledgerRows
    self.status = status
    self.scanBtn = scanBtn
    self:PaintTabs()

    self:RestorePosition()
    frame:Hide()
end

function UI:HideMobRows()
    local rows = self.mobRows or {}
    for i = 1, #rows do
        local row = rows[i]
        row:Hide()
        row.model:ClearModel()
        row.model:Hide()
        for d = 1, #row.drops do
            local button = row.drops[d]
            button:Hide()
            button.itemID = nil
            button.label:SetText("")
        end
    end
end

function UI:ShowFarmCard(entry)
    local card = ns:FarmCard(entry, MOB_ROWS)
    self.heroDrop:SetText(card.note or "")
    self:HideMobRows()
    local targets = card.targets or {}
    for i = 1, #targets do
        local row = self.mobRows[i]
        local target = targets[i]
        if row and target then
            row:Show()
            row.name:SetText(target.name or "")
            SetMobModel(row.model, target.id)
            local drops = target.drops or {}
            for d = 1, #row.drops do
                local button = row.drops[d]
                local drop = drops[d]
                if drop then
                    SetItemButton(button, drop.itemID)
                    button.label:SetText(drop.label or "")
                    button.label:Show()
                else
                    button:Hide()
                    button.itemID = nil
                    button.label:SetText("")
                    button.label:Hide()
                end
            end
        end
    end
end

function UI:PaintTabs()
    local tabs = { self.farmTab, self.ahfTab }
    for i = 1, #tabs do
        local tab = tabs[i]
        if tab then
            local selected = self.tab == tab.tabID
            if selected then
                tab.label:SetTextColor(0.96, 0.84, 0.42)
                tab.line:Show()
            else
                tab.label:SetTextColor(0.62, 0.58, 0.48)
                tab.line:Hide()
            end
        end
    end
end

function UI:ShowTab(tabID)
    self.tab = tabID or "farm"
    self:Refresh()
    if self.frame then
        self.frame:Show()
    end
end

function UI:RefreshFlips()
    local market = ns:MarketData()
    local flips = ns:FindFlips()
    local rows = self.flipRows or {}
    if not market.scannedAt or market.scannedAt == 0 then
        self.flipEmpty:SetText("Scan the auction house to rank flips. Gold Farm needs a full list before it can compare buy prices with the market.")
        self.flipEmpty:Show()
    elseif market.complete == false then
        self.flipEmpty:SetText("This scan is partial, so flips stay hidden. A short list can make a cheap listing look safer than it is.")
        self.flipEmpty:Show()
    elseif #flips == 0 then
        self.flipEmpty:SetText("No safe flip on this scan. A flip needs units at or under 80% of the sell-soon price, enough listings, room in your gold, and profit after the cut and deposit risk. Scan again if this list is from before the sell-soon fix.")
        self.flipEmpty:Show()
    else
        self.flipEmpty:Hide()
    end

    for i = 1, #rows do
        local row = rows[i]
        local flip = flips[i]
        if flip and market.complete ~= false then
            row:Show()
            row.itemID = flip.itemID
            SetItemButton(row.icon, flip.itemID)
            row.name:SetText(ns:ItemLabel(flip.itemID))
            row.profit:SetText(ns:MoneyText(flip.profit))
            row.buy:SetText(string.format("Buy %d at %s each. Spend %s.", flip.qty, ns:MoneyText(flip.unitBuy), ns:MoneyText(flip.spend)))
            row.sell:SetText(string.format("Sell soon at %s each after the cut.", ns:MoneyText(flip.resell)))
            row.listed:SetText(string.format("%d listed in %d auctions. %s. %s.", flip.listed or 0, flip.listings or 0, flip.saleText or "sale speed unknown", ns:FlipTurnoverText(flip)))
        else
            row:Hide()
            row.itemID = nil
            row.icon:Hide()
            row.icon.itemID = nil
        end
    end
    local shown = 0
    for i = 1, #rows do
        if rows[i]:IsShown() then
            shown = shown + 1
        end
    end
    if self.flipChild then
        self.flipChild:SetHeight(math.max(1, shown * 102))
    end
    if self.flipScroll then
        self.flipScroll:SetVerticalScroll(0)
    end
end

function UI:ApplyTab()
    local farm = self.tab ~= "ahf"
    if self.hero then
        self.hero:SetShown(farm)
    end
    if self.ledger then
        self.ledger:SetShown(farm)
    end
    local rows = self.rows or {}
    if not farm then
        for i = 1, #rows do
            rows[i]:Hide()
        end
    end
    if self.flipPage then
        self.flipPage:SetShown(not farm)
    end
    self:PaintTabs()
end

function UI:Refresh()
    if not self.frame then
        return
    end
    local profile = ns:ReadProfile()
    local ranked, bagTip = ns:BuildAdvice()
    local profText = {}
    for i = 1, #profile.professions do
        local p = profile.professions[i]
        profText[#profText + 1] = string.format("%s %d", p.name, p.rank)
    end

    self.identity:SetText(string.format(
        "%s  ·  %s  ·  %s  ·  %s %d%s%s",
        profile.realm ~= "" and profile.realm or profile.region,
        profile.factionName,
        profile.raceName,
        profile.className,
        profile.level,
        profile.specName and ("  ·  " .. profile.specName) or "",
        #profText > 0 and ("  ·  " .. table.concat(profText, ", ")) or ""
    ))

    local best = ranked[1]
    local selected = self.selected
    if selected then
        local stillRanked = false
        for i = 1, #ranked do
            if ranked[i].entry.id == selected.entry.id then
                selected = ranked[i]
                stillRanked = true
                break
            end
        end
        if not stillRanked then
            selected = nil
        end
    end
    selected = selected or best
    self.selected = selected

    if selected then
        local guide = ns:GuideFor(selected.entry)
        self.heroTitle:SetText(selected.entry.title)
        self.heroZone:SetText(selected.entry.zone .. (guide and guide.spot and ("  ·  " .. guide.spot) or ""))
        self:ShowFarmCard(selected.entry)
        local pace = ns:ClassPace()
        if selected.entry.kind == "fish" then
            pace = 1
        end
        for i = 1, 2 do
            local button = self.itemButtons[i]
            local item = selected.entry.items[i]
            if item then
                SetItemButton(button, item.id)
                button.name:SetText(ns:ItemLabel(item.id))
                local unit = ns:NetAHPrice(item.id)
                local count = math.floor((item.perHour * pace) + 0.5)
                local price = ns:ItemPrice(item.id)
                if unit > 0 and price then
                    local sale = ns:SaleSpeed(price, item.perHour * pace)
                    local speed = "slow"
                    if sale >= 0.85 then
                        speed = "fast"
                    elseif sale >= 0.60 then
                        speed = "steady"
                    elseif sale < 0.40 then
                        speed = "sits"
                    end
                    button.detail:SetText(string.format("%d/hr  %s  %s", count, ns:MoneyText(unit), speed))
                elseif unit > 0 then
                    button.detail:SetText(string.format("%d an hour, %s each", count, ns:MoneyText(unit)))
                else
                    button.detail:SetText(string.format("%d an hour", count))
                end
                button.name:Show()
                button.detail:Show()
            else
                button:Hide()
                button.name:Hide()
                button.detail:Hide()
                button.itemID = nil
            end
        end
        self.heroGold:SetText(ns:MoneyText(selected.gph) .. "  / hour")
        local steps = guide and guide.steps or {}
        local stepText = {}
        for i = 1, math.min(3, #steps) do
            stepText[i] = i .. ". " .. steps[i]
        end
        self.heroSteps:SetText(table.concat(stepText, "\n"))
        local market = ns:MarketData()
        if market.complete == false then
            self.heroWhy:SetText("Partial auction list. Prices may change after a full scan.")
        elseif selected.source == "ah" then
            self.heroWhy:SetText(ns:GuideYieldText(selected))
        else
            self.heroWhy:SetText("No auction prices yet. Showing vendor value until you scan.")
        end
        self.goBtn:Enable()
    else
        self.heroTitle:SetText("No eligible farm yet")
        self.heroZone:SetText("Train a gathering skill or reach a higher level.")
        self.heroDrop:SetText("")
        self:HideMobRows()
        for i = 1, 2 do
            local button = self.itemButtons[i]
            button:Hide()
            button.name:Hide()
            button.detail:Hide()
            button.itemID = nil
        end
        self.heroGold:SetText("")
        self.heroSteps:SetText("")
        self.heroWhy:SetText("Gold Farm ranks work this character can actually do.")
        self.goBtn:Disable()
    end

    local others = {}
    for i = 1, #ranked do
        if #others >= 3 then
            break
        end
        if not selected or ranked[i].entry.id ~= selected.entry.id then
            others[#others + 1] = { rank = i, advice = ranked[i] }
        end
    end

    for i = 1, 3 do
        local row = self.rows[i]
        local item = others[i]
        if item then
            row:Show()
            row.advice = item.advice
            row.rank:SetText(tostring(item.rank))
            SetItemButton(row.item, item.advice.entry.items[1] and item.advice.entry.items[1].id)
            row.title:SetText(item.advice.entry.title)
            row.zone:SetText(item.advice.entry.zone)
            row.gold:SetText(ns:MoneyText(item.advice.gph))
        else
            row:Hide()
            row.advice = nil
            row.item:Hide()
            row.item.itemID = nil
        end
    end

    local ledger = ns:LedgerRows()
    local flip = ns:BestFlip()
    if flip then
        ledger[#ledger + 1] = {
            label = "Auction House Flip",
            value = ns:MoneyText(flip.profit) .. " best. Open AHF.",
        }
    else
        ledger[#ledger + 1] = { label = "Auction House Flip", value = "Open AHF for the scan." }
    end
    if bagTip then
        ledger[#ledger + 1] = { label = "Bags over vendor", value = ns:MoneyText(bagTip.extra) }
        ledger[#ledger + 1] = { label = "Best bag stack", value = bagTip.bestName }
    else
        ledger[#ledger + 1] = { label = "Bags", value = "Nothing beats vendor after the cut." }
    end
    for i = 1, LEDGER_ROWS do
        local slot = self.ledgerRows[i]
        local row = ledger[i]
        if row then
            slot.label:SetText(row.label)
            slot.value:SetText(row.value)
            slot.label:Show()
            slot.value:Show()
        else
            slot.label:SetText("")
            slot.value:SetText("")
            slot.label:Hide()
            slot.value:Hide()
        end
    end

    self.status:SetText(ns:ScanAgeText())
    if ns.ahOpen then
        self.scanBtn:Enable()
    else
        self.scanBtn:Disable()
    end
    self:RefreshFlips()
    self:ApplyTab()
end

function UI:SaveCoinPosition()
    local db = ns.db
    local coin = self.coin
    if not db or not coin then
        return
    end
    local point, _, relPoint, x, y = coin:GetPoint(1)
    if not point then
        return
    end
    db.coinPoint = point
    db.coinRelPoint = relPoint
    db.coinX = x
    db.coinY = y
end

function UI:RestoreCoinPosition()
    local db = ns.db
    local coin = self.coin
    if not coin then
        return
    end
    coin:ClearAllPoints()
    if db and db.coinPoint then
        coin:SetPoint(db.coinPoint, UIParent, db.coinRelPoint or db.coinPoint, db.coinX or 0, db.coinY or 0)
    else
        coin:SetPoint("RIGHT", UIParent, "RIGHT", -18, 40)
    end
end

function UI:ResetCoinPosition()
    local db = ns.db
    if db then
        db.coinPoint = nil
        db.coinRelPoint = nil
        db.coinX = nil
        db.coinY = nil
    end
    self:CreateCoin()
    self:RestoreCoinPosition()
end

function UI:CreateCoin()
    if self.coin then
        return
    end

    local coin = CreateFrame("Button", "GildCoinButton", UIParent)
    coin:SetSize(36, 36)
    coin:SetFrameStrata("HIGH")
    coin:SetClampedToScreen(true)
    coin:SetMovable(true)
    coin:EnableMouse(true)
    coin:RegisterForClicks("LeftButtonUp")
    coin:RegisterForDrag("LeftButton")

    local icon = coin:CreateTexture(nil, "ARTWORK")
    icon:SetSize(28, 28)
    icon:SetPoint("CENTER")
    icon:SetAtlas("coin-gold-20x20")
    coin.icon = icon

    local highlight = coin:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetSize(32, 32)
    highlight:SetPoint("CENTER")
    highlight:SetAtlas("coin-gold-20x20")
    highlight:SetAlpha(0.35)

    coin:SetScript("OnMouseDown", function(self)
        self.dragging = false
    end)
    coin:SetScript("OnDragStart", function(self)
        if InCombat() then
            return
        end
        self.dragging = true
        self:StartMoving()
    end)
    coin:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        UI:SaveCoinPosition()
    end)
    coin:SetScript("OnClick", function(self)
        if self.dragging then
            self.dragging = false
            return
        end
        UI:Show()
    end)
    coin:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Gold Farm", 0.93, 0.82, 0.48)
        GameTooltip:AddLine("Click to open. Drag to move.", 1, 1, 1)
        GameTooltip:Show()
    end)
    coin:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    self.coin = coin
    self:RestoreCoinPosition()
end

function UI:ShowCoin()
    self:CreateCoin()
    self.coin:Show()
end

function UI:Toggle()
    self:Create()
    if self.frame:IsShown() then
        self.frame:Hide()
    else
        self:Refresh()
        self.frame:Show()
    end
end

function UI:Show()
    self:Create()
    self:Refresh()
    self.frame:Show()
end
