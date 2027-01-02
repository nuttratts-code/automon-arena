# Set 420 notes: hub tab "ไอเทม" (list of the rune objects)

**State (2 Jan 2027, 2nd chat):** merged to main 18c0c877 (GATE: PASS, hub suites 24/24, e2e_runes 41/41). Picture: r2-1600.jpg (r1 = before the fixes).

## Owner's answers (buttons, 2 Jan)
- **A1** he types the names in the hub only; when he says it is complete, Claude shows an old / new table and, after his OK, puts them into the Balance Room (replaces set 346 D2 "he types them in the Balance Room"; HARD RULE 6 still holds).
- **B1** press the picture in use (one per rune) + button "วาดใหม่" when neither is right.
- **C1** first set left, second set right; the 19 missing ones say "ยังไม่ได้วาด".
- **D1 D2 D3** the three passed pictures are in (53 runes, they start picked) · a note box per rune · a box for the English name (the Balance Room has no such field yet, kept in the hub).
- **E1** the hub must be restarted once to show the tab: ASK HIM right before it (unsaved work in the hub page would be lost).

## How it works
- Code: tools/asset-hub/runes.js (page), runelist.json (groups + the three passed ones), server.mjs "rune objects tab", style.css end, tests/e2e_runes.py.
- Pictures are read from claude/preview-set418 (h, h2, r6-px-*), so the 19 missing ones show by themselves when they land in h2/ as px-<ID>.png (reopen the tab).
- His answers: art/hub/runes/latest.json, per rune {rev, star 0/1/2, redo, name ("" = unchanged), en, note} + history.jsonl. Not in git until committed by name, like stillpicks.

## Claude's own calls (tell him, he may change them)
Tab name "ไอเทม" · Thai name at most 16 letters (the game cuts longer ones, stage.js RUNE_NAME_MAX), English 24 · filters ทั้งหมด / ยังไม่เลือก / เลือกแล้ว / วาดใหม่ / ยังชื่อเดิม · a warning when two runes have the same name · small picture top right = real size in the game.

## Left
- [x] 1. Shots looked at: the filter row hid under the hub's own bar on the first screen → on this tab that bar scrolls away (the bar never stuck past one screen anyway) · "เดิม …" and "ชื่อซ้ำกับ …" are two parts, only the warning is amber · contrast of the pressed filter's number + the grey box texts raised. Left as it is, hub-wide: thin box borders (1.6:1), the phone header.
- [x] 2. README section + table row, skill food-picture step 9.
- [x] 3. All suites on fresh copies; review (low) found 4, all fixed with a test each: a damaged latest.json is never written over · a pasted tab becomes a space · the last text is kept when the page closes during a save · a redraw waits for a running save.
- [x] 4. setup 352/352, gate, main.
- [x] 5. Hub restarted 2 Jan 11:43 after his yes (no unsaved work), tab checked: 53 runes, no broken picture, 19 "ยังไม่ได้วาด".
- [ ] 6. He reviewed 2 Jan (39 picked, 14 to draw again). The rest = claude/preview-set418/list-418k.md: names table → Balance Room, draw 13 + copy F1 from 6 Jan 11:50, passed pictures → PROVENANCE + PICKS.

## For the next hub test run
- All suites at once = tools/asset-hub/README.md step 6d + tests/run_parallel.sh (owner B1, merged 3b56598c). The old D:/GitHub/automon-scratch/hub-suites-parallel.sh is no longer needed. The fake server needs a picture ≥ 512 px (README 6 ⑤; a rune picture failed e2e_sketch).
- Playwright trap: `page.evaluate("{ ...; window.fetch = async (...) => ... }")` ends in a function, so Playwright CALLS it with null (GET /null, a false "page error"). End the text with `0`.
