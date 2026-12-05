local _, ns = ...

local locales = {}

locales.enUS = {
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
    GENERIC_MESSAGE = "<%s> is recruiting players for our raid core. Whisper me for more info!",
    MINIMAP_TIP = "Click: settings.\nRight click: turn on or off.",
    HELP = {
        "/herald - open the settings window",
        "/herald msg <text> - set the recruiting message",
        "/herald cd <minutes> - cooldown per zone (default 5)",
        "/herald on | off - turn it on or off",
        "/herald status - zones on cooldown",
        "/herald preview - show the message only to you",
        "/herald lock | unlock - lock the button (Shift + drag to move)",
        "/herald reset - reset button position and history",
        "/herald minimap - show or hide the minimap icon",
    },
    BINDING_HEADER = "GuildHerald",
    BINDING_POST = "Post recruiting message",
    TOOLTIP = "Click: post to General.\nRight click: hide until the next zone.\nCtrl + click: settings.\nShift + drag: move.",
    -- Settings window
    UI_MESSAGE = "Recruiting message for %s",
    UI_COUNTER = "%d/255",
    UI_SAVE = "Save",
    UI_SAVED = "Saved",
    UI_PREVIEW = "Preview",
    UI_DEFAULT = "Default",
    UI_ENABLED = "Enabled",
    UI_LOCK = "Lock button",
    UI_COOLDOWN = "Cooldown per zone: %d min",
    UI_LANGUAGE = "Language",
    UI_AUTO = "Auto",
    UI_RESET_POS = "Reset button",
    UI_DEVELOPED = "Developed by GG Forge",
    UI_COPY = "Press Ctrl+C to copy the link",
    UI_NO_GUILD = "Join a guild to set its recruiting message.",
}

locales.esES = {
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
    GENERIC_MESSAGE = "<%s> recluta jugadores para su core de raid. ¡Susurra para más información!",
    MINIMAP_TIP = "Clic: configuración.\nClic derecho: activar o desactivar.",
    HELP = {
        "/herald - abrir la ventana de configuración",
        "/herald msg <texto> - cambia el mensaje de reclutamiento",
        "/herald cd <minutos> - cooldown por zona (5 por defecto)",
        "/herald on | off - activar o desactivar",
        "/herald status - zonas en cooldown",
        "/herald preview - ver el mensaje solo tú",
        "/herald lock | unlock - bloquear el botón (Shift + arrastrar para moverlo)",
        "/herald reset - reiniciar posición del botón e historial",
        "/herald minimap - mostrar u ocultar el icono del minimapa",
    },
    BINDING_HEADER = "GuildHerald",
    BINDING_POST = "Publicar mensaje de reclutamiento",
    TOOLTIP = "Clic: publicar en General.\nClic derecho: ocultar hasta la próxima zona.\nCtrl + clic: configuración.\nShift + arrastrar: mover.",
    UI_MESSAGE = "Mensaje de reclutamiento de %s",
    UI_COUNTER = "%d/255",
    UI_SAVE = "Guardar",
    UI_SAVED = "Guardado",
    UI_PREVIEW = "Vista previa",
    UI_DEFAULT = "Por defecto",
    UI_ENABLED = "Activado",
    UI_LOCK = "Bloquear botón",
    UI_COOLDOWN = "Cooldown por zona: %d min",
    UI_LANGUAGE = "Idioma",
    UI_AUTO = "Auto",
    UI_RESET_POS = "Reiniciar botón",
    UI_DEVELOPED = "Desarrollado por GG Forge",
    UI_COPY = "Pulsa Ctrl+C para copiar el enlace",
    UI_NO_GUILD = "Únete a una guild para configurar su mensaje.",
}

