-- GuildHerald - by GG Forge
-- One click per zone recruiting with a cooldown shared by the whole guild.
-- Public chat channels need a hardware event (click or key press), so the
-- addon never posts on its own: it only shows a button when the zone is free.

local ADDON, ns = ...
local L = ns.L

local PREFIX = "GHERALD"
local PROTOCOL = "1"
local MAX_MSG = 255
local MEDIA = "Interface\\AddOns\\GuildHerald\\Media\\"
local MIN_COOLDOWN = 10 -- minutes; nobody can go lower, to keep channels clean
local MAX_COOLDOWN = 60
local OFFICER_RANK = 1  -- rank index 0 is the guild master, 1 the officers
local TURN_SIZE = 1     -- members who see the button at the same time
local TURN_SECONDS = 30 -- then the turn passes to the next one
local TURN_GUARD = 3    -- last seconds of a turn without the button, so a post
                        -- made right at the end reaches the others before
                        -- the next turn starts

local db            -- GuildHeraldDB (account wide)
local dismissed = {} -- maps hidden with right click until the next zone change
local lastStateHeard = 0
local presence = {}      -- member name -> zone mapID, from hidden addon messages
local ranks = {}         -- member name -> guild rank index, from the roster
local online = {}        -- member name -> true, from the guild roster
local rosterDirty = true
local presenceSent       -- last zone we announced (0 = not available)
local button

-- Helpers ------------------------------------------------------------------

local function Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffff9900GuildHerald|r: " .. text)
end

-- Our name in the same form as the senders of chat and addon messages, which
-- may keep the realm ("Name-Realm") on some clients, so both compare equal.
local function PlayerName()
    local name = UnitName("player")
    local realm = GetNormalizedRealmName and GetNormalizedRealmName()
    if not realm or realm == "" then return name end
    return Ambiguate(name .. "-" .. realm, "none")
end

-- In combat and in some instances the client hands out "secret" values (names,
-- GUIDs, chat text...) that addons cannot compare or use as table keys.
-- True if any argument is one; callers then ignore that event.
local issecretvalue = _G.issecretvalue
local function Secret(...)
    if not issecretvalue then return false end
    for i = 1, select("#", ...) do
        if issecretvalue((select(i, ...))) then return true end
    end
    return false
end
ns.Secret = Secret

local function ShortName(sender)
    return Ambiguate(sender or "?", "none")
end

local function GuildKey()
    if not IsInGuild() then return nil end
    local name = GetGuildInfo("player")
    return name
end

local function ClampCooldown(minutes)
    minutes = math.floor(tonumber(minutes) or MIN_COOLDOWN)
    return math.min(MAX_COOLDOWN, math.max(MIN_COOLDOWN, minutes))
end

local function GuildData()
    local key = GuildKey()
    if not key then return nil end
    db.guilds[key] = db.guilds[key] or { posts = {} }
    local g = db.guilds[key]
    g.posts = g.posts or {}
    g.cooldown = ClampCooldown(g.cooldown)
    return g, key
end

local function CooldownSeconds(g)
    return ClampCooldown(g.cooldown) * 60
end

-- A post is respected for the longer of our cooldown and the poster's one,
-- so lowering it on your side never lets you skip someone else's post.
local function EntrySeconds(g, e)
    return math.max(CooldownSeconds(g), e.cd and ClampCooldown(e.cd) * 60 or 0)
end

-- The guild master and officers (rank index 0 and 1) set the cooldown for the
-- whole guild. The message is personal: every player writes their own.
local function CanEditGuild()
    if not IsInGuild() then return false end
    if IsGuildLeader and IsGuildLeader() then return true end
    local _, _, rank = GetGuildInfo("player")
    return rank ~= nil and rank <= OFFICER_RANK
end

local function DefaultMessage(key)
    return L.GENERIC_MESSAGE:format(key)
end

local function GetMessage(g, key)
    if g.message and g.message ~= "" then return g.message end
    return DefaultMessage(key)
end

-- A lone "|" is an escape code and the server rejects the message.
local function SanitizeMessage(text)
    text = (text or ""):gsub("[\r\n]+", " "):gsub("|", "/")
    return strtrim(text)
