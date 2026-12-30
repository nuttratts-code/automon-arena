# Set 417 (30 Dec 2026): run end page (plan-set413 A7), sample s339zzf/g

- **Owner's order (buttons):** page = A7 · B2 = only the bugs already noted for that page, the rest of the look stays.
- **B13, cause confirmed:** `run_end.gd say_code` picked its colour outside `TH.as_dark`, so a PC in light mode got the light-theme text (#1f7a4a / #b3261e) on the dark plate.
- **Fix (1 line, same way as resume.gd `say`):** the colour is read inside `TH.as_dark`. Light theme now = dark theme: #6fd49b / #ff8f86. Position, size, words: same.
- **Ids on the page (handoff 353d C1, run_end.gd):** already names in the sample (`_name_of`, 339zzg). Nothing to do.
- **Checks:** shots before / after, both themes (sheet.png) · Godot ui tests 40/40. Script errors in that test log: 8, none in run_end.gd (6 = detail_panel.gd:617 as on 29 Dec; 2 = app.gd:555 + battle.gd:567, a wait that outlives the test's page; app.gd = the backup, not touched here).
- **Owner: page OK, closed (button D2, 30 Dec).** Backup: claude/sample-339zz f6a108c9 (run_end.gd only, then main merged in, dry merge clean).
- **Godot tests on the backup (golden built new, Node 22):** battles 3,000 of 3,000 exact · ui 40/40 · team, stage, credits, golden_util, project, rng, rules, runrunes pass · the same 5 fails as set 416h, same counts (plan-set413 C1): shop golden 302 lines, "sell failed", bot golden 86, bot runs 200 of 200, save golden 1,441.
- **Trap (cost one test round):** the robocopy of close-out 0c also copied the sample's OLD tests/ over the backup: golden files of 23 Dec (git-ignored, so git shows nothing) and 5 older test files. Fix used: only run_end.gd was committed, the rest restored, golden built again. Proposed for close-out 0c (owner not asked yet): add `/XD tests` to the robocopy. Also: TEST_PART counts 0/8 to 7/8, and s415z8 logs keep old runs in the same file (read after the last "=== try").
- **Rebuild:** claude/sample-339zz 201d6d6b, then in scripts/ui/run_end.gd `say_code` wrap the colour: `TH.as_dark(func() -> Color: return TH.c("bad" if err else "ok"))`.
- **Shoot again:** `bash claude/preview-set417/shoot.sh <out dir> <log name> <light|dark>` (~16 s, both themes can run at once).
- **Next:** nothing on this page. Seen, not ordered: the left plate covers 3 of 6 creatures · one team icon (yellow fox) has no frame.
