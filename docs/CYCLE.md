# Fury cycle experiment · 16 December 2026

[Offline model](../experiments/Fury.lua) and [boundary cases](../tests/cycle.lua). No TOC entry. No automation. These experiments compare individual decisions and cannot estimate DPS.

## Two baselines

Use [MythicSim Quick Sim](https://mythicsim.com/wow-forever/sim) → Build a character → Warrior → Fury → Gnome → Advanced settings → Automatic (Arms or Fury) (standard) → Customise rotation. The December 16 builder showed 18/31/2 and [engine f4611f4](https://github.com/sage3648/mythicsim-forever-engine/commit/f4611f4d3a2198d8dd4c9f44add96e3a7750176e). These are displayed rules before character-specific filtering. The earlier saved custom draft is excluded. Select 18/33/0 explicitly for controlled trials. [Wowhead Forever Fury guide](https://www.wowhead.com/forever/guide/classes/warrior/fury/rotation-cooldowns-pve-dps), Babyhoof, Nov 29. Both assume maintenance and cooldown responsibilities beyond this experiment.

| Decision | Stock editor | Wowhead | Starting hypothesis |
|---|---|---|---|
| Mono core | 15–18 Execute, missing Rend, BT, WW | Execute, WW, BT | WW wins ties, compare BT first |
| Cleave core | WW, Execute, missing Rend, BT, WW again | WW, priority Execute, BT | Wowhead order, keep Rend separate |
| HS | ≥40. Rule 2 reviews an active queue below 35 when either core timer is ≤1.5 s | >65 | Start >65, compare ≥40 with the same reserve |
| Cleave | ≥40 or execute health | >60 | Start >60, compare ≥40. Protect a priority Execute |
| Overpower | Mono entry with proc at ≤45, multi at ≤30 | Mono <40, AoE <30 | Later test with proc expiry, retained rage and return time |
| Hamstring | Multi-target >70 with both timers >1.5 s | Mono >85 | Defer until swing income and proc opportunities are measured |

Stock Mono row 19 allows Battle entry with Overpower or a ready Spearing Strike at ≤15 rage, subject to a 45 rage outer cap. Overpower precedes Spearing Strike in Battle. Rend is checked earlier, so the next decision may use it after entry. No explicit spear line was observed for Cleave. Wowhead does not list spear. The [pinned 18/33 WoWSims APL](APL.md) supplies the dedicated swap and in-Battle variants. The [observed casts](VALIDATION.md) support testing the latter. They cannot explain why a player skipped the ability.

## Scope and input contract

Call at a free GCD after maintenance. Supply current rage, mode, stance, executePhase, priorityTarget, queued (false means confirmed empty), and skill records with known, readyIn seconds, legal in current stance and effective cost. Unknown skill facts suppress that action. Queue advice needs an explicit reserve for the next core after the immediate GCD. Subtract the immediate cost and swing cost before checking it. Account for a pending queue in the caller's available rage. The review flag is informational. Resolve actual HS rank and Eureka! costs upstream. Never automatically cancel.

Options btFirst and earlyQueue independently vary the two disputed choices. They reproduce only selected decisions. The default protects Execute even when the saved simulation would spend on Cleave. No time-to-kill, cooldown stacking, maintenance, procs or filler policy is implemented here.

Spear options are off, battle (already there), and dance (also allow dedicated entry). Only consider an idle core GCD outside Execute without a pending queue. Require learned, ready and legalInBattle, confirmed canSwap for entry, valid retention cap, no entry loss, affordability before generation, and enough time for both lock and returnIn plus buffer. Times are seconds from the decision, including swap delays. Protect the first returning core cost after capping retained rage. The plan is conditional on rechecking after entry. No second cast or return is automated.

## Post-hotfix Battle window

[Blizzard hotfixes](https://worldofwarcraft.blizzard.com/en-us/news/24315281/wow-forever-hotfixes-december-15-2026) supersede the previous cost assumption. Use zero upfront and +15 generation in the successful scenario. The old 15 upfront test is a negative control for generic cost handling only.

[Weave.lua](../experiments/Weave.lua) separately compares one or two GCDs in Mono. Assume a free GCD, legal spear, no unresolved Overpower or higher priorities and immediate entry. Only credit generation in the landed scenario. Verify actual miss behavior, timing and stance loss in game. Shortfall is a diagnostic, not permission to delay a core attack. Recheck after each action. Only consider [Rend](https://www.wowhead.com/forever/spell=11574) if missing, legal, useful for the target lifetime and the second GCD fits. The reserve is caller supplied. This is a conservative budget experiment, not a simulator or live rotation.

## Evaluation

Hold gear, talents, buffs, target type/count, encounter duration and cooldown policy fixed. Compare WW-first against BT-first, then vary queue thresholds, then off/battle/dance independently. Repeat on 17/34 as a negative control for spear. Track DPS uncertainty, core delays, wasted rage, missed Execute opportunities and rage lost on both swaps. Verify minimum rage, miss behavior, gain timing, swing queue visibility and stance lock on the client before enabling advice.

## Offline sequence experiment

Run `lua5.1 experiments/queue.lua`. Forecast.lua propagates a probability distribution over rage, merging equal balances after each ordered event. Supply MH/OH outcomes, fixed gains or a gain distribution, costs, swap caps and strictly increasing milliseconds. A queued attack replaces only the first MH, pays the supplied cost and earns no white rage. An optional queuedOutcomes distribution permits sensitivity tests before that swing. Stop each path at its first unaffordable spend. Track lost rage from caps and swaps independently.

Sequence.lua exposes gcd, swing and stance. Missing swing advice is distinct from pool, keep, review and late. Supply a window matching the immediate GCD and cost. Exclude swaps and Execute from queue suggestions pending validation. The caller must model future timers, procs, effective costs, rage gains and encounter policy. No Flurry transition model, automatic fight prediction or DPS scoring yet. See [validation](VALIDATION.md).
