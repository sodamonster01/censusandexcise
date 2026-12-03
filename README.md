# Census and Excise

*"Ahhh yes, we've been expecting you..."*

A passive, 100% organic realm demographics observatory for **World of Warcraft: Forever** (`1.60.1`). Zero `/who` spam, zero `COMBAT_LOG_EVENT_UNFILTERED`, zero external libraries.

Unlike old-school census addons that hammer `/who`, **Census and Excise** quietly records only the real players you physically cross paths with in towns, roads, dungeons, and contested zones—so your charts mirror the actual living population you see around you.

## Features
- **Visual Demographics (`DEMOGRAPHICS` tab):**
  - **Class Distribution** horizontal bar chart in official class colors (hover for average level & top race).
  - **Race Distribution** horizontal bar chart (hover for average level & gender split).
  - **Level Bell-Curve Histogram** (`1-9`, `10-19`, `20-29`, `30-39`, `40-49`, `50-59`, `60`) with Average & Median Level KPIs—watch your server's leveling wave shift rightward over time!
  - Filter cleanly by **Faction (`ALL | ALLIANCE | HORDE`)** and **Scope (`ALL ZONES | THIS ZONE`)**.
- **Guild Charters (`GUILD CHARTERS` tab):** Ranked leaderboard of active guilds encountered in the wild (unique members seen, total sightings, average level, top class, common zones, and member roster tooltip).
- **Familiar Faces & Growth Tracking (`CITIZENS` tab):** Searchable registry of every cataloged player, sorted by `FAMILIAR`, `RECENT`, `GROWTH` (highlights players you watched level up, e.g. `L29->L38`!), or `LEVEL`.
- **Zone Demographics (`ZONES` tab):** Unique citizens per zone with Alliance vs. Horde proportion bars, average level, top class, and largest local guild.
- **Unit Tooltip Footnotes (Optional `TIPS: ON`):** Out-of-combat safe 1-line note showing how many times you've met a player and whether they've leveled up since you first crossed paths.
- **Circular Minimap Button (`CEN`):** Sits cleanly on the minimap ring alongside **Azeroth Meteorology (`AM`)**, **Vigilance (`VIG`)**, and **Chronometry (`CHR`)**.
- **Passive Battleground Clipboard (`UPDATE_BATTLEFIELD_SCORE`):** Automatically catalogs Horde and Alliance opponents encountered inside live Battlegrounds (faction, class, custom Forever races) without polluting level bell curves.

## Slash Commands
- `/census` (or `/excise`, `/ce`) — Toggle the Imperial Field Registry
- `/census charts | guilds | citizens | zones` — Open a specific tab
- `/census stats` — Print a quick demographic summary in chat
- `/census tips | minimap | reset` — Toggle unit tooltip notes, minimap icon, or reset positions

## Credits & Authors
**Authors:** **Vaehl & Vane (Gemini)**

Part of the zero-library Forever suite alongside [Azeroth Meteorology](https://github.com/sodamonster01/BetaSoul), [Vigilance](https://github.com/sodamonster01/Vigilance), and [Chronometry](https://github.com/sodamonster01/Chronometry).
