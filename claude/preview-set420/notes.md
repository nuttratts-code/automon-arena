# Set 420 notes: hub tab "ไอเทม" (list of the rune objects)

**State (2 Jan 2027, closed mid-set at 231k tokens):** tab built on branch `claude/hub-runes-420` (worktree D:/GitHub/automon-scratch/hub420), own suite e2e_runes 31/31 on a test copy. Not merged, the owner's hub does not show it yet. Picture: r1-1600.jpg.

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
- [ ] 1. Look at the shots at 1600 / 1100 / 390 (the empty line between name and effect is 20 px, kept for "เดิม …"; the phone header is the hub's old one), skills design:design-critique + accessibility-review.
- [ ] 2. README section "Rune objects tab" + the data table row; skill food-picture: "he sorts on the hub tab, read art/hub/runes/latest.json".
- [ ] 3. Test copy again (README "Testing on a test copy"), launch entry asset-hub-test → the worktree's server.mjs (put .claude/launch.json back after); e2e_runes + the other suites.
- [ ] 4. merge-code: setup → gate → main. Ripple: plan-set346 D2 + step 1 (done 2 Jan), handoff line.
- [ ] 5. Home folder to main, ask him (E1), restart the hub (README "Run"), open the tab for him.
- [ ] 6. He reviews. Then: names table → Balance Room, "วาดใหม่" list + the 19 (from 6 Jan 11:50), passed pictures → PROVENANCE + PICKS.
