# Structure review of the Godot game (set 412, 28 Dec 2026) — read-only audit, nothing fixed

V1.0 · Owner order: "check the whole structure, research first, list what to do from most to least important". Owner pick so far: **"สำรองก่อน"** = item 1 first half (backup) + this file. Items 2–10 wait for the owner.
Looked at: sample `automon-scratch/s339zzf/g` (= branch claude/sample-339zz da4fcb1e) and godot/ on main. Measured on a renamed copy (own user:// folder), owner's PC, RX 580, gl_compatibility; web build in the app's browser pane, 1366x768, from localhost.

## Verdict
The base is right, no rewrite. The battle core is separate from the screens (no UI, node, engine random or clock in scripts/*.gd outside ui/), seeded and replayable; values live in data/game.json, no creature ids in game code; saves are validated JSON. The weak spots are around it.

## To do, most important first
| # | Item | Evidence | Do | Gain | Cost / clash | Status |
|---|---|---|---|---|---|---|
| 1 | Bring the newest game back into the normal system | Sample 30,696 script lines vs 14,084 on main; last GitHub backup was 25 Dec; no gate or CI runs on it | (a) backup now and after every round · (b) a date for the port to main | Work survives a dead PC; tests guard it | (b) clashes with "port only on the owner's order, no dates" (set 339n) → owner decides. itch.io Draft = 21 Jan 2027 | (a) done 28 Dec · (b) open |
| 2 | Same rules in both cores | `RULES.shop.bench` 5 on main / JS, 6 in the sample; the overflow slot `xs` is not in src/core/shop.js. Sample tests: test_shop golden fails, test_bot 2 of 2 runs differ | Port both to src/core, rebuild golden (= B16 of the 23 Dec review) | Balance Room tunes the game people play | A new export from JS puts the bench back to 5 | open |
| 3 | Safe saves | save.gd `store_text` writes straight over the old file; app.gd `boot` deletes save.json when it is broken or the creature data hash changed | Write temp file → rename, keep 1 backup, move a refused save aside | No lost run after a crash | Owner choice: old runs after a value update = continue or restart | open |
| 4 | Fight-press freeze + start-up | Press Fight = 202–757 ms on the PC, 385 ms on the web in round 1 (2 v 3). `_on_fight` simulates twice: plain 46–99 ms, then `show_result_of` with detail 165–414 ms. Web start: main thread blocked ~9 s (2 loads: 9.3 / 9.0 s, download not counted). PC: ~12 s first start, 5.3 s later | One simulation with detail, spread over frames during the camera move; loading screen | Feels smooth, players do not think it hangs | The web build is single-threaded → slice the work, a thread does not help there | open |
| 5 | Lighter shop screen | Late run, nobody touching: 15.0 ms per frame; scripts frozen 6.2; SubViewports off 10.7 (64 of 88 always drawing); 3D stage off 10.8; screen pass off 14.0. ~1,150 draw calls, ~480 MB textures. Biggest: s339zm_pop_780.png 3820x2110. Web = pck 76.5 MB + wasm 39.5 MB, ~54 MB gzipped | Freeze cards that rest or are hidden (B10 too), cut `_process` work, smaller pictures | A chance on phones, less heat | Compare shots before / after | open |
| 6 | Test keys + web-only bugs before release | F2 / F6 cheats and other test keys still in prep.gd and shop_card3d.gd (B2 B8). Web: second line of the "turn the phone" notice shows boxes instead of Thai | Delete the keys; give that label the theme font; rest of the 23 Dec list | Nothing of ours ships by mistake | Likely cause of the boxes: set 403b put the notice in a CanvasLayer, which cuts theme inheritance; not proven | open |
| 7 | Sound | No audio file, no audio code, not found in the plan docs | Small system: music, battle, buttons + volume; ~15 sounds first | Hits, merges and wins get weight | New scope → owner; licences (HARD RULE 9 ②). Web sample playback has no AudioEffects | open |
| 8 | Full English | 219 of 444 UI texts missing in ui_en.json; Thai text inside shop.gd, runrunes.gd, save.gd, validate.gd | Core returns message key + values, the screen translates | Foreign players; more languages | Messages are part of the golden files → both cores | open |
| 9 | Run flow out of the screen | Order of a round lives in ui/app.gd (`_on_fight` 95 lines); the bot has its own copy in botteams.gd `sim_run`; prep.gd 3,072 lines | One run controller without UI, used by player and bot | One place to change; ready for Ghost Battle | After itch.io, before MVP2 | open |
| 10 | Clean up | 309 `.bak` files in the sample; automon-scratch = 110 GB; dead-code list in the 23 Dec review | After item 1 (b), owner sees the list first (skill scratch-cleanup) | Easier to find things | `_sym299` / `_area299` = picked look, keep | open |

Not now: another language, a rewrite of the battle core, a server. They risk 31 Jan 2027 and give the player nothing yet.

## Not checked / not certain
- Real phones: not measured. Web frame rate: the pane may slow a page down, so no number is given.
- Battle parity on the sample: 120 of 3,000 golden battles (pass). UI tests 39/39 pass.
- test_save and test_stage golden also fail on the sample (stage: js_pow 1,602 of 17,514 differ). Cause not looked for; old golden files are one possible reason. Rebuild golden with Node 22 first.

## Sources
80.lv "deterministic and scripted match3 engine" · Node Wars devlog "Pre-Calculated Battles" (itch.io) · Godot docs: scene organization, exporting for the web, pipeline compilations · bugnet.io "game save best practices godot".
