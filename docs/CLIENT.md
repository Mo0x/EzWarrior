# 0.4.0 field test

1. Install the new folder while the game is closed. Run `/ezw help` and check 0.4.0. Use `/ezw preview on`, `/ezw unlock`, `/ezw scale 1.2` and `/ezw utility on`. Drag to the edges, then above the action bars. Check clipping, main-hand and off-hand bars, grey demo icon, proc text and timers. Use `/ezw lock` then `/ezw preview off`. Verify clicks pass through. Try `/ezw resetpos` if needed.
2. Switch with `/ezw cleave` or `/ezw mono`. Test `/ezw ooc off` and `/ezw ooc on`. Reload and later restart to check saved settings separately.
3. At zero use `/ezw diag zero`. Manually change stance and verify the default UI before taking each stance sample below. Compare `/ezw spell 1310222` with the actual talent and spellbook outside preview. Note any disagreement. Save a sample with nonzero rage when possible.
4. Type `/ezw record on` before a normal pull. Fight two ordinary mobs with a combat break between. Use your normal attacks. No dummy, potion or special raid setup required. Check `/ezw record status` between pulls. Try one GCD sample as described below. Stop with `/ezw record off`, then `/reload`.
5. Check the saved file for two segments. Report missing values, UI errors, flicker, timing issues or resets along with the character's actual build. A target result has no confirmed attacker. Do not equate it with your swing. Review older labels before sharing.

# First login test card

Use a safe target and normal manual play. No raid or expensive consumables needed. The addon gives no rotation advice. Avoid spending major cooldowns before a pull just for testing.

## M1 acceptance

1. **Load.** Verify the folder in README. If absent or out of date, run `/dump GetBuildInfo()` and record the fourth value. If needed enable errors with `/console scriptErrors 1` then `/reload`. Save the first error including file and line. Restore your original error setting afterwards. If no slash command on a Warrior, check the addon list and restart.
2. **Baseline.** Use `/ezw diag baseline`. Compare current/cap with the default UI at zero and after gaining rage. Record level, talents, locale and any unusual max. Check below-center placement, icon overlap, text and UI scale. Verify only learned abilities show. Unknown values print as ?.
3. **Stances.** In Battle, Defensive and Berserker use `/ezw diag battle`, `/ezw diag defensive`, `/ezw diag berserker`. Verify the label and check that ready Whirlwind remains visible in Battle. If it vanishes run `/ezw spell 1680` in both stances. Compare low and high rage. No target should be needed.
4. **Use and recovery.** In Berserker manually use Whirlwind or Bloodthirst. Capture `/ezw diag spent` while cooling, switch stance and capture `/ezw diag swapped`. The used icon should disappear, neighbors stay put and the icon remain absent until expiry. Other ready icons should survive the GCD. Expect recovery within about 0.5 s of timer expiry. Repeat with Bloodrage and one learned utility. Check shared lockouts and zoning/reload while cooling.
5. **GCD.** Put `/ezw diag gcd` on a separate macro button and press immediately after an ordinary GCD. Compare 61304 start/duration with untouched spells. Note flicker, missing icons, stale rage, unsupported event messages or errors in combat.
6. **Gnome.** Capture `/ezw diag before`, manually activate Eureka!, press `/ezw diag during` within 8 s, then `/ezw diag after` once the buff fades. Compare Bloodthirst, Whirlwind, Heroic Strike, Cleave, Execute and Sunder. Confirm racial icon disappearance, actual recovery, independent Escape Artist timer and cap. Costs are API readings only. Missing or unchanged costs need investigation.

## Return evidence

Run `/reload` or log out normally to flush samples. Under the Forever client look for `WTF/Account/<account>/<realm>/<character>/SavedVariables/EzWarrior.lua`. Share just this file or the relevant samples, plus any first Lua error and what the HUD did. Omit account paths. Labels are saved verbatim up to 32 bytes. Keep them anonymous. The last 20 samples persist locally. No automatic uploads. Single-spell queries only print.

