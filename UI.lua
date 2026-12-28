-- Gild/UI.lua
local _, ns = ...

local LOGO = "Interface\\AddOns\\Gild\\Logo"
local LOGO_SIZE, HEADER_H = 32, 46
local SCORE_H = 124
local PAGE_TOP = HEADER_H + SCORE_H + 36
local HERO_H = 468
local ROW_H = 48
local ROW_TOP = PAGE_TOP + HERO_H + 18
local LEDGER_TOP = ROW_TOP + 3 * (ROW_H + 6) + 6
local WIDTH = 440
local FARM_HEIGHT = LEDGER_TOP + 214
local HOME_HEIGHT = PAGE_TOP + 48
local SETTINGS_HEIGHT = PAGE_TOP + 292
local LEDGER_ROWS = 10
local MOB_ROWS = 5
local MOB_H = 22
local HERO_FOOTER = 76
local NOTE_MAX_H = 46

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

-- Vertical gradients put the first color on the bottom and the second on the top.
local function FadeDown(texture, r, g, b, topAlpha)
    texture:SetColorTexture(1, 1, 1, 1)
    texture:SetGradient("VERTICAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, topAlpha))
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
    frame:SetSize(WIDTH, HOME_HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:SetClipsChildren(true)
    EnableDrag(frame, frame)
    PaintBackdrop(frame, 0.055, 0.048, 0.038, 0.97)
    -- Gold Farm stays on screen. Escape does not dismiss the collapsed banner.

    local banner = frame:CreateTexture(nil, "ARTWORK")
    banner:SetPoint("TOPLEFT", 1, -1)
    banner:SetPoint("TOPRIGHT", -1, -1)
    banner:SetHeight(HEADER_H - 2)
    banner:SetColorTexture(0.075, 0.062, 0.05, 1)

    local bannerShine = frame:CreateTexture(nil, "ARTWORK", nil, 1)
    bannerShine:SetPoint("TOPLEFT", banner, "TOPLEFT")
    bannerShine:SetPoint("TOPRIGHT", banner, "TOPRIGHT")
    bannerShine:SetHeight(1)
    bannerShine:SetColorTexture(1, 0.84, 0.42, 0.12)

    local bannerLine = frame:CreateTexture(nil, "ARTWORK", nil, 2)
    bannerLine:SetPoint("BOTTOMLEFT", banner, "BOTTOMLEFT", 10, 0)
    bannerLine:SetPoint("BOTTOMRIGHT", banner, "BOTTOMRIGHT", -10, 0)
    bannerLine:SetHeight(1)
    bannerLine:SetColorTexture(0.72, 0.52, 0.16, 0.85)

    local fadeFill = frame:CreateTexture(nil, "BACKGROUND")
    fadeFill:SetPoint("TOPLEFT", 0, 0)
    fadeFill:SetPoint("BOTTOMRIGHT", 0, 0)
    fadeFill:Hide()

    local fadeTop = frame:CreateTexture(nil, "BORDER")
    fadeTop:SetHeight(1)
    fadeTop:SetPoint("TOPLEFT", 0, 0)
    fadeTop:SetPoint("TOPRIGHT", 0, 0)
    fadeTop:Hide()

    local fadeLeft = frame:CreateTexture(nil, "BORDER")
    fadeLeft:SetWidth(1)
    fadeLeft:SetPoint("TOPLEFT", 0, 0)
    fadeLeft:SetPoint("BOTTOMLEFT", 0, 0)
    fadeLeft:Hide()

    local fadeRight = frame:CreateTexture(nil, "BORDER")
    fadeRight:SetWidth(1)
    fadeRight:SetPoint("TOPRIGHT", 0, 0)
    fadeRight:SetPoint("BOTTOMRIGHT", 0, 0)
    fadeRight:Hide()

    local logo = frame:CreateTexture(nil, "OVERLAY")
    logo:SetSize(LOGO_SIZE, LOGO_SIZE)
    logo:SetPoint("LEFT", frame, "TOPLEFT", 12, -HEADER_H / 2)
    logo:SetTexture(LOGO)

    local title = MakeFont(frame, "GameFontNormalLarge", 17)
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 8, 0)
    title:SetText("Gold Farm")
    title:SetTextColor(1, 0.94, 0.82)

    local subtitle = MakeFont(frame, "GameFontNormalSmall", 10)
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    subtitle:SetText("FOREVER COMPANION")
    subtitle:SetTextColor(0.91, 0.73, 0.38)

    local bannerHit = CreateFrame("Button", nil, frame)
    bannerHit:SetPoint("TOPLEFT", 0, 0)
    bannerHit:SetPoint("TOPRIGHT", 0, 0)
    bannerHit:SetHeight(HEADER_H)
    bannerHit:EnableMouse(true)
    bannerHit:RegisterForClicks("LeftButtonUp")
    bannerHit:RegisterForDrag("LeftButton")
    bannerHit:SetScript("OnMouseDown", function(self)
        self.dragging = false
    end)
    bannerHit:SetScript("OnDragStart", function(self)
        if InCombat() then
            return
        end
        self.dragging = true
        BeginMove(frame)
    end)
    bannerHit:SetScript("OnDragStop", function(self)
        EndMove(frame)
    end)
    bannerHit:SetScript("OnClick", function(self)
        if self.dragging then
            self.dragging = false
            return
        end
        if ns.db and ns.db.collapsed then
            UI:Expand()
        else
            UI:Collapse()
        end
    end)
    bannerHit:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        if ns.db and ns.db.collapsed then
            GameTooltip:SetText("Click to expand")
        else
            GameTooltip:SetText("Click to collapse")
        end
        GameTooltip:Show()
    end)
    bannerHit:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("RIGHT", frame, "TOPRIGHT", -8, -HEADER_H / 2)
    close:SetScript("OnClick", function()
        if ns.db and ns.db.collapsed then
            ns.db.shown = false
            if UI.widget then
                UI.widget:Hide()
            end
            frame:Hide()
            UI:ShowCoin()
            return
        end
        UI:Collapse()
    end)

    local minimize = CreateFrame("Button", nil, frame)
    minimize:SetSize(20, 20)
    minimize:SetPoint("RIGHT", close, "LEFT", -2, 0)
    minimize:SetNormalAtlas("ui-questtrackerbutton-collapse-all")
    minimize:SetPushedAtlas("ui-questtrackerbutton-collapse-all-pressed")
    minimize:SetHighlightAtlas("UI-Panel-MinimizeButton-Highlight")
    minimize:SetScript("OnClick", function()
        if ns.db and ns.db.collapsed then
            UI:Expand()
        else
            UI:Collapse()
        end
    end)
    minimize:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Collapse")
        GameTooltip:AddLine("Shrinks Gold Farm to the top banner and keeps the session gold live.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    minimize:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    close:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(ns.db and ns.db.collapsed and "Hide" or "Collapse")
        GameTooltip:Show()
    end)
    close:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    close:SetFrameLevel(bannerHit:GetFrameLevel() + 2)
    minimize:SetFrameLevel(bannerHit:GetFrameLevel() + 2)

    local identity = MakeFont(frame, "GameFontHighlightSmall")
    identity:SetPoint("TOPLEFT", 18, -HEADER_H - 8)
    identity:SetPoint("TOPRIGHT", -18, -HEADER_H - 8)
    identity:SetJustifyH("LEFT")
    identity:SetWordWrap(false)
    identity:SetTextColor(0.78, 0.76, 0.70)
    identity:Hide()

    local professions = MakeFont(frame, "GameFontDisableSmall")
    professions:SetPoint("TOPLEFT", 18, -HEADER_H - 26)
    professions:SetPoint("TOPRIGHT", -18, -HEADER_H - 26)
    professions:SetJustifyH("LEFT")
    professions:SetWordWrap(false)
    professions:SetTextColor(0.62, 0.58, 0.48)
    professions:Hide()

    local sessionBar = CreateFrame("Button", nil, frame, "BackdropTemplate")
    sessionBar:SetPoint("TOPLEFT", 14, -HEADER_H - 8)
    sessionBar:SetPoint("TOPRIGHT", -14, -HEADER_H - 8)
    sessionBar:SetHeight(SCORE_H)
    PaintBackdrop(sessionBar, 0.08, 0.07, 0.05, 0.96)
    sessionBar:SetBackdropBorderColor(0.72, 0.55, 0.22, 0.9)
    EnableDrag(sessionBar, frame)
    sessionBar:RegisterForClicks("LeftButtonUp")
    sessionBar:SetScript("OnClick", function()
        UI.tab = "session"
        UI:Refresh()
    end)
    sessionBar:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(0.93, 0.78, 0.38, 1)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("This session")
        GameTooltip:AddLine("Gained is the change in your purse, already minus what you spent. Projected is the haul still in your bags plus auctions last checked at the auction house. Gold per hour follows how that haul value has grown.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    sessionBar:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(0.72, 0.55, 0.22, 0.9)
        GameTooltip:Hide()
    end)

    local sessionKicker = MakeFont(sessionBar, "GameFontNormalSmall")
    sessionKicker:SetPoint("TOPLEFT", 12, -8)
    sessionKicker:SetText("GAINED")
    sessionKicker:SetTextColor(0.83, 0.69, 0.35)

    local sessionNet = MakeFont(sessionBar, "GameFontNormalLarge", 26)
    sessionNet:SetPoint("TOPLEFT", 12, -24)
    sessionNet:SetPoint("RIGHT", -12, 0)
    sessionNet:SetJustifyH("LEFT")
    sessionNet:SetWordWrap(false)
    sessionNet:SetTextColor(0.96, 0.84, 0.42)

    local sessionMood = MakeFont(sessionBar, "GameFontDisableSmall")
    sessionMood:SetPoint("TOPRIGHT", -12, -10)
    sessionMood:SetJustifyH("RIGHT")

    local function MakeScoreBit(parent, x)
        local label = MakeFont(parent, "GameFontDisableSmall")
        label:SetPoint("BOTTOMLEFT", x, 22)
        label:SetTextColor(0.70, 0.64, 0.46)
        local value = MakeFont(parent, "GameFontNormal", 13)
        value:SetPoint("BOTTOMLEFT", x, 8)
        value:SetTextColor(0.93, 0.82, 0.48)
        return label, value
    end

    local spentLabel, spentValue = MakeScoreBit(sessionBar, 12)
    spentLabel:SetText("SPENT")
    local projectedLabel, projectedValue = MakeScoreBit(sessionBar, 148)
    projectedLabel:SetText("PROJECTED")
    local rateLabel, sessionRate = MakeScoreBit(sessionBar, 292)
    rateLabel:SetText("GOLD / HOUR")

    local miniNet = MakeFont(frame, "GameFontNormal", 14)
    miniNet:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
    miniNet:Hide()

    local miniRate = MakeFont(frame, "GameFontHighlightSmall")
    miniRate:SetPoint("LEFT", miniNet, "RIGHT", 10, 0)
    miniRate:Hide()

    local miniMood = MakeFont(frame, "GameFontNormalSmall")
    miniMood:SetPoint("RIGHT", minimize, "LEFT", -10, 0)
    miniMood:SetJustifyH("RIGHT")
    miniMood:Hide()

    local function MakeTab(label, tabID, tip)
        local tab = CreateFrame("Button", nil, frame)
        tab:SetSize(78, 24)
        tab.tabID = tabID
        local text = MakeFont(tab, "GameFontNormal")
        text:SetPoint("CENTER", 0, 1)
        text:SetText(label)
        tab.label = text
        local line = tab:CreateTexture(nil, "ARTWORK")
        line:SetHeight(2)
        line:SetPoint("BOTTOMLEFT", 8, 0)
        line:SetPoint("BOTTOMRIGHT", -8, 0)
        line:SetColorTexture(0.83, 0.69, 0.35, 1)
        tab.line = line
        tab:SetScript("OnClick", function()
            UI.tab = tabID
            UI:Refresh()
        end)
        tab:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(tip)
            GameTooltip:Show()
            UI:PaintTabs()
        end)
        tab:SetScript("OnLeave", function()
            GameTooltip:Hide()
            UI:PaintTabs()
        end)
        return tab
    end

    local homeTab = MakeTab("Home", "home", "Session gold at a glance")
    homeTab:SetSize(64, 24)
    homeTab:SetPoint("TOPLEFT", 12, -PAGE_TOP + 30)
    local farmTab = MakeTab("Farm", "farm", "What to farm now")
    farmTab:SetSize(64, 24)
    farmTab:SetPoint("LEFT", homeTab, "RIGHT", 2, 0)
    local ahfTab = MakeTab("Flips", "ahf", "Auction House Flip")
    ahfTab:SetSize(64, 24)
    ahfTab:SetPoint("LEFT", farmTab, "RIGHT", 2, 0)
    local sessionTab = MakeTab("Details", "session", "Session ledger and pickups")
    sessionTab:SetSize(78, 24)
    sessionTab:SetPoint("LEFT", ahfTab, "RIGHT", 2, 0)
    local settingsTab = MakeTab("Settings", "settings", "Gold Farm settings")
    settingsTab:SetSize(84, 24)
    settingsTab:SetPoint("LEFT", sessionTab, "RIGHT", 2, 0)

    local homeNote = MakeFont(frame, "GameFontDisableSmall")
    homeNote:SetPoint("TOPLEFT", 18, -PAGE_TOP)
    homeNote:SetPoint("TOPRIGHT", -18, -PAGE_TOP)
    homeNote:SetJustifyH("LEFT")
    homeNote:SetWordWrap(true)
    homeNote:SetText("Farm, flips, the session ledger, and settings are on the tabs above.")
    homeNote:SetTextColor(0.62, 0.58, 0.48)

    local hero = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    hero:SetPoint("TOPLEFT", 14, -PAGE_TOP)
    hero:SetPoint("TOPRIGHT", -14, -PAGE_TOP)
    hero:SetHeight(HERO_H)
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
    heroGold:SetPoint("BOTTOMLEFT", 12, 44)
    heroGold:SetPoint("RIGHT", -140, 44)
    heroGold:SetJustifyH("LEFT")
    heroGold:SetWordWrap(false)
    heroGold:SetTextColor(0.98, 0.86, 0.42)

    local heroWhy = MakeFont(hero, "GameFontDisableSmall")
    heroWhy:SetPoint("BOTTOMLEFT", 12, 8)
    heroWhy:SetPoint("RIGHT", -140, 8)
    heroWhy:SetHeight(32)
    heroWhy:SetJustifyH("LEFT")
    heroWhy:SetJustifyV("BOTTOM")
    heroWhy:SetWordWrap(true)
    heroWhy:SetMaxLines(2)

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
    heroDrop:SetMaxLines(3)
    heroDrop:SetHeight(NOTE_MAX_H)
    heroDrop:SetTextColor(0.90, 0.86, 0.74)

    local mobRows = {}
    for i = 1, MOB_ROWS do
        local row = CreateFrame("Frame", nil, hero)
        row:SetHeight(MOB_H)
        row:SetPoint("TOPLEFT", 10, -124 - ((i - 1) * MOB_H))
        row:SetPoint("TOPRIGHT", -10, -124 - ((i - 1) * MOB_H))
        EnableDrag(row, frame)

        local model = CreateFrame("PlayerModel", nil, row)
        model:SetSize(20, 20)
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
    heroSteps:SetPoint("BOTTOMRIGHT", -12, HERO_FOOTER)
    heroSteps:SetJustifyH("LEFT")
    heroSteps:SetJustifyV("TOP")
    heroSteps:SetWordWrap(true)
    heroSteps:SetSpacing(2)
    heroSteps:SetMaxLines(6)
    heroSteps:SetTextColor(0.82, 0.82, 0.78)

    local goBtn = CreateFrame("Button", nil, hero, "UIPanelButtonTemplate")
    goBtn:SetSize(118, 22)
    goBtn:SetPoint("BOTTOMRIGHT", -10, 12)
    goBtn:SetText("Take me there")
    goBtn:RegisterForClicks("LeftButtonUp")
    goBtn:SetFrameLevel(hero:GetFrameLevel() + 8)
    goBtn:SetScript("OnClick", function(self)
        local function currentAdvice()
            return self.advice or UI.selected or (ns.advice and ns.advice[1])
        end
        local advice = currentAdvice()
        if not (advice and advice.entry) then
            local refreshed, refreshErr = pcall(UI.Refresh, UI)
            if not refreshed then
                ns:Print("Gold Farm could not refresh: " .. tostring(refreshErr))
            end
            advice = currentAdvice()
        end
        if not (advice and advice.entry) then
            local built, ranked = pcall(ns.BuildAdvice, ns)
            if built and ranked and ranked[1] then
                advice = ranked[1]
            elseif not built then
                ns:Print("Gold Farm could not rank farms: " .. tostring(ranked))
            end
        end
        if advice and advice.entry then
            local guided, guideErr = pcall(ns.TakeMeThere, ns, advice.entry)
            if not guided then
                ns:Print("Take me there failed: " .. tostring(guideErr))
            end
            return
        end
        ns:Print("No farm is ready to guide yet.")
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
    flipPage:SetPoint("TOPLEFT", 14, -PAGE_TOP)
    flipPage:SetPoint("TOPRIGHT", -14, -PAGE_TOP)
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
    flipChild:SetSize(370, 1)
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

    local sessionPage = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    sessionPage:SetPoint("TOPLEFT", 14, -PAGE_TOP)
    sessionPage:SetPoint("TOPRIGHT", -14, -PAGE_TOP)
    sessionPage:SetPoint("BOTTOMLEFT", 14, 42)
    sessionPage:SetPoint("BOTTOMRIGHT", -14, 42)
    PaintBackdrop(sessionPage, 0.07, 0.06, 0.045, 0.97)
    sessionPage:SetBackdropBorderColor(0.78, 0.62, 0.28, 0.9)
    EnableDrag(sessionPage, frame)
    sessionPage:Hide()

    local sessionTitle = MakeFont(sessionPage, "GameFontNormalSmall")
    sessionTitle:SetPoint("TOPLEFT", 16, -14)
    sessionTitle:SetText("THIS SESSION")
    sessionTitle:SetTextColor(0.83, 0.69, 0.35)

    local resetBtn = CreateFrame("Button", nil, sessionPage, "UIPanelButtonTemplate")
    resetBtn:SetSize(132, 22)
    resetBtn:SetPoint("TOPRIGHT", -12, -8)
    resetBtn:SetText("Reset session")
    resetBtn:SetScript("OnClick", function()
        UI:ClickResetSession()
    end)
    resetBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        if UI.resetArmed then
            GameTooltip:SetText("Click again to clear this session.")
        else
            GameTooltip:SetText("Start a new session. Sellable bag items are counted again.")
        end
        GameTooltip:Show()
    end)
    resetBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local sessionVerdict = MakeFont(sessionPage, "GameFontNormal", 15)
    sessionVerdict:SetPoint("TOPRIGHT", -16, -40)
    sessionVerdict:SetJustifyH("RIGHT")

    local sessionBig = MakeFont(sessionPage, "GameFontNormalLarge", 24)
    sessionBig:SetPoint("TOPLEFT", 16, -36)
    sessionBig:SetPoint("RIGHT", sessionVerdict, "LEFT", -8, 0)
    sessionBig:SetJustifyH("LEFT")
    sessionBig:SetWordWrap(false)
    sessionBig:SetTextColor(0.96, 0.84, 0.42)

    local sessionHour = MakeFont(sessionPage, "GameFontHighlightSmall")
    sessionHour:SetPoint("TOPLEFT", 16, -68)
    sessionHour:SetPoint("RIGHT", -16, 0)
    sessionHour:SetJustifyH("LEFT")
    sessionHour:SetWordWrap(false)
    sessionHour:SetTextColor(0.86, 0.80, 0.62)

    local function MakeStatCard(parent)
        local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        card:SetHeight(52)
        PaintBackdrop(card, 0.10, 0.085, 0.06, 0.98)
        card:SetBackdropBorderColor(0.42, 0.34, 0.18, 0.9)
        local label = MakeFont(card, "GameFontDisableSmall")
        label:SetPoint("TOPLEFT", 10, -8)
        label:SetTextColor(0.70, 0.64, 0.46)
        local value = MakeFont(card, "GameFontNormal", 14)
        value:SetPoint("BOTTOMLEFT", 10, 8)
        value:SetPoint("RIGHT", -8, 0)
        value:SetJustifyH("LEFT")
        value:SetWordWrap(false)
        card.label = label
        card.value = value
        return card
    end

    local cashCard = MakeStatCard(sessionPage)
    cashCard:SetPoint("TOPLEFT", sessionPage, "TOPLEFT", 16, -96)
    cashCard:SetPoint("TOPRIGHT", sessionPage, "TOP", -6, -96)
    cashCard.label:SetText("CASH GAINED")
    local haulCard = MakeStatCard(sessionPage)
    haulCard:SetPoint("TOPLEFT", sessionPage, "TOP", 6, -96)
    haulCard:SetPoint("TOPRIGHT", sessionPage, "TOPRIGHT", -16, -96)
    haulCard.label:SetText("HAUL IN BAGS")

    local haulReset = CreateFrame("Button", nil, haulCard, "UIPanelButtonTemplate")
    haulReset:SetSize(58, 18)
    haulReset:SetPoint("TOPRIGHT", -6, -6)
    haulReset:SetText("Reset")
    haulCard.label:SetPoint("RIGHT", haulReset, "LEFT", -6, 0)
    haulReset:SetScript("OnClick", function()
        UI:ClickResetHaul()
    end)
    haulReset:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Reset haul")
        GameTooltip:AddLine("Recount sellable bag items as the haul you plan to sell.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    haulReset:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local sessionNote = MakeFont(sessionPage, "GameFontDisableSmall")
    sessionNote:SetPoint("TOPLEFT", 16, -158)
    sessionNote:SetPoint("TOPRIGHT", -16, -158)
    sessionNote:SetHeight(32)
    sessionNote:SetJustifyH("LEFT")
    sessionNote:SetJustifyV("TOP")
    sessionNote:SetWordWrap(true)
    sessionNote:SetMaxLines(2)
    sessionNote:SetTextColor(0.62, 0.58, 0.48)

    local tradeHead = MakeFont(sessionPage, "GameFontNormalSmall")
    tradeHead:SetPoint("TOPLEFT", 16, -196)
    tradeHead:SetText("TRADES")
    tradeHead:SetTextColor(0.83, 0.69, 0.35)

    local tradeRows = {}
    for i = 1, 6 do
        local row = CreateFrame("Frame", nil, sessionPage, "BackdropTemplate")
        row:SetHeight(34)
        row:SetPoint("TOPLEFT", 16, -216 - ((i - 1) * 38))
        row:SetPoint("TOPRIGHT", -16, -216 - ((i - 1) * 38))
        PaintBackdrop(row, 0.09, 0.078, 0.055, 0.92)
        row:SetBackdropBorderColor(0.28, 0.23, 0.14, 0.8)
        EnableDrag(row, frame)

        local name = MakeFont(row, "GameFontHighlightSmall")
        name:SetPoint("LEFT", 10, 5)
        name:SetWidth(92)
        name:SetJustifyH("LEFT")
        row.name = name

        local qty = MakeFont(row, "GameFontDisableSmall")
        qty:SetPoint("LEFT", 104, 5)
        qty:SetWidth(70)
        qty:SetJustifyH("LEFT")
        row.qty = qty

        local value = MakeFont(row, "GameFontNormalSmall")
        value:SetPoint("RIGHT", -10, 5)
        value:SetJustifyH("RIGHT")
        value:SetTextColor(0.93, 0.82, 0.48)
        row.value = value

        local track = row:CreateTexture(nil, "ARTWORK")
        track:SetHeight(3)
        track:SetPoint("BOTTOMLEFT", 10, 6)
        track:SetPoint("BOTTOMRIGHT", -10, 6)
        track:SetColorTexture(0.20, 0.17, 0.12, 1)
        row.track = track

        local fill = row:CreateTexture(nil, "OVERLAY")
        fill:SetHeight(3)
        fill:SetPoint("BOTTOMLEFT", 10, 6)
        fill:SetColorTexture(0.83, 0.69, 0.35, 1)
        row.fill = fill

        tradeRows[i] = row
    end

    local ledgerHead = MakeFont(sessionPage, "GameFontNormalSmall")
    ledgerHead:SetPoint("TOPLEFT", 16, -452)
    ledgerHead:SetText("LEDGER")
    ledgerHead:SetTextColor(0.83, 0.69, 0.35)

    local sessionLines = {}
    for i = 1, 8 do
        local label = MakeFont(sessionPage, "GameFontDisableSmall")
        label:SetPoint("TOPLEFT", 16, -474 - ((i - 1) * 20))
        label:SetWidth(168)
        label:SetJustifyH("LEFT")
        local value = MakeFont(sessionPage, "GameFontHighlightSmall")
        value:SetPoint("TOPRIGHT", -16, -474 - ((i - 1) * 20))
        value:SetJustifyH("RIGHT")
        sessionLines[i] = { label = label, value = value }
    end

    local pickupHead = MakeFont(sessionPage, "GameFontNormalSmall")
    pickupHead:SetPoint("TOPLEFT", 16, -642)
    pickupHead:SetText("BEST PICKUPS")
    pickupHead:SetTextColor(0.83, 0.69, 0.35)

    local pickupEmpty = MakeFont(sessionPage, "GameFontDisableSmall")
    pickupEmpty:SetPoint("TOPLEFT", 16, -668)
    pickupEmpty:SetPoint("TOPRIGHT", -16, -668)
    pickupEmpty:SetJustifyH("LEFT")
    pickupEmpty:SetText("No session loot left in your bags.")
    pickupEmpty:SetTextColor(0.62, 0.58, 0.48)

    local pickupRows = {}
    for i = 1, 3 do
        local row = CreateFrame("Frame", nil, sessionPage, "BackdropTemplate")
        row:SetHeight(40)
        row:SetPoint("TOPLEFT", 16, -664 - ((i - 1) * 44))
        row:SetPoint("TOPRIGHT", -16, -664 - ((i - 1) * 44))
        PaintBackdrop(row, 0.09, 0.078, 0.055, 0.92)
        row:SetBackdropBorderColor(0.28, 0.23, 0.14, 0.8)
        EnableDrag(row, frame)

        local rank = MakeFont(row, "GameFontNormal")
        rank:SetPoint("LEFT", 8, 0)
        rank:SetWidth(16)
        rank:SetJustifyH("CENTER")
        rank:SetText(tostring(i))
        rank:SetTextColor(0.96, 0.84, 0.42)
        row.rank = rank

        local icon = MakeItemButton(row, 28)
        icon:SetPoint("LEFT", 28, 0)
        row.icon = icon

        local name = MakeFont(row, "GameFontHighlightSmall")
        name:SetPoint("LEFT", 62, 7)
        name:SetPoint("RIGHT", -118, 7)
        name:SetJustifyH("LEFT")
        name:SetWordWrap(false)
        row.name = name

        local qty = MakeFont(row, "GameFontDisableSmall")
        qty:SetPoint("LEFT", 62, -8)
        qty:SetJustifyH("LEFT")
        row.qty = qty

        local value = MakeFont(row, "GameFontNormalSmall")
        value:SetPoint("RIGHT", -10, 0)
        value:SetJustifyH("RIGHT")
        value:SetTextColor(0.93, 0.82, 0.48)
        row.value = value

        pickupRows[i] = row
    end

    local settingsPage = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    settingsPage:SetPoint("TOPLEFT", 14, -PAGE_TOP)
    settingsPage:SetPoint("TOPRIGHT", -14, -PAGE_TOP)
    settingsPage:SetPoint("BOTTOMLEFT", 14, 16)
    settingsPage:SetPoint("BOTTOMRIGHT", -14, 16)
    PaintBackdrop(settingsPage, 0.07, 0.06, 0.045, 0.97)
    settingsPage:SetBackdropBorderColor(0.78, 0.62, 0.28, 0.9)
    EnableDrag(settingsPage, frame)
    settingsPage:Hide()

    local settingsTitle = MakeFont(settingsPage, "GameFontNormalSmall")
    settingsTitle:SetPoint("TOPLEFT", 16, -14)
    settingsTitle:SetText("SETTINGS")
    settingsTitle:SetTextColor(0.83, 0.69, 0.35)

    local function MakeSetting(parent, y, label, tip)
        local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
        check:SetSize(26, 26)
        check:SetPoint("TOPLEFT", 12, y)
        local text = MakeFont(check, "GameFontHighlight")
        text:SetPoint("LEFT", check, "RIGHT", 4, 0)
        text:SetText(label)
        check.label = text
        check:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(label)
            GameTooltip:AddLine(tip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        check:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        return check
    end

    local scanCheck = MakeSetting(settingsPage, -42, "Scan the auction house when it opens", "Starts Gold Farm's scan if no other addon already used this client's scan window.")
    local bagCheck = MakeSetting(settingsPage, -78, "Show sale highlights in bags", "Gold means the auction house pays more after the cut. Red means vendor it.")
    local awayCheck = MakeSetting(settingsPage, -114, "Keep highlights away from vendors and the auction house", "Off means the marks appear only while a merchant or the auction house is open.")

    local settingsNote = MakeFont(settingsPage, "GameFontDisableSmall")
    settingsNote:SetPoint("TOPLEFT", 16, -158)
    settingsNote:SetPoint("TOPRIGHT", -16, -158)
    settingsNote:SetJustifyH("LEFT")
    settingsNote:SetWordWrap(true)
    settingsNote:SetTextColor(0.62, 0.58, 0.48)

    scanCheck:SetScript("OnClick", function(self)
        ns.db.autoScan = self:GetChecked() and true or false
    end)
    bagCheck:SetScript("OnClick", function(self)
        ns.db.bagHighlights = self:GetChecked() and true or false
        if not ns.db.bagHighlights then
            ns.db.bagHighlightsAway = false
        end
        ns:RefreshBagMarks()
        UI:RefreshSettings()
    end)
    awayCheck:SetScript("OnClick", function(self)
        ns.db.bagHighlightsAway = self:GetChecked() and true or false
        ns:RefreshBagMarks()
    end)

    self.frame = frame
    self.banner = banner
    self.bannerLine = bannerLine
    self.fadeFill = fadeFill
    self.fadeTop = fadeTop
    self.fadeLeft = fadeLeft
    self.fadeRight = fadeRight
    self.logo = logo
    self.title = title
    self.subtitle = subtitle
    self.close = close
    self.minimize = minimize
    self.miniNet = miniNet
    self.miniRate = miniRate
    self.miniMood = miniMood
    self.identity = identity
    self.professions = professions
    self.sessionBar = sessionBar
    self.sessionNet = sessionNet
    self.sessionRate = sessionRate
    self.sessionMood = sessionMood
    self.spentValue = spentValue
    self.projectedValue = projectedValue
    self.homeTab = homeTab
    self.farmTab = farmTab
    self.sessionTab = sessionTab
    self.ahfTab = ahfTab
    self.settingsTab = settingsTab
    self.homeNote = homeNote
    self.sessionPage = sessionPage
    self.resetBtn = resetBtn
    self.sessionVerdict = sessionVerdict
    self.sessionBig = sessionBig
    self.sessionHour = sessionHour
    self.sessionNote = sessionNote
    self.cashCard = cashCard
    self.haulCard = haulCard
    self.haulReset = haulReset
    self.tradeRows = tradeRows
    self.sessionLines = sessionLines
    self.pickupEmpty = pickupEmpty
    self.pickupRows = pickupRows
    self.settingsPage = settingsPage
    self.scanCheck = scanCheck
    self.bagCheck = bagCheck
    self.awayCheck = awayCheck
    self.settingsNote = settingsNote
    self.hero = hero
    self.ledger = ledger
    self.flipPage = flipPage
    self.flipNote = flipNote
    self.flipEmpty = flipEmpty
    self.flipScroll = flipScroll
    self.flipChild = flipChild
    self.flipRows = flipRows
    self.tab = self.tab or "home"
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

local function NoteHeight(fontString)
    local text = fontString:GetText()
    if not text or text == "" then
        return 0
    end
    return NOTE_MAX_H
end

function UI:LayoutFarmCard()
    if not self.heroDrop or not self.heroSteps then
        return
    end

    local noteH = NoteHeight(self.heroDrop)
    self.heroDrop:SetHeight(math.max(noteH, 1))

    local y = -108
    if noteH > 0 then
        y = y - noteH - 8
    end

    local shown = 0
    local rows = self.mobRows or {}
    for i = 1, #rows do
        local row = rows[i]
        if row:IsShown() then
            shown = shown + 1
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 10, y - ((shown - 1) * MOB_H))
            row:SetPoint("TOPRIGHT", -10, y - ((shown - 1) * MOB_H))
        end
    end

    local stepsTop = y - (shown * MOB_H)
    if shown > 0 or noteH > 0 then
        stepsTop = stepsTop - 10
    end
    self.heroSteps:ClearAllPoints()
    self.heroSteps:SetPoint("TOPLEFT", 12, stepsTop)
    self.heroSteps:SetPoint("BOTTOMRIGHT", -12, HERO_FOOTER)

    local available = HERO_H + stepsTop - HERO_FOOTER
    local lines = math.floor(available / 14)
    if lines < 2 then
        lines = 2
    elseif lines > 6 then
        lines = 6
    end
    self.heroSteps:SetMaxLines(lines)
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
    local tabs = { self.homeTab, self.farmTab, self.ahfTab, self.sessionTab, self.settingsTab }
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
    self.tab = tabID or "home"
    self:Show()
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

function UI:PageHeight()
    local tab = self.tab or "home"
    if tab == "farm" or tab == "ahf" or tab == "session" then
        return FARM_HEIGHT
    end
    if tab == "settings" then
        return SETTINGS_HEIGHT
    end
    return HOME_HEIGHT
end

function UI:RefreshSettings()
    if not self.scanCheck or not ns.db then
        return
    end
    self.scanCheck:SetChecked(ns.db.autoScan ~= false)
    self.bagCheck:SetChecked(ns.db.bagHighlights and true or false)
    self.awayCheck:SetChecked(ns.db.bagHighlightsAway and true or false)
    if ns.db.bagHighlights then
        self.awayCheck:Enable()
        self.awayCheck.label:SetTextColor(0.90, 0.86, 0.74)
    else
        self.awayCheck:Disable()
        self.awayCheck.label:SetTextColor(0.45, 0.42, 0.36)
    end
    local ignored = 0
    for _ in pairs(ns.db.ignoredItems or {}) do
        ignored = ignored + 1
    end
    if self.settingsNote then
        self.settingsNote:SetText(string.format(
            "Ctrl-Right-Click a bag item to ignore it. %d item%s ignored. The bag gear can start advising an ignored item again.",
            ignored,
            ignored == 1 and " is" or "s are"
        ))
    end
end

function UI:ApplyTab()
    local farm = self.tab == "farm"
    local session = self.tab == "session"
    local flips = self.tab == "ahf"
    local settings = self.tab == "settings"
    local home = self.tab == "home" or self.tab == nil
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
        self.flipPage:SetShown(flips)
    end
    if self.sessionPage then
        self.sessionPage:SetShown(session)
    end
    if self.settingsPage then
        self.settingsPage:SetShown(settings)
    end
    if self.homeNote then
        self.homeNote:SetShown(home)
    end
    local footer = farm or flips
    if self.status then
        self.status:SetShown(footer)
    end
    if self.scanBtn then
        self.scanBtn:SetShown(footer)
    end
    if settings then
        self:RefreshSettings()
    end
    if not session then
        self:DisarmResetSession()
    end
    if self.frame and not (ns.db and ns.db.collapsed) then
        self.frame:SetHeight(self:PageHeight())
    end
    self:PaintTabs()
end

function UI:DisarmResetSession()
    self.resetArmed = false
    self.resetArmToken = (self.resetArmToken or 0) + 1
    if self.resetBtn then
        self.resetBtn:SetText("Reset session")
    end
end

function UI:ClickResetSession()
    if self.resetArmed then
        self:DisarmResetSession()
        ns:ResetSession()
        ns:Print("Session reset. Sellable items in your bags are counted in the new session.")
        self:Refresh()
        return
    end
    self.resetArmed = true
    self.resetArmToken = (self.resetArmToken or 0) + 1
    local token = self.resetArmToken
    if self.resetBtn then
        self.resetBtn:SetText("Confirm reset")
    end
    C_Timer.After(4, function()
        if UI.resetArmed and UI.resetArmToken == token then
            UI:DisarmResetSession()
        end
    end)
end

function UI:ClickResetHaul()
    local summary = ns:ResetHaul()
    local worth = summary and summary.haul or 0
    ns:Print("Haul reset. Sellable bag items are worth " .. ns:MoneyText(worth) .. ".")
    self:RefreshLive()
end

local function SignedMoney(copper)
    copper = math.floor(copper or 0)
    if copper < 0 then
        return "-" .. ns:MoneyText(-copper)
    end
    if copper > 0 then
        return "+" .. ns:MoneyText(copper)
    end
    return ns:MoneyText(0)
end

local function PlayedText(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    if hours > 0 then
        return string.format("%dh %dm", hours, minutes)
    end
    return string.format("%dm", minutes)
end

local function SessionTone(net)
    if net > 0 then
        return 0.45, 0.86, 0.48, "Ahead"
    end
    if net < 0 then
        return 0.92, 0.38, 0.32, "Behind"
    end
    return 0.93, 0.82, 0.48, "Even"
end

function UI:RefreshSessionBar()
    if not self.sessionNet then
        return
    end
    local summary = ns:SessionSummary()
    local r, g, b, mood = SessionTone(summary.cash)
    self.sessionNet:SetText(SignedMoney(summary.cash))
    self.sessionNet:SetTextColor(r, g, b)
    if self.spentValue then
        self.spentValue:SetText(ns:MoneyText(summary.spent or 0))
    end
    if self.projectedValue then
        self.projectedValue:SetText(ns:MoneyText(summary.projected or 0))
    end
    if summary.played >= 60 then
        self.sessionRate:SetText(SignedMoney(summary.perHour) .. "/h")
    else
        self.sessionRate:SetText("after 1 min")
    end
    self.sessionRate:SetTextColor(r, g, b)
    self.sessionMood:SetText(mood .. "  ·  " .. PlayedText(summary.played))
    self.sessionMood:SetTextColor(r, g, b)
    self:RefreshWidget()
end

-- Fast path for loot, bags, and money. Does not rebuild farm ranking.
function UI:RefreshLive()
    if not self.frame then
        return
    end
    self:RefreshSessionBar()
    if self.sessionPage and self.sessionPage:IsShown() then
        self:RefreshSession()
    end
    if self.settingsPage and self.settingsPage:IsShown() then
        self:RefreshSettings()
    end
    if self.status then
        self.status:SetText(ns:ScanAgeText())
    end
end

function UI:RefreshSession()
    if not self.sessionPage then
        return
    end
    local summary = ns:SessionSummary()
    local r, g, b, mood = SessionTone(summary.cash)
    if summary.cash > 0 then
        self.sessionVerdict:SetText("Ahead")
    elseif summary.cash < 0 then
        self.sessionVerdict:SetText("Behind")
    else
        self.sessionVerdict:SetText("Even")
    end
    self.sessionVerdict:SetTextColor(r, g, b)
    self.sessionBig:SetText(SignedMoney(summary.cash))
    self.sessionBig:SetTextColor(r, g, b)
    if summary.played >= 60 then
        self.sessionHour:SetText("Haul growth  ·  " .. SignedMoney(summary.perHour) .. " / hour  ·  " .. PlayedText(summary.played))
    else
        self.sessionHour:SetText("Haul growth  ·  gold / hour after 1 min  ·  " .. PlayedText(summary.played))
    end
    self.sessionHour:SetTextColor(0.86, 0.80, 0.62)
    if self.cashCard then
        self.cashCard.label:SetText("SPENT")
        self.cashCard.value:SetText(ns:MoneyText(summary.spent or 0))
        self.cashCard.value:SetTextColor(0.92, 0.48, 0.40)
    end
    if self.haulCard then
        self.haulCard.label:SetText("PROJECTED")
        self.haulCard.value:SetText(ns:MoneyText(summary.projected or 0))
        self.haulCard.value:SetTextColor(0.93, 0.82, 0.48)
    end
    local listedNote = summary.listedKnown and ("Auctions " .. ns:MoneyText(summary.listed or 0) .. " after the cut.") or "Open the auction house to count what you have listed."
    self.sessionNote:SetText("Bags " .. ns:MoneyText(summary.haul or 0) .. ". " .. listedNote)

    local peak = 1
    for i = 1, #summary.trades do
        if summary.trades[i].copper > peak then
            peak = summary.trades[i].copper
        end
    end
    local rows = self.tradeRows or {}
    for i = 1, #rows do
        local trade = summary.trades[i]
        local row = rows[i]
        if trade then
            row.name:SetText(trade.label)
            row.qty:SetText(trade.qty > 0 and (trade.qty .. " items") or "none yet")
            row.value:SetText(ns:MoneyText(trade.copper))
            local trackWidth = math.max(40, (row:GetWidth() or 380) - 20)
            local width = math.max(4, math.floor(trackWidth * (trade.copper / peak)))
            if trade.copper <= 0 then
                width = 4
                row.fill:SetColorTexture(0.32, 0.28, 0.22, 1)
            else
                row.fill:SetColorTexture(0.83, 0.69, 0.35, 1)
            end
            row.fill:SetWidth(width)
            row:Show()
        else
            row:Hide()
        end
    end

    local lines = {
        { "Coin looted", ns:MoneyText(summary.coin) },
        { "Quest gold", ns:MoneyText(summary.quest) },
        { "Mail gold", ns:MoneyText(summary.mail) },
        { "Other gold in", ns:MoneyText(summary.other) },
        { "Repairs", "-" .. ns:MoneyText(summary.repair) },
        { "Vendor buys", "-" .. ns:MoneyText(summary.buy) },
        { "Auction buys", "-" .. ns:MoneyText(summary.ahBuy) },
        { "Auction fees", "-" .. ns:MoneyText(summary.ahFee) },
    }
    for i = 1, #(self.sessionLines or {}) do
        local slot = self.sessionLines[i]
        local line = lines[i]
        if line then
            slot.label:SetText(line[1])
            slot.value:SetText(line[2])
            if i >= 5 and i <= 8 then
                slot.value:SetTextColor(0.92, 0.48, 0.40)
            else
                slot.value:SetTextColor(0.86, 0.84, 0.76)
            end
        end
    end

    local top = summary.top or {}
    if self.pickupEmpty then
        self.pickupEmpty:SetShown(#top == 0)
    end
    local pickupRows = self.pickupRows or {}
    for i = 1, #pickupRows do
        local row = pickupRows[i]
        local pick = top[i]
        if pick then
            local itemName = C_Item.GetItemInfo(pick.id)
            row.name:SetText(itemName or "Loading item")
            row.qty:SetText(pick.qty .. " in bags")
            row.value:SetText(ns:MoneyText(pick.copper))
            SetItemButton(row.icon, pick.id)
            row:Show()
        else
            row:Hide()
        end
    end
    self:RefreshSessionBar()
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
        profText[#profText + 1] = string.format("%s %d", p.name, p.skill or p.rank)
    end

    self.identity:SetText(string.format(
        "%s  ·  %s  ·  %s %s  ·  Level %d%s",
        profile.realm ~= "" and profile.realm or profile.region,
        profile.factionName,
        profile.raceName,
        profile.className,
        profile.level,
        profile.specName and ("  ·  " .. profile.specName) or ""
    ))
    if self.professions then
        self.professions:SetText(#profText > 0 and table.concat(profText, "   ") or "No professions read yet")
    end
    self:RefreshSessionBar()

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
    if self.goBtn then
        self.goBtn.advice = selected
        if selected then
            self.goBtn:Enable()
        else
            self.goBtn:Disable()
        end
    end

    if selected then
        local guide = ns:GuideFor(selected.entry)
        self.heroTitle:SetText(selected.entry.title)
        local camps = ns:FarmCamps(selected.entry)
        local spot = camps and camps[1] and camps[1].name or (guide and guide.spot)
        if ns.activeCamp and ns.activeCamp.id == selected.entry.id then
            spot = ns.activeCamp.name
        end
        self.heroZone:SetText(selected.entry.zone .. (spot and ("  ·  " .. spot) or ""))
        self:ShowFarmCard(selected.entry)
        local pace = ns:FarmPace(selected.entry, ns:ClassPace())
        local shown = selected.shown or selected.entry.items
        for i = 1, 2 do
            local button = self.itemButtons[i]
            local item = shown[i]
            if item then
                SetItemButton(button, item.id)
                button.name:SetText(ns:ItemLabel(item.id))
                local unit = ns:FarmUnitPrice(item.id)
                local hourly = item.hourly or ns:HourlyYield(selected.entry, item, pace)
                local count = math.floor(hourly + 0.5)
                local price = ns:ItemPrice(item.id)
                if unit > 0 and price then
                    local sale = ns:SaleSpeed(price, hourly)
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
        if camps then
            local bits = {}
            for i = 1, math.min(3, #camps) do
                bits[#bits + 1] = string.format("%s %.1f, %.1f", camps[i].name, camps[i].x, camps[i].y)
            end
            stepText[#stepText + 1] = "Camps: " .. table.concat(bits, " · ")
            stepText[#stepText + 1] = "Take me there pins the next camp."
        end
        for i = 1, math.min(3, #steps) do
            if #stepText >= 4 then
                break
            end
            stepText[#stepText + 1] = i .. ". " .. steps[i]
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
        self:LayoutFarmCard()
    else
        self.heroTitle:SetText("No eligible farm yet")
        self.heroZone:SetText("Train the needed skill, or reach a zone and level you can farm.")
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
        self:LayoutFarmCard()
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
            local icon = item.advice.shown and item.advice.shown[1] or (item.advice.entry.items[1])
            SetItemButton(row.item, icon and icon.id)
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
    if bagTip and (bagTip.vendorStacks or 0) > 0 then
        ledger[#ledger + 1] = {
            label = "Vendor these",
            value = bagTip.vendorStacks .. " stacks, " .. ns:MoneyText(bagTip.vendorCopper),
        }
    end
    if bagTip and (bagTip.extra or 0) > 0 then
        ledger[#ledger + 1] = { label = "Bags over vendor", value = ns:MoneyText(bagTip.extra) }
        ledger[#ledger + 1] = { label = "Best bag stack", value = bagTip.bestName }
    elseif not bagTip or (bagTip.vendorStacks or 0) <= 0 then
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
    self:RefreshSession()
    self:ApplyTab()
    self:ApplyCollapsed()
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
    icon:SetSize(32, 32)
    icon:SetPoint("CENTER")
    icon:SetTexture(LOGO)
    coin.icon = icon

    local highlight = coin:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetSize(34, 34)
    highlight:SetPoint("CENTER")
    highlight:SetTexture(LOGO)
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
    if ns.db and ns.db.collapsed and self.frame and self.frame:IsShown() then
        self.coin:Hide()
        return
    end
    self.coin:Show()
end

local function BestTrade(summary)
    local best = nil
    local trades = summary.trades or {}
    for i = 1, #trades do
        local trade = trades[i]
        if trade.copper > 0 and (not best or trade.copper > best.copper) then
            best = trade
        end
    end
    return best
end

function UI:SaveWidgetPosition()
    local db = ns.db
    local widget = self.widget
    if not db or not widget then
        return
    end
    local point, _, relPoint, x, y = widget:GetPoint(1)
    if not point then
        return
    end
    db.widgetPoint = point
    db.widgetRelPoint = relPoint
    db.widgetX = x
    db.widgetY = y
end

function UI:RestoreWidgetPosition()
    local db = ns.db
    local widget = self.widget
    if not widget then
        return
    end
    widget:ClearAllPoints()
    if db and db.widgetPoint then
        widget:SetPoint(db.widgetPoint, UIParent, db.widgetRelPoint or db.widgetPoint, db.widgetX or 0, db.widgetY or 0)
    else
        widget:SetPoint("TOP", UIParent, "TOP", 0, -140)
    end
end

function UI:RefreshWidget()
    if not self.frame or not self.miniNet or not ns.db or not ns.db.collapsed then
        return
    end
    local summary = ns:SessionSummary()
    local r, g, b, mood = SessionTone(summary.cash)
    self.miniNet:SetText(SignedMoney(summary.cash))
    self.miniNet:SetTextColor(r, g, b)
    if summary.played >= 60 then
        self.miniRate:SetText(SignedMoney(summary.perHour) .. " / hour")
    else
        self.miniRate:SetText("Gold / hour after 1 min")
    end
    self.miniRate:SetTextColor(r, g, b)
    self.miniMood:SetText(mood .. "  ·  " .. PlayedText(summary.played))
    self.miniMood:SetTextColor(r, g, b)
    if summary.cash < 0 then
        self:SetCollapsedBorder(0.82, 0.30, 0.24, 1)
    elseif summary.cash > 0 then
        self:SetCollapsedBorder(0.42, 0.72, 0.38, 1)
    else
        self:SetCollapsedBorder(0.72, 0.55, 0.22, 0.9)
    end
end

function UI:SetCollapsedBorder(r, g, b, a)
    if self.fadeTop then
        self.fadeTop:SetColorTexture(r, g, b, a)
    end
    if self.fadeLeft then
        FadeDown(self.fadeLeft, r, g, b, a)
    end
    if self.fadeRight then
        FadeDown(self.fadeRight, r, g, b, a)
    end
end

function UI:StartWidgetTicker()
    if self.widgetTicking then
        return
    end
    self.widgetTicking = true
    local function tick()
        if not UI.frame or not UI.frame:IsShown() or not ns.db or not ns.db.collapsed then
            UI.widgetTicking = false
            return
        end
        UI:RefreshWidget()
        C_Timer.After(1, tick)
    end
    C_Timer.After(1, tick)
end

function UI:ApplyCollapsed()
    local frame = self.frame
    if not frame then
        return
    end
    local collapsed = ns.db and ns.db.collapsed
    local body = {
        self.identity,
        self.professions,
        self.sessionBar,
        self.homeTab,
        self.farmTab,
        self.sessionTab,
        self.ahfTab,
        self.settingsTab,
        self.homeNote,
        self.hero,
        self.ledger,
        self.flipPage,
        self.sessionPage,
        self.settingsPage,
        self.status,
        self.scanBtn,
    }
    if collapsed then
        frame:SetHeight(HEADER_H)
        frame:SetBackdrop(nil)
        if self.fadeFill then
            FadeDown(self.fadeFill, 0.09, 0.07, 0.045, 0.55)
            self.fadeFill:Show()
        end
        if self.fadeTop then
            self.fadeTop:Show()
        end
        if self.fadeLeft then
            self.fadeLeft:Show()
        end
        if self.fadeRight then
            self.fadeRight:Show()
        end
        if self.banner then
            self.banner:Hide()
        end
        if self.bannerLine then
            self.bannerLine:Hide()
        end
        if self.subtitle then
            self.subtitle:Hide()
        end
        if self.title then
            self.title:Hide()
        end
        if self.miniNet and self.logo then
            self.miniNet:ClearAllPoints()
            self.miniNet:SetPoint("LEFT", self.logo, "RIGHT", 8, 0)
            self.miniNet:Show()
            self.miniRate:Show()
            self.miniMood:Show()
        end
        if self.minimize then
            self.minimize:SetNormalAtlas("ui-questtrackerbutton-expand-all")
            self.minimize:SetPushedAtlas("ui-questtrackerbutton-expand-all-pressed")
        end
        for i = 1, #body do
            if body[i] then
                body[i]:Hide()
            end
        end
        local rows = self.rows or {}
        for i = 1, #rows do
            rows[i]:Hide()
        end
        self:RefreshWidget()
    else
        frame:SetSize(WIDTH, UI:PageHeight())
        PaintBackdrop(frame, 0.055, 0.048, 0.038, 0.97)
        if self.fadeFill then
            self.fadeFill:Hide()
        end
        if self.fadeTop then
            self.fadeTop:Hide()
        end
        if self.fadeLeft then
            self.fadeLeft:Hide()
        end
        if self.fadeRight then
            self.fadeRight:Hide()
        end
        if self.banner then
            self.banner:Show()
        end
        if self.bannerLine then
            self.bannerLine:Show()
        end
        if self.subtitle then
            self.subtitle:Show()
        end
        if self.title then
            self.title:Show()
        end
        if self.miniNet then
            self.miniNet:ClearAllPoints()
            self.miniNet:SetPoint("TOPLEFT", self.title, "BOTTOMLEFT", 0, -3)
            self.miniNet:Hide()
            self.miniRate:Hide()
            self.miniMood:Hide()
        end
        if self.minimize then
            self.minimize:SetNormalAtlas("ui-questtrackerbutton-collapse-all")
            self.minimize:SetPushedAtlas("ui-questtrackerbutton-collapse-all-pressed")
        end
        if self.identity then
            self.identity:Hide()
        end
        if self.professions then
            self.professions:Hide()
        end
        if self.sessionBar then
            self.sessionBar:Show()
        end
        if self.homeTab then
            self.homeTab:Show()
            self.farmTab:Show()
            self.sessionTab:Show()
            self.ahfTab:Show()
            self.settingsTab:Show()
        end
        self:ApplyTab()
    end
end

function UI:CreateWidget()
    if self.widget then
        return
    end

    local widget = CreateFrame("Button", "GildSessionWidget", UIParent, "BackdropTemplate")
    widget:SetSize(300, 96)
    widget:SetFrameStrata("HIGH")
    widget:SetClampedToScreen(true)
    widget:SetMovable(true)
    widget:EnableMouse(true)
    widget:RegisterForClicks("LeftButtonUp")
    widget:RegisterForDrag("LeftButton")
    PaintBackdrop(widget, 0.055, 0.048, 0.038, 0.97)

    local shine = widget:CreateTexture(nil, "ARTWORK")
    shine:SetPoint("TOPLEFT", 1, -1)
    shine:SetPoint("TOPRIGHT", -1, -1)
    shine:SetHeight(14)
    shine:SetColorTexture(1, 0.84, 0.42, 0.08)

    local accent = widget:CreateTexture(nil, "ARTWORK")
    accent:SetPoint("BOTTOMLEFT", 8, 1)
    accent:SetPoint("BOTTOMRIGHT", -8, 1)
    accent:SetHeight(2)
    accent:SetColorTexture(0.83, 0.69, 0.35, 1)
    widget.accent = accent

    local logo = widget:CreateTexture(nil, "OVERLAY")
    logo:SetSize(LOGO_SIZE, LOGO_SIZE)
    logo:SetPoint("LEFT", 10, 2)
    logo:SetTexture(LOGO)

    local kicker = MakeFont(widget, "GameFontNormalSmall")
    kicker:SetPoint("TOPLEFT", 58, -10)
    kicker:SetText("SESSION")
    kicker:SetTextColor(0.83, 0.69, 0.35)

    local mood = MakeFont(widget, "GameFontNormalSmall")
    mood:SetPoint("TOPRIGHT", -36, -10)
    mood:SetJustifyH("RIGHT")
    widget.mood = mood

    local net = MakeFont(widget, "GameFontNormalLarge", 18)
    net:SetPoint("TOPLEFT", 58, -26)
    net:SetPoint("RIGHT", -12, 0)
    net:SetJustifyH("LEFT")
    net:SetWordWrap(false)
    widget.net = net

    local rate = MakeFont(widget, "GameFontNormalSmall")
    rate:SetPoint("TOPLEFT", 58, -50)
    rate:SetPoint("RIGHT", -12, 0)
    rate:SetJustifyH("LEFT")
    rate:SetWordWrap(false)
    widget.rate = rate

    local best = MakeFont(widget, "GameFontDisableSmall")
    best:SetPoint("BOTTOMLEFT", 58, 12)
    best:SetPoint("RIGHT", -48, 12)
    best:SetJustifyH("LEFT")
    best:SetWordWrap(false)
    best:SetTextColor(0.78, 0.74, 0.62)
    widget.best = best

    local played = MakeFont(widget, "GameFontDisableSmall")
    played:SetPoint("BOTTOMRIGHT", -12, 12)
    played:SetJustifyH("RIGHT")
    widget.played = played

    local expand = CreateFrame("Button", nil, widget)
    expand:SetSize(18, 19)
    expand:SetPoint("TOPRIGHT", -8, -8)
    expand:SetNormalAtlas("ui-questtrackerbutton-expand-all")
    expand:SetPushedAtlas("ui-questtrackerbutton-expand-all-pressed")
    expand:SetHighlightAtlas("UI-Panel-MinimizeButton-Highlight")
    expand:SetScript("OnClick", function()
        UI:Expand()
    end)
    expand:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Open Gold Farm")
        GameTooltip:Show()
    end)
    expand:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    widget:SetScript("OnMouseDown", function(self)
        self.dragging = false
    end)
    widget:SetScript("OnDragStart", function(self)
        if InCombat() then
            return
        end
        self.dragging = true
        self:StartMoving()
    end)
    widget:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        UI:SaveWidgetPosition()
    end)
    widget:SetScript("OnClick", function(self)
        if self.dragging then
            self.dragging = false
            return
        end
        UI:Expand()
    end)
    widget:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Session gold", 0.93, 0.82, 0.48)
        GameTooltip:AddLine("Click to open Gold Farm. Drag to move.", 1, 1, 1)
        GameTooltip:Show()
    end)
    widget:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    self.widget = widget
    self:RestoreWidgetPosition()
    widget:Hide()
end

function UI:Collapse()
    self:Create()
    if ns.db then
        ns.db.collapsed = true
        ns.db.shown = true
    end
    if self.widget then
        self.widget:Hide()
    end
    if self.coin then
        self.coin:Hide()
    end
    self:Refresh()
    self.frame:Show()
    self:ApplyCollapsed()
    self:StartWidgetTicker()
end

function UI:Expand()
    if ns.db then
        ns.db.collapsed = false
    end
    self:Show()
end

function UI:Toggle()
    self:Create()
    if self.frame:IsShown() and ns.db and ns.db.collapsed then
        self:Expand()
        return
    end
    if self.frame:IsShown() then
        self.frame:Hide()
        if ns.db then
            ns.db.shown = false
        end
        self:ShowCoin()
    else
        self:Show()
    end
end

function UI:Show()
    self:Create()
    if ns.db then
        ns.db.collapsed = false
        ns.db.shown = true
    end
    if self.widget then
        self.widget:Hide()
    end
    self:Refresh()
    self.frame:Show()
    self:ApplyCollapsed()
    self:ShowCoin()
end

function UI:RestoreOnLogin()
    self:Create()
    if ns.db and ns.db.collapsed then
        self:Collapse()
        return
    end
    if ns.db and ns.db.shown then
        self:Show()
        return
    end
    self:ShowCoin()
end
