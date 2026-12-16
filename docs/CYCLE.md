# Fury cycle experiment · 16 December 2026

[Offline model](../experiments/Fury.lua) and [boundary cases](../tests/cycle.lua). No TOC entry. No automation. These experiments compare individual decisions and cannot estimate DPS.

## Two baselines

The inspected MythicSim result was a saved level 60 Gnome Best Gear run with 17/34/0, 5,000 iterations and a 120 ± 15 second fight. Its 31-line rotation was **custom**. Reproduce from its expanded Rotation card using the rule numbers below. Do not treat it as the site's default or a test of Spearing Strike. [MythicSim settings documentation](https://mythicsim.com/changelog). [Wowhead Forever Fury guide](https://www.wowhead.com/forever/guide/classes/warrior/fury/rotation-cooldowns-pve-dps), Babyhoof, Nov 29. Both assume maintenance and cooldown responsibilities beyond this experiment.

| Decision | Saved MythicSim | Wowhead | Starting hypothesis |
|---|---|---|---|
| Mono core | 9–11 Execute, BT, WW | Execute, WW, BT | WW wins ties, compare BT first |
| Cleave core | 20–24 WW, Execute, missing Rend, BT, WW again | WW, priority Execute, BT | Wowhead order, keep Rend separate |
| HS | 12 at ≥40. Rule 2 reviews an active queue below 35 when either core timer is ≤1.5 s | >65 | Start >65, compare ≥40 with the same reserve |
| Cleave | 28 at ≥40 or execute health | >60 | Start >60, compare ≥40. Protect a priority Execute |
| Overpower | 25–27 multi-target entry at ≤30 with proc | Mono <40, AoE <30 | Later test with proc expiry, retained rage and return time |
| Hamstring | 30 multi-target >70 with both timers >1.5 s | Mono >85 | Defer until swing income and proc opportunities are measured |

No spear rule appears in either inspected list. The [pinned 18/33 WoWSims APL](APL.md) supplies the dedicated swap and in-Battle variants. The [observed casts](VALIDATION.md) support testing the latter. They cannot explain why a player skipped the ability.

## Scope and input contract

Call at a free GCD after maintenance. Supply current rage, mode, stance, executePhase, priorityTarget, queued (false means confirmed empty), and skill records with known, readyIn seconds, legal in current stance and effective cost. Unknown skill facts suppress that action. Queue advice needs an explicit reserve for the next core after the immediate GCD. Subtract the immediate cost and swing cost before checking it. Account for a pending queue in the caller's available rage. The review flag is informational. Resolve actual HS rank and Eureka! costs upstream. Never automatically cancel.

Options btFirst and earlyQueue independently vary the two disputed choices. They reproduce only selected decisions. The default protects Execute even when the saved simulation would spend on Cleave. No time-to-kill, cooldown stacking, maintenance, procs or filler policy is implemented here.

Spear options are off, battle (already there), and dance (also allow dedicated entry). Only consider an idle core GCD outside Execute without a pending queue. Require learned, ready and legalInBattle, confirmed canSwap for entry, valid retention cap, no entry loss, affordability before generation, and enough time for both lock and returnIn plus buffer. Times are seconds from the decision, including swap delays. Protect the first returning core cost after capping retained rage. The plan is conditional on rechecking after entry. No second cast or return is automated.

With 25 retained, 15 upfront and 25 required next, zero guaranteed gain fails. A hypothetical 15 gained before returning passes. A miss, delayed gain or lower retention can change that verdict. Even with that gain, 25 retained cannot fund a 30-cost BT without other income. Synthetic zero-cost cases isolate timing. No gain, cost or retention assumption here is a live measurement.

## Evaluation

Hold gear, talents, buffs, target type/count, encounter duration and cooldown policy fixed. Compare WW-first against BT-first, then vary queue thresholds, then off/battle/dance independently. Repeat on 17/34 as a negative control for spear. Track DPS uncertainty, core delays, wasted rage, missed Execute opportunities and rage lost on both swaps. Verify minimum rage, miss behavior, gain timing, swing queue visibility and stance lock on the client before enabling advice.
