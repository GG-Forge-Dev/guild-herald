local _, ns = ...

local L = {
    BUTTON = "Recruit in %s",
    POSTED = "Recruiting message posted in %s.",
    NO_GENERAL = "No General channel in this zone; nothing was posted.",
    LOCKDOWN = "Chat is locked right now; try again in a moment.",
    ON_COOLDOWN = "%s was covered by %s %s ago.",
    ENABLED = "Enabled.",
    DISABLED = "Disabled.",
    MSG_SET = "Message saved (%d/255 characters).",
    MSG_TOO_LONG = "The message is %d characters long; the maximum is 255.",
    MSG_EMPTY = "Write the message after the command: /herald msg <text>",
    CD_SET = "Cooldown per zone: %d minutes.",
    CD_BAD = "Use a number from 1 to 60: /herald cd <minutes>",
    RESET = "Button position and post history reset.",
    LOCKED = "Button locked.",
    UNLOCKED = "Button unlocked: Shift + drag to move it.",
    NO_GUILD = "You are not in a guild.",
    STATUS_HEAD = "Zones on cooldown (%d min):",
    STATUS_NONE = "No zone is on cooldown.",
    PREVIEW = "Message preview:",
    HELP = {
        "/herald msg <text> - set the recruiting message",
        "/herald cd <minutes> - cooldown per zone (default 5)",
        "/herald on | off - turn it on or off",
        "/herald status - zones on cooldown",
        "/herald preview - show the message only to you",
        "/herald lock | unlock - lock the button (Shift + drag to move)",
        "/herald reset - reset button position and history",
    },
    BINDING_HEADER = "GuildHerald",
    BINDING_POST = "Post recruiting message",
    TOOLTIP = "Click: post to General.\nRight click: hide until the next zone.\nShift + drag: move.",
}

local locale = GetLocale()
if locale == "esES" or locale == "esMX" then
    L = {
        BUTTON = "Reclutar en %s",
        POSTED = "Mensaje de reclutamiento publicado en %s.",
        NO_GENERAL = "No hay canal General en esta zona; no se ha publicado nada.",
        LOCKDOWN = "El chat está bloqueado ahora mismo; prueba en un momento.",
        ON_COOLDOWN = "%s ya lo cubrió %s hace %s.",
        ENABLED = "Activado.",
        DISABLED = "Desactivado.",
        MSG_SET = "Mensaje guardado (%d/255 caracteres).",
        MSG_TOO_LONG = "El mensaje tiene %d caracteres; el máximo es 255.",
        MSG_EMPTY = "Escribe el mensaje después del comando: /herald msg <texto>",
        CD_SET = "Cooldown por zona: %d minutos.",
        CD_BAD = "Usa un número del 1 al 60: /herald cd <minutos>",
        RESET = "Posición del botón e historial reiniciados.",
        LOCKED = "Botón bloqueado.",
        UNLOCKED = "Botón desbloqueado: Shift + arrastrar para moverlo.",
        NO_GUILD = "No estás en una guild.",
        STATUS_HEAD = "Zonas en cooldown (%d min):",
        STATUS_NONE = "Ninguna zona está en cooldown.",
        PREVIEW = "Vista previa del mensaje:",
        HELP = {
            "/herald msg <texto> - cambia el mensaje de reclutamiento",
            "/herald cd <minutos> - cooldown por zona (5 por defecto)",
            "/herald on | off - activar o desactivar",
            "/herald status - zonas en cooldown",
            "/herald preview - ver el mensaje solo tú",
            "/herald lock | unlock - bloquear el botón (Shift + arrastrar para moverlo)",
            "/herald reset - reiniciar posición del botón e historial",
        },
        BINDING_HEADER = "GuildHerald",
        BINDING_POST = "Publicar mensaje de reclutamiento",
        TOOLTIP = "Clic: publicar en General.\nClic derecho: ocultar hasta la próxima zona.\nShift + arrastrar: mover.",
    }
end

ns.L = L
BINDING_HEADER_GUILDHERALD = L.BINDING_HEADER
BINDING_NAME_GUILDHERALD_POST = L.BINDING_POST
