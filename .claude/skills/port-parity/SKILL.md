---
name: port-parity
description: JS ↔ Godot parity (parity / พอร์ต / ผลไม่ตรงกัน / golden): JS core is the reference — rebuild golden fixtures from JS and replay them in Godot until every log matches. Use when a set edits a src/core file with a "change both" comment, game.json values, or godot/scripts game logic.
---
# port-parity (set 209 — runbook from plan-godot-migration §2/§3; the CI job `godot` runs the same commands)

> Rules: claude/plan-godot-migration.md §2–§3 — they win if anything differs (description trimmed set 219 A1).

1. **Find the pairs:** `git diff --name-only origin/main...HEAD -- src/core godot/scripts godot/data` → for each changed src/core file `grep -n "change both" <file>`: the .gd file and test named there change in the same commit (and the other way round). JS is the reference — never bend JS to match Godot unless JS is the bug (skill `find-cause`).
2. **Values or data changed:** `cd src && node tools/exportdata.mjs` → godot/data/game.json + hash (CI fails when it is stale). Game values themselves only through `balance-import` (HARD RULE 6).
3. **Golden fixtures:** `cd src && node lab/golden.mjs` → godot/tests/golden/ (git-ignored, ~180 MB, always rebuilt from the current core — never trust an old set).
4. **Godot tests:** engine = cloud `bash godot/tools/get_godot.sh <scratch>/godot` · owner's PC = the console exe (skill `ui-work` step 4e). While developing: `TESTS_ONLY=battle,rng bash .claude/scripts/godot-run.sh <godot> --headless --path godot -s res://tests/run.gd` (names = tests/test_<name>.gd). Before merging, the full run in the background (~11 min): `LIMIT=900 bash .claude/scripts/godot-run.sh <godot> --headless --path godot -s res://tests/run.gd -- --require-golden` → last line `GODOT TESTS: PASS n/n` (grep it; never trust the exit code alone). **Set 342g:** a fresh worktree has no `godot/tests/golden/` (not in git) → run `cd src && node lab/golden.mjs` (~80 s) first, else 11 golden tests fail at once and the 11 min are lost · start this full run in the background at the same time as merge-code step 3 setup (both ~3–11 min), not after the gate. Windows-only fail `test_stage.gd::test_golden_stage_exact` (js_pow) = known, judge by CI (gdscript.md §7).
5. **Run code both ways:** `cd src && node lab/golden-save.mjs check ../godot/tests/golden/godot-arun1.txt` and the same for `godot-ui-arun1.txt` (a Godot-made ARUN1 code must open in the Balance Room reader).
6. **Mismatch = find the cause first (HARD RULE 5):** narrow to one battle/run and the first differing event, then walk the §3 risk list: 32-bit math (`imul`, `>>> 0`) · `js_round` vs `round()` · sort without an index tie-break · int vs float division · float parse (golden floats are `{"$f": bits}`) · dictionary / key order.
7. **A new ported file:** break the .gd on purpose once → its test must fail → restore (sets 193/194 did this). Add the "change both" comment to the JS file.
8. **Record:** commit `ripple:` line names both files; the Relay line says `Godot tests n/n (golden)`. A run that did not happen or did not finish (no engine, cloud without Godot, LIMIT hit, golden missing, Windows-only js_pow fail judged by CI) is written `Godot tests ไม่ได้ตรวจ (<why>)` or `n/n except <test> (<why>)` — never a bare n/n (claude/workflow/replies.md "Check results", set 368b 1a). Then skill `merge-code`.

Security: ③ golden + game.json are data only (JSON, validated on load) · ④ godot/tests/ and tools/ are excluded from every export.
