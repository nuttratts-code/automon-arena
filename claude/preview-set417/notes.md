# Set 417 (30 Dec 2026): run end page (plan-set413 A7), sample s339zzf/g

- **Owner's order (buttons):** page = A7 · B2 = only the bugs already noted for that page, the rest of the look stays.
- **B13, cause confirmed:** `run_end.gd say_code` picked its colour outside `TH.as_dark`, so a PC in light mode got the light-theme text (#1f7a4a / #b3261e) on the dark plate.
- **Fix (1 line, same way as resume.gd `say`):** the colour is read inside `TH.as_dark`. Light theme now = dark theme: #6fd49b / #ff8f86. Position, size, words: same.
- **Ids on the page (handoff 353d C1, run_end.gd):** already names in the sample (`_name_of`, 339zzg). Nothing to do.
- **Checks:** shots before / after, both themes (sheet.png) · Godot ui tests 40/40. Script errors in that test log: 8, none in run_end.gd (6 = detail_panel.gd:617 as on 29 Dec; 2 = app.gd:555 + battle.gd:567, a wait that outlives the test's page; app.gd = the backup, not touched here).
- **Backup:** not yet, comes when the owner says the page is OK (close-out 0c).
- **Rebuild:** claude/sample-339zz 201d6d6b, then in scripts/ui/run_end.gd `say_code` wrap the colour: `TH.as_dark(func() -> Color: return TH.c("bad" if err else "ok"))`.
- **Shoot again:** `bash claude/preview-set417/shoot.sh <out dir> <log name> <light|dark>` (~16 s, both themes can run at once).
- **Next:** owner looks at the page (F5) → OK = PICKS.md + backup, or a list of look changes = round 2.
