-- GuildHerald whisper recruiting - by GG Forge
-- Off by default. Collects players without a guild (nameplates, target,
-- mouseover, and the results of the /who searches the player types) and
-- whispers ONE of them per click, with anti-spam limits:
-- 20 seconds between whispers, 99 every 12 hours, and never the same player twice
-- in 30 days. It never whispers on its own.
-- The 30-day list is shared with the guild through hidden addon messages, so
-- two members never whisper the same player.

local _, ns = ...
local L = ns.L

local MIN_INTERVAL = 20         -- seconds between whispers
local CAP = 99                  -- whispers allowed in any 12-hour window
local WINDOW = 12 * 3600        -- each whisper stops counting 12 hours after it was sent
local REMEMBER = 30 * 86400     -- never whisper the same player again for 30 days
local CANDIDATE_TTL = 30 * 60   -- forget players seen more than 30 minutes ago
local HOUR = 3600               -- shared times travel in hours to keep messages short
local MAX_SHARED = 5000         -- most names kept from guildmates (memory and SavedVariables)
local ANSWER_EVERY = 300        -- answer the same member's request at most every 5 minutes
local MAX_CANDIDATES = 200      -- the list stops growing here (busy cities)
local CONFIRM_DELAY = 3         -- seconds to wait for "player not found" before sharing a whisper
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

local candidates = {} -- ordered list of { name, level, class, seen }
local listed = {}     -- name -> true while the name is in the list
local skipped = {}    -- names skipped with right click this session
local lastWhisper = -MIN_INTERVAL
local button
local events = CreateFrame("Frame")
local UpdateButton

ns.WHISPER_CLASSES = CLASSES
ns.WHISPER_CAP = CAP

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
    -- Times of my own whispers in the last 12 hours (oldest first). Until 1.0.6
    -- the count reset each day; that count is dropped.
    w.times = w.times or {}
    w.day, w.count = nil, nil
    return w, key
end

-- Whispers sent in the last 12 hours; older ones are forgotten.
local function SentRecent(w)
    local times, now = w.times, GetServerTime()
    while times[1] and now - times[1] >= WINDOW do table.remove(times, 1) end
    return #times
end

-- Seconds until the oldest whisper of the window stops counting.
local function SecondsToFree(w)
    local oldest = w.times[1]
    if not oldest then return 0 end
    return math.max(0, oldest + WINDOW - GetServerTime())
end

-- "3 h 05 min" / "12 min".
local function Duration(seconds)
    local minutes = math.max(1, math.ceil(seconds / 60))
    if minutes < 60 then return ("%d min"):format(minutes) end
    return ("%d h %02d min"):format(math.floor(minutes / 60), minutes % 60)
end

local function CapMessage(w)
    return L.WHISPER_CAP:format(CAP, Duration(SecondsToFree(w)))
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

local Secret = ns.Secret -- players whose data comes as secret values are skipped

-- Forgets whispers older than 30 days. It walks the whole list, so it only
-- runs at login, at logout and before answering a guildmate.
local function PruneSent(w)
    local now, count = GetServerTime(), 0
    for name, t in pairs(w.sent) do
        if now - t >= REMEMBER then w.sent[name] = nil else count = count + 1 end
    end
    w.sentCount = count
end

-- Guildmates and people in my group are never whispered, whatever the game
-- said about their guild when they were seen.
local function Excluded(name)
    if ns.IsGuildmate(name) then return true end
    local ok, party = pcall(UnitInParty, name)
    local okR, raid = pcall(UnitInRaid, name)
    party = ok and not Secret(party) and party
    raid = okR and not Secret(raid) and raid
    return party and true or raid ~= nil and raid ~= false
end

-- Drops candidates that no longer qualify.
local function Prune(w)
    local now = GetServerTime()
    for i = #candidates, 1, -1 do
        local c = candidates[i]
        if now - c.seen > CANDIDATE_TTL or not Passes(w, c.level, c.class) or Recently(w, c.name)
            or Excluded(c.name) then
            listed[c.name] = nil
            table.remove(candidates, i)
        end
    end
end

