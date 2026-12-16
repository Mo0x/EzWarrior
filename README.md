# EzWarrior
Combat HUD and rotation assistant for WoW Forever Warriors

**EzWarrior 0.4.0-alpha** is the installable addon. This first build is for level 60 dual-wield Fury. 0.3.0 loaded on build 71427. 0.4.0 needs in-game validation. See [changes](CHANGELOG.md).

## Install and position

1. From the extracted source tree, copy only the inner `EzWarrior` directory to the Forever client's `Interface/AddOns/`. Check for `Interface/AddOns/EzWarrior/EzWarrior.toc`. Preserve case on Linux.
2. Restart the client, enable EzWarrior on your Warrior and log in. Use `/ezw preview on`, `/ezw unlock`, drag the panel, then `/ezw lock` and `/ezw preview off`. Preview is a static layout example.
3. Run `/ezw diag baseline`, then follow [the test card](docs/CLIENT.md). Use `/ezw spell 1680` for one Whirlwind reading. No chat messages are sent to other players.

**Ready means the spell's own cooldown is clear.** A visible icon can still require rage, a target or another stance. Icons have fixed positions. Grey means the client reports unusable, faded means usability unknown. Even full color cannot guarantee range or target validity. ROT tracks Bloodthirst, Whirlwind and Spearing Strike. OFF tracks Death Wish, Recklessness, Reckless Swings and Eureka! UTIL tracks Bloodrage, Berserker Rage, Pummel, Intercept and Escape Artist. Only recognized, learned IDs are shown. Modes are manual. No recommendations or actions run in game.

MH and OH count down separately after their first observed swings. MH shows HS, Cleave, a dash for no detected queue or ? for unavailable data. LATE means little time remains for a new press. It does not mean cancel. Use `/ezw reaction 350` to set the manual buffer in milliseconds. World latency is added when available.

## Controls

Use `/ezw help`. The HUD starts locked and click-through. Position, scale, visibility, utility and mode are per-character settings. Preview, unlocking and recording end on reload.

| Command after /ezw | Effect |
|---|---|
| unlock / lock | Enable dragging / return to click-through |
| scale 1.2 / resetpos | Scale from 0.6 to 2 / restore default scale and bottom-center position |
| preview on / off | Show simulated values and a sample proc / restore live display |
| utility on / off | Show / hide utility icons, hidden initially |
| ooc on / off | Show / hide outside combat, shown initially |
| mono / cleave | Select the mode for the display and recorder |
| record on / status / off | Arm local recording / inspect / stop |

Record a few normal pulls. Use `/ezw record off` then `/reload`. See [the test card](docs/CLIENT.md) for the local file and privacy details. A question mark means unavailable. A numeric zero is a reading.

## Development

Run `lua5.1 tests/run.lua` or `texlua tests/run.lua` from the repository root. Tests exercise the pure model and a simulated client. See [specification and decisions](docs/DESIGN.md), [roadmap](docs/ROADMAP.md), [mechanics](docs/MECHANICS.md) and [Fury priority analysis](docs/APL.md).

The offline reference APL is from [WoWSims Forever](https://github.com/wowsims/forever), © 2022 wowsims team, [MIT](reference/LICENSE). The addon loads none of the reference files.

[Build fixtures and Warcraft Logs validation](docs/VALIDATION.md) cover both 17/34/0 and 18/33/0. Talent reads and mode capabilities are diagnostic only. The definition map uses WoWSims data under the MIT license linked above.

See [the offline Fury cycle experiment](docs/CYCLE.md) for MythicSim and Wowhead comparisons. It runs in the test suite only.

## Burst panel

Above rage, FULL CDs means all tracked majors report clear cooldowns. Otherwise the fraction counts ready majors. EU (Eureka), DW (Death Wish), Reck (Recklessness), Pot and optional T1/T2 count. BR (Berserker Rage), BT and WW are context. UP means cooldown clear, numbers are seconds remaining, OUT means no potion and ? means unavailable data. Eureka seconds appear only with a readable matching aura.

- Default potion is Mighty Rage Potion. Use `/ezw pot 13442` to restore it, substitute another potion item ID or use `/ezw pot 0` to exclude it.
- Use `/ezw trinkets 13` for upper, `/ezw trinkets 14` for lower, `/ezw trinkets both` or `/ezw trinkets off` (default). Select only on-use slots and revisit after gear changes.
- Settings persist per character. Check with `/ezw diag burst`. FULL CDs cannot guarantee simultaneous use, sufficient rage, a valid stance or optimal timing. Watch for shared cooldowns.

## Offline cooldown comparison

Run `texlua experiments/compare.lua 150 130 10` from the repository root. This compares first use now against holding until 130 seconds, with a projected 150-second kill and an alternate 140-second kill. Change these seconds to test a different fight. See [timing assumptions](docs/DESIGN.md#offline-cooldown-comparison).
