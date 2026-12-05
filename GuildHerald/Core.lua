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


local db            -- GuildHeraldDB (account wide)
local dismissed = {} -- maps hidden with right click until the next zone change
local lastStateHeard = 0
local button

-- Helpers ------------------------------------------------------------------

local function Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffff9900GuildHerald|r: " .. text)
end

local function PlayerName()
    return UnitName("player")
end

local function ShortName(sender)
    return Ambiguate(sender or "?", "none")
end

local function GuildKey()
    if not IsInGuild() then return nil end
    local name = GetGuildInfo("player")
    return name
end

local function GuildData()
    local key = GuildKey()
    if not key then return nil end
    db.guilds[key] = db.guilds[key] or { posts = {}, cooldown = 5 }
    local g = db.guilds[key]
    g.posts = g.posts or {}
    g.cooldown = g.cooldown or 5
    return g, key
end

local function CooldownSeconds(g)
    return (g.cooldown or 5) * 60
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

-- Returns true, or false and the error text.
local function SetMessage(g, text)
    text = SanitizeMessage(text)
    if text == "" then return false, L.MSG_EMPTY end
    if #text > MAX_MSG then return false, L.MSG_TOO_LONG:format(#text) end
    g.message = text
    return true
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
local function GeneralChannel()
    local general = EnumerateServerChannels()
    local list = { GetChannelList() }
    for i = 1, #list, 3 do
        local id, name, disabled = list[i], list[i + 1], list[i + 2]
        if name and not disabled and (name == general or name:find("^General")) then
            return id
        end
    end
    return nil
end

-- Post history -------------------------------------------------------------

-- Keeps the earliest post inside one cooldown window, so when two members
-- post at almost the same moment the lowest timestamp wins.
local function Record(g, mapID, ts, by)
    local key = tostring(mapID)
    local e = g.posts[key]
    local cd = CooldownSeconds(g)
    if not e or ts >= e.t + cd or ts < e.t then
        g.posts[key] = { t = ts, by = by }
    end
end

local function IsFree(g, mapID)
    local e = g.posts[tostring(mapID)]
    return not e or (GetServerTime() - e.t) >= CooldownSeconds(g)
end

local function Prune(g)
    local now, cd = GetServerTime(), CooldownSeconds(g)
    for key, e in pairs(g.posts) do
        if now - e.t >= cd then g.posts[key] = nil end
    end
end

local function SendAddon(text)
    if IsInGuild() then
        C_ChatInfo.SendAddonMessage(PREFIX, text, "GUILD")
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
    local show = eligible and IsFree(g, mapID) and GeneralChannel() ~= nil
    if eligible and not show then
        local e = g.posts[tostring(mapID)]
        if e then
            ScheduleRefresh(math.max(1, e.t + CooldownSeconds(g) - GetServerTime() + 1))
        end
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