-- Adds a player without a guild to the list if it passes the filters.
local function Add(w, name, level, class)
    if not name or name == "" or name == UNKNOWNOBJECT or listed[name] or skipped[name] or Recently(w, name) then return false end
    if #candidates >= MAX_CANDIDATES or not Passes(w, level, class) or Excluded(name) then return false end
    listed[name] = true
    candidates[#candidates + 1] = { name = name, level = level, class = class, seen = GetServerTime() }
    return true
end

local function Consider(unit)
    local w = Settings()
    if not w or not w.enabled or InPvP() or InCombatLockdown() then return end
    local exists, isPlayer, isMe = UnitExists(unit), UnitIsPlayer(unit), UnitIsUnit(unit, "player")
    if Secret(exists, isPlayer, isMe) or not exists or not isPlayer or isMe then return end
    local faction, myFaction, guild = UnitFactionGroup(unit), UnitFactionGroup("player"), GetGuildInfo(unit)
    if Secret(faction, myFaction, guild) or faction ~= myFaction or guild then return end
    local _, class = UnitClass(unit)
    local name, level = GetUnitName(unit, true), UnitLevel(unit)
    if Secret(class, name, level) then return end
    if Add(w, name, level, class) then UpdateButton() end
end

-- Results of a /who the player typed. The addon never searches by itself:
-- it only reads what the game already returned. /who only lists your faction.
local function ReadWho()
    local w = Settings()
    if not w or not w.enabled then return end
    local realm = "-" .. (GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName():gsub("%s", ""))
    local me = UnitName("player")
    local total = C_FriendList and C_FriendList.GetNumWhoResults and C_FriendList.GetNumWhoResults() or GetNumWhoResults()
    local added = 0
    for i = 1, total or 0 do
        local name, guild, level, class
        if C_FriendList and C_FriendList.GetWhoInfo then
            local info = C_FriendList.GetWhoInfo(i)
            if info then name, guild, level, class = info.fullName, info.fullGuildName, info.level, info.filename end
        else
            local _
            name, guild, level, _, _, _, class = GetWhoInfo(i)
        end
        if name then
            -- Same realm: keep the short name, as GetUnitName does.
            if name:sub(-#realm) == realm then name = name:sub(1, -#realm - 1) end
            if name ~= me and (guild == nil or guild == "") and Add(w, name, level, class) then
                added = added + 1
            end
        end
    end
    if added > 0 then
        ns.Print(L.WHO_ADDED:format(added))
        UpdateButton()
    end
end

-- A unit's guild arrives a moment after it appears: check after a second,
-- and only if the token still points to the same player.
local function ConsiderLater(unit)
    -- Cheap checks first: most units are NPCs, guildmates or already listed,
    -- and those must not create a timer each time.
    if InCombatLockdown() then return end
    local isPlayer, isMe = UnitIsPlayer(unit), UnitIsUnit(unit, "player")
    if Secret(isPlayer, isMe) or not isPlayer or isMe then return end
    local faction, myFaction = UnitFactionGroup(unit), UnitFactionGroup("player")
    if Secret(faction, myFaction) or faction ~= myFaction then return end
    local name, guid = GetUnitName(unit, true), UnitGUID(unit)
    if Secret(name, guid) or not name or not guid or listed[name] or skipped[name] then return end
    C_Timer.After(1, function()
        local now = UnitGUID(unit)
        if not Secret(now) and now == guid then Consider(unit) end
    end)
end

-- Guild sync -----------------------------------------------------------------
-- "W|name:hour,..."  players a member just whispered
-- "WQ|hour"          a member logs in and asks for what it missed since then
-- "WS|name:hour,..." the answer, from one member with the feature on

local function Hour(t)
    return math.floor((t or GetServerTime()) / HOUR)
end

-- One message per second, the client's limit for addon messages.
local queue, sending = {}, false
local function Flush()
    local text = table.remove(queue, 1)
    if not text then
        sending = false
        return
    end
    ns.SendAddon(text)
    C_Timer.After(1, Flush)
end

local function Queue(text)
    queue[#queue + 1] = text
    if not sending then
        sending = true
        Flush()
    end
end

-- Packs "name:hour" entries in messages of at most 250 bytes.
local function SendList(kind, entries)
    local text = kind .. "|"
    for _, entry in ipairs(entries) do
        if #text + #entry + 1 > 250 then
            Queue(text)
            text = kind .. "|"
        end
        text = text .. (text:sub(-1) == "|" and "" or ",") .. entry
    end
    Queue(text) -- sent even when empty, so the others know it was answered
end

local lastAnswerHeard = 0

local answered = {} -- member -> last time we answered them

local function Answer(since, from)
    local w = Settings()
    if not w or not w.enabled then return end
    local asked = GetTime()
    if answered[from] and asked - answered[from] < ANSWER_EVERY then return end
    answered[from] = asked
    -- Random wait: the first member to answer stops the others.
    C_Timer.After(1 + math.random() * 3, function()
        if lastAnswerHeard >= asked then return end
        lastAnswerHeard = GetTime()
        PruneSent(w)
        local entries = {}
        for name, t in pairs(w.sent) do
            local h = Hour(t)
            if h >= since then entries[#entries + 1] = name .. ":" .. h end
        end
        SendList("WS", entries)
    end)
end

local function Receive(data)
    local w = Settings()
    if not w or not w.enabled then return end
    local now = Hour()
    for name, h in (data or ""):gmatch("([^,:]+):(%d+)") do
        h = tonumber(h)
        -- Character names (with realm) are short. Forever allows a space
        -- ("Baby North"), so only control characters are refused.
        if #name <= 40 and not name:find("%c") and h <= now + 1 and now - h < REMEMBER / HOUR then
            local t, old = h * HOUR, w.sent[name]
            if old then
                if old < t then w.sent[name] = t end
            elseif (w.sentCount or 0) < MAX_SHARED then
                w.sent[name] = t
                w.sentCount = (w.sentCount or 0) + 1
            end
        end
    end
    Prune(w) -- also drops from the list anyone a guildmate already whispered
    UpdateButton()
end

function ns.OnWhisperSync(kind, data, from)
    if kind == "WQ" then
        Answer(tonumber(data) or 0, from)
    else
        if kind == "WS" then lastAnswerHeard = GetTime() end
        Receive(data)
    end
end

-- Asked once per session, a few seconds after the feature is on.
local requested = false
local function RequestList()
    if requested then return end
    requested = true
    C_Timer.After(6, function()
        local w = Settings()
        if w and w.enabled then
            -- One hour of margin: times travel rounded down to the hour.
            ns.SendAddon(("WQ|%d"):format(math.max(0, (w.seenH or 0) - 1)))
        end
    end)
end

local function ColoredName(c)
    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
    local short = Ambiguate(c.name, "none")
    if color and color.colorStr then return ("|c%s%s|r"):format(color.colorStr, short) end
    return short
end

-- The last whisper, until the server has had time to say the player is gone.
local pending

local function ConfirmWhisper()
    if not pending then return end
    local w = pending.w
    Queue(("W|%s:%d"):format(pending.name, Hour()))
    pending = nil
    events:UnregisterEvent("CHAT_MSG_SYSTEM")
    if SentRecent(w) >= CAP then
        -- Cap reached: hide the button and stop scanning until a whisper is
        -- 12 hours old.
        ns.Print(CapMessage(w))
        ns.ApplyWhisper()
    end
end

-- "No player named X": the whisper did not arrive, so it does not count.
local function WhisperFailed(message)
    if not pending or not ERR_CHAT_PLAYER_NOT_FOUND_S or ns.Secret(message)
        or message ~= ERR_CHAT_PLAYER_NOT_FOUND_S:format(pending.name) then return end
    local w, name, at = pending.w, pending.name, pending.at
    pending = nil
    events:UnregisterEvent("CHAT_MSG_SYSTEM")
    if w.sent[name] then
        w.sent[name] = nil
        w.sentCount = math.max(0, (w.sentCount or 1) - 1)
    end
    for i = #w.times, 1, -1 do
        if w.times[i] == at then table.remove(w.times, i) break end
    end
    lastWhisper = -MIN_INTERVAL -- the next one can go right away
    ns.Print(L.WHISPER_FAILED:format(Ambiguate(name, "none")))
    UpdateButton()
    if ns.RefreshWhisperConfig then ns.RefreshWhisperConfig() end
end

function GuildHerald_WhisperNext()
    local w, key = Settings()
    if not w or not w.enabled then return end
    ConfirmWhisper() -- a previous whisper still waiting counts as delivered
    Prune(w)
    local c = candidates[1]
    if not c then UpdateButton() return end
    local wait = MIN_INTERVAL - (GetTime() - lastWhisper)
    if wait > 0 then
        ns.Print(L.WHISPER_WAIT:format(math.ceil(wait)))
        return
    end
    if SentRecent(w) >= CAP then
        ns.Print(CapMessage(w))
        UpdateButton()
        return
    end

    local send = C_ChatInfo.SendChatMessage or SendChatMessage
    send(Message(w, key), "WHISPER", nil, c.name)

    table.remove(candidates, 1)
    listed[c.name] = nil
    if not w.sent[c.name] then w.sentCount = (w.sentCount or 0) + 1 end
    local now = GetServerTime()
    w.sent[c.name] = now
    w.times[#w.times + 1] = now
    lastWhisper = GetTime()
    pending = { name = c.name, w = w, at = now }
    events:RegisterEvent("CHAT_MSG_SYSTEM")
    local sent = pending
    C_Timer.After(CONFIRM_DELAY, function()
        if pending == sent then ConfirmWhisper() end
    end)
    ns.Print(L.WHISPER_SENT:format(ColoredName(c), #w.times, CAP))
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
    return SentRecent(w), #candidates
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
    if not w or not w.enabled or #candidates == 0 or InCombatLockdown() or InPvP()
        or SentRecent(w) >= CAP then
        button:Hide()
        return
    end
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
    button:SetWidth(math.max(170, button:GetFontString():GetStringWidth() + 30))
    button:Show()
end
ns.UpdateWhisperButton = UpdateButton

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

local SCAN_EVENTS = { "NAME_PLATE_UNIT_ADDED", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "WHO_LIST_UPDATE" }

-- Scanning events are only registered while the feature is on, so it costs
-- nothing for players who never turn it on.
local pruned = false
local resetToken = 0

function ns.ApplyWhisper()
    local w = Settings()
    local on = w and w.enabled
    if w and not pruned then
        pruned = true
        PruneSent(w) -- once per session; also counts the list for MAX_SHARED
    end
    -- At the cap nothing is scanned until the oldest whisper is 12 hours old;
    -- one timer wakes it up.
    local capped = on and SentRecent(w) >= CAP
    local scan = on and not capped
    for _, e in ipairs(SCAN_EVENTS) do
        if scan then events:RegisterEvent(e) else events:UnregisterEvent(e) end
    end
    resetToken = resetToken + 1
    if capped then
        local token = resetToken
        C_Timer.After(SecondsToFree(w) + 5, function()
            if token == resetToken then ns.ApplyWhisper() end
        end)
    end
    if on then RequestList() end
    if not scan then ns.ClearWhisperList() end
    UpdateButton()
end

events:SetScript("OnEvent", function(_, event, unit)
    if event == "NAME_PLATE_UNIT_ADDED" then
        ConsiderLater(unit)
    elseif event == "PLAYER_TARGET_CHANGED" then
        ConsiderLater("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        ConsiderLater("mouseover")
    elseif event == "WHO_LIST_UPDATE" then
        ReadWho()
    elseif event == "CHAT_MSG_SYSTEM" then
        WhisperFailed(unit) -- first argument is the message
    elseif event == "PLAYER_LOGIN" then
        CreateButton()
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_GUILD_UPDATE" then
        ns.ApplyWhisper()
    elseif event == "PLAYER_LOGOUT" then
        ConfirmWhisper()
        -- Up to here we heard every whisper live; next login asks from here.
        local w = Settings()
        if w then
            PruneSent(w)
            if w.enabled then w.seenH = Hour() end
        end
    else
        UpdateButton()
    end
end)

for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_GUILD_UPDATE",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_LOGOUT" }) do
    events:RegisterEvent(e)
end

ns.WhisperSettings = Settings
ns.WhisperMessage = Message
