# GuildHerald

[English](README.md) · **Español**

Addon de World of Warcraft Forever para reclutar en el canal General de cada zona con **un clic**, sin que la guild repita el mensaje: el cooldown por zona (10 minutos como mínimo) es compartido entre todos los miembros que llevan el addon.

Hecho por **GG Forge**. Gratis y de código abierto (licencia MIT).

Descárgalo en [CurseForge](https://www.curseforge.com/wow/addons/guildherald) o [Wago](https://addons.wago.io/addons/guildherald).

| Pestaña General | Pestaña Susurros |
| --- | --- |
| ![Pestaña General](docs/screenshots/general.png) | ![Pestaña Susurros](docs/screenshots/whispers.png) |

## Cómo funciona

1. Entras en una zona (por ejemplo, Tanaris).
2. El addon mira si algún miembro de tu guild ha publicado allí en los últimos minutos. Esa información viaja por el canal oculto de addons de la guild, sin servidor externo.
3. Si la zona está libre, aparece un botón pequeño: **"Reclutar en Tanaris"**.
4. Al pulsarlo, el mensaje sale por el canal General de la zona y el addon avisa al resto de la guild. Al resto se le oculta el botón para esa zona hasta que pase el cooldown.

### Turnos de uno en uno

Si hay varios miembros de la guild con el addon en la misma zona, el botón no les sale a todos a la vez: le sale a uno solo. Si en 30 segundos no publica, el turno pasa al siguiente, y así en rueda. En los últimos 3 segundos de cada turno el botón se oculta, para que una publicación hecha justo al final llegue a los demás antes de que empiece el turno siguiente. Así no salen varios mensajes de la misma guild a la vez. Las guilds distintas no se afectan entre sí.

Cada addon avisa en secreto a la guild de en qué zona está su jugador, por el canal oculto de addons (no aparece en ningún chat). Todos ordenan los nombres de la misma forma y llegan solos a la misma conclusión de a quién le toca, sin servidor. Si con la tecla asignada intentas publicar fuera de tu turno, el addon te dice a quién le toca.

Para que los turnos funcionen, todos tienen que tener la misma versión del addon.

¿Por qué hace falta el clic? Blizzard no deja que un addon escriba en canales públicos sin una acción tuya (clic o tecla). Es una protección contra bots de spam, así que el addon nunca publica solo.

No aparece en mazmorras, banda, campos de batalla ni arenas, ni durante el combate.

## Instalación

Instálalo con la app de CurseForge o de Wago, o descarga el zip de la última versión en CurseForge o Wago y descomprímelo en:

```
World of Warcraft\_forever_\Interface\AddOns\
```

Debe quedar la carpeta `AddOns\GuildHerald` con el archivo `GuildHerald.toc` dentro.

Después **cierra el juego del todo y vuelve a abrirlo**: un addon nuevo no se carga con `/reload`.

Para que el cooldown compartido funcione, los demás miembros de la guild también tienen que instalarlo.

## Mensaje y cooldown

- **El mensaje es personal:** cada jugador escribe el suyo en la ventana y se guarda solo en su ordenador. Si no ha escrito ninguno, se usa uno genérico que recluta para PvE y PvP con el nombre de la guild.
- **El cooldown es de la guild:** solo el GM y los oficiales (los dos rangos más altos) pueden cambiarlo. Al guardarlo, llega a toda la guild por el canal oculto de addons, y quien se conecta más tarde lo recibe al entrar. Al resto, la barra le sale bloqueada.
- El addon comprueba con la lista de la guild que quien envía el cooldown tiene rango de oficial, así que nadie más puede cambiarlo.
- El cooldown mínimo es de 10 minutos y no se puede bajar, para no llenar los canales. Además, cada publicación lleva oculto el cooldown de quien la hizo, y el resto lo respeta aunque tenga otro valor.

Cada guild tiene su propia configuración, así que un personaje en otra guild tiene la suya.

## Reclutamiento por susurro

Viene **desactivado**. Se activa en la pestaña **Susurros** de la ventana de configuración.

- El addon va apuntando a los jugadores cercanos de tu facción **sin guild**: los que ves con placa de nombre, tu objetivo y el que tienes bajo el ratón. Solo lo hace mientras la función está activada, y no en campos de batalla ni arenas.
- **Para reclutar en otra zona**, haz tú mismo una búsqueda `/who`, por ejemplo `/who 60 Tanaris`. Los jugadores sin guild que salgan en el resultado se añaden a la lista. El addon nunca busca por su cuenta: solo lee lo que el juego ya te ha devuelto.
- Filtros: nivel mínimo (60 por defecto) y las clases que te interesen.
- Aparece un segundo botón, "Susurrar a <nombre> (n)". **Cada clic envía un solo susurro**: el addon nunca susurra por su cuenta. Clic derecho salta al siguiente, Ctrl + clic abre los ajustes y Shift + arrastrar lo mueve. También se puede asignar una tecla.
- El mensaje del susurro es personal y distinto al de General.
- Límites anti-spam, que no se pueden cambiar:
  - 20 segundos entre susurros.
  - Máximo 99 cada 12 horas: cada susurro deja de contar 12 horas después de enviarlo. Si el jugador ya no está conectado, el susurro no cuenta ni se comparte con la guild, y puedes susurrar al siguiente sin esperar. Al llegar al tope, el botón se oculta y el addon deja de buscar jugadores hasta que tu susurro más antiguo cumple 12 horas; te dice cuánto falta.
  - Nunca dos veces a la misma persona en 30 días, **contando a toda la guild**: cada susurro se avisa en secreto al resto de miembros con el addon, y quien se conecta pide lo que se perdió.
- Los jugadores vistos hace más de 30 minutos salen de la lista, y la lista no pasa de 200 jugadores.

Los susurros masivos pueden acabar en denuncias y en que el juego silencie la cuenta, así que estos límites protegen a quien usa el addon.

## Ventana de configuración

Escribe `/herald`, haz clic en el icono del minimapa o haz **Ctrl + clic** en el botón para abrirla. Tiene dos pestañas: **General**, para el mensaje de General, y **Susurros**, para el reclutamiento por susurro. En General puedes:

- Ver y editar el mensaje de reclutamiento de tu guild, con contador de caracteres (máximo 255).
- Guardar, ver una vista previa en tu chat o volver al mensaje por defecto.
- Activar o desactivar el addon y bloquear el botón.
- Cambiar el cooldown por zona (5 a 60 minutos).
- Elegir idioma: automático (el del cliente), español, inglés o portugués.
- Mostrar u ocultar el icono del minimapa.
- Devolver el botón a su posición inicial.
- Ver qué zonas están en cooldown, quién publicó y hace cuánto.

El fondo lleva el logo de GG Forge y en la esquina inferior derecha aparece "Desarrollado por GG Forge". Al pulsarlo se muestra el enlace a https://gg-forge.com seleccionado para copiarlo con Ctrl+C: WoW no deja que un addon abra el navegador.

## Comando

Solo hay uno: `/herald` abre o cierra la ventana de configuración. Todo lo demás se hace desde la ventana.

El botón: clic izquierdo publica, clic derecho lo oculta hasta la siguiente zona, Ctrl + clic abre la configuración, Shift + arrastrar lo mueve. También puedes asignar una tecla para publicar en **Opciones > Atajos de teclado > AddOns > GuildHerald**.

Si tu guild no ha puesto mensaje, se usa uno genérico que recluta para PvE y PvP con el nombre de la guild, en el idioma elegido. El carácter `|` se cambia por `/`, porque el chat lo rechaza.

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
2. En la ventana (`/herald`), pulsa Vista previa para ver el mensaje.
3. Pulsa el botón: el mensaje sale en General y el botón desaparece.
4. Abre la ventana: en "Zonas en cooldown" aparece la zona con tu nombre.
5. Cambia de zona: el botón vuelve a salir para la nueva zona. Vuelve a la primera: no sale hasta que pasen 10 minutos.
6. Entra en una BG o mazmorra: el botón no sale.

Con dos personas de la guild (A y B), las dos con el addon:

1. A y B en zonas distintas. A publica en su zona.
2. B entra en la zona de A: el botón **no** debe salir. En la ventana de B, "Zonas en cooldown" muestra la zona con el nombre de A.
3. Pasados 10 minutos, el botón vuelve a salir para B.
4. B hace `/reload` o reconecta dentro de los 10 minutos: a los ~5 segundos pide el estado a la guild y sigue sin mostrar el botón en la zona de A.
5. A y B en la misma zona libre: cuando uno publica, al otro se le oculta el botón en un momento.

Turnos (hacen falta 3 o más personas de la guild en la misma zona libre):

1. Solo 2 ven el botón.
2. Si no publican, a los 30 segundos se les oculta y les sale a los 2 siguientes.
3. Si uno sale de la zona, el reparto se recalcula para los que quedan.

## Protocolo

Prefijo de addon `GHERALD`, canal `GUILD`:

- `Z|mapID` - en qué zona está el jugador (0 si está en una instancia o tiene el addon desactivado). Se envía al cambiar de zona y cuando alguien se conecta.
- `P|mapID|timestamp|versión|cooldown` - alguien publicó en esa zona.
- `C|fecha|minutos` - cooldown de la guild fijado por un oficial.
- `Q` - un miembro recién conectado pide el estado. Todos responden con su `Z`.
- `S|mapID:timestamp:nombre:cooldown,...` - respuesta con las zonas en cooldown, seguida del cooldown de la guild. Responde un solo miembro: cada uno espera de 1 a 4 segundos al azar y no responde si ya lo hizo otro.
- `W|nombre:hora` - un miembro acaba de susurrar a ese jugador. La hora va en horas desde 1970 para que el mensaje sea corto.
- `WQ|hora` - un miembro con los susurros activados se conecta y pide los susurros que se perdió desde esa hora.
- `WS|nombre:hora,...` - respuesta, de un solo miembro y con el mismo sorteo que `S`. Si la lista es larga va en varios mensajes, uno por segundo.

Las zonas se identifican por el `mapID` del mapa de zona, así que funciona aunque los miembros jueguen con el cliente en idiomas distintos. Si dos miembros publican casi a la vez, queda el aviso con el timestamp más bajo. Con los turnos, eso solo puede pasar entre los 2 que tienen el turno en ese momento.

## Licencia

MIT. Ver [LICENSE](LICENSE).
