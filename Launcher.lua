-- Gild/Launcher.lua
-- Visible opener for Gold Farm. The AddOns folder and GildDB stay named Gild
-- so the local install and saved scans keep working.
local addonName, ns = ...

ns.displayName = "Gold Farm"

local ICON = "Interface\\AddOns\\Gild\\Logo"

local function ShowTip(owner, anchor)
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_LEFT")
    GameTooltip:SetText("Gold Farm", 0.93, 0.82, 0.48)
    GameTooltip:AddLine("Click to open the advisor.", 1, 1, 1)
    GameTooltip:Show()
end

function ns:CreateMinimapButton()
    if self.minimapButton then
        return
    end

    -- OneForAll collects frames named LibDBIcon10_* that are children of Minimap.
    local button = CreateFrame("Button", "LibDBIcon10_Gold_Farm", Minimap)
    button:SetSize(32, 32)
    button:SetFrameStrata("MEDIUM")
    button:SetPoint("CENTER", Minimap, "BOTTOMLEFT", 0, 0)
    button:RegisterForClicks("LeftButtonUp")
    button:SetNormalTexture(ICON)
    button:SetPushedTexture(ICON)
    button:SetHighlightTexture(ICON, "ADD")

    button:SetScript("OnClick", function()
        ns.UI:Toggle()
    end)
    button:SetScript("OnEnter", function(self)
        ShowTip(self, "ANCHOR_LEFT")
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    self.minimapButton = button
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

local function SessionFigures()
    if not ns.SessionSummary then
        return nil
    end
    return ns:SessionSummary()
end

local function InfoBarText()
    local summary = SessionFigures()
    if not summary then
        return "Gold Farm"
    end
    local text = SignedMoney(summary.cash)
    if (summary.played or 0) >= 60 then
        text = text .. "  ·  " .. SignedMoney(summary.perHour) .. "/h"
    end
    return text
end

local function InfoBarTip(tooltip)
    local summary = SessionFigures()
    tooltip:AddLine("Gold Farm", 0.93, 0.82, 0.48)
    if summary then
        tooltip:AddLine("Gained  " .. SignedMoney(summary.cash), 1, 1, 1)
        tooltip:AddLine("Spent  " .. ns:MoneyText(summary.spent or 0), 1, 1, 1)
        tooltip:AddLine("Projected  " .. ns:MoneyText(summary.projected or 0), 1, 1, 1)
        if (summary.played or 0) >= 60 then
            tooltip:AddLine("Gold / hour  " .. SignedMoney(summary.perHour), 1, 1, 1)
        else
            tooltip:AddLine("Gold / hour after 1 min", 0.82, 0.78, 0.66)
        end
    end
    tooltip:AddLine("Click to open or close Gold Farm.", 0.82, 0.78, 0.66)
end

function ns:RefreshInfoBar()
    local api = OneForAll_API
    if self.ofaBarRegistered and api and api.RefreshInfoBarElement then
        api.RefreshInfoBarElement("goldfarm_session")
    end
end

function ns:RegisterOneForAll()
    local api = OneForAll_API
    if not (api and api.version >= 1) then
        return
    end
    self:RegisterOneForAllBar()
    if self.ofaRegistered then
        return
    end
    if not api.RegisterPanel then
        return
    end

    local ok, err = api.RegisterPanel({
        addon = "GoldFarm",
        key = "goldfarm_main",
        label = "Gold Farm",
        desc = "Open the gold farm advisor.",
        icon = ICON,
        settings = {
            {
                type = "text",
                text = "Gold Farm ranks what this character can farm this hour from live auction prices.",
            },
            {
                type = "button",
                label = "Advisor",
                text = "Open",
                onClick = function()
                    ns.UI:Show()
                end,
            },
        },
    })

    if ok then
        self.ofaRegistered = true
        return
    end
    self:Print("OneForAll did not add the Gold Farm page: " .. tostring(err))
end

function ns:RegisterOneForAllBar()
    if self.ofaBarRegistered then
        return
    end
    local api = OneForAll_API
    if not (api and api.version >= 1 and api.RegisterInfoBarElement) then
        return
    end
    local ok, err = api.RegisterInfoBarElement({
        addon = "GoldFarm",
        key = "goldfarm_session",
        label = "Gold Farm",
        icon = ICON,
        text = InfoBarText,
        tooltip = InfoBarTip,
        onClick = function()
            ns.UI:Toggle()
        end,
    })
    if ok then
        self.ofaBarRegistered = true
        if not self.ofaBarTicker then
            -- Gold / hour moves with time even when no loot event fires.
            self.ofaBarTicker = C_Timer.NewTicker(15, function()
                ns:RefreshInfoBar()
            end)
        end
        return
    end
    self:Print("OneForAll did not add the Gold Farm info bar value: " .. tostring(err))
end

function ns:ShowLauncher()
    self:CreateMinimapButton()
    if self.minimapButton then
        self.minimapButton:Show()
    end
    self:RegisterOneForAll()
end

-- Blizzard's addon compartment calls these globals from the TOC.
_G.GoldFarm_OnAddonCompartmentClick = function()
    ns.UI:Toggle()
end

_G.GoldFarm_OnAddonCompartmentEnter = function(_, button)
    if button then
        ShowTip(button, "ANCHOR_LEFT")
    end
end

_G.GoldFarm_OnAddonCompartmentLeave = function()
    GameTooltip:Hide()
end
