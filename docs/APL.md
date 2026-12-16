# Dual-wield Fury priority audit

[WoWSims Forever](https://github.com/wowsims/forever) revision [0413794](https://github.com/wowsims/forever/commit/0413794df13ccefc801c7fd2b789ecb720919c76), inspected 16 December 2026. **[Exact JSON](../reference/fury.apl.json)** from [upstream](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/ui/specs/warrior/dps/apls/fury.apl.json), SHA-256 `4e51398d204b77cf1095223cf9b52d5e704dcf7f975224622a66afbad9bbc621`. © 2022 wowsims team, [MIT](../reference/LICENSE). No simulator code executes in the addon.

[Presets](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/ui/specs/warrior/dps/presets.ts) use Fury talents `30303213102-050530035122100231`. Confirm the actual build. [Simple rotation](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/ui/specs/warrior/dps/spec.ts) selects this file for Fury without a two-hander. Defaults enable Overpower, Rend, Hamstring and Sunder Help, with Recklessness and Sunder refresh disabled. Book toggles replace Heroic Strike 11567 with 25286 and Battle Shout 11551 with 25289. The Simple stance toggle looks for a group absent from this Fury file. Verify effective behavior before copying it.

## Reading the list

Each entry is an attempt subject to availability, cost, stance and simulator cast rules. The JSON is authoritative for subgroup details, tags and disabled rows. N = targets, R = rage, E = simulator E20 phase, T = remaining fight time. D means **both** Bloodthirst and Whirlwind have at least their own hasted GCD duration until ready. B means Battle Stance is ready. M means the simulator's multipleCdUsages predicate with zero offset and alignCdEnd enabled, evaluated per ability. It needs encounter knowledge. Do not equate M with ready.

Prepull in order: Berserker Rage at −4.5 s, Bloodrage then Battle Shout at −3 s, Reckless Swings at −1.5 s, then Charge in Battle or Intercept in Berserker at −0.9 s. These are reference actions only.

| JSON rows (1-based) | Ordered behavior |
|---|---|
| 1–3 | Group switches for Recklessness (hidden), Rend and Hamstring. |
| 4–5 | Engineering items 10646, 11566, 260814, 18588, then trinket group including stat buffs and item-specific windows. |
| 6–7 | N=1 Sunder until five stacks unless 11198 active (including raid variant). Optional refresh when D and ≤10 s left without 11198. |
| 8–9 | Non-rage offensive potion with M. Racial group, including Warrior Eureka! with M. |
| 10–11 | Death Wish with M, then configured Recklessness with M. |
| 12–13 | N>1 Sweeping Strikes (sim action 12723, learned spell candidate 12292), then N>1 Whirlwind (1680 tag 14). |
| 14 | Overpower group requires enabled weave, 1282733 active after reaction, R≥5 and 11585 ready. First try strict Battle → Overpower if buff outlasts GCD remaining, B, R≤40 and timer ≤0. Then try direct Overpower. |
| 15–16 | Known and ready Spearing Strike with B, outside E and D true → strict Battle then Spearing Strike. Also try directly in Battle. |
| 17–20 | Execute 20662 in E, then Whirlwind, then queue Cleave 20569 tag 1 if N>1 and R≥25, then Bloodthirst 23894. |
| 21 | Queue Heroic Strike 11567 tag 1 if (N=1 and outside E and R≥40) **or** (D and R>60). Second branch has no N or E restriction. |
| 22–23 | Rend eligible when enabled, outside E, no active Rend and R≥10. Strict Battle → Rend for N=1, eligible, B and R≤40. Then direct Rend if eligible. |
| 24 | Return from Battle to Berserker if neither Overpower nor Rend is eligible. Spearing Strike is absent from the wanted predicate. |
| 25 | Hamstring if enabled, Windfury 10612 tag −1 known, D, outside E, N<2. |
| 26–27 | Resource potion if non-rage or R≤30, then offensive rage potion if R≤30. Rage item IDs 5631, 5633, 13442. |
| 28–29 | Reckless Swings, then Bloodrage if (T exceeds its full cooldown and R<90) or T<2 s or (E, R+10 covers Execute cost, Execute cannot cast, next melee auto >0.5 s away and Berserker active after reaction). |
| 30–31 | Berserker Rage with D and Improved Berserker Rage rank ≥1. Battle Shout with D, no raid equivalent and ≤10 s left. |
| 32–36 | Hidden stance/major cooldown rows, then autocast other cooldowns. |

## Translation risks

Simulator tags identify internal actions. Never concatenate them into client IDs. Preserve priority across queues and GCDs before separating display channels. Verify whether an earlier Cleave prevents a later Heroic Strike. Test R=24/25, 39/40/41, 60/61 and 89/90, D at equality, Execute transitions and short fights. Test unknown encounter duration explicitly. The client cannot know exact time to kill, future swings or the simulator's reaction schedule. Do not offer an encounter-timed recommendation on invented data.
