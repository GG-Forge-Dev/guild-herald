# GuildHerald

Addon de World of Warcraft Forever para reclutar en el canal General de cada zona con **un clic**, sin que la guild repita el mensaje: el cooldown por zona (5 minutos por defecto) es compartido entre todos los miembros que llevan el addon.

Hecho por **GG Forge**. Gratis y de código abierto (licencia MIT).

## Cómo funciona

1. Entras en una zona (por ejemplo, Tanaris).
2. El addon mira si algún miembro de tu guild ha publicado allí en los últimos minutos. Esa información viaja por el canal oculto de addons de la guild, sin servidor externo.
3. Si la zona está libre, aparece un botón pequeño: **"Reclutar en Tanaris"**.
4. Al pulsarlo, el mensaje sale por el canal General de la zona y el addon avisa al resto de la guild. Al resto se le oculta el botón para esa zona hasta que pase el cooldown.

¿Por qué hace falta el clic? Blizzard no deja que un addon escriba en canales públicos sin una acción tuya (clic o tecla). Es una protección contra bots de spam, así que el addon nunca publica solo.

No aparece en mazmorras, banda, campos de batalla ni arenas, ni durante el combate.

## Instalación

Copia la carpeta `GuildHerald` en:

```
World of Warcraft\_forever_\Interface\AddOns\
```

Después **cierra el juego del todo y vuelve a abrirlo**: un addon nuevo no se carga con `/reload`.

Para que el cooldown compartido funcione, los demás miembros de la guild también tienen que instalarlo.

## Ventana de configuración

Escribe `/herald` (sin nada más) o haz **Ctrl + clic** en el botón para abrirla. Desde ahí puedes:

- Ver y editar el mensaje de reclutamiento de tu guild, con contador de caracteres (máximo 255).
- Guardar, ver una vista previa en tu chat o volver al mensaje por defecto.
- Activar o desactivar el addon y bloquear el botón.
- Cambiar el cooldown por zona (1 a 60 minutos).
- Elegir idioma: automático (el del cliente), español, inglés o portugués.
- Devolver el botón a su posición inicial.

El fondo lleva el logo de GG Forge y en la esquina inferior derecha aparece "Desarrollado por GG Forge". Al pulsarlo se muestra el enlace a https://gg-forge.com seleccionado para copiarlo con Ctrl+C: WoW no deja que un addon abra el navegador.

## Comandos

| Comando | Qué hace |
|---|---|
| `/herald` | Abre o cierra la ventana de configuración. |
| `/herald msg <texto>` | Cambia el mensaje de reclutamiento de tu guild (máximo 255 caracteres). |
| `/herald cd <minutos>` | Cooldown por zona, de 1 a 60 (5 por defecto). |
| `/herald on` / `off` | Activa o desactiva el addon. |
| `/herald status` | Zonas en cooldown, quién publicó y hace cuánto. |
| `/herald preview` | Muestra el mensaje solo a ti. |
| `/herald lock` / `unlock` | Bloquea el botón. Desbloqueado, se mueve con Shift + arrastrar. |
| `/herald reset` | Reinicia la posición del botón y el historial. |
| `/herald minimap` | Muestra u oculta el icono del minimapa. |

`/gherald` funciona igual que `/herald`.

El botón: clic izquierdo publica, clic derecho lo oculta hasta la siguiente zona, Ctrl + clic abre la configuración, Shift + arrastrar lo mueve. También puedes asignar una tecla en **Opciones > Atajos de teclado > AddOns > GuildHerald**.

El mensaje y el cooldown se guardan por guild, así que un personaje en otra guild tiene los suyos. Si tu guild no ha puesto mensaje, se usa uno genérico que recluta para el core de raid con el nombre de la guild, en el idioma elegido. El carácter `|` se cambia por `/`, porque el chat lo rechaza.

## Icono del minimapa

El addon registra su icono con LibDBIcon, la librería estándar de iconos de minimapa. Así lo recogen los agrupadores como MinimapButtonButton. Clic abre la configuración y clic derecho activa o desactiva el addon.

## Ligero por diseño

- Sin bucles periódicos: cuando la zona está en cooldown, un único temporizador lo despierta justo cuando vence.
- La ventana de configuración se crea la primera vez que se abre, y el logo solo se carga en memoria mientras está abierta.
- Al cerrar sesión se borran del historial las zonas que ya no están en cooldown, así que el archivo guardado ocupa casi nada.
- Las librerías del minimapa (LibStub, LibDataBroker, LibDBIcon) se cargan una sola vez para todos los addons que las usan.
- Los mensajes de otros addons por el canal oculto se descartan con una sola comparación del prefijo.

Para ver lo que ocupa en tu juego:

```
/run UpdateAddOnMemoryUsage() print(GetAddOnMemoryUsage("GuildHerald"), "KB")
```

## Cómo probarlo en el juego

Con una persona:

1. Entra en una zona abierta (no capital ni instancia). Tras unos 2 segundos debe aparecer "Reclutar en <zona>".
2. `/herald preview` para ver el mensaje.
3. Pulsa el botón: el mensaje sale en General y el botón desaparece.
4. `/herald status` muestra la zona con tu nombre.
5. Cambia de zona: el botón vuelve a salir para la nueva zona. Vuelve a la primera: no sale hasta que pasen 5 minutos.
6. Entra en una BG o mazmorra: el botón no sale.

Con dos personas de la guild (A y B), las dos con el addon:

1. A y B en zonas distintas. A publica en su zona.
2. B entra en la zona de A: el botón **no** debe salir. `/herald status` en B muestra la zona con el nombre de A.
3. Pasados 5 minutos, el botón vuelve a salir para B.
4. B hace `/reload` o reconecta dentro de los 5 minutos: a los ~5 segundos pide el estado a la guild y sigue sin mostrar el botón en la zona de A.
5. A y B en la misma zona libre: cuando uno publica, al otro se le oculta el botón en un momento.

## Protocolo

Prefijo de addon `GHERALD`, canal `GUILD`:

- `P|mapID|timestamp|versión` - alguien publicó en esa zona.
- `Q` - un miembro recién conectado pide el estado.
- `S|mapID:timestamp:nombre,...` - respuesta con las zonas en cooldown. Responde un solo miembro: cada uno espera de 1 a 4 segundos al azar y no responde si ya lo hizo otro.

Las zonas se identifican por el `mapID` del mapa de zona, así que funciona aunque los miembros jueguen con el cliente en idiomas distintos. Si dos miembros publican casi a la vez, queda el aviso con el timestamp más bajo. Si los dos pulsan en el mismo segundo, antes de que llegue el aviso del otro, los dos mensajes salen: el addon no puede esperar a confirmar, porque el permiso del clic se pierde si espera.

## Licencia

MIT. Ver [LICENSE](LICENSE).
