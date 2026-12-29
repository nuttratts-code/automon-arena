# set 339zh (21 Dec 2026, PC) — gold gradient at the ODDS STRIP's bottom-right cut (samples only, s342h/g untouched)
Owner after ../s339zg: "กรอบร้านดีแล้ว ที่ให้เพิ่มคือ มุมล่างขวาของตรงนี้" + a crop of the odds strip. Asked back → the panel = last round's C1. So the "bottom corner" order was always the strip's own cut corner.
**Agreed now:** panel C1 and the give-up window as in 339zf (339zg's G1 / I1 gold corners dropped) · strip line dark as B4, gold only at the bottom-right cut · divider after "Lv.6" gold · B4 E1 F1 P1 Q1 K2 M1 stay.
Sheets: s339zh-1-shop-{th,en}.png last round / S1 / S2, 1:1 · s339zh-2-strip.png in game / last round / S1 / S2 ×1.6, TH + EN. 1600x900 rendered, not stored.
## Recipe (s339zh_sheet.py AMT, bake4)
Full gold on the cut, fades (squared) left along 30 % of the strip's width and up the right edge until it meets the panel; line only, fill untouched. Colours = the panel's line (#ffdf8c / #2a2a24).
- **S1 (PICKED)** = the same amount as the C1 panel's own bottom-right cut (.55 → 136,121,80 at 1920): strip and panel are one family.
- S2 (not taken) = .85 (191,168,107): clearer at real size, but brighter than the panel's own corner.
## Checks
4 runs (1600x900, 1920x1080; TH + EN), 4 DONE, 0 SCRIPT ERROR, rects = 339zf's · ×4 zoom at 1920 + 1600: thickness even, no steps ✓ · tells 1 (as before) · design-critique ไม่ได้ตรวจ (not in this session) · phone sizes ไม่ได้ตรวจ.
## Rebuild
As ../s339zg/notes.md with s339zh_sheet.py + s339zh_shot.gd.txt + run.sh here.
## Next (339zi)
1. DONE: owner picked **S1** (21 Dec) → 2. draft the painted-pieces brief for popup plates + shop panel + strip (target crop + our piece + brief shown to the owner first, all edits collected, then ONE GPT call) → 3. the F1 batch (../s339zf/notes.md). Rule R → claude/ui-patterns.md at the port; no port until the owner orders it.
