# GuildHerald 1.0.9

- Whisper recruiting never whispers a guildmate or someone in your group: it checks the guild roster, which is complete even when the game has not yet sent a player's guild (far away or dead). Before, a guildmate could get the recruiting whisper.

# GuildHerald 1.0.8

- Turns are now one player at a time instead of two, so two guildmates can no longer post in General at the same moment.
- The button hides in the last 3 seconds of each turn, so a post made right at the end reaches the others before the next turn starts.

# GuildHerald 1.0.7

- Whisper limit: 99 every 12 hours instead of 99 a day. Each whisper stops counting 12 hours after it was sent, so the limit frees up little by little instead of all at once at midnight. When you reach it, the addon tells you how long until the next whisper.

# GuildHerald 1.0.6

- Fixed: after posting to General, 1.0.5 could say the channel had not taken the message even though it went out, so the zone did not go on cooldown. The addon now recognizes your own message by your character, even when the game shows your name with the realm.
- Fixed: your own hidden guild messages are ignored again on clients that add the realm to names, so you are not counted twice in a zone's turns.

# GuildHerald 1.0.5

- The minimum cooldown per zone goes up from 5 to 10 minutes, so General channels see the guild's message less often. Guilds that had it below 10 minutes now use 10.
- Fixed: a post to General only counts once the game shows it in the channel. If the server refuses it (for example "You are not on channel 1") or it never shows up, the zone stays free, the guild is not told it was covered, and the addon tells you to try again.

# GuildHerald 1.0.4

- Fixed: no more "attempt to compare a secret string value" errors in combat or dungeons. Players whose data the game keeps hidden there are simply skipped.

# GuildHerald 1.0.3

- Half the download size: smaller logo and icon, and the Lua files ship without comments.
- The two tabs of the settings window now share the same widgets, with no change in behavior.

# GuildHerald 1.0.2

- When you reach the daily limit of 99 whispers, the whisper button hides and the addon stops looking for players until the next day, instead of showing a disabled button.

# GuildHerald 1.0.1

- Fixed: the "Zones on cooldown" list and the whisper button now switch language right away when you change it in the settings.

# GuildHerald 1.0.0

First public release, for World of Warcraft Forever.

- One-click recruiting post to each zone's General channel, with a per-zone cooldown shared by the whole guild (5 to 60 minutes, set by officers).
- Turns two players at a time when several guildmates are in the same zone.
- Personal recruiting message, editable in the settings window (`/herald`), in English, Spanish and Portuguese.
- Whisper recruiting, off by default: players without a guild from nameplates, target, mouseover and your own `/who` searches. One click per whisper, 20 seconds apart, at most 99 a day, never the same player twice in 30 days across the whole guild.
- Minimap icon compatible with minimap button bags.
