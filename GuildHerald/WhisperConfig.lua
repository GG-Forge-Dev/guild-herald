-- GuildHerald whisper recruiting settings window - by GG Forge

local _, ns = ...
local L = ns.L

local MEDIA = "Interface\\AddOns\\GuildHerald\\Media\\"
local WIDTH, HEIGHT = 440, 470

local frame -- created the first time the window opens
local ui = {}

local function Label(parent, template)
    return parent:CreateFontString(nil, "OVERLAY", template or "GameFontNormal")
end

local function SetCheckLabel(check, text)
    check.label = check.label or Label(check, "GameFontHighlight")
    check.label:SetPoint("LEFT", check, "RIGHT", 2, 1)
    check.label:SetText(text)
end

local function UpdateCounter()
    local len = #ns.SanitizeMessage(ui.edit:GetText())
    ui.counter:SetText(L.UI_COUNTER:format(len))
    if len > ns.MAX_MSG then ui.counter:SetTextColor(1, 0.2, 0.2) else ui.counter:SetTextColor(0.7, 0.7, 0.7) end
end

local function ShowStatus(text, r, g, b)
    ui.status:SetText(text)
    ui.status:SetTextColor(r or 0.4, g or 1, b or 0.4)
    ui.status.token = (ui.status.token or 0) + 1
    local token = ui.status.token
    C_Timer.After(3, function()
        if ui.status.token == token then ui.status:SetText("") end
    end)
end

local function UpdateStats()
    local today, listed = ns.WhisperStats()
    ui.stats:SetText(L.W_STATS:format(today, ns.DAILY_CAP, listed))
end

local function ApplyTexts()
    ui.title:SetText(L.W_TITLE)
    SetCheckLabel(ui.enabled, L.W_ENABLED)
    ui.note:SetText(L.W_NOTE)
    ui.messageLabel:SetText(L.W_MESSAGE)
    ui.save:SetText(L.UI_SAVE)
    ui.preview:SetText(L.UI_PREVIEW)
    ui.default:SetText(L.UI_DEFAULT)
    ui.levelLabel:SetText(L.W_MINLEVEL:format(math.floor(ui.level:GetValue() + 0.5)))
    ui.classesLabel:SetText(L.W_CLASSES)
    for class, check in pairs(ui.classes) do
        SetCheckLabel(check, (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class]) or class)
        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if color then check.label:SetTextColor(color.r, color.g, color.b) end
    end
    ui.clear:SetText(L.W_CLEAR)
    ui.resetPos:SetText(L.UI_RESET_POS)
    UpdateCounter()
    UpdateStats()
end