locales.ptBR = {
    BUTTON = "Recrutar em %s",
    POSTED = "Mensagem de recrutamento publicada em %s.",
    NO_GENERAL = "Não há canal Geral nesta zona; nada foi publicado.",
    LOCKDOWN = "O chat está bloqueado agora; tente de novo em um instante.",
    ON_COOLDOWN = "%s já foi coberta por %s há %s.",
    ENABLED = "Ativado.",
    DISABLED = "Desativado.",
    MSG_SET = "Mensagem salva (%d/255 caracteres).",
    MSG_TOO_LONG = "A mensagem tem %d caracteres; o máximo é 255.",
    MSG_EMPTY = "Escreva a mensagem depois do comando: /herald msg <texto>",
    CD_SET = "Cooldown por zona: %d minutos.",
    CD_BAD = "Use um número de 1 a 60: /herald cd <minutos>",
    RESET = "Posição do botão e histórico reiniciados.",
    LOCKED = "Botão travado.",
    UNLOCKED = "Botão destravado: Shift + arrastar para movê-lo.",
    NO_GUILD = "Você não está em uma guilda.",
    STATUS_HEAD = "Zonas em cooldown (%d min):",
    STATUS_NONE = "Nenhuma zona está em cooldown.",
    PREVIEW = "Prévia da mensagem:",
    GENERIC_MESSAGE = "<%s> está recrutando jogadores para o core de raide. Me chame no sussurro para mais informações!",
    MINIMAP_TIP = "Clique: configuração.\nClique direito: ativar ou desativar.",
    HELP = {
        "/herald - abrir a janela de configuração",
        "/herald msg <texto> - muda a mensagem de recrutamento",
        "/herald cd <minutos> - cooldown por zona (5 por padrão)",
        "/herald on | off - ativar ou desativar",
        "/herald status - zonas em cooldown",
        "/herald preview - ver a mensagem só para você",
        "/herald lock | unlock - travar o botão (Shift + arrastar para mover)",
        "/herald reset - reiniciar posição do botão e histórico",
        "/herald minimap - mostrar ou ocultar o ícone do minimapa",
    },
    BINDING_HEADER = "GuildHerald",
    BINDING_POST = "Publicar mensagem de recrutamento",
    TOOLTIP = "Clique: publicar no Geral.\nClique direito: ocultar até a próxima zona.\nCtrl + clique: configuração.\nShift + arrastar: mover.",
    UI_MESSAGE = "Mensagem de recrutamento de %s",
    UI_COUNTER = "%d/255",
    UI_SAVE = "Salvar",
    UI_SAVED = "Salvo",
    UI_PREVIEW = "Prévia",
    UI_DEFAULT = "Padrão",
    UI_ENABLED = "Ativado",
    UI_LOCK = "Travar botão",
    UI_COOLDOWN = "Cooldown por zona: %d min",
    UI_LANGUAGE = "Idioma",
    UI_AUTO = "Auto",
    UI_RESET_POS = "Reiniciar botão",
    UI_DEVELOPED = "Desenvolvido por GG Forge",
    UI_COPY = "Pressione Ctrl+C para copiar o link",
    UI_NO_GUILD = "Entre em uma guilda para configurar a mensagem.",
}

locales.esMX = locales.esES
locales.ptPT = locales.ptBR

-- Languages offered in the settings window, in order.
ns.LANGUAGES = {
    { code = "esES", label = "ES" },
    { code = "enUS", label = "EN" },
    { code = "ptBR", label = "PT" },
}

-- ns.L is filled in place so every file that captured it sees the change.
local L = {}
ns.L = L

function ns.ResolveLanguage(choice)
    if choice and locales[choice] then return choice end
    local client = GetLocale()
    if locales[client] then return client end
    return "enUS"
end

function ns.SetLanguage(choice)
    local strings = locales[ns.ResolveLanguage(choice)]
    wipe(L)
    for k, v in pairs(locales.enUS) do L[k] = v end
    for k, v in pairs(strings) do L[k] = v end
end

ns.SetLanguage(nil)
BINDING_HEADER_GUILDHERALD = L.BINDING_HEADER
BINDING_NAME_GUILDHERALD_POST = L.BINDING_POST
