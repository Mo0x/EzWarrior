# EzWarrior specification and architecture

## First playable slice

A level 60 Fury Warrior should be able to see current rage, capacity, stance and which personal timers have expired without paging action bars. The frame defaults to 225 UI units above the bottom center. It loads only on Warriors, including other levels for diagnosis. The target build uses trained top ranks. No specialization inference.

Input events → one deferred read per burst → snapshot → pure view model → existing textures. A half-second fallback refresh covers missed expiry events. The controller filters other units. The diagnostic command takes an independent detailed reading and keeps only the last 20 labeled samples per character. Recording is opt-in and local.

| Module | Contract |
|---|---|
| API | Read displayed power and cap, active form then unique stance aura, GCD probe and learned spell records keyed by numeric ID. Detailed reads add raw units, costs, client and aura evidence. |
| State | Input is a snapshot. Output is rage, max, stance and fixed icon slots, usability and compatibility lists. No mutation, time calls, frames or global game dependencies. |
| HUD | Create once. Render the model, hide unused slots and empty labels. Preserve the cap when current power is unknown. |
| Main | Own login, event filtering, coalescing and fallback timer. |
| Recorder | Store bounded observations and state deltas in combat segments. |
| Diagnostics | Register local slash commands and manage bounded SavedVariables. |

## Decisions

1. Use EzWarrior for the repository, runtime folder and TOC. Only files in the TOC load. This keeps tests and simulator data outside the game.
2. Use spell IDs independently of stance or action-bar slot. Require positive knowledge, an icon, an enabled timer and zero duration or an exact active GCD start/duration match. Missing data hides the icon. If the GCD probe fails, a global lockout can temporarily hide icons. Never infer GCD solely from a short duration. Revisit for charges, resets and shared locks.
3. Separate cooldown readiness from castability. Costs, usability, range, proc windows and stance are later decision inputs. Reactive abilities such as Overpower stay out of M1's ready rows.
4. Keep cooldown updates event-driven with a bounded fallback. Profile in raids before changing refresh frequency. Never create UI objects in a refresh.
5. Keep the upstream APL offline. A future pure function takes a snapshot, explicit mode, build and timing context. Return independent optional next-GCD, next-swing and off-GCD suggestions with reasons, plus an optional stance transition and predicted loss. Missing decisive inputs should suppress a suggestion or identify uncertainty.

## Future contracts

Manual Mono means one target and Cleave means multiple targets. No automatic changes. Preserve exact target counts separately if later rules require them. Keep MH and OH timestamps independent. Track queued attack, proc charges/expiration, target health, assigned debuffs, learned ranks, GCD end, cooldown ends, equipped items, rage costs and stance retention. Never turn a forecast into a cast.

For a proposed swap compute lost rage as max(0, current − verified retention cap). Check affordability after the swap and the opportunity cost of returning. A simulator swap condition alone is insufficient. Predictive rage, encounter duration and future raid buffs require an explicit confidence policy. Record policy differences from the reference APL in fixtures.

## Talent flexibility

Both 17/34/0 and 18/33/0 use the same state and eligibility functions. The HUD checks the spellbook on every update. The detailed diagnostic path additionally reads active talent definitions in Talents.lua and computes separate Mono and Cleave capability records. Definition IDs are keyed to the pinned simulator tree. Unknown definitions are retained for diagnosis. A missing talent read disables rules requiring positive rank evidence. It does not hide otherwise learned abilities.

Costs and personal timers come from the client. Never subtract talent discounts twice. Keep active proc state separate from talent ownership. Spearing Strike can appear as ready in Berserker even though its direct-cast flag requires Battle. The mode-specific queue field identifies the usual available attack for that mode. It is not a recommendation and does not resolve the second Heroic Strike branch. Future decisions should reuse this state after client validation, with talent refresh on login and spec changes instead of a full trait scan per frame.

## Swing clocks and human input

Swing.lua provides pure timing and single-swing probability functions. Main.lua anchors MH and OH on PLAYER_SWING, discards ranged events, clears on stop, weapon replacement, death or zoning, and never invents a swing at expiry. HUD.lua paints only active clocks at up to 40 Hz. Queue probes run on state updates, not on each animation frame. Speed changes between anchors and early attacks can invalidate the estimate.

LATE starts when remaining time is at most the configured response allowance plus reported world latency, or the allowance alone if latency is unavailable. This conservative policy is uncalibrated. A future stance-exit recommendation must budget two deadlines independently. Allow time to queue before the swing, then time to observe the outcome and swap before the next core deadline. A queued HS needs no new queue press. Never encourage a late cancel just because the bar turns grey.

whiteRisk accepts one calibrated white swing distribution per hand with unconditional outcome probabilities and rage gains. Use the smaller of max rage and retention as the cap for an immediate swap. Clip each outcome before averaging. A miss can leave the next ability unfunded even if mean income looks sufficient. Exclude replaced MH swings and model their cost independently. Multiple swings, buffs, enemy avoidance and conditional crit rates require separate calibration. The live HUD uses measured rage only.

## Burst visibility

Burst.lua derives a separate summary from a timestamped snapshot. Leave the existing ready-only rows intact. Use independent timers for potion and racial even when their nominal durations match. Only learned major spells and configured items count. Unknown cooldowns block FULL CDs. Display BR and rotational spenders independently so a short timer cannot suppress the major signal. The summary describes current readiness, with no prediction of kill time, future shared lockouts or guaranteed rage income. Item cooldowns never use the spell GCD exception.

## Offline cooldown comparison

BurstPlan.lua compares first use at readiness with first use at or after a chosen time. All inputs are seconds relative to now. Later casts occur immediately on cooldown. Count a partial final window toward active seconds and casts, excluding casts at death. The latest first start preserves the maximum number of complete windows only. Waiting can still sacrifice partial uptime. The CLI assumes both spells are ready, with base values from [Forever Eureka](https://www.wowhead.com/forever/spell=1259813/eureka) and [Death Wish](https://www.wowhead.com/forever/spell=12328/death-wish).

Example for 150 seconds with Execute expected at 130 seconds. Eureka at 10 and 130 and Death Wish at 120 cover the start of Execute and fit all 46 combined buff-seconds, including overlap. The times are illustrative. No target downtime, rage, latency, damage weighting, shared locks or automatic Execute estimate is modeled. The CLI compares each cooldown independently. Keep this experiment outside the TOC until effective timings are measured.

## 0.4.0 recording contract

PLAYER_REGEN_DISABLED and PLAYER_REGEN_ENABLED define combat segments. Enabling mid-combat starts a partial segment. Stop, logout and world transitions close it. Keep the last eight segments, each capped at 600 rows with a truncation flag. An active recording never resumes automatically after reload. The older 120-event swing trace and 20 diagnostic samples remain independent.

Row t is milliseconds since segment start. Elapsed time, swing durations, cooldown and aura end offsets are seconds. The first sample carries all tracked fields. Apply later changes by key. A zero timer means clear, ? means unknown and false is distinct from missing. Cooldowns are raw observed timers and can include a GCD. Samples are coalesced with a 0.5 second fallback, so short events can be missed. MH/OH rows are timing events. Cast rows record successful spell IDs when readable. Unit rows identify a recipient only. Player-source combat-log rows are separate and may overlap unit rows. Never add both streams or infer an outcome by proximity. No inferred hits, names, chat, combat GUIDs, wall-clock times or raw client errors enter the recorder.

Preview replaces the view after live observation. It never writes to the model used by diagnostics. The HUD is click-through unless explicitly unlocked.
