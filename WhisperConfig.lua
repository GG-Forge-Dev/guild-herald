-- GuildHerald whisper recruiting tab of the settings window - by GG Forge

local _, ns = ...
local L = ns.L
local W = ns.Widgets

local WIDTH = 480

local page -- the tab page, built the first time the window opens
local ui = {}

local function UpdateStats()
    local today, listed = ns.WhisperStats()
    ui.stats:SetText(L.W_STATS:format(today, ns.WHISPER_CAP, listed))
end

local function ApplyTexts()
    W.SetCheckLabel(ui.enabled, L.W_ENABLED)
    ui.note:SetText(L.W_NOTE)
    ui.messageLabel:SetText(L.W_MESSAGE)
    ui.message.ApplyTexts()
    ui.levelLabel:SetText(L.W_MINLEVEL:format(math.floor(ui.level:GetValue() + 0.5)))
    ui.classesLabel:SetText(L.W_CLASSES)
    for class, check in pairs(ui.classes) do
        W.SetCheckLabel(check, (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class]) or class)
        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if color then check.label:SetTextColor(color.r, color.g, color.b) end
    end
    ui.clear:SetText(L.W_CLEAR)
    ui.resetPos:SetText(L.UI_RESET_POS)
    UpdateStats()
end

local function Load()
    local w, key = ns.WhisperSettings()
    local m = ui.message
    local widgets = { ui.enabled, m.edit, m.save, m.preview, m.default, ui.level, ui.clear }
    for _, check in pairs(ui.classes) do widgets[#widgets + 1] = check end
    for _, widget in ipairs(widgets) do
        local method = w and widget.Enable or widget.Disable
        if method then method(widget) end
    end
    if w then
        ui.enabled:SetChecked(w.enabled)
        m.edit:SetText(ns.WhisperMessage(w, key))
        ui.level:SetValue(w.minLevel)
        for class, check in pairs(ui.classes) do check:SetChecked(w.classes[class] == true) end
    else
        m.edit:SetText(L.UI_NO_GUILD)
    end
    ApplyTexts()
end

-- Builds the whisper tab inside the settings window (see Config.lua).
function ns.BuildWhisperPage(parent)
    page = parent

    ui.enabled = W.Check(page, function(on)
        local w = ns.WhisperSettings()
        if not w then return end
        w.enabled = on
        ns.ApplyWhisper()
        UpdateStats()
    end)
    ui.enabled:SetPoint("TOPLEFT", 14, -30)

    ui.note = W.Label(page, "GameFontDisableSmall")
    ui.note:SetPoint("TOPLEFT", 18, -62)
    ui.note:SetWidth(WIDTH - 36)
    ui.note:SetJustifyH("LEFT")

    ui.messageLabel = W.Label(page)
    ui.messageLabel:SetPoint("TOPLEFT", 18, -96)

    -- The whisper message; nil goes back to the default one.
    ui.message = W.MessageEditor(page, "GuildHeraldWhisperScroll", -114, WIDTH, 78, function(text)
        local w = ns.WhisperSettings()
        if not w then return end
        if text then
            local clean, err = ns.CheckMessage(text)
            if not clean then return false, err end
            text = clean
        end
        w.message = text
        Load()
        return true
    end)

    ui.levelLabel = W.Label(page)
    ui.levelLabel:SetPoint("TOPLEFT", ui.message.save, "BOTTOMLEFT", 2, -16)
    ui.level = W.Slider(page, "GuildHeraldWhisperLevel", 1, 60, 200, function(value)
        ui.levelLabel:SetText(L.W_MINLEVEL:format(value))
        local w = ns.WhisperSettings()
        if w then w.minLevel = value end
    end)
    ui.level:SetPoint("TOPLEFT", ui.levelLabel, "BOTTOMLEFT", 0, -10)

    ui.resetPos = W.Button(page, 140, function() ns.ResetWhisperButton() end)
    ui.resetPos:SetPoint("LEFT", ui.level, "RIGHT", 40, 0)

    -- Classes, three per row.
    ui.classesLabel = W.Label(page)
    ui.classesLabel:SetPoint("TOPLEFT", ui.level, "BOTTOMLEFT", 0, -24)
    ui.classes = {}
    for i, class in ipairs(ns.WHISPER_CLASSES) do
        local check = W.Check(page, function(on)
            local w = ns.WhisperSettings()
            if w then w.classes[class] = on end
        end)
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        check:SetPoint("TOPLEFT", ui.classesLabel, "BOTTOMLEFT", -4 + col * 135, -4 - row * 26)
        ui.classes[class] = check
    end

    ui.stats = W.Label(page, "GameFontHighlight")
    ui.stats:SetPoint("TOPLEFT", ui.classesLabel, "BOTTOMLEFT", 0, -96)

    ui.clear = W.Button(page, 120, function()
        ns.ClearWhisperList()
        UpdateStats()
    end)
    ui.clear:SetPoint("LEFT", ui.stats, "LEFT", WIDTH - 158, 0)

    page:SetScript("OnShow", Load)
end

function ns.RefreshWhisperConfig()
    if page and page:IsVisible() then UpdateStats() end
end
