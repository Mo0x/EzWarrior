# Forever evidence ledger · 16 December 2026

The first idle observations are listed below. Combat values still need confirmation. Tooltip values below are base values. Talent adjustments, rank selection, effective costs, timing and API exposure require [client checks](CLIENT.md).

## Published Forever data

| Source | Evidence and consequence |
|---|---|
| [Warrior racial comparison](https://azeroth.wiki/forever/guides/best-race-for-warrior) | Expansive Mind adds 5% maximum rage. A base of 100 would yield 105. Always read UnitPowerMax. |
| [Eureka! 1259813](https://www.wowhead.com/forever/spell=1259813) | Warrior variant, 120 s cooldown, 8 s effect, zero listed GCD. Eligible nonperiodic damaging abilities gain 10% damage and cost 10% less rage. Check each spell separately, including queued attacks. Never apply a second reduction to an already modified API cost. |
| [Escape Artist 20589](https://www.wowhead.com/forever/spell=20589) and [Gnome traits](https://azeroth.wiki/forever/spells/racials/gnome) | Movement impairment removal plus 3 s immunity, 120 s cooldown. Engineering Specialization reduces device failure/backfire rate by 20%. No timer for that passive. Generic racial pages may show other resource variants. |
| [Bloodthirst 23894](https://www.wowhead.com/forever/spell=23894) | 30 rage, 6 s cooldown, 1.5 s listed GCD. |
| [Whirlwind 1680](https://www.wowhead.com/forever/spell=1680) | 25 rage, 10 s cooldown, Berserker, both weapons, up to four targets within 8 yards. |
| [Spearing Strike 1310222](https://www.wowhead.com/forever/spell=1310222) | Battle, 15 s cooldown. [December 15 hotfix](https://us.forums.blizzard.com/en/wow/t/wow-forever-class-tuning-incoming-december-15/2447984/1) replaces the old 15 cost with 15 generation. Test at zero rage, on miss and before returning to Berserker. |
| [Reckless Swings 1329555](https://www.wowhead.com/forever/spell=1329555) | 15 s cooldown, next four melee attacks add 5 rage each within 8 s. Verify charge consumption with multi-hit attacks. |
| [Death Wish 12328](https://www.wowhead.com/forever/spell=12328) | 10 rage, 180 s base cooldown. |
| [Tactical Mastery](https://www.wowhead.com/forever/spell=1310185) and [Improved Tactical Mastery](https://www.wowhead.com/forever/spell=12295) | 10 base retained and up to 15 additional suggested. Measure by actual talent rank. Do not confuse the APL's 40-rage weave limit with retention. |

## Simulator evidence

Links use the [pinned revision](APL.md). See [racial implementation](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/sim/core/racials.go) and [tests](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/sim/core/racials_test.go). The sim multiplies maximum rage by 1.05 and uses class masks for Eureka! Its test excludes Sunder Armor, a useful control.

[Stances](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/sim/warrior/stances.go) share a one-second timer in the model. The simulator caps retained rage from passive and talent data. Its optional 10 ms aura delay is a simulation choice.

[Warrior rank data](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/sim/warrior/spell_data_auto_gen.go) supplies candidate IDs. [Fury talents](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/sim/warrior/talents_fury.go) model Gore Drinker 1323969 per qualifying landed hit and Reckless Swings separately. Do not assume either is learned. Overpower's simulated trigger 1282733 may be invisible to addons.

## API hypotheses

[Community compatibility report](https://github.com/daniam-dev/wow-forever-addons/blob/main/docs/compatibility.md) reports interface 16001 and Lua 5.1 for 1.60.1. [Generated API inventory](https://github.com/Atraeau/WoW-Addons/blob/main/types/WowForeverAPI.lua) includes C_Spell, C_SpellBook and C_UnitAuras functions. Function names do not prove combat availability, unrestricted returns, event timing or ID coverage. Probe 61304 is provisional. No Classic or Retail cost table is used.

## Swing evidence · 0.2.0

[Forever native event observations](https://github.com/ssdeanx/SwedgeTimer/blob/main/swing_source.lua) describe PLAYER_SWING(durationSeconds, type) with MainHand 0, OffHand 1 and Ranged 2. [Beta haste observations](https://github.com/Ralgathor/LibClassicSwingTimerAPI/blob/main/docs/HASTE_API_BUG_REPORT.md) motivate testing inter-swing speed changes again. Queue probes use C_Spell.IsCurrentSpell or its legacy equivalent for 11567, 25286 and 20569. Confirm per-rank visibility in combat.

[WoWSims EV-0053](https://github.com/wowsims/forever/blob/0413794df13ccefc801c7fd2b789ecb720919c76/docs/evidence/EV-0053-white-crit-doubles-swing-rage.md) measured doubled rage on critical white swings in October, build unspecified. Synthetic examples are not current character probabilities. Never infer hit probability from bonus hit alone or assume that a timer restart means damage landed.

### Burst timing

[Mighty Rage Potion 13442](https://www.wowhead.com/forever/item=13442/mighty-rage-potion) lists 120 seconds. Check actual repeat use and shared locks. For a hypothetical 150-second kill and an 8-second effect on a 120-second cooldown, first use by second 22 permits two complete windows if the second starts immediately when ready. Earlier use buys slack for mechanics and kill-time uncertainty. This arithmetic does not establish an optimal Execute policy.

## First installation on build 71427

Six idle 0.3.0 samples from a level 60 enUS Gnome, 1.60.1, interface 16001, project 18, Lua 5.1. See [anonymized fixture](../tests/build71427.lua). The screenshot shows default 0/105 while the addon hid both numbers. All six snapshots lack both current values. The previous reader discarded all returns if any was restricted and did not report nil versus error. This is a possible cause, not a confirmed diagnosis. Zero is truthy in Lua.

Observe the first numeric UnitPower return for Rage, explicit unmodified=false, and default power only when UnitPowerType confirms Rage. Restricted typed readings stay unknown. Compare unmodified=true with both maxima using their observed ratio as a diagnostic only. 1050/105 does not establish a permanent divisor. No raw-only estimate drives the HUD.

All six samples report form 1 and Battle regardless of label. An active form spell now takes precedence over a unique stance aura. Check conflicts. Idle 61304 had no usable timer. Its own cooldown is queried independently of learned status. Never treat missing data as a free GCD.

HS 11567 known, 25286 unknown to the character, reported cost 15. Spearing Strike 1310222 was usable with duration zero and known=false. Trait definition 135480 was absent. The screenshot has a third rotation icon, but the capture time and exact loaded code are unverified. The fixture cannot reproduce that icon. Compare individual spellbook checks and the active talent in a new sample. No build is inferred from this data.

[Forever beta addon kit observations](https://github.com/Thunderz96/forever-addon-kit/tree/8dc297689059dd204bf8663a05aaa36d6a628b76) describe PLAYER_SWING duration and type, restricted health, auras and combat log, and readable UNIT_COMBAT data in some contexts. These are leads for testing only. Event registration success does not establish data access on 71427.
