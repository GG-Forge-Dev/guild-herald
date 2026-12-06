-- GuildHerald widgets shared by the tabs of the settings window - by GG Forge

local _, ns = ...
local L = ns.L

local W = {}
ns.Widgets = W

function W.Label(parent, template)
    return parent:CreateFontString(nil, "OVERLAY", template or "GameFontNormal")
end

function W.SetCheckLabel(check, text)
    check.label = check.label or W.Label(check, "GameFontHighlight")
    check.label:SetPoint("LEFT", check, "RIGHT", 2, 1)
    check.label:SetText(text)
end

-- onClick receives true or false.
function W.Check(parent, onClick)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetScript("OnClick", function(self) onClick(self:GetChecked() and true or false) end)
    return check
end

function W.Button(parent, width, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, 24)
    if onClick then button:SetScript("OnClick", onClick) end
    return button
end

-- Whole-number slider with its limits written below; onChange gets the value.
function W.Slider(parent, name, min, max, width, onChange)
    local slider = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    slider:SetWidth(width)
    slider:SetMinMaxValues(min, max)
    slider:SetValueStep(1)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    local low = slider.Low or _G[name .. "Low"]
    local high = slider.High or _G[name .. "High"]
    local text = slider.Text or _G[name .. "Text"]
    if low then low:SetText(tostring(min)) end
    if high then high:SetText(tostring(max)) end
    if text then text:SetText("") end
    slider:SetScript("OnValueChanged", function(_, value) onChange(math.floor(value + 0.5)) end)
    return slider
end

-- Message box with a character counter, a status line and the Save, Preview
-- and Default buttons. save(text) gets the text, or nil to go back to the
-- default message, and returns ok, err.
function W.MessageEditor(parent, scrollName, top, width, height, save)
    local m = {}

    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    box:SetPoint("TOPLEFT", 16, top)
    box:SetSize(width - 32, height)
    box:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    box:SetBackdropColor(0, 0, 0, 0.6)
    box:SetBackdropBorderColor(0.9, 0.5, 0.1, 0.9)

    local scroll = CreateFrame("ScrollFrame", scrollName, box, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 8, -8)
    scroll:SetPoint("BOTTOMRIGHT", -28, 8)

    local edit = CreateFrame("EditBox", nil, scroll)
    m.edit = edit
    edit:SetMultiLine(true)
    edit:SetMaxBytes(1024)
    edit:SetAutoFocus(false)
    edit:SetFontObject(ChatFontNormal)
    edit:SetWidth(width - 72)
    edit:SetScript("OnEscapePressed", edit.ClearFocus)
    scroll:SetScrollChild(edit)
    box:EnableMouse(true)
    box:SetScript("OnMouseDown", function() edit:SetFocus() end)

    local counter = W.Label(parent, "GameFontNormalSmall")
    counter:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", -4, -4)
    local status = W.Label(parent, "GameFontNormalSmall")
    status:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 4, -4)
    status:SetPoint("RIGHT", counter, "LEFT", -8, 0)
    status:SetJustifyH("LEFT")

    function m.UpdateCounter()
        local len = #ns.SanitizeMessage(edit:GetText())
        counter:SetText(L.UI_COUNTER:format(len))
        if len > ns.MAX_MSG then counter:SetTextColor(1, 0.2, 0.2) else counter:SetTextColor(0.7, 0.7, 0.7) end
    end
    edit:SetScript("OnTextChanged", m.UpdateCounter)

    -- Shown for 3 seconds; a newer status replaces it.
    local token = 0
    local function ShowStatus(text, r, g, b)
        status:SetText(text)
        status:SetTextColor(r or 0.4, g or 1, b or 0.4)
        token = token + 1
        local mine = token
        C_Timer.After(3, function()
            if token == mine then status:SetText("") end
        end)
    end

    local function Save(text)
        local ok, err = save(text)
        if ok then
            edit:ClearFocus()
            ShowStatus(L.UI_SAVED)
        elseif err then
            ShowStatus(err, 1, 0.3, 0.3)
        end
    end

    m.save = W.Button(parent, 120, function() Save(edit:GetText()) end)
    m.save:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -24)
    m.preview = W.Button(parent, 120, function()
        ns.Print(L.PREVIEW)
        DEFAULT_CHAT_FRAME:AddMessage(ns.SanitizeMessage(edit:GetText()))
    end)
    m.preview:SetPoint("LEFT", m.save, "RIGHT", 8, 0)
    m.default = W.Button(parent, 120, function() Save(nil) end)
    m.default:SetPoint("LEFT", m.preview, "RIGHT", 8, 0)

    function m.ApplyTexts()
        m.save:SetText(L.UI_SAVE)
        m.preview:SetText(L.UI_PREVIEW)
        m.default:SetText(L.UI_DEFAULT)
        m.UpdateCounter()
    end

    return m
end
