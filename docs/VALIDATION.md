# Fury evidence and discrepancy log

## Initial comparison · 16 December 2026

| Evidence | Arms / Fury / Prot | Spearing Strike | Enrage | Interpretation |
|---|---|---|---|---|
| [Published raid build](https://talentsforever.com/warrior/raid/course/raid-builds) | 17/34/0 | absent | 4 | Example fixture only |
| [WoWSims preset](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/ui/specs/warrior/dps/presets.ts) | 18/33/0 | learned | 3 | Theoretical fixture, APL rows 15–16 |
| [Rendbot War armory](https://armorywowforever.com/c/forever/us/pvp/Rendbot-War), snapshot Dec 15 at 20:51 UTC | 18/33/0 | unknown | unknown | Dual wield, High Order Skyborne. Snapshot does not establish a raid loadout. |

The [pinned talent tree](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/ui/sim/talents/trees/warrior.json) maps Arms digit 9 to Spearing Strike and Fury digit 8 to Enrage. The examples differ by one point. No rule may infer either rank from totals alone. The extra button already exists in the pinned preset.

## Warcraft Logs · 2026-12-16

**Patch boundary.** B4, B8, B9 and G19 predate the December 15 Spearing Strike change. Exclude them from post-buff usage estimates. Verify G5 against regional deployment before pooling it with later fights. These logs cannot establish the value of the new generator or why a player skipped it. See [cycle experiment](CYCLE.md).

The selected ranking pages were Hyjal Summit, Damage, Warriors, all regions. Take the first 20 rows marked Fury, preserving DPS order and skipping Arms. These are encounter entries, potentially overlapping players. The first 100 Warrior rows provide a sensitivity check. Rankings are dynamic.

| Encounter | First 20 Fury: 17/34/0 | 18/33/0 | Other | All Fury in first 100 Warrior rows: 17/34/0, 18/33/0, other |
|---|---:|---:|---:|---|
| [Bandalar](https://forever.warcraftlogs.com/zone/rankings/3002?class=Warrior&boss=3337) | 14 | 3 | 3 | 75, 12, 10 |
| [Old Gloomlurker](https://forever.warcraftlogs.com/zone/rankings/3002?class=Warrior&boss=3338) | 17 | 2 | 1 | 70, 17, 9 |

The leading Fury result on each board used 17/34/0. Selection frequency is not a controlled comparison of damage. Keep 18/33/0 as the development case with the additional button and 17/34/0 as an equally supported regression case. Never infer talent ownership from totals.

### All five 18/33/0 entries in those top twenties

Report links below identify the fight. Select the corresponding Warrior using the displayed Warrior rank at collection, date, DPS and duration. No character IDs stored. Counts use successful Cast rows for the named abilities, except the final row which uses the Casts table. HS and Cleave are recorded uses, not queue timestamps. The encounter split comes from the rankings. Only B8's Spearing Strike 1/1 was explicitly checked in the fight summary, and B9 and G5 demonstrate it by casting. Zero casts alone cannot establish talent ownership.

| Fight / Warrior rank | Dec | DPS | Time | WW | BT | HS | Cleave | Execute | Battle entries | Spearing Strike |
|---|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|
| [B4](https://forever.warcraftlogs.com/reports/hQtPmJvqZcRK3drH?fight=1&type=casts) | 13 | 1311.7 | 2:37 | 15 | 18 | 26 | 29 | 17 | 0 | 0 |
| [B8](https://forever.warcraftlogs.com/reports/qLMCzXfnkFtmJZ6d?fight=1&type=casts) | 10 | 1291.9 | 2:33 | 15 | 15 | 35 | 25 | 13 | 3 | 0 |
| [B9](https://forever.warcraftlogs.com/reports/4TKLgJy39WGhXcbf?fight=1&type=casts) | 16 | 1286.0 | 2:13 | 13 | 16 | 28 | 16 | 13 | 1 | 1 |
| [G5](https://forever.warcraftlogs.com/reports/rtRLV3ZCDafYqQvH?fight=7&type=casts) | 16 | 1134.9 | 1:39 | 10 | 10 | 14 | 1 | 11 | 8 | 2 |
| [G19](https://forever.warcraftlogs.com/reports/42ZxT8KzWfjPaYhL?fight=34&type=casts) | 14 | 1018.0 | 2:43 | 15 | 17 | 38 | 0 | 15 | 7 | 0 |

B8's fight summary overrides the character profile showing 11/40/0. B8 returned to Battle for Rend once and Overpower twice. Its 178 total table entries yielded 177 simple timestamped Cast rows, so use the named table counts and avoid claims about every event. G19's events view failed. The two attempted 17/34/0 controls did not yield usable timelines before HTTP 429. No matched rotation or race-adjusted comparison is available.

### Observed sequences and implications for the [pinned APL](APL.md)

Seconds from pull. These are selected actions in order. Other action types can intervene.

| Kill | Battle | Preceding actions in Battle | Spearing Strike | Berserker | Next WW | Next BT |
|---|---:|---|---:|---:|---:|---:|
| B9 | 73.506 | Overpower 74.133, BT 75.632 | 77.141 | 78.075 | 80.871 | 82.368 |
| G5 | 13.541 | Rend 13.855, Hamstring 15.526 | 17.030 | 17.325 | 18.869 | 20.355 |
| G5 | 47.350 | Overpower 47.847 | 49.337 | 49.677 | 52.849 | unverified |

- **Rows 14–16.** All three spears occurred during an existing Battle window. None immediately followed entry as the first attack. This is consistent with direct use in Battle. The logs do not establish whether the dedicated swap predicate ever passed, why a player swapped, or whether delaying a core skill was profitable. Preserve the dedicated swap as a separate simulation hypothesis. Compare opportunistic use with dedicated swaps and no spear under matched rage, retention, enemy type, GCD and cooldown state.
- **Rows 17–21.** WW preceded BT on three of four observed openers. B4 used BT at 4.256 then WW at 8.274. Readiness at the decision point is unknown. All three Bandalar players used both queue styles, with first Cleaves between 27.421 and 30.831 s. Gloomlurker had zero or one Cleave. Treat these as cleave-heavy versus mostly single-target behavior, without inferring the exact target count or a rage threshold. Manual modes must be switchable mid-fight.
- **Execute.** Using first Execute as a phase proxy, four timelines show 54 Executes, two subsequent Whirlwinds and zero subsequent Bloodthirsts. On B8, Battle 136.360 → Overpower 137.036 → Execute 138.528 → Berserker 138.959. Preserve reactive checks through Execute and test for target changes. This proxy cannot establish health, range or target identity.
- **No runtime change.** Before changing recommendations, verify resource samples, stance loss, movement, actual cooldown modifiers, target eligibility, raid assignments and proc windows. Match 17/34 controls and include additional players and bosses. Neither top parses nor cast gaps measure the counterfactual DPS of delaying an ability.

## How to compare logs

1. Record public report, fight ID, actor, date, partition, encounter, duration, percentile, race, weapons, talents, buffs, target count and assigned debuffs. Match top parses with comparable kills, including more than one player per build. Separate single-target and adds, execute and normal phases, downtime and immunity.
2. Align casts, aura changes and resources on pull time. Inspect Battle → Spearing Strike → Berserker, Overpower, Rend, Whirlwind vs Bloodthirst when both available, and Execute windows. Separate next-swing hits from queue decisions. Mark unobservable inputs unknown. Never infer queue time from a hit or a missing cast from absent damage alone.
3. For each discrepancy record timestamps, APL row, observed action, eligible opportunities, matched examples, confounders and confidence. Compare Spearing Strike use on Giants/Dragonkin and other targets. Separate racial effects from class behavior.
4. Replay repeatable differences with offline fixtures before changing defaults. A high parse alone cannot establish that the choice caused higher DPS.

## 0.4.0 offline stress grid

3,648 equally weighted synthetic Mono decisions. Rage 30–105, HS cost 15 from the first idle sample, max 105, MH at 500/1100 ms, OH at 300/900/1700 ms then every 1800 ms. One spend at 1500 ms and optionally another at 3000 ms, 25 and 30 in either order. Assume normal gains 12/6, 10% or 25% avoidance, 20% each double and three-quarter gain, otherwise normal. No refunds or cancellation. The 390 ms buffer and 5% risk tolerance are trial parameters.

| Isolated rule | Queues | Mean probability of any unfunded spend |
|---|---:|---:|
| At least 40 | 3168 | 17.232% |
| Above 65 | 1920 | 4.137% |
| Forecast | 2436 | 3.950% |

The grid includes unavoidable shortfalls. These thresholds isolate one decision and omit the simulator's other rules. The forecast uses the same assumptions as the evaluator. Neither live accuracy nor a DPS advantage follows. Calibrate on separate data before changing live priorities.
