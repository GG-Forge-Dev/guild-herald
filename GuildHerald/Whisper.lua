-- GuildHerald whisper recruiting - by GG Forge
-- Off by default. Collects nearby players without a guild (nameplates, target,
-- mouseover) and whispers ONE of them per click, with anti-spam limits:
-- 20 seconds between whispers, 99 per day, and never the same player twice
-- in 30 days. It never whispers on its own.

local _, ns = ...
local L = ns.L

local MIN_INTERVAL = 20         -- seconds between whispers
local DAILY_CAP = 99
local REMEMBER = 30 * 86400     -- never whisper the same player again for 30 days
local CANDIDATE_TTL = 30 * 60   -- forget players seen more than 30 minutes ago
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

local candidates = {} -- ordered list of { name, level, class, seen }
local listed = {}     -- name -> true while the name is in the list
local skipped = {}    -- names skipped with right click this session
local lastWhisper = -MIN_INTERVAL
local button
local events = CreateFrame("Frame")
local UpdateButton

ns.WHISPER_CLASSES = CLASSES
ns.DAILY_CAP = DAILY_CAP

-- Whisper settings of the current guild.
local function Settings()
    local g, key = ns.GuildData()
    if not g then return nil end
    g.whisper = g.whisper or {}
    local w = g.whisper
    if w.enabled == nil then w.enabled = false end
    w.minLevel = w.minLevel or 60
    if not w.classes then
        w.classes = {}
        for _, class in ipairs(CLASSES) do w.classes[class] = true end
    end
    w.sent = w.sent or {}
    return w, key
end

local function Today()
    return date("%Y-%m-%d", GetServerTime())
end

local function SentToday(w)
    if w.day ~= Today() then
        w.day = Today()
        w.count = 0
    end
    return w.count or 0
end

local function Message(w, key)
    if w.message and w.message ~= "" then return w.message end
    return L.WHISPER_DEFAULT:format(key)
end

local function Passes(w, level, class)
    return level ~= nil and level >= w.minLevel and w.classes[class] == true
end

local function Recently(w, name)
    local t = w.sent[name]
    return t ~= nil and GetServerTime() - t < REMEMBER
end

local function InPvP()
    local inInstance, kind = IsInInstance()
    return inInstance and (kind == "pvp" or kind == "arena")
end

-- Drops old whispers from memory and candidates that no longer qualify.
local function Prune(w)
    local now = GetServerTime()
    for name, t in pairs(w.sent) do
        if now - t >= REMEMBER then w.sent[name] = nil end
    end
    for i = #candidates, 1, -1 do
        local c = candidates[i]
        if now - c.seen > CANDIDATE_TTL or not Passes(w, c.level, c.class) or Recently(w, c.name) then
            listed[c.name] = nil
            table.remove(candidates, i)
        end
    end
end

