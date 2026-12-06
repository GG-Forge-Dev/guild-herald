-- GuildHerald settings window - by GG Forge

local _, ns = ...
local L = ns.L

local MEDIA = "Interface\\AddOns\\GuildHerald\\Media\\"
local WIDTH, HEIGHT = 480, 490
local MAX_ZONES = 4 -- zones listed in the window; the rest are counted

local frame -- created the first time the window opens
local ui = {}
local W = ns.Widgets
local Label, SetCheckLabel = W.Label, W.SetCheckLabel

-- Tabs ----------------------------------------------------------------------

local TABS = { "general", "whisper" }
local pages, tabs = nil, {}
local selected = "general"

-- Blizzard's tab look when the client has it, plain buttons otherwise.
local TAB_TEMPLATE = C_XMLUtil and C_XMLUtil.GetTemplateInfo
    and C_XMLUtil.GetTemplateInfo("PanelTabButtonTemplate") and "PanelTabButtonTemplate"

local function UpdateTabTexts()
    tabs.general:SetText(L.UI_TAB_GENERAL)
    tabs.whisper:SetText(L.UI_WHISPER)
    for _, tab in pairs(tabs) do
        if TAB_TEMPLATE and PanelTemplates_TabResize then
            PanelTemplates_TabResize(tab, 0)
        else
            tab:SetWidth(tab:GetTextWidth() + 40)
        end
    end
end

local function SelectTab(name)
    selected = name
    for i, key in ipairs(TABS) do
        local on = key == name
        if on then pages[key]:Show() else pages[key]:Hide() end
        if not TAB_TEMPLATE then
            if on then tabs[key]:Disable() else tabs[key]:Enable() end
        elseif PanelTemplates_SetTab and on then
            PanelTemplates_SetTab(frame, i)
        end
    end
end

