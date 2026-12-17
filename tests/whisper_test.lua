-- Reclutamiento por susurros: a quién se susurra y cuántos caben en 12 horas.
local T = {}

local function Setup(ns, WOW)
    local w = assert(ns.GuildData(), "sin datos de la hermandad").whisper or {}
    ns.GuildData().whisper = w
    w.enabled, w.sent, w.times = true, {}, {}
    WOW.sent, WOW.group = {}, {}
    WOW.roster = { "Tester-Realm" }
    WOW.fire("GUILD_ROSTER_UPDATE")
    ns.ClearWhisperList()
    ns.ApplyWhisper()
    WOW.advance(60) -- la pausa mínima entre susurros
    return w
end

local function Next(WOW)
    WOW.advance(25)
    GuildHerald_WhisperNext()
    WOW.advance(5)
end

T["susurra a los de /who sin hermandad"] = function(ns, WOW)
    Setup(ns, WOW)
    WOW.whoList({ "Nuevo-Realm" })
    Next(WOW)
    assert(#WOW.sent == 1 and WOW.sent[1].chat == "WHISPER" and WOW.sent[1].target == "Nuevo",
        "susurro a Nuevo: " .. tostring(WOW.sent[1] and WOW.sent[1].target))
end

T["nunca a un compañero de hermandad, aunque el juego no sepa aún su hermandad"] = function(ns, WOW)
    Setup(ns, WOW)
    WOW.roster = { "Tester-Realm", "Parabellam-Realm", "Lejano-OtroReino" }
    WOW.fire("GUILD_ROSTER_UPDATE")
    WOW.whoList({ "Parabellam-Realm", "Lejano-OtroReino", "Nuevo-Realm" })
    Next(WOW)
    Next(WOW)
    assert(#WOW.sent == 1 and WOW.sent[1].target == "Nuevo", "solo al de fuera")
end

T["nunca a quien está en mi grupo o banda"] = function(ns, WOW)
    Setup(ns, WOW)
    WOW.group = { Andy = true }
    WOW.whoList({ "Andy-Realm" })
    Next(WOW)
    assert(#WOW.sent == 0, "Andy está en el grupo")
end

T["si entra en la hermandad después de verlo, ya no se le susurra"] = function(ns, WOW)
    Setup(ns, WOW)
    WOW.whoList({ "Recluta-Realm" })
    table.insert(WOW.roster, "Recluta-Realm")
    WOW.fire("GUILD_ROSTER_UPDATE")
    Next(WOW)
    assert(#WOW.sent == 0, "ya es compañero")
end

T["como mucho 99 susurros cada 12 horas"] = function(ns, WOW)
    local w = Setup(ns, WOW)
    for i = 1, 99 do w.times[i] = WOW.now - 3600 end -- 99 en la última hora
    ns.ApplyWhisper()
    WOW.whoList({ "Otro-Realm" })
    Next(WOW)
    assert(#WOW.sent == 0, "al tope no sale ninguno")
    wipe(w.times)
    ns.ApplyWhisper()
end

return T
