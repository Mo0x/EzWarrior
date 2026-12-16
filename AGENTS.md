# EzWarrior contributor instructions

- Keep EzWarrior standalone and advisory. Never cast, queue, cancel, change stance or control input. No WeakAuras, external services or runtime libraries.
- Start with level 60 dual-wield Fury in Forever. Keep Fury/Prot separate until its milestone. Check docs/ROADMAP.md for scope.
- Use Lua 5.1-compatible syntax. Keep WoW combat queries in API.lua, event wiring in Main.lua, drawing in HUD.lua and diagnostic storage in Diagnostics.lua. Keep State.lua and future decisions deterministic and callable without WoW.
- Preserve unknown values. Distinguish tooltips, pinned simulation behavior and build-specific observations. Record evidence and remaining doubts in docs/MECHANICS.md and docs/CLIENT.md. Never assume another game branch behaves identically.
- For changes to priorities, pin upstream commit and preset, preserve reference/LICENSE and attribution, explain differences and add boundary fixtures. Do not edit the upstream snapshot by hand.
- Run tests/run.lua from the root with a Lua 5.1 interpreter when available. Report interpreter version, test gaps and in-client checks. Update the TOC for new runtime files. Keep paths case-correct for Linux.
- Maintain README, design decisions and roadmap with behavior changes. Do not commit WTF data, player identifiers or local settings.
- Keep talent reads in Talents.lua. Gate future priorities on observed capabilities. Test both 17/34/0 and 18/33/0 in both modes. Log evidence and discrepancies in docs/VALIDATION.md before changing the simulator baseline.