## Before implementing advice

- Confirm learned ranks and numeric IDs, especially book upgrades, Pummel, Overpower, Spearing Strike, Reckless Swings, stance spells and racials. Compare known APIs, enabled flags, true cooldowns, charges, resets, haste and shared categories under combat restrictions. Check EN/FR localization.
- Measure displayed vs raw rage units, talents, rounding and actual cost before/during/after Eureka! Isolate swings, passive ticks, incoming damage, refunds, misses, queued-at-cast versus queued-at-hit effects and Execute's additional spending. Check Spearing Strike gating and generation separately.
- Measure rage immediately around each stance transition below/above retention, with actual Improved Tactical Mastery rank. Check switch lock, GCD overlap, delayed effects and reactive expiry.
- Verify availability and target binding of Overpower after dodge and Revenge after defensive triggers. Check aura IDs, stacks, durations and consumption for Reckless Swings, Gore Drinker if talented, Flurry, Enrage and Eureka! Compare multi-hit and off-hand behavior.
- Validate combat log/event availability, MH/OH ordering, haste changes, parry, weapon swaps, missed swings, queue visibility/cancellation, range and target changes. Check Execute threshold, debuffs, shout ranks, raid assignment and Windfury detection. Profile in raids. These require additional probes beyond the current snapshots.

## Talent checks in 0.1.1

Disable any previous prototype that registers /ezw. Run `/ezw diag talents` and compare the reported Enrage rank, Improved Tactical Mastery rank and Spearing Strike knowledge against the talent UI and spellbook. Check `/ezw spell 1310222` in both Battle and Berserker. A learned spell should remain visible when ready across both stances. If you already have another build available, repeat after switching. There is no need to pay to respec for this test.

Inspect the saved talents.source (traits, unmapped, error or unavailable), definitions, ranks and modes fields. Verify both queue IDs, effective costs, rank upgrades and the stance flag. Report a missing rank as unknown. Do not treat it as zero.

## 0.2.0 · two-hand timing test

1. Run `/ezw reaction`. Note the manual budget and world latency in milliseconds. The initial 350 ms is an adjustable estimate. Try `/ezw reaction 450` if decisions still feel rushed.
2. Run `/ezw trace on` just before a short test. Start normal dual-wield attacks. Check each timer starts after that hand swings, counts down and disappears when events stop. Compare with the native timer through haste changes, misses, target switches and range breaks.
3. Queue HS early, manually cancel one, allow the next to land and repeat with Cleave. Check the MH indicator. LATE should retain queue information. Compare the indicator against your action bar. Watch for an unsupported PLAYER_SWING message or a stuck dash.
4. Use `/ezw diag swings` in combat. Run `/ezw trace off` then `/reload`. The last 120 changes are stored locally in the character's EzWarrior.lua. Starting a new trace replaces the previous trace. Record both stances around the spear manually. No need to risk a late swap to collect data.

Trace entries are observed events, not hardware presses or hit classifications. A hand event records last sampled rage and queue. Follow-up updates record state changes. Verify timing against a combat log before attributing rage changes to any one hand.

## Burst checks for 0.3.0

1. Set on-use slots per README. Save `/ezw diag burst`. Check the fraction against the spellbook, bags and equipped items. Compare an empty bag, a disabled slot and a passive trinket excluded from tracking.
2. During normal play sample `/ezw diag active` during Eureka. Compare the aura clock, current/max rage, BT and WW to the client. Check again across a stance swap and GCD. Check BR does not change the major count.
3. When using a potion or trinket normally, save `/ezw diag locks`. Check both trinket timers, potion count, effective cooldowns, same-fight reuse and whether Eureka stays independent. Check the last potion reads OUT. Verify no false FULL CDs with unreadable combat data. Check for overlap at raid UI scale.