end

-- Validates a message; returns the clean text, or nil and the error text.
local function CheckMessage(text)
    text = SanitizeMessage(text)
    if text == "" then return nil, L.MSG_EMPTY end
    if #text > MAX_MSG then return nil, L.MSG_TOO_LONG:format(#text) end
    return text
end

local function FormatAgo(seconds)
    seconds = math.max(0, math.floor(seconds))
    return ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

-- Zone level map ID, so subzones share one key and every client language agrees.
local function CurrentZone()
    local id = C_Map.GetBestMapForUnit("player")
    while id do
        local info = C_Map.GetMapInfo(id)
        if not info then break end
        if info.mapType <= Enum.UIMapType.Zone or not info.parentMapID or info.parentMapID == 0 then
            return id, info.name
        end
        id = info.parentMapID
    end
    return nil
end

local function ZoneName(mapID)
    local info = C_Map.GetMapInfo(tonumber(mapID) or 0)
    return info and info.name or tostring(mapID)
end

-- The first server channel is "General" in the client language.
-- Returns its number and its name without the zone.
local function GeneralChannel()
    local general = EnumerateServerChannels()
    local list = { GetChannelList() }
    for i = 1, #list, 3 do
        local id, name, disabled = list[i], list[i + 1], list[i + 2]
        if name and not disabled and (name == general or name:find("^General")) then
            return id, name
        end
    end
    return nil
end

-- Post history -------------------------------------------------------------

-- Keeps the earliest post inside one cooldown window, so when two members
-- post at almost the same moment the lowest timestamp wins.
local function Record(g, mapID, ts, by, cd)
    -- A time in the future would block the zone forever, and one older than
    -- the longest cooldown means nothing: both are ignored.
    local now = GetServerTime()
    if ts > now + 60 or now - ts >= MAX_COOLDOWN * 60 then return end
    by = by and by:sub(1, 48)
    local key = tostring(mapID)
    local e = g.posts[key]
    if not e or ts >= e.t + EntrySeconds(g, e) or ts < e.t then
        g.posts[key] = { t = ts, by = by, cd = cd and ClampCooldown(cd) or nil }
    end
end

local function IsFree(g, mapID)
    local e = g.posts[tostring(mapID)]
    return not e or (GetServerTime() - e.t) >= EntrySeconds(g, e)
end

local function Prune(g)
    local now = GetServerTime()
    for key, e in pairs(g.posts) do
        if now - e.t >= EntrySeconds(g, e) then g.posts[key] = nil end
    end
end

local function SendAddon(text)
    if IsInGuild() then
        C_ChatInfo.SendAddonMessage(PREFIX, text, "GUILD")
    end
end

-- Turns ---------------------------------------------------------------------
-- Every client knows which members with the addon are in each zone. They all
-- sort those names the same way and, every TURN_SECONDS, the next TURN_SIZE
-- names get the button. No server is needed and nothing shows in any chat.

local function RequestRoster()
    if C_GuildInfo and C_GuildInfo.GuildRoster then
        C_GuildInfo.GuildRoster()
    elseif GuildRoster then
        GuildRoster()
    end
end

local function UpdateOnline()
    if not rosterDirty then return end
    rosterDirty = false
    wipe(online)
    wipe(ranks)
    for i = 1, GetNumGuildMembers() do
        local name, _, rankIndex, _, _, _, _, _, isOnline = GetGuildRosterInfo(i)
        if name then
            local short = ShortName(name)
            ranks[short] = rankIndex
            if isOnline then online[short] = true end
        end
    end
end

-- true if the player is in our guild. The roster is complete even when the
-- game has not yet sent a unit's guild (far away, dead...), so whispers never
-- go to a guildmate.
function ns.IsGuildmate(name)
    if type(name) ~= "string" or name == "" then return false end
    UpdateOnline()
    if ranks[ShortName(name)] then return true end
    local exists = C_GuildInfo and C_GuildInfo.MemberExistsByName
    if exists then
        local ok, yes = pcall(exists, name)
        if ok and not ns.Secret(yes) and yes == true then return true end
    end
    return false