-- Tabs hang below the window, like the character window's.
local function CreateTabs()
    for i, key in ipairs(TABS) do
        -- PanelTemplates finds tabs by the name <window>Tab<n>.
        local tab = CreateFrame("Button", "GuildHeraldConfigTab" .. i, frame, TAB_TEMPLATE or "UIPanelButtonTemplate")
        tab:SetID(i)
        if not TAB_TEMPLATE then tab:SetHeight(24) end
        if i == 1 then
            tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 12, TAB_TEMPLATE and 2 or -2)
        else
            tab:SetPoint("LEFT", tabs[TABS[i - 1]], "RIGHT", TAB_TEMPLATE and -14 or 4, 0)
        end
        tab:SetScript("OnClick", function() SelectTab(key) end)
        tabs[key] = tab
    end
    if TAB_TEMPLATE and PanelTemplates_SetNumTabs then PanelTemplates_SetNumTabs(frame, #TABS) end
    UpdateTabTexts()
end

-- General tab -----------------------------------------------------------------

-- The zones list is localized too ("5 min ago", "None right now").
local function UpdateZones()
    local zones = ns.ActiveZones()
    if zones and #zones > 0 then
        local lines = {}
        for i = 1, math.min(#zones, MAX_ZONES) do lines[i] = zones[i] end
        if #zones > MAX_ZONES then lines[#lines + 1] = L.UI_ZONES_MORE:format(#zones - MAX_ZONES) end
        ui.zones:SetText(table.concat(lines, "\n"))
    else
        ui.zones:SetText(L.UI_ZONES_NONE)
    end
end

-- Texts that change with the language.
local function ApplyTexts()
    local g, key = ns.GuildData()
    ui.title:SetText("GuildHerald")
    ui.messageLabel:SetText(g and L.UI_MESSAGE:format(key) or L.UI_NO_GUILD)
    ui.permission:SetText(g and (ns.CanEditGuild() and L.UI_OFFICER or L.UI_READONLY) or "")
    ui.message.ApplyTexts()
    SetCheckLabel(ui.enabled, L.UI_ENABLED)
    SetCheckLabel(ui.lock, L.UI_LOCK)
    SetCheckLabel(ui.minimap, L.UI_MINIMAP)
    ui.zonesLabel:SetText(L.UI_ZONES)
    UpdateZones()
    ui.languageLabel:SetText(L.UI_LANGUAGE)
    ui.langButtons.auto:SetText(L.UI_AUTO)
    ui.resetPos:SetText(L.UI_RESET_POS)
    UpdateTabTexts()
    ui.credit.text:SetText(L.UI_DEVELOPED)
    ui.linkHint:SetText(L.UI_COPY)
    ui.cooldownLabel:SetText(L.UI_COOLDOWN:format(math.floor(ui.cooldown:GetValue() + 0.5)))
end

local function UpdateLanguageButtons()
    local current = ns.DB().language or "auto"
    for code, btn in pairs(ui.langButtons) do
        if code == current then btn:LockHighlight() else btn:UnlockHighlight() end
    end
end

-- Loads the saved values into the widgets.
local function Load()
    local db = ns.DB()
    local g, key = ns.GuildData()
    local m = ui.message
    for _, widget in ipairs({ m.edit, m.save, m.preview, m.default }) do
        if g then widget:Enable() else widget:Disable() end
    end
    m.edit:SetText(g and ns.GetMessage(g, key) or "")
    if g then ui.cooldown:SetValue(g.cooldown) end
    if g and ns.CanEditGuild() then ui.cooldown:Enable() else ui.cooldown:Disable() end
    ui.enabled:SetChecked(db.enabled)
    ui.lock:SetChecked(db.locked)
    ui.minimap:SetChecked(not (db.minimap and db.minimap.hide))
    UpdateLanguageButtons()
    ApplyTexts()
end

local function CreateWindow()
    frame = CreateFrame("Frame", "GuildHeraldConfig", UIParent, "BasicFrameTemplateWithInset")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:Hide()
    tinsert(UISpecialFrames, "GuildHeraldConfig") -- closes with Escape

    -- GG Forge logo as a faded background.
    -- The texture is only loaded while the window is open (see OnShow/OnHide).
    local logo = frame:CreateTexture(nil, "ARTWORK")
    ui.logo = logo
    logo:SetSize(260, 260)
    logo:SetPoint("CENTER", 0, -10)
    logo:SetAlpha(0.12)

    ui.title = Label(frame, "GameFontHighlight")
    ui.title:SetPoint("TOP", 0, -6)

    -- One page per tab; both cover the whole window.
    local general = CreateFrame("Frame", nil, frame)
    general:SetAllPoints()
    general:SetScript("OnShow", Load)
    local whisper = CreateFrame("Frame", nil, frame)
    whisper:SetAllPoints()
    ns.BuildWhisperPage(whisper)
    pages = { general = general, whisper = whisper }
    CreateTabs()

    -- Message box.
    ui.messageLabel = Label(general, "GameFontNormal")
    ui.messageLabel:SetPoint("TOPLEFT", 18, -36)

    ui.permission = Label(general, "GameFontDisableSmall")
    ui.permission:SetPoint("TOPLEFT", 18, -54)

    -- Saves the personal message; officers also send the guild cooldown.
    ui.message = W.MessageEditor(general, "GuildHeraldConfigScroll", -72, WIDTH, 96, function(text)
        local ok, err = ns.SaveSettings(text, ui.cooldown:GetValue())
        if ok then Load() end
        return ok, err
    end)

    -- Options.
    ui.enabled = W.Check(general, function(on)
        ns.DB().enabled = on
        ns.Refresh()
    end)
    ui.enabled:SetPoint("TOPLEFT", ui.message.save, "BOTTOMLEFT", -4, -16)

    ui.lock = W.Check(general, function(on) ns.DB().locked = on end)
    ui.lock:SetPoint("LEFT", ui.enabled, "RIGHT", 110, 0)

    ui.minimap = W.Check(general, ns.SetMinimapIcon)
    ui.minimap:SetPoint("LEFT", ui.lock, "RIGHT", 120, 0)

    ui.cooldownLabel = Label(general)
    ui.cooldownLabel:SetPoint("TOPLEFT", ui.enabled, "BOTTOMLEFT", 4, -12)

    -- Applied to the guild when the officer presses Save.
    ui.cooldown = W.Slider(general, "GuildHeraldConfigCooldown", ns.MIN_COOLDOWN, ns.MAX_COOLDOWN, 220,
        function(value) ui.cooldownLabel:SetText(L.UI_COOLDOWN:format(value)) end)
    ui.cooldown:SetPoint("TOPLEFT", ui.cooldownLabel, "BOTTOMLEFT", 0, -10)

    ui.resetPos = W.Button(general, 140, function() ns.ResetButton() end)
    ui.resetPos:SetPoint("LEFT", ui.cooldown, "RIGHT", 40, 0)

    -- Language.
    ui.languageLabel = Label(general, "GameFontNormal")
    ui.languageLabel:SetPoint("TOPLEFT", ui.cooldown, "BOTTOMLEFT", 0, -26)

    ui.langButtons = {}
    local previous = ui.languageLabel
    local choices = { { code = "auto" } }
    for _, lang in ipairs(ns.LANGUAGES) do choices[#choices + 1] = lang end
    for _, lang in ipairs(choices) do
        local b = W.Button(general, lang.code == "auto" and 64 or 44, function()
            local db = ns.DB()
            db.language = lang.code ~= "auto" and lang.code or nil
            ns.SetLanguage(db.language)
            UpdateLanguageButtons()
            ApplyTexts()
            ns.Refresh()
            ns.UpdateWhisperButton()
        end)
        b:SetPoint("LEFT", previous, "RIGHT", 10, 0)
        if lang.label then b:SetText(lang.label) end
        ui.langButtons[lang.code] = b
        previous = b
    end

    -- Zones on cooldown for the guild.
    ui.zonesLabel = Label(general, "GameFontNormal")
    ui.zonesLabel:SetPoint("TOPLEFT", ui.languageLabel, "BOTTOMLEFT", 0, -22)
    ui.zones = Label(general, "GameFontHighlightSmall")
    ui.zones:SetPoint("TOPLEFT", ui.zonesLabel, "BOTTOMLEFT", 0, -6)
    ui.zones:SetWidth(WIDTH - 40)
    ui.zones:SetJustifyH("LEFT")
    ui.zones:SetMaxLines(MAX_ZONES + 1)

    -- Credit in the bottom right corner. WoW cannot open a browser, so the
    -- link is shown in a box ready to copy.
    ui.credit = CreateFrame("Button", nil, frame)
    ui.credit:SetSize(180, 22)
    ui.credit:SetPoint("BOTTOMRIGHT", -12, 10)
    local icon = ui.credit:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(MEDIA .. "Icon")
    icon:SetSize(20, 20)
    icon:SetPoint("RIGHT")
    ui.credit.text = Label(ui.credit, "GameFontNormalSmall")
    ui.credit.text:SetPoint("RIGHT", icon, "LEFT", -4, 0)
    ui.credit.text:SetTextColor(1, 0.6, 0.1)
    ui.credit:SetScript("OnEnter", function() ui.credit.text:SetTextColor(1, 0.85, 0.3) end)
    ui.credit:SetScript("OnLeave", function() ui.credit.text:SetTextColor(1, 0.6, 0.1) end)

    ui.link = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    ui.link:SetSize(250, 20)
    ui.link:SetPoint("BOTTOMLEFT", 22, 12)
    ui.link:SetAutoFocus(false)
    ui.link:Hide()
    ui.linkHint = Label(frame, "GameFontDisableSmall")
    ui.linkHint:SetPoint("BOTTOMLEFT", ui.link, "TOPLEFT", -4, 2)
    ui.linkHint:Hide()

    local function HideLink()
        ui.link:ClearFocus()
        ui.link:Hide()
        ui.linkHint:Hide()
    end
    ui.link:SetScript("OnEscapePressed", HideLink)
    ui.link:SetScript("OnEditFocusLost", HideLink)
    -- Keep the text fixed: it is only there to be copied.
    ui.link:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            self:SetText(L.WEBSITE)
            self:HighlightText()
        end
    end)
    ui.credit:SetScript("OnClick", function()
        ui.link:SetText(L.WEBSITE)
        ui.link:Show()
        ui.linkHint:Show()
        ui.link:SetFocus()
        ui.link:HighlightText()
    end)

    frame:SetScript("OnShow", function()
        ui.logo:SetTexture(MEDIA .. "Logo")
        UpdateTabTexts()
    end)
    SelectTab(selected)
    frame:SetScript("OnHide", function()
        ui.logo:SetTexture(nil)
    end)
end

-- Toggles the window, or opens it on the given tab ("general" or "whisper").
function ns.OpenConfig(tab)
    if not frame then CreateWindow() end
    if tab then
        SelectTab(tab)
        frame:Show()
    elseif frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end

function ns.RefreshConfig()
    if pages and pages.general:IsVisible() then Load() end
end
