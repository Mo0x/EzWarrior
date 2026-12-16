# Fury evidence and discrepancy log

## Initial comparison · 16 December 2026

| Evidence | Arms / Fury / Prot | Spearing Strike | Enrage | Interpretation |
|---|---|---|---|---|
| [Published raid build](https://talentsforever.com/warrior/raid/course/raid-builds) | 17/34/0 | absent | 4 | Example fixture only |
| [WoWSims preset](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/ui/specs/warrior/dps/presets.ts) | 18/33/0 | learned | 3 | Theoretical fixture, APL rows 15–16 |
| [Rendbot War armory](https://armorywowforever.com/c/forever/us/pvp/Rendbot-War), snapshot Dec 15 at 20:51 UTC | 18/33/0 | unknown | unknown | Dual wield, High Order Skyborne. Snapshot does not establish a raid loadout. |

The [pinned talent tree](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/ui/sim/talents/trees/warrior.json) maps Arms digit 9 to Spearing Strike and Fury digit 8 to Enrage. The examples differ by one point. No rule may infer either rank from totals alone. The extra button already exists in the pinned preset.

[Warcraft Logs profile](https://forever.warcraftlogs.com/character/us/pvp/rendbot%20war) required human verification. No cast timelines, rankings or fight-specific talent selections were verified. No live priority discrepancy established. Keep the [APL](APL.md) unchanged pending evidence.

## How to compare logs

1. Record public report, fight ID, actor, date, partition, encounter, duration, percentile, race, weapons, talents, buffs, target count and assigned debuffs. Match top parses with comparable kills, including more than one player per build. Separate single-target and adds, execute and normal phases, downtime and immunity.
2. Align casts, aura changes and resources on pull time. Inspect Battle → Spearing Strike → Berserker, Overpower, Rend, Whirlwind vs Bloodthirst when both available, and Execute windows. Separate next-swing hits from queue decisions. Mark unobservable inputs unknown. Never infer queue time from a hit or a missing cast from absent damage alone.
3. For each discrepancy record timestamps, APL row, observed action, eligible opportunities, matched examples, confounders and confidence. Compare Spearing Strike use on Giants/Dragonkin and other targets. Separate racial effects from class behavior.
4. Replay repeatable differences with offline fixtures before changing defaults. A high parse alone cannot establish that the choice caused higher DPS.
