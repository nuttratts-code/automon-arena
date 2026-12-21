# set 339zg (21 Dec 2026, PC) — gold gradient at the shop panel's bottom corners (samples only, s342h/g untouched)
**DROPPED by the owner the same day: the order meant the odds strip's bottom-right cut, the panel stays C1 → ../s339zh/notes.md. J and the strength question below are closed.**
Owner's order "เพิ่มไล่สีมุมล่างของแผงร้านหน่อย" + picks in the paste-message: G1 both bottom corners, middle stays dark · H1 border line only · I1 give-up window the same. Kept: C1 B4 E1 F1 P1 Q1 K2 M1, divider after "Lv.6" gold. Continues ../s339zf/notes.md.
Sheets: s339zg-1-shop-{th,en}.png in game / last round / G1 ×2 strips, 1:1 · s339zg-2-window.png give-up window last round / new, TH + EN · s339zg-3-corner.png bottom-left ×1.6 · s339zg-full-{th,en}.png whole screen last round / new. 1600x900 rendered, not stored.
## Recipe (s339zg_sheet.py CORNER, panel and window the same)
Same line colours (#ffdf8c lit → #2a2a24 dim), only the amount changes: .85 at the bottom-left corner and along the whole bottom-right cut (was ~0 and .55; top-left = 1, still the brightest) · fades (squared) along the bottom over 30 % of the width from each side · up both sides over 50 % of the height. Bottom edge at 1920, left → right: 182,160,103 → 105,95,65 (10 %) → 36,36,31 (30–70 %) → 178,157,101. Claude's small choice: the .85 strength (owner can ask weaker / stronger).
## Open question for the owner: J the odds strip under the now golden bottom-left corner
B4 = "the strip's line takes the colour of the panel's bottom edge where they touch". That edge is no longer one colour, so two readings, both drawn:
- J1 (Claude recommends): the strip keeps last round's dark line (36,36,31). One gold line at the corner; the strip hangs behind it.
- J2: the strip's line follows the panel column by column (gold left end → dark by ~1/3 of the panel width). Closest to the wording of B4, but three gold lines (Lock button, panel, strip) stack within ~55 px at the corner.
## Checks
4 runs (1600x900, 1920x1080; TH + EN), 4 DONE, 0 SCRIPT ERROR · all rects = 339zf's · ×4 zoom of both corners at 1920 + 1600: thickness even, no steps, no blur ✓ · tells 1 (thin line + soft shadow = the owner's popup recipe, kept) · design-critique ไม่ได้ตรวจ (not in this session) · phone sizes ไม่ได้ตรวจ.
## Rebuild
Edit S in run.sh; copy one earlier run's r-*.log there for the rects, and s339zg_shot.gd.txt as s339zg_shot.gd: `python s339zg_sheet.py <root> <s342h/g> <out> bake` → run.sh → same with `sheet`.
## Next (339zh)
1. Owner picks J (+ strength) → 2. draft the painted-pieces brief for popup plates + shop panel (target crop + our piece + brief shown to the owner first, all edits collected, then ONE GPT call) → 3. the F1 batch (../s339zf/notes.md). Rule R goes into claude/ui-patterns.md at the port; no port until the owner orders it.