local function Consider(unit)
    local w = Settings()
    if not w or not w.enabled or InPvP() then return end
    if not UnitExists(unit) or not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then return end
    if UnitFactionGroup(unit) ~= UnitFactionGroup("player") then return end
    if GetGuildInfo(unit) then return end
    local name = GetUnitName(unit, true)
    if not name or name == UNKNOWNOBJECT or listed[name] or skipped[name] or Recently(w, name) then return end
    local level = UnitLevel(unit)
    local _, class = UnitClass(unit)
    if not Passes(w, level, class) then return end
    listed[name] = true
    candidates[#candidates + 1] = { name = name, level = level, class = class, seen = GetServerTime() }
    UpdateButton()
end

-- A unit's guild arrives a moment after it appears: check after a second,
-- and only if the token still points to the same player.
local function ConsiderLater(unit)
    local guid = UnitGUID(unit)
    if not guid then return end
    C_Timer.After(1, function()
        if UnitGUID(unit) == guid then Consider(unit) end
    end)
end

local function ColoredName(c)
    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
    local short = Ambiguate(c.name, "none")
    if color and color.colorStr then return ("|c%s%s|r"):format(color.colorStr, short) end
    return short
end

function GuildHerald_WhisperNext()
    local w, key = Settings()
    if not w or not w.enabled then return end
    Prune(w)
    local c = candidates[1]
    if not c then UpdateButton() return end
    local wait = MIN_INTERVAL - (GetTime() - lastWhisper)
    if wait > 0 then
        ns.Print(L.WHISPER_WAIT:format(math.ceil(wait)))
        return
    end
    if SentToday(w) >= DAILY_CAP then
        ns.Print(L.WHISPER_CAP:format(DAILY_CAP))
        UpdateButton()
        return
    end

    local send = C_ChatInfo.SendChatMessage or SendChatMessage
    send(Message(w, key), "WHISPER", nil, c.name)

    table.remove(candidates, 1)
    listed[c.name] = nil
    w.sent[c.name] = GetServerTime()
    w.count = SentToday(w) + 1
    lastWhisper = GetTime()
    ns.Print(L.WHISPER_SENT:format(ColoredName(c), w.count, DAILY_CAP))
    UpdateButton()
    if ns.RefreshWhisperConfig then ns.RefreshWhisperConfig() end
end

local function SkipNext()
    local c = table.remove(candidates, 1)
    if c then
        listed[c.name] = nil
        skipped[c.name] = true
    end
    UpdateButton()
end

function ns.ClearWhisperList()
    wipe(candidates)
    wipe(listed)
    UpdateButton()
end

function ns.WhisperStats()
    local w = Settings()
    if not w then return 0, 0 end
    Prune(w)
    return SentToday(w), #candidates
end

-- Button ---------------------------------------------------------------------

local function SavePosition(self)
    local point, _, relPoint, x, y = self:GetPoint()
    ns.DB().whisperPoint = { point, relPoint, x, y }
end

local function ApplyPosition()
    button:ClearAllPoints()
    local p = ns.DB().whisperPoint
    if p then
        button:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        button:SetPoint("CENTER", UIParent, "CENTER", 0, 115)
    end
end

function ns.ResetWhisperButton()
    ns.DB().whisperPoint = nil
    if button then ApplyPosition() end
end

local enableToken = 0

function UpdateButton()
    if not button then return end
    local w = Settings()
    if not w or not w.enabled or #candidates == 0 or InCombatLockdown() or InPvP() then
        button:Hide()
        return
    end
    if SentToday(w) >= DAILY_CAP then
        button:SetText(L.WHISPER_CAP_BUTTON)
        button:Disable()
    else
        button:SetText(L.WHISPER_BUTTON:format(ColoredName(candidates[1]), #candidates))
        local wait = MIN_INTERVAL - (GetTime() - lastWhisper)
        if wait > 0 then
            -- One timer re-enables the button; no per-frame updates.
            button:Disable()
            enableToken = enableToken + 1
            local token = enableToken
            C_Timer.After(wait, function()
                if token == enableToken then UpdateButton() end
            end)
        else
            button:Enable()
        end
    end
    button:SetWidth(math.max(170, button:GetFontString():GetStringWidth() + 30))
    button:Show()
end

local function CreateButton()
    button = CreateFrame("Button", "GuildHeraldWhisperButton", UIParent, "UIPanelButtonTemplate")
    button:SetSize(190, 26)
    button:SetFrameStrata("MEDIUM")
    button:SetClampedToScreen(true)
    button:SetMovable(true)
    button:RegisterForDrag("LeftButton")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetMotionScriptsWhileDisabled(true)
    button:Hide()

    button:SetScript("OnDragStart", function(self)
        if not ns.DB().locked and IsShiftKeyDown() then
            self.dragging = true
            self:StartMoving()
        end
    end)
    button:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition(self)
        C_Timer.After(0, function() self.dragging = false end)
    end)
    button:SetScript("OnClick", function(self, mouse)
        if self.dragging then return end
        if IsControlKeyDown() then
            ns.OpenConfig("whisper")
        elseif mouse == "RightButton" then
            SkipNext()
        else
            GuildHerald_WhisperNext()
        end
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("GuildHerald")
        GameTooltip:AddLine(L.WHISPER_TOOLTIP, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    ApplyPosition()
end

-- Events ---------------------------------------------------------------------

local SCAN_EVENTS = { "NAME_PLATE_UNIT_ADDED", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT" }

-- Scanning events are only registered while the feature is on, so it costs
-- nothing for players who never turn it on.
function ns.ApplyWhisper()
    local w = Settings()
    local on = w and w.enabled
    for _, e in ipairs(SCAN_EVENTS) do
        if on then events:RegisterEvent(e) else events:UnregisterEvent(e) end
    end
    if not on then ns.ClearWhisperList() end
    UpdateButton()
end

events:SetScript("OnEvent", function(_, event, unit)
    if event == "NAME_PLATE_UNIT_ADDED" then
        ConsiderLater(unit)
    elseif event == "PLAYER_TARGET_CHANGED" then
        ConsiderLater("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        ConsiderLater("mouseover")
    elseif event == "PLAYER_LOGIN" then
        CreateButton()
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_GUILD_UPDATE" then
        ns.ApplyWhisper()
    else
        UpdateButton()
    end
end)

for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_GUILD_UPDATE",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do
    events:RegisterEvent(e)
end

ns.WhisperSettings = Settings
ns.WhisperMessage = Message
