local _, ns = ...

local locales = {}

locales.enUS = {
    BUTTON = "Recruit in %s",
    NO_GENERAL = "No General channel in this zone; nothing was posted.",
    POST_FAILED = "%1$s did not take the message, so it does not count and the zone stays free. Try again in a moment; if it keeps happening, type /join %1$s.",
    LOCKDOWN = "Chat is locked right now; try again in a moment.",
    ON_COOLDOWN = "%s was covered by %s %s ago.",
    NOT_YOUR_TURN = "It is %s's turn to post here right now.",
    ENABLED = "Enabled.",
    DISABLED = "Disabled.",
    MSG_TOO_LONG = "The message is %d characters long; the maximum is 255.",
    MSG_EMPTY = "The message is empty.",
    NO_GUILD = "You are not in a guild.",
    PREVIEW = "Message preview:",
    GENERIC_MESSAGE = "<%s> is recruiting! PvE & PvP guild looking for active, committed players to progress together through the new Forever content. Whisper me for more info!",
    MINIMAP_TIP = "Click: settings.\nRight click: turn on or off.",
    BINDING_HEADER = "GuildHerald",
    BINDING_POST = "Post recruiting message",
    BINDING_WHISPER = "Whisper the next candidate",
    UI_WHISPER = "Whispers",
    UI_TAB_GENERAL = "General",
    WHISPER_DEFAULT = "Hi! <%s> is recruiting players for our raid core. Would you like to join? If not, sorry for the bother!",
    WHISPER_BUTTON = "Whisper %s (%d)",
    WHISPER_WAIT = "Wait %d s before the next whisper.",
    WHISPER_CAP = "You reached the limit of %d whispers in 12 hours. The whisper button and the player search come back in %s.",
    WHISPER_SENT = "Whisper sent to %s (%d/%d in 12 h).",
    WHISPER_TOOLTIP = "Click: whisper the next one.\nRight click: skip.\nCtrl + click: settings.\nShift + drag: move.",
    W_ENABLED = "Enabled",
    W_NOTE = "Lists players without a guild you see nearby or find with /who. One click, one whisper: at most 99 every 12 hours, 20 s apart, and never the same player twice in 30 days, counting the whole guild.",
    W_MESSAGE = "Whisper message",
    W_MINLEVEL = "Minimum level: %d",
    W_CLASSES = "Classes",
    W_STATS = "Last 12 h: %d/%d   In list: %d",
    W_CLEAR = "Clear list",
    WHO_ADDED = "%d players without a guild added from /who.",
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
    -- The GG Forge website in the addon language; ?ref= counts visits from the addon.
    WEBSITE = "https://gg-forge.com/en/?ref=guildherald",
    UI_NO_GUILD = "Join a guild to set its recruiting message.",
    UI_OFFICER = "You are an officer: the cooldown you save applies to the whole guild.",
    UI_READONLY = "Only the guild master and officers can change the cooldown.",
    CONFIG_RECEIVED = "Guild cooldown set to %2$d min by %1$s.",
    UI_MINIMAP = "Minimap icon",
    UI_ZONES = "Zones on cooldown:",
    UI_ZONES_NONE = "None right now.",
    UI_ZONES_MORE = "...and %d more.",
    WHISPER_FAILED = "%s is not online: the whisper does not count.",
}

locales.esES = {
    BUTTON = "Reclutar en %s",
    NO_GENERAL = "No hay canal General en esta zona; no se ha publicado nada.",
    POST_FAILED = "%1$s no ha aceptado el mensaje: no cuenta y la zona sigue libre. Prueba otra vez en un momento; si se repite, escribe /join %1$s.",
    LOCKDOWN = "El chat está bloqueado ahora mismo; prueba en un momento.",
    ON_COOLDOWN = "%s ya lo cubrió %s hace %s.",
    NOT_YOUR_TURN = "Ahora le toca publicar aquí a %s.",
    ENABLED = "Activado.",
    DISABLED = "Desactivado.",
    MSG_TOO_LONG = "El mensaje tiene %d caracteres; el máximo es 255.",
    MSG_EMPTY = "El mensaje está vacío.",
    NO_GUILD = "No estás en una guild.",
    PREVIEW = "Vista previa del mensaje:",
    GENERIC_MESSAGE = "¡<%s> recluta! Hermandad PvE y PvP busca jugadores activos y comprometidos para progresar juntos en el nuevo contenido de Forever. ¡Susúrrame para más información!",
    MINIMAP_TIP = "Clic: configuración.\nClic derecho: activar o desactivar.",
    BINDING_HEADER = "GuildHerald",
    BINDING_POST = "Publicar mensaje de reclutamiento",
    BINDING_WHISPER = "Susurrar al siguiente candidato",
    UI_WHISPER = "Susurros",
    UI_TAB_GENERAL = "General",
    WHISPER_DEFAULT = "¡Hola! <%s> recluta jugadores para su core de raid. ¿Te interesaría unirte? Si no, ¡perdona la molestia!",
    WHISPER_BUTTON = "Susurrar a %s (%d)",
    WHISPER_WAIT = "Espera %d s antes del siguiente susurro.",
    WHISPER_CAP = "Has llegado al tope de %d susurros en 12 horas. El botón de susurro y la búsqueda de jugadores vuelven en %s.",
    WHISPER_SENT = "Susurro enviado a %s (%d/%d en 12 h).",
    WHISPER_TOOLTIP = "Clic: susurrar al siguiente.\nClic derecho: saltar.\nCtrl + clic: configuración.\nShift + arrastrar: mover.",
    W_ENABLED = "Activado",
    W_NOTE = "Apunta a los jugadores sin guild que ves cerca o que salen en tus /who. Un clic, un susurro: máximo 99 cada 12 horas, 20 s entre susurros y nunca dos veces a la misma persona en 30 días, contando a toda la guild.",
    W_MESSAGE = "Mensaje del susurro",
    W_MINLEVEL = "Nivel mínimo: %d",
    W_CLASSES = "Clases",
    W_STATS = "Últimas 12 h: %d/%d   En lista: %d",
    W_CLEAR = "Vaciar lista",
    WHO_ADDED = "%d jugadores sin guild añadidos desde /who.",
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
    WEBSITE = "https://gg-forge.com/?ref=guildherald",
    UI_NO_GUILD = "Únete a una guild para configurar su mensaje.",
    UI_OFFICER = "Eres oficial: el cooldown que guardes se aplica a toda la guild.",
    UI_READONLY = "Solo el GM y los oficiales pueden cambiar el cooldown.",
    CONFIG_RECEIVED = "%s ha puesto el cooldown de la guild en %d min.",
    UI_MINIMAP = "Icono del minimapa",
    UI_ZONES = "Zonas en cooldown:",
    UI_ZONES_NONE = "Ninguna ahora mismo.",
    UI_ZONES_MORE = "...y %d más.",
    WHISPER_FAILED = "%s no está conectado: el susurro no cuenta.",
}

