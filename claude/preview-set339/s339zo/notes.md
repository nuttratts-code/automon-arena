# set 339zo (22 Dec 2026, PC) — samples before step 8x-e: light theme · rune offer · tribe icons. No game file touched
Owner answered "ขอดูตัวอย่าง" to all three questions → runtime samples on s342h/g (the popup / rune offer / name / continue code there is identical to r38port). **PICKED: A1 · B1 · C1 (owner, 22 Dec).**
Sheets: s339zo-1-light-theme.png · s339zo-2-rune-offer.png · s339zo-3-tribe-icons.png (1600x900, TH).
## Variants
- Q1 light theme: A1 = dark plate + dark-theme colours in both themes · A2 = new light plate, gold line (light panel colours, no black outline) · A3 = white popup as now. The cards-over-popup fix is in all three.
- Q2 rune offer (dark theme): B1 = new frame + gold buttons + z fix · B2 = z fix only · B3 = not touched. The before shot proves the same z cause as the popups: shop and bench cards stay bright over the dim layer.
- Q3 tribe shapes → card icons (glyphol_*, cut to ink, same slot size): C1 = all places · C2 = popups only (tribes, tribe, flag picker) · C3 = none.
## Build facts for the port (8x-e)
- rune_offer.gd reads `_panel.get_child(0)` as its ScrollContainer: a PopFrame at index 0 breaks it. Add the frame as LAST child with show_behind_parent = true (works in pop.gd too) — replaces the "index 0" note of plan line 8x-e.
- Frame numbers of the plan are right: margin_px 225, corner_scale 1/4.5, grow = 34.44 + content margin. The 560 texture also fits the 600-wide rune offer.
- Narrow buttons (< 80 UI, "ปิด"): s339zm_btn (120 wide) squeezed to ~40 blurs the middle of its top + bottom line (mipmap). Own texture 44 UI wide = `btn_s` (recipe in s339zo_light.py, dark + light); clean at x3.
- A1: set TH.dark = true while the popup content is built, give the popup its own theme built the same way, and keep it for shape _draw(); restore after.
- Corner badge on unit pictures (enemy mini board 30, run end 56): icon 14 / 21, TOP LEFT as on the shop card (bottom right lies under the stars).
## Findings for the owner
- Rune cards inside B1 keep their blue-grey box; the dark plate behind them is darker than before.
- The white icons carry no tribe colour; in the tribe popup only the dots stay coloured.
- Run end screen, light theme (already there, not from this round): dark text on the dark side panel, e.g. the top unit's name, is hard to read. Seen in s342h/g; r38port not shot.
## Checks
2 runs (light, dark): DONE, 0 SCRIPT ERROR, 0 MISS · x3 zoom: frame corners, rows, narrow button, badge · tells + design-critique ไม่ได้ตรวจ · phone sizes ไม่ได้ตรวจ (8x-g does them) · 780-wide popup not shot.
## Rebuild
Folder D:/GitHub/automon-scratch/s339zo: s339zo_light.py → run.sh 1600x900 light dark (s339zo_shot.gd from .gd.txt) → s339zo_sheet.py.

# Port (same day, r38port 7776ba4e) — plan steps 8x-e, e2, t1, t3, t4, t5, f done; 8x-g shot, waits for the owner look
Sheet: s339zo-4-r38port-look.png. Shots 1366x768, 844x390, 667x375 × light, dark: no clip / off (zoom-start/mid = on purpose), 0 SCRIPT ERROR, MOVE CHECK PASS. ui + project tests 41/41. ไม่ได้ตรวจ: full gate (step 9) · design-critique · tells.
Found while porting, fixed: narrow button kept the wide plate when it already had its size (gold line broke; test seen failing first) · accent button in the Log popup had dark text on the dark plate.
## Claude's own calls (ask at the look round, with those of s339zm / s339zn)
- Match details tabs: the picked tab is lit, the others have a darker frame (0.55), same text colour.
- Accent buttons inside popups (Log copy) = same gold plate as the rest.
- Unit picture tribe icon: top left, 14 (30-wide picture) / 21 (56-wide).
- Symbols popup: rarity name white under the card.
## Open defects, NOT fixed (need the owner's yes)
- Credits screen: a bench / shop card shows through it (same z cause as the popups). Fix = one z_index line in credits.gd.
- Run end screen, light theme: dark text on the dark side panel. Same idea as A1 = dark-theme colours there too.
- Phone sizes: card names 5.5–5.7 px, "รอบหน้า" 9.4–9.8 px, lock button 22–23 px high: sizes unchanged this round.