end

-- Returns whether it is our turn in this zone, who has the turn, the seconds
-- until the button must change (nil when we are alone) and whether we are in
-- the quiet end of our own turn.
local function Turn(mapID)
    UpdateOnline()
    local me = PlayerName()
    local names = { me }
    for name, zone in pairs(presence) do
        if zone == mapID and name ~= me and (online[name] or next(online) == nil) then
            names[#names + 1] = name
        end
    end
    if #names <= TURN_SIZE then return true, names, nil end
    table.sort(names)
    local now = GetServerTime()
    local groups = math.ceil(#names / TURN_SIZE)
    local slot = math.floor(now / TURN_SECONDS) % groups
    local first = slot * TURN_SIZE + 1
    local current, mine = {}, false
    for i = first, math.min(first + TURN_SIZE - 1, #names) do
        current[#current + 1] = names[i]
        if names[i] == me then mine = true end
    end
    local left = TURN_SECONDS - now % TURN_SECONDS
    if not mine then return false, current, left, false end
    if left <= TURN_GUARD then return false, current, left, true end
    return true, current, left - TURN_GUARD, false
end

local function SendPresence(force)
    local zone = 0
    if db and db.enabled and GuildKey() and not IsInInstance() then
        zone = CurrentZone() or 0
    end
    if force or zone ~= presenceSent then
        presenceSent = zone
        SendAddon("Z|" .. zone)
    end
end

-- Button -------------------------------------------------------------------

local function SavePosition(self)
    local point, _, relPoint, x, y = self:GetPoint()
    db.point = { point, relPoint, x, y }
end

local function ApplyPosition()
    button:ClearAllPoints()
    local p = db.point
    if p then
        button:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        button:SetPoint("CENTER", UIParent, "CENTER", 0, 150)
    end
end

-- No periodic ticker: when the zone is on cooldown, one timer wakes the
-- addon up right when it expires. The token drops timers that are stale.
local Refresh
local refreshToken = 0
local presenceTimer = false

local function ScheduleRefresh(seconds)
    refreshToken = refreshToken + 1
    local token = refreshToken
    C_Timer.After(seconds, function()
        if token == refreshToken then Refresh() end
    end)
end

function Refresh()
    if not button then return end
    local g = db and db.enabled and GuildData() or nil
    local mapID, name = CurrentZone()
    local eligible = g
        and mapID
        and not InCombatLockdown()
        and not IsInInstance()
        and not dismissed[mapID]
    local free = eligible and IsFree(g, mapID)
    local show = free and GeneralChannel() ~= nil
    if show then
        local mine, _, wait = Turn(mapID)
        show = mine
        -- Wake up when the turn passes to the next members.
        if wait then ScheduleRefresh(wait + 0.5) end
    elseif eligible and not free then
        local e = g.posts[tostring(mapID)]
        ScheduleRefresh(math.max(1, e.t + EntrySeconds(g, e) - GetServerTime() + 1))
    end
    -- Zone changes, entering an instance or turning the addon off are
    -- announced a moment later, once the zone has settled.
    if not presenceTimer then
        presenceTimer = true
        C_Timer.After(1, function()
            presenceTimer = false
            SendPresence(false)
        end)
    end
    if show then
        button.mapID = mapID
        button:SetText(L.BUTTON:format(name))
        button:SetWidth(math.max(160, button:GetFontString():GetStringWidth() + 30))
        button:Show()
    else
        button:Hide()
    end
end

-- A post only counts once the server echoes it back on General. Until then
-- the zone stays free, so a message the server refused can be sent again.
local CONFIRM_SECONDS = 5
local FAILED_NOTICES = { NOT_MEMBER = true, MUTED = true, BANNED = true, THROTTLED = true, TRIAL_RESTRICTED = true }
local pending      -- { mapID, ts, channel, name } while we wait for the echo
local confirmFrame -- listens to channel chat only while a post is pending

local function StopWaiting()
    pending = nil
    confirmFrame:UnregisterAllEvents()
end

local function PostConfirmed()
    local p = pending
    StopWaiting()
    local g = GuildData()
    if g then
        Record(g, p.mapID, p.ts, PlayerName(), g.cooldown)
        SendAddon(("P|%s|%d|%s|%d"):format(p.mapID, p.ts, PROTOCOL, g.cooldown))
    end
    Refresh()
end

local function PostFailed()
    local p = pending
    StopWaiting()
    Print(L.POST_FAILED:format(p.name))
    Refresh()
end

-- Whether a channel line is ours. The GUID is the sure way; the sender can
-- come with the realm ("Name-Realm"), so the name is compared without it.
local function IsMe(sender, guid)
    if guid and not Secret(guid) then return guid == UnitGUID("player") end
    if not sender or Secret(sender) then return false end
    return sender:match("^[^-]+") == UnitName("player")
end

-- Same arguments for CHAT_MSG_CHANNEL and CHAT_MSG_CHANNEL_NOTICE: the 1st is
-- the text (the notice type), the 2nd the sender, the 8th the channel number
-- and the 12th the sender's GUID.
local function OnConfirmEvent(_, event, text, sender, _, _, _, _, _, index, _, _, _, guid)
    if not pending or Secret(index) or index ~= pending.channel then return end
    if event == "CHAT_MSG_CHANNEL" then
        if IsMe(sender, guid) then PostConfirmed() end
    elseif not Secret(text) and FAILED_NOTICES[text] then
        PostFailed()
    end
end

function GuildHerald_Post()
    if pending then return end
    local g, key = GuildData()
    if not g then Print(L.NO_GUILD) return end
    if IsInInstance() then return end
    local mapID, name = CurrentZone()
    if not mapID then return end

    if not IsFree(g, mapID) then
        local e = g.posts[tostring(mapID)]
        Print(L.ON_COOLDOWN:format(name, e.by or "?", FormatAgo(GetServerTime() - e.t)))
        Refresh()
        return
    end
    if C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then
        Print(L.LOCKDOWN)
        return
    end
    local mine, current, _, guard = Turn(mapID)
    if guard then return end -- end of our turn: the button is already hidden
    if not mine then
        Print(L.NOT_YOUR_TURN:format(table.concat(current, ", ")))
        return
    end
    local channel, channelName = GeneralChannel()
    if not channel then Print(L.NO_GENERAL) return end

    local p = { mapID = mapID, ts = GetServerTime(), channel = channel, name = channelName }
    pending = p
    if not confirmFrame then
        confirmFrame = CreateFrame("Frame")
        confirmFrame:SetScript("OnEvent", OnConfirmEvent)
    end
    confirmFrame:RegisterEvent("CHAT_MSG_CHANNEL")
    confirmFrame:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE")
    C_Timer.After(CONFIRM_SECONDS, function()
        if pending == p then PostFailed() end
    end)

    local send = C_ChatInfo.SendChatMessage or SendChatMessage
    send(GetMessage(g, key), "CHANNEL", nil, channel)
end

local function CreateButton()
    button = CreateFrame("Button", "GuildHeraldButton", UIParent, "UIPanelButtonTemplate")
    button:SetSize(180, 26)
    button:SetFrameStrata("MEDIUM")
    button:SetClampedToScreen(true)
    button:SetMovable(true)
    button:RegisterForDrag("LeftButton")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:Hide()

    button:SetScript("OnDragStart", function(self)
        if not db.locked and IsShiftKeyDown() then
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
            ns.OpenConfig()
            return
        end
        if mouse == "RightButton" then
            if self.mapID then dismissed[self.mapID] = true end
            self:Hide()
            return
        end
        GuildHerald_Post()
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("GuildHerald")
        GameTooltip:AddLine(L.TOOLTIP, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)

    ApplyPosition()
end

-- Guild sync ---------------------------------------------------------------

local function SendState(g)
    Prune(g)
    local parts = {}
    local text = "S|"
    for key, e in pairs(g.posts) do
        local entry = ("%s:%d:%s:%d"):format(key, e.t, e.by or "?", e.cd or g.cooldown)
        if #text + #entry + 1 > 250 then break end
        parts[#parts + 1] = entry
        text = "S|" .. table.concat(parts, ",")
    end
    -- Sent even when empty, so the other members know the request was answered.
    SendAddon(text)
end

-- The guild cooldown travels as "C|time|minutes", set by an officer.
local function BroadcastConfig(g)
    if g.cfgT then SendAddon(("C|%d|%d"):format(g.cfgT, g.cooldown)) end
end

-- Saves the personal message (text nil = default message) and, for officers,
-- the guild cooldown, which is sent to everyone.
local function SaveSettings(text, cooldown)
    local g = GuildData()
    if not g then return false, L.NO_GUILD end
    if text then
        local clean, err = CheckMessage(text)
        if not clean then return false, err end
        text = clean
    end
    g.message = text
    cooldown = ClampCooldown(cooldown)
    if CanEditGuild() and cooldown ~= g.cooldown then
        g.cooldown = cooldown
        g.cfgT = GetServerTime()
        g.cfgBy = PlayerName()
        BroadcastConfig(g)
    end
    return true
end

local function ApplyConfig(g, from, ts, cooldown, retried)
    UpdateOnline()
    local rank = ranks[from]
    if rank == nil and not retried then
        -- The roster is not loaded yet: ask for it and check again.
        RequestRoster()
        C_Timer.After(3, function() ApplyConfig(g, from, ts, cooldown, true) end)
        return
    end
    if rank == nil or rank > OFFICER_RANK then return end
    if g.cfgT and ts <= g.cfgT then return end
    g.cooldown = ClampCooldown(cooldown)
    g.cfgT = ts
    g.cfgBy = from
    Print(L.CONFIG_RECEIVED:format(from, g.cooldown))
    if ns.RefreshConfig then ns.RefreshConfig() end
    Refresh()
end

local function OnAddonMessage(prefix, text, _, sender)
    if Secret(prefix, text, sender) or prefix ~= PREFIX or not db then return end
    local from = ShortName(sender)
    if from == PlayerName() then return end
    local g = GuildData()
    if not g then return end

    local kind, a, b, c, d = strsplit("|", text, 5)
    if kind == "Z" then
        local zone = tonumber(a)
        presence[from] = zone and zone > 0 and zone or nil
    elseif kind == "P" then
        local mapID, ts = tonumber(a), tonumber(b)
        if mapID and ts then Record(g, mapID, ts, from, tonumber(d)) end
    elseif kind == "C" then
        local ts, cd = tonumber(a), tonumber(b)
        if ts and cd then ApplyConfig(g, from, ts, cd) end
    elseif kind == "Q" then
        local asked = GetTime()
        -- Everyone tells the new member where they are.
        C_Timer.After(0.5 + math.random() * 3, function() SendPresence(true) end)
        C_Timer.After(1 + math.random() * 3, function()
            -- Someone else already answered this request.
            if lastStateHeard >= asked then return end
            SendState(g)
            BroadcastConfig(g)
        end)
    elseif kind == "S" then
        lastStateHeard = GetTime()
        for entry in (a or ""):gmatch("[^,]+") do
            local mapID, ts, by, cd = strsplit(":", entry)
            mapID, ts = tonumber(mapID), tonumber(ts)
            if mapID and ts then Record(g, mapID, ts, by, tonumber(cd)) end
        end
    elseif kind == "W" or kind == "WS" or kind == "WQ" then
        ns.OnWhisperSync(kind, a, from) -- players already whispered, see Whisper.lua
        return
    end
    Refresh()
end

-- Zones on cooldown, for the settings window --------------------------------

local function ActiveZones()
    local g = GuildData()
    if not g then return nil end
    Prune(g)
    local now, posts, list = GetServerTime(), {}, {}
    for key, e in pairs(g.posts) do posts[#posts + 1] = { key = key, e = e } end
    table.sort(posts, function(a, b) return a.e.t > b.e.t end)
    for i, p in ipairs(posts) do
        list[i] = ("%s - %s (%s)"):format(ZoneName(p.key), p.e.by or "?", FormatAgo(now - p.e.t))
    end
    return list
end

-- Minimap icon -------------------------------------------------------------
-- LibDBIcon is shared by many addons (and collected by MinimapButtonButton),
-- so LibStub loads one copy for all of them.

local function MinimapIconLib()
    local stub = _G.LibStub
    if not stub then return nil, nil end
    return stub:GetLibrary("LibDataBroker-1.1", true), stub:GetLibrary("LibDBIcon-1.0", true)
end

function ns.CreateMinimapIcon()
    local ldb, icon = MinimapIconLib()
    if not ldb or not icon then return end
    db.minimap = db.minimap or {}
    local launcher = ldb:NewDataObject("GuildHerald", {
        type = "launcher",
        text = "GuildHerald",
        icon = MEDIA .. "Icon",
        OnClick = function(_, mouse)
            if mouse == "RightButton" then
                db.enabled = not db.enabled
                Print(db.enabled and L.ENABLED or L.DISABLED)
                Refresh()
                if ns.RefreshConfig then ns.RefreshConfig() end
            else
                ns.OpenConfig()
            end
        end,
        OnTooltipShow = function(tip)
            tip:AddLine("GuildHerald")
            tip:AddLine(db.enabled and L.ENABLED or L.DISABLED, 1, 1, 1)
            tip:AddLine(L.MINIMAP_TIP, 0.8, 0.8, 0.8, true)
        end,
    })
    icon:Register("GuildHerald", launcher, db.minimap)
end

function ns.SetMinimapIcon(show)
    local _, icon = MinimapIconLib()
    if not icon or not db.minimap then return end
    db.minimap.hide = not show
    if show then icon:Show("GuildHerald") else icon:Hide("GuildHerald") end
end

-- Shared with Config.lua ----------------------------------------------------

ns.Print = Print
ns.GuildData = GuildData
ns.GetMessage = GetMessage
ns.SanitizeMessage = SanitizeMessage
ns.CheckMessage = CheckMessage
ns.SaveSettings = SaveSettings
ns.CanEditGuild = CanEditGuild
ns.MIN_COOLDOWN = MIN_COOLDOWN
ns.MAX_COOLDOWN = MAX_COOLDOWN
ns.Refresh = Refresh
ns.MAX_MSG = MAX_MSG
ns.SendAddon = SendAddon
function ns.DB() return db end
function ns.ResetButton()
    db.point = nil
    ApplyPosition()
end

ns.ActiveZones = ActiveZones

-- One command: everything else lives in the settings window.
SLASH_GUILDHERALD1 = "/herald"
SlashCmdList.GUILDHERALD = function() ns.OpenConfig() end

-- Events -------------------------------------------------------------------

local events = CreateFrame("Frame")
local requested = false

local function RequestState()
    if requested or not IsInGuild() or not GuildKey() then return end
    requested = true
    C_Timer.After(5, function() SendAddon("Q") end)
end

events:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if ... ~= ADDON then return end
        GuildHeraldDB = GuildHeraldDB or {}
        db = GuildHeraldDB
        if db.enabled == nil then db.enabled = true end
        db.guilds = db.guilds or {}
        ns.SetLanguage(db.language)
        C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
        CreateButton()
        ns.CreateMinimapIcon()
        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGOUT" then
        -- Keep SavedVariables tiny: only zones still on cooldown are written.
        for _, g in pairs(db.guilds) do Prune(g) end
    elseif event == "PLAYER_ENTERING_WORLD" then
        wipe(dismissed)
        RequestRoster()
        RequestState()
        C_Timer.After(2, Refresh)
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        wipe(dismissed)
        RequestRoster()
        -- Channels are rejoined a moment after the zone changes.
        C_Timer.After(2, Refresh)
    elseif event == "PLAYER_GUILD_UPDATE" then
        RequestState()
        Refresh()
    elseif event == "CHAT_MSG_ADDON" then
        OnAddonMessage(...)
    elseif event == "GUILD_ROSTER_UPDATE" then
        rosterDirty = true
    else
        Refresh()
    end
end)

for _, e in ipairs({
    "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA",
    "PLAYER_GUILD_UPDATE", "CHAT_MSG_ADDON", "CHANNEL_UI_UPDATE",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_LOGOUT",
    "GUILD_ROSTER_UPDATE",
}) do
    events:RegisterEvent(e)
end