locales.ptBR = {
    BUTTON = "Recrutar em %s",
    NO_GENERAL = "Não há canal Geral nesta zona; nada foi publicado.",
    POST_FAILED = "%1$s não aceitou a mensagem: ela não conta e a zona continua livre. Tente de novo em um instante; se repetir, digite /join %1$s.",
    LOCKDOWN = "O chat está bloqueado agora; tente de novo em um instante.",
    ON_COOLDOWN = "%s já foi coberta por %s há %s.",
    NOT_YOUR_TURN = "Agora é a vez de %s publicar aqui.",
    ENABLED = "Ativado.",
    DISABLED = "Desativado.",
    MSG_TOO_LONG = "A mensagem tem %d caracteres; o máximo é 255.",
    MSG_EMPTY = "A mensagem está vazia.",
    NO_GUILD = "Você não está em uma guilda.",
    PREVIEW = "Prévia da mensagem:",
    GENERIC_MESSAGE = "<%s> está recrutando! Guilda PvE e PvP procura jogadores ativos e comprometidos para progredir juntos no novo conteúdo de Forever. Me chame no sussurro para mais informações!",
    MINIMAP_TIP = "Clique: configuração.\nClique direito: ativar ou desativar.",
    BINDING_HEADER = "GuildHerald",
    BINDING_POST = "Publicar mensagem de recrutamento",
    BINDING_WHISPER = "Sussurrar ao próximo candidato",
    UI_WHISPER = "Sussurros",
    UI_TAB_GENERAL = "Geral",
    WHISPER_DEFAULT = "Olá! <%s> está recrutando jogadores para o core de raide. Quer se juntar a nós? Se não, desculpe o incômodo!",
    WHISPER_BUTTON = "Sussurrar a %s (%d)",
    WHISPER_WAIT = "Espere %d s antes do próximo sussurro.",
    WHISPER_CAP = "Você atingiu o limite de %d sussurros em 12 horas. O botão de sussurro e a busca de jogadores voltam em %s.",
    WHISPER_SENT = "Sussurro enviado a %s (%d/%d em 12 h).",
    WHISPER_TOOLTIP = "Clique: sussurrar ao próximo.\nClique direito: pular.\nCtrl + clique: configuração.\nShift + arrastar: mover.",
    W_ENABLED = "Ativado",
    W_NOTE = "Lista os jogadores sem guilda que você vê por perto ou encontra com /who. Um clique, um sussurro: no máximo 99 a cada 12 horas, 20 s entre sussurros e nunca duas vezes para a mesma pessoa em 30 dias, contando toda a guilda.",
    W_MESSAGE = "Mensagem do sussurro",
    W_MINLEVEL = "Nível mínimo: %d",
    W_CLASSES = "Classes",
    W_STATS = "Últimas 12 h: %d/%d   Na lista: %d",
    W_CLEAR = "Limpar lista",
    WHO_ADDED = "%d jogadores sem guilda adicionados pelo /who.",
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
    WEBSITE = "https://gg-forge.com/pt/?ref=guildherald",
    UI_NO_GUILD = "Entre em uma guilda para configurar a mensagem.",
    UI_OFFICER = "Você é oficial: o cooldown que salvar vale para toda a guilda.",
    UI_READONLY = "Só o líder e os oficiais podem mudar o cooldown.",
    CONFIG_RECEIVED = "%s definiu o cooldown da guilda em %d min.",
    UI_MINIMAP = "Ícone no minimapa",
    UI_ZONES = "Zonas em cooldown:",
    UI_ZONES_NONE = "Nenhuma agora.",
    UI_ZONES_MORE = "...e mais %d.",
    WHISPER_FAILED = "%s não está online: o sussurro não conta.",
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
BINDING_NAME_GUILDHERALD_WHISPER = L.BINDING_WHISPER