function GuildHerald_Post()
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
    local channel = GeneralChannel()
    if not channel then Print(L.NO_GENERAL) return end

    local send = C_ChatInfo.SendChatMessage or SendChatMessage
    send(GetMessage(g, key), "CHANNEL", nil, channel)

    local ts = GetServerTime()
    Record(g, mapID, ts, PlayerName())
    SendAddon(("P|%s|%d|%s"):format(mapID, ts, PROTOCOL))
    Print(L.POSTED:format(name))
    Refresh()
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
        local entry = ("%s:%d:%s"):format(key, e.t, e.by or "?")
        if #text + #entry + 1 > 250 then break end
        parts[#parts + 1] = entry
        text = "S|" .. table.concat(parts, ",")
    end
    if #parts > 0 then SendAddon(text) end
end

local function OnAddonMessage(prefix, text, _, sender)
    if prefix ~= PREFIX or not db then return end
    local from = ShortName(sender)
    if from == PlayerName() then return end
    local g = GuildData()
    if not g then return end

    local kind, a, b = strsplit("|", text)
    if kind == "P" then
        local mapID, ts = tonumber(a), tonumber(b)
        if mapID and ts then Record(g, mapID, ts, from) end
    elseif kind == "Q" then
        local asked = GetTime()
        C_Timer.After(1 + math.random() * 3, function()
            -- Someone else already answered this request.
            if lastStateHeard >= asked then return end
            SendState(g)
        end)
    elseif kind == "S" then
        lastStateHeard = GetTime()
        for entry in (a or ""):gmatch("[^,]+") do
            local mapID, ts, by = strsplit(":", entry)
            mapID, ts = tonumber(mapID), tonumber(ts)
            if mapID and ts then Record(g, mapID, ts, by) end
        end
    end
    Refresh()
end

-- Slash commands -----------------------------------------------------------

local function ShowStatus(g)
    Prune(g)
    local now, any = GetServerTime(), false
    Print(L.STATUS_HEAD:format(g.cooldown))
    for key, e in pairs(g.posts) do
        any = true
        Print(("  %s - %s (%s)"):format(ZoneName(key), e.by or "?", FormatAgo(now - e.t)))
    end
    if not any then Print(L.STATUS_NONE) end
end

local function HandleSlash(input)
    local cmd, rest = (input or ""):match("^(%S*)%s*(.-)%s*$")
    cmd = (cmd or ""):lower()
    local g, key = GuildData()

    if cmd == "on" then
        db.enabled = true
        Print(L.ENABLED)
    elseif cmd == "off" then
        db.enabled = false
        Print(L.DISABLED)
    elseif cmd == "lock" then
        db.locked = true
        Print(L.LOCKED)
    elseif cmd == "unlock" then
        db.locked = false
        Print(L.UNLOCKED)
    elseif cmd == "reset" then
        db.point = nil
        if g then g.posts = {} end
        wipe(dismissed)
        ApplyPosition()
        Print(L.RESET)
    elseif not g and (cmd == "msg" or cmd == "cd" or cmd == "status" or cmd == "preview") then
        Print(L.NO_GUILD)
    elseif cmd == "msg" then
        local ok, err = SetMessage(g, rest)
        Print(ok and L.MSG_SET:format(#g.message) or err)
    elseif cmd == "cd" then
        local minutes = tonumber(rest)
        if minutes and minutes >= 1 and minutes <= 60 then
            g.cooldown = math.floor(minutes)
            Print(L.CD_SET:format(g.cooldown))
        else
            Print(L.CD_BAD)
        end
    elseif cmd == "status" then
        ShowStatus(g)
    elseif cmd == "preview" then
        Print(L.PREVIEW)
        DEFAULT_CHAT_FRAME:AddMessage(GetMessage(g, key))
    elseif cmd == "minimap" then
        ns.ToggleMinimapIcon()
    elseif cmd == "" then
        ns.OpenConfig()
    else
        for _, line in ipairs(L.HELP) do Print(line) end
    end
    Refresh()
    if ns.RefreshConfig then ns.RefreshConfig() end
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

function ns.ToggleMinimapIcon()
    local _, icon = MinimapIconLib()
    if not icon then return end
    db.minimap.hide = not db.minimap.hide
    if db.minimap.hide then icon:Hide("GuildHerald") else icon:Show("GuildHerald") end
end

-- Shared with Config.lua ----------------------------------------------------

ns.Print = Print
ns.GuildData = GuildData
ns.GetMessage = GetMessage
ns.DefaultMessage = DefaultMessage
ns.SanitizeMessage = SanitizeMessage
ns.SetMessage = SetMessage
ns.Refresh = Refresh
ns.MAX_MSG = MAX_MSG
function ns.DB() return db end
function ns.ResetButton()
    db.point = nil
    ApplyPosition()
end

SLASH_GUILDHERALD1 = "/herald"
SLASH_GUILDHERALD2 = "/gherald"
SlashCmdList.GUILDHERALD = HandleSlash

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
        RequestState()
        C_Timer.After(2, Refresh)
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        wipe(dismissed)
        -- Channels are rejoined a moment after the zone changes.
        C_Timer.After(2, Refresh)
    elseif event == "PLAYER_GUILD_UPDATE" then
        RequestState()
        Refresh()
    elseif event == "CHAT_MSG_ADDON" then
        OnAddonMessage(...)
    else
        Refresh()
    end
end)

for _, e in ipairs({
    "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA",
    "PLAYER_GUILD_UPDATE", "CHAT_MSG_ADDON", "CHANNEL_UI_UPDATE",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_LOGOUT",
}) do
    events:RegisterEvent(e)
end
