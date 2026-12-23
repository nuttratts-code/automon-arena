# ร้อยหินใต้สมุทร (deep-stones) — prototype, not part of Automon

A web prototype: a survivors-like swarm game with linked skill stones. Owner's picks 23 Dec 2026:
A1 web prototype, separate from Automon, not merged to main · B1 skill stones + support stones · C1 level up → pick 1 of 3 → arrange · D1 simple shapes.
It is outside the MVP1.5 scope; the Godot port (target 31 Jan 2027) keeps priority.

Everything is original: names, texts, drawings and sounds are made in code. No outside asset, font or library.

| File | Holds |
|---|---|
| stones.js | the 8 skill + 15 support stones, socket levels, the maths of a rope (pure) |
| sim.js | the run: enemies, waves, bosses, skills, XP, offers, save/load (no page code) |
| view.js | all drawing |
| ui.js | panels, input, sound, main loop |
| *.test.js | `node --test stones.test.js sim.test.js` (in this folder) |

Published files: index.html, style.css, stones.js, sim.js, view.js, ui.js. Never the tests or this file.

## Rules in short
- 3 ropes. Sockets open by level (`UNLOCK`): 3 at the start, 15 at level 21.
- A support changes every skill on the same rope. Each stone exists once; picking it again raises its level (max 5).
- ชนวน (fuse): the leftmost skill triggers the other skills of its rope.
- Bosses at 2:40, 5:20 and 8:00. Killing the last one wins.

All numbers are first proposals (ค่าเสนอ), checked only with a simple bot. The owner's play decides.
