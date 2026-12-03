# Hunter's HUD

A HUD mod for [Rotwood](https://store.steampowered.com/app/2015270/Rotwood/) that puts your weapon state right above your character, so you can keep your eyes on the fight instead of the corner of the screen.

It only draws UI. It does not change damage, enemies or saves, and your co-op partners do not need it.

## Features

**Per weapon**
- **Greatsword** – Meter as pips, heavy combo level, which pips your next Heavy spends, perfect guard feedback, and counters for the Berserk, Sword Plant and guard variants.
- **Cannon** – shots as pips (Focus shots and mines marked), a timing bar for the fast reload and other planted actions, overheat countdown.
- **Bow** – draw timing bar with the Focus zone, Hypershot and Skillshot.
- **Striker** – balls as pips, the Focus window after a catch, juggle counter.
- **Hammer** – charge bar for charged Heavies, spin counter.

**All weapons**
- Dodge bar for your invincible frames, and a "DODGED!" pop on a perfect dodge.
- Low health glow.
- Skill row: stocks, active time and cooldown, "primed" state, and a charge bar for hold-to-charge skills.
- The name of each attack as you perform it.
- A combo list for your current weapon in the pause screen, shown with your own keybinds.
- Fades out when you are idle.

## Install

1. Download [`customcommands.lua`](https://github.com/MvdLanden/hunters-hud/raw/main/customcommands.lua) (right-click > Save link as).
2. Close Rotwood.
3. Press `Win+R`, paste `%APPDATA%\Klei\Rotwood` and press Enter. Open the folder named `steam-<a long number>`.
4. Copy `customcommands.lua` into that folder (next to `client_log.txt`). If a `customcommands.lua` is already there, back it up first.
5. In Steam: right-click Rotwood > Properties > Launch Options, and add `-enable_customcommands`.
6. Start the game.

## Settings

Open the pause screen and press the **Hunter's HUD** button (bottom left). Tick or untick each feature; changes apply immediately and are remembered between sessions.

Positions and sizes are in the `CONFIG` block at the top of `customcommands.lua`.

## Uninstall

Delete `customcommands.lua`, or remove `-enable_customcommands` from the launch options. Nothing else is changed.

## Good to know

- This is an unofficial mod. It uses the game's built-in custom commands file, which Klei mentions in `data/scripts_readme.txt`.
- Rotwood has no official mod support. Klei only gives technical support for the unmodified game, so use this at your own risk and remove the mod before reporting a bug to Klei.
- A game update can break it. If something looks wrong, remove the file and the game is back to normal.
- Errors are written to `client_log.txt` in the same folder; search for `WeaponOverhead`.
- A `customcommands.lua` file runs as part of the game, so only install one from a source you trust. The full source is in this repository.
- Found a bug? Open an [issue](https://github.com/MvdLanden/hunters-hud/issues) and attach the `WeaponOverhead` lines from your log.

## Disclaimer

Not affiliated with or endorsed by Klei Entertainment. Rotwood is a trademark of Klei Entertainment.
