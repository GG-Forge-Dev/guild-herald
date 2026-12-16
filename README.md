# GuildHerald

**English** · [Español](README.es.md)

A free recruiting addon for **World of Warcraft Forever**. Post your guild's recruiting message to each zone's General channel with **one click**, without your guildmates repeating it: a per-zone cooldown (at least 10 minutes) is shared by every member who runs the addon.

Made by **[GG Forge](https://gg-forge.com/en/?ref=guildherald)**. Free and open source (MIT license).

Get it on [CurseForge](https://www.curseforge.com/wow/addons/guildherald) or [Wago](https://addons.wago.io/addons/guildherald).

| General tab | Whispers tab |
| --- | --- |
| ![General tab](docs/screenshots/general.png) | ![Whispers tab](docs/screenshots/whispers.png) |

## How it works

1. You enter a zone, for example Tanaris.
2. The addon checks whether a guildmate posted there in the last few minutes. That information travels through the guild's hidden addon channel, with no external server.
3. If the zone is free, a small button shows up: **"Recruit in Tanaris"**.
4. Click it and your message goes out on the zone's General channel. The rest of the guild is told, and their button stays hidden for that zone until the cooldown ends.

Why a click? Blizzard does not let addons write to public channels without an action from you (a click or a key press). It is an anti-spam protection, so GuildHerald never posts on its own.

It does not show up in dungeons, raids, battlegrounds, arenas or combat.

### Turns, one player at a time

When several guildmates with the addon are in the same zone, the button does not appear for all of them at once: it appears for only one. If they don't post within 30 seconds, the turn passes to the next one, and so on. In the last 3 seconds of each turn the button hides, so a post made right at the end reaches the others before the next turn starts. Every client sorts the names the same way and reaches the same answer on its own, so no server is needed. Different guilds never affect each other.

### Message and cooldown

- **The message is personal:** every player writes their own in the settings window. If you have not written one, a generic PvE and PvP recruiting message with your guild's name is used.
- **The cooldown is for the whole guild** and only the guild master and officers can change it, from 10 to 60 minutes. Nobody can go below 10 minutes, so channels never fill up with your guild's messages.

## Whisper recruiting

Off by default. Turn it on in the **Whispers** tab of the settings window.

- The addon lists players of your faction **without a guild**: the ones you see with a nameplate, your target and the one under your mouse.
- To recruit in another zone, run a `/who` search yourself, for example `/who 60 Tanaris`. Players without a guild in the result are added to the list. The addon never searches on its own; it only reads what the game already returned.
- Filters: minimum level (60 by default) and the classes you want.
- A second button appears, "Whisper Name (n)". **Each click sends exactly one whisper.** Right click skips, Ctrl + click opens the settings, Shift + drag moves it. You can also bind a key.
- Anti-spam limits that cannot be changed:
  - 20 seconds between whispers.
  - At most 99 every 12 hours: each whisper stops counting 12 hours after you sent it. If the player has logged off, the whisper does not count. Once you reach the limit, the button hides and the addon stops looking for players until your oldest whisper is 12 hours old; it tells you how long that is.
  - Never the same player twice in 30 days, **counting the whole guild**: each whisper is shared through the hidden addon channel, so two guildmates never whisper the same person.

Mass whispers can lead to reports and account silences, so these limits protect the people who use the addon.

## Settings window

Type `/herald`, click the minimap icon or Ctrl + click the button. It has two tabs:

- **General:** your recruiting message (with a 255-character counter), preview, enable or disable, lock the button, minimap icon, guild cooldown, language (automatic, English, Spanish or Portuguese) and the zones currently on cooldown.
- **Whispers:** the whisper recruiting settings above.

The minimap icon can be collected by minimap button bags such as MinimapButtonButton.

## Lightweight by design

- No timers running in the background: it only wakes up on game events.
- The settings window is created the first time you open it, and the logo is only loaded while it is open.
- Whisper scanning is not registered at all while the feature is off.
- Every list has a cap, and old data expires on its own.

## Installation

Install it with the CurseForge or Wago app, or download the zip of the latest version from CurseForge or Wago and extract it into:

```
World of Warcraft\_forever_\Interface\AddOns\
```

You should end up with `AddOns\GuildHerald\GuildHerald.toc`. Then **restart the game completely**: a new addon does not load with `/reload`.

For the shared cooldown and turns to work, your guildmates need the addon too, ideally the same version.

## Addon protocol

Prefix `GHERALD`, channel `GUILD`. Every message fits in 255 bytes.

- `Z|mapID` - the zone a player is in (0 in an instance or with the addon disabled).
- `P|mapID|timestamp|version|cooldown` - someone posted in that zone.
- `C|time|minutes` - guild cooldown set by an officer. Checked against the sender's guild rank.
- `Q` / `S|mapID:timestamp:name:cooldown,...` - state request when logging in, and the answer from one member.
- `W|name:hour` - a member just whispered that player.
- `WQ|hour` / `WS|name:hour,...` - a member with whispers on asks for what it missed, and one member answers.

## License

MIT. The embedded libraries keep their own licenses: see `Libs/THIRD_PARTY_NOTICES.txt`.
