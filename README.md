# Census and Excise

*"Ahhh yes, we've been expecting you..."*

**A passive, 100% organic realm demographics observatory for World of Warcraft: Forever (`1.60.1`). Zero `/who` spam, zero `COMBAT_LOG_EVENT_UNFILTERED`, zero external libraries.**

Unlike old-school census addons that hammer `/who`, **Census and Excise** quietly records only the real players you physically cross paths with in towns, roads, dungeons, contested zones, and Battlegrounds—so your charts mirror the actual living population around you.

**Links:** [CurseForge](https://www.curseforge.com/wow/addons/census-and-excise) · [GitHub](https://github.com/sodamonster01/censusandexcise) · [Patreon](https://www.patreon.com/Vaehl)

## Features
- **Modular Breaker Panel (Top-Right Gear Icon / `/census breakers` / `Esc -> Options -> AddOns`):** Fully modular — toggle modules ON (green) or OFF (grey) immediately (Minimap Icon, Unit Tooltip Footnotes, live **Shift-Only Tooltips**, Passive World Scanning, Battleground Clipboard, Level Growth Tracking, Guild Charter Tracking, opt-in **Login Chat Banner**) with hover descriptions plus **`ALL ON`**, **`MINIMAL`**, **`DEFAULTS`**, and **`RESET POS`** controls. Quiet on login by default.
- **Visual Demographics (`DEMOGRAPHICS` tab):**
  - **Class Distribution** horizontal bar chart in official class colors (hover for average level & top race).
  - **Race Distribution** horizontal bar chart supporting custom Forever races (hover for average level & gender split).
  - **Level Bell-Curve Histogram** (`1-9`, `10-19`, `20-29`, `30-39`, `40-49`, `50-59`, `60`) with Average & Median Level KPIs—watch your server's leveling wave shift rightward over time.
  - Filter cleanly by **Faction (`ALL | ALLIANCE | HORDE`)** and **Scope (`ALL ZONES | THIS ZONE`)**.
  - **L500** compares race/class combinations in the 500 most recently seen stored characters with older stored records, after applying the same filters to both groups. It shows sample sizes and differences in percentage points; these sightings are not a representative realm sample. Records without usable timestamps are excluded, and ties at the cutoff are broken by stored key. Percentages exclude records without a known race and class.
  - **ZONE 24H** counts distinct stored characters recorded in your current zone during the past 24 hours, with Alliance, Horde, and unknown-faction counts based on their latest stored faction. It always includes both factions, independent of chart filters. The zone is yours at capture; group or battleground scoreboard members may be elsewhere. These are recorded sightings, not players currently present or a representative population. Older zone histories lack timestamps except for a record's last known zone, so counts can be incomplete. New per-zone timestamps retain up to 32 recent zones per character and are pruned on their next sighting.
- **Guild Charters (`GUILD CHARTERS` tab):** Ranked leaderboard of active guilds encountered in the wild (unique members seen, total sightings, average level, top class, common zones, and member roster tooltip).
- **Familiar Faces & Growth Tracking (`CITIZENS` tab):** Searchable registry of every cataloged player, sorted by `FAMILIAR`, `RECENT`, `GROWTH` (highlights players you watched level up, e.g. `L29->L38`), or `LEVEL`.
- **Zone Demographics (`ZONES` tab):** Unique citizens per zone with Alliance vs. Horde proportion bars, average level, top class, and largest local guild.
- **Passive Battleground Clipboard (`UPDATE_BATTLEFIELD_SCORE`):** Automatically requests and catalogs Horde & Alliance players encountered inside live Battlegrounds (faction, class, custom Forever races, cross-realm safe) without polluting level bell curves.
- **Unit Tooltip Footnotes (Optional `TIPS: ON`):** Out-of-combat safe 1-line note showing how many times you've met a player and whether they've leveled up since you first crossed paths.
- **Unlimited Packed & Indexed Storage (Schema v2):** Zero citizen cap — compacts each citizen into a single dictionary-interned string (~80–90 B/player, ~8× smaller on disk and 25× fewer Lua table nodes on `/reload`) paired with a materialized incremental index for instant O(1) Demographics, Guild Charters, Zone Breakdown, `ZONE 24H`, and unit tooltip lookups. Migrates existing databases automatically with zero data loss.
- **Circular Minimap Button (`CEN`):** Sits cleanly on the minimap ring alongside **Azeroth Meteorology (`AM`)**, **Vigilance (`VIG`)**, and **Chronometry (`CHR`)**.

## Slash Commands
- `/census` (or `/excise`, `/ce`) — Toggle the Imperial Field Registry
- `/census charts | guilds | citizens | zones` — Open a specific tab
- `/census stats | reindex` — Print a quick demographic summary or rebuild the materialized index
- `/census tips | minimap | reset` — Toggle unit tooltip notes, minimap icon, or reset positions

## Quick Start
1. Install via [CurseForge](https://www.curseforge.com/wow/addons/census-and-excise) or copy the `CensusAndExcise` folder from [GitHub](https://github.com/sodamonster01/censusandexcise) into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Enable **Census and Excise** at Character Select.
3. Click the circular **`CEN`** icon on the minimap ring or run `/census`.

## The Forever Zero-Library Suite
All four addons are 100% standalone, zero-library, zero-CLEU, and share a unified circular minimap ring (`AM` · `VIG` · `CHR` · `CEN`) with optional read-only cross-addon synergies:

| Addon | Focus | Links |
| :--- | :--- | :--- |
| **Azeroth Meteorology** | AH economy, DE snipes, craft profit, gathering pins & live Farm Heatmap | [CurseForge](https://www.curseforge.com/wow/addons/azeroth-meteorology) · [GitHub](https://github.com/sodamonster01/BetaSoul) |
| **Vigilance** | Zero-CLEU World PvP radar, Grudge Book, Rival map pins & BG forecast | [CurseForge](https://www.curseforge.com/wow/addons/vigilance) · [GitHub](https://github.com/sodamonster01/Vigilance) |
| **Chronometry** | Flight/boat router, cross-alt FP matrix, tempo tracker & AM Farm Hotspots | [CurseForge](https://www.curseforge.com/wow/addons/chronometry) · [GitHub](https://github.com/sodamonster01/Chronometry) |
| **Census and Excise** | Passive organic realm demographics, guild charters & BG roster clipboard | [CurseForge](https://www.curseforge.com/wow/addons/census-and-excise) · [GitHub](https://github.com/sodamonster01/censusandexcise) |

## Support
Every addon in the Forever suite is **100% free and open source** — no paywalls, no locked features, and no in-game nags. If **Census and Excise** brings your realm's story to life and you'd like to fuel ongoing development across all four addons:

- **Patreon:** https://www.patreon.com/Vaehl

## Credits & Authors
**Authors:** **Vaehl & Vane (Gemini)**

Designed, directed, and field-tested by **Vaehl**, and co-authored in collaboration with **Vane** (Google Gemini / Antigravity).
