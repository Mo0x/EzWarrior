# Roadmap

| Milestone | Deliverable | Exit test |
|---|---|---|
| 1 · client validation pending | Rage, stance, ready-only rows and local diagnostics | Complete the M1 test card. Resolve unknown IDs and GCD flicker. Verify spent icons stay hidden across stances and return on expiry. |
| 2 · observations | Learned ranks, effective costs, Gnome buffs, stance retention, reactive windows, GCD and both swing clocks | Replay anonymized observations for changes in haste, target, aura and stance. Verify cost rounding against actual spends. |
| 3 · decisions | Manual Mono/Cleave, pure dual-wield Fury priorities and three advice channels | Check threshold boundaries, queue conflicts, proc expiry, swaps, Execute and missing data against the pinned APL. Document deliberate differences. |
| 4 · raid testing | Configurable placement and cooldown groups, encounter policy, profiling | Verify with raid events, performance measurements and recorded scenarios. |
| Later | Separate Fury/Prot profile | Define tank-specific requirements and tests before sharing any Fury policy. |

Before adjusting priorities compare both builds in both modes using [the evidence log](VALIDATION.md). Keep encounter-specific differences separate from general rules.

The [offline cycle comparison](CYCLE.md) precedes live recommendations. In-game validation of costs, queue state and stance timing remains open.

0.2.0 adds native swing countdowns, an adjustable manual timing budget and queue diagnostics for M2. Confirm hand attribution, haste behavior and effective attack probabilities before using projections live.

0.3.0 adds a descriptive burst panel for M2. Confirm item timers, slot configuration and aura reads before evaluating Execute alignment or use-count recommendations.

Offline cooldown comparison now measures uses and clipped uptime separately. Validate kill estimates, target uptime and damage per window before suggesting holds.

0.4.0 delivers a movable HUD, explicit API diagnostics, manual modes, a local recorder and offline sequence tests. 0.3.0 loaded on 71427. Recheck current rage and stance transitions first. Validate recording, saved preferences, GCD, queue and outcome coverage in ordinary combat before estimating probabilities. Then replay both builds and modes with measured timings, proc consumption, effective costs, Execute and burst alignment. Keep live advice disabled until these gates pass.