local function Load()
    local w, key = ns.WhisperSettings()
    local widgets = { ui.enabled, ui.edit, ui.save, ui.preview, ui.default, ui.level, ui.clear }
    for _, check in pairs(ui.classes) do widgets[#widgets + 1] = check end
    for _, widget in ipairs(widgets) do
        local method = w and widget.Enable or widget.Disable
        if method then method(widget) end
    end
    if w then
        ui.enabled:SetChecked(w.enabled)
        ui.edit:SetText(ns.WhisperMessage(w, key))
        ui.level:SetValue(w.minLevel)
        for class, check in pairs(ui.classes) do check:SetChecked(w.classes[class] == true) end
    else
        ui.edit:SetText(L.UI_NO_GUILD)
    end
    ApplyTexts()
end

local function CreateWindow()
    frame = CreateFrame("Frame", "GuildHeraldWhisperConfig", UIParent, "BasicFrameTemplateWithInset")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", 60, -30)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:Hide()
    tinsert(UISpecialFrames, "GuildHeraldWhisperConfig")

    local logo = frame:CreateTexture(nil, "ARTWORK")
    logo:SetSize(240, 240)
    logo:SetPoint("CENTER", 0, -10)
    logo:SetAlpha(0.12)
    ui.logo = logo

    ui.title = Label(frame, "GameFontHighlight")
    ui.title:SetPoint("TOP", 0, -6)

    ui.enabled = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
    ui.enabled:SetPoint("TOPLEFT", 14, -30)
    ui.enabled:SetScript("OnClick", function(self)
        local w = ns.WhisperSettings()
        if not w then return end
        w.enabled = self:GetChecked() and true or false
        ns.ApplyWhisper()
        UpdateStats()
    end)

    ui.note = Label(frame, "GameFontDisableSmall")
    ui.note:SetPoint("TOPLEFT", 18, -62)
    ui.note:SetWidth(WIDTH - 36)
    ui.note:SetJustifyH("LEFT")

    ui.messageLabel = Label(frame, "GameFontNormal")
    ui.messageLabel:SetPoint("TOPLEFT", 18, -96)

    local box = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    box:SetPoint("TOPLEFT", 16, -114)
    box:SetSize(WIDTH - 32, 78)
    box:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    box:SetBackdropColor(0, 0, 0, 0.6)
    box:SetBackdropBorderColor(0.9, 0.5, 0.1, 0.9)

    local scroll = CreateFrame("ScrollFrame", "GuildHeraldWhisperScroll", box, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 8, -8)
    scroll:SetPoint("BOTTOMRIGHT", -28, 8)
    ui.edit = CreateFrame("EditBox", nil, scroll)
    ui.edit:SetMultiLine(true)
    ui.edit:SetAutoFocus(false)
    ui.edit:SetFontObject(ChatFontNormal)
    ui.edit:SetWidth(WIDTH - 72)
    ui.edit:SetScript("OnEscapePressed", ui.edit.ClearFocus)
    ui.edit:SetScript("OnTextChanged", UpdateCounter)
    scroll:SetScrollChild(ui.edit)
    box:EnableMouse(true)
    box:SetScript("OnMouseDown", function() ui.edit:SetFocus() end)

    ui.counter = Label(frame, "GameFontNormalSmall")
    ui.counter:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", -4, -4)
    ui.status = Label(frame, "GameFontNormalSmall")
    ui.status:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 4, -4)
    ui.status:SetPoint("RIGHT", ui.counter, "LEFT", -8, 0)
    ui.status:SetJustifyH("LEFT")

    local function MakeButton(width)
        local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        b:SetSize(width, 24)
        return b
    end

    local function SaveMessage(text)
        local w = ns.WhisperSettings()
        if not w then return end
        if text then
            local clean, err = ns.CheckMessage(text)
            if not clean then ShowStatus(err, 1, 0.3, 0.3) return end
            text = clean
        end
        w.message = text
        ui.edit:ClearFocus()
        Load()
        ShowStatus(L.UI_SAVED)
    end

    ui.save = MakeButton(120)
    ui.save:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -22)
    ui.save:SetScript("OnClick", function() SaveMessage(ui.edit:GetText()) end)

    ui.preview = MakeButton(120)
    ui.preview:SetPoint("LEFT", ui.save, "RIGHT", 8, 0)
    ui.preview:SetScript("OnClick", function()
        ns.Print(L.PREVIEW)
        DEFAULT_CHAT_FRAME:AddMessage(ns.SanitizeMessage(ui.edit:GetText()))
    end)

    ui.default = MakeButton(120)
    ui.default:SetPoint("LEFT", ui.preview, "RIGHT", 8, 0)
    ui.default:SetScript("OnClick", function() SaveMessage(nil) end)

    ui.levelLabel = Label(frame, "GameFontNormal")
    ui.levelLabel:SetPoint("TOPLEFT", ui.save, "BOTTOMLEFT", 2, -16)
    ui.level = CreateFrame("Slider", "GuildHeraldWhisperLevel", frame, "OptionsSliderTemplate")
    ui.level:SetPoint("TOPLEFT", ui.levelLabel, "BOTTOMLEFT", 0, -10)
    ui.level:SetWidth(200)
    ui.level:SetMinMaxValues(1, 60)
    ui.level:SetValueStep(1)
    if ui.level.SetObeyStepOnDrag then ui.level:SetObeyStepOnDrag(true) end
    local low = ui.level.Low or _G["GuildHeraldWhisperLevelLow"]
    local high = ui.level.High or _G["GuildHeraldWhisperLevelHigh"]
    local text = ui.level.Text or _G["GuildHeraldWhisperLevelText"]
    if low then low:SetText("1") end
    if high then high:SetText("60") end
    if text then text:SetText("") end
    ui.level:SetScript("OnValueChanged", function(_, value)
        value = math.floor(value + 0.5)
        ui.levelLabel:SetText(L.W_MINLEVEL:format(value))
        local w = ns.WhisperSettings()
        if w then w.minLevel = value end
    end)

    ui.resetPos = MakeButton(140)
    ui.resetPos:SetPoint("LEFT", ui.level, "RIGHT", 40, 0)
    ui.resetPos:SetScript("OnClick", function() ns.ResetWhisperButton() end)

    -- Classes, three per row.
    ui.classesLabel = Label(frame, "GameFontNormal")
    ui.classesLabel:SetPoint("TOPLEFT", ui.level, "BOTTOMLEFT", 0, -24)
    ui.classes = {}
    for i, class in ipairs(ns.WHISPER_CLASSES) do
        local check = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        check:SetPoint("TOPLEFT", ui.classesLabel, "BOTTOMLEFT", -4 + col * 135, -4 - row * 26)
        check:SetScript("OnClick", function(self)
            local w = ns.WhisperSettings()
            if w then w.classes[class] = self:GetChecked() and true or false end
        end)
        ui.classes[class] = check
    end

    ui.stats = Label(frame, "GameFontHighlight")
    ui.stats:SetPoint("BOTTOMLEFT", 18, 18)

    ui.clear = MakeButton(120)
    ui.clear:SetPoint("BOTTOMRIGHT", -16, 14)
    ui.clear:SetScript("OnClick", function()
        ns.ClearWhisperList()
        UpdateStats()
    end)

    frame:SetScript("OnShow", function()
        ui.logo:SetTexture(MEDIA .. "Logo")
        Load()
    end)
    frame:SetScript("OnHide", function() ui.logo:SetTexture(nil) end)
end

function ns.OpenWhisperConfig()
    if not frame then CreateWindow() end
    if frame:IsShown() then frame:Hide() else frame:Show() end
end

function ns.RefreshWhisperConfig()
    if frame and frame:IsShown() then UpdateStats() end
end
