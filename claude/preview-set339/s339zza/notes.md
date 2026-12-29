# set 339zza (23 Dec 2026, PC) — lifted card's shadow past the gold line (again) + detail panel pushed down · FIXED in the sample game, waits for the owner's look
Continues ../s339zz/notes.md. Picture: s339zza-1-built.png (before | after, 1920 dark).

## Owner (23 Dec)
- Shot of a picked shop card: "เงาการ์ดตอนที่เลือกแล้วเงาทะลุเคยแก้ไปแล้วหนิ ทำกลับมาเป็นอีกแล้ว".
- Buttons: **A1** fix the shadow + add a test · **B1** detail panel back to its old place.
- Asked in the same chat, NOT answered (the shadow report came instead): paw slot of 339zz OK? · the 12 windows: all at once / 2 rounds / one by one · the word รูน → อาหาร in the windows · English for the other 11 windows. Do not take any of them as decided.

## Cause (measured, 1920x1061)
- 339zp (22 Dec) put s339zm_panel.png on Top/ShopPlate: plate + baked soft shadow in one picture, drawn WHOLE, grow_bottom 5.0 → 22.56.
- Two scripts measured from the picture's bottom as if it were the plate's edge:
  - shop_card3d.gd `_line_row` (339u4r4 shadow cut, 13 texture rows x corner_scale): cut at row 291, gold line at 250 → shadow seen down to row 259 (hover) / 270 (pick).
  - detail_panel.gd `_panel_rect`: top of the panel 304 instead of 265 px, panel 40 px shorter; gap under the shop 51 px instead of 9.
- No test looked at either, so 339zp–339zz passed 39/39 with both faults in.

## Fix (s339zp/g, then s342h/g; same files in both) — apply.py <game> test, then fix
- shop_card3d.gd: `line_ui()` = picture bottom − 90/636 of the drawn height (rows 546–550 gold, 551–554 dark rim, 555–635 shadow).
- detail_panel.gd: `_shop_end()` = the plate's edge (picture bottom − 17.56/141.32 of the drawn height) = exactly the old place.
- tests/test_ui.gd `_shop_plate_edge_bad` (in test_prep_set213_parts): reads gold line + edge from the picture itself and compares both scripts with it, so the next panel picture cannot move them unnoticed.
- No scene file touched. Undo = *.bak-s339zza.

## Checked
- Test on the old maths: FAIL "cut at picture row 627.8, line at 547"; with only the shadow fixed: FAIL "picture row 636.0, edge at 555"; after the fix PASS 39/39 in both games, 7 SCRIPT ERROR lines as before.
- Shots (same frozen frame with / without the shadow), hover + pick, 0 SCRIPT ERROR: 1920x1061 dark last + middle card, light middle card · 1600x900 dark + light last card. Last shadow row 250 (gold starts 251) and 211 (gold starts 213). Panel: badge top 265.3, bottom 824 at 1920. s342h/g itself: 1920 dark last card, panel the same.
- ไม่ได้ตรวจ: 1366x768 · phone sizes (owner: skip) · English · bench cards (no cut there, code path unchanged) · full gate (sample folder).

## Found, not touched
- Detail panel in the light theme: the coloured words of the skill text ("เมื่อล้ม", "+5") use the light theme's dark colours on the dark panel = hard to read.

## Port note
r38port has neither the lifted card's drop shadow (card3d.gd drop_*) nor its cut → when it is ported, carry `plate` + `line_ui` + `_line_row` + card3d.gd's drop clip, detail_panel.gd `_shop_end` and the test.

## Verdict: COMPLETE WITH NOTES — waits for the owner's look
Claude's own call (ask): the panel went back to the exact old pixel place; the new plate's rim ends 1 px higher, so the gap reads 10 px, not 9.

## Next (339zzb)
Owner's look at this + the paw slot → the 4 open questions above → windows page (../s339zw/notes.md "Next (339zx)" 2 + 3).
