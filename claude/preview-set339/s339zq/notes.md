# set 339zq (22 Dec 2026, PC) — shop look applied to the newest sample s342h/g, shop bar first
## Owner
- "ใส่หน้าร้านลง s342h/g ได้เลย" (tab prep_layout closed). Button questions A/B/C not answered: the owner sent a crop of the shop bar (gold / reroll / lock / 5 cards / odds, 1600x900, still the OLD look) with "เอาจุดนี้ก่อน" → do not re-ask the other buttons (Fight, gear, side icons) until the bar is done.
## Done
`python -I claude/preview-set339/s339zp/apply.py D:/GitHub/automon-scratch/s342h/g` + headless import. Undo = the *.bak-s339zp files next to each changed file. Scene file = byte-identical to the test copy.
## Checks
- UI + project tests 39/39 before and 39/39 after. Shots 1600x900 dark TH · 1366x768 light TH · 1366x768 dark EN · 667x375 dark TH · 667x375 light EN: exit 0, 0 SCRIPT ERROR, MOVE CHECK PASS ×5, no clipped / off-screen part on any prep shot. English = env AM_LANG=en.
- ไม่ได้ตรวจ: 1920, design-critique, tells, full gate, the owner's running editor (it was open with the game running during the apply; the MCP link points at another folder, so the closed tab was taken from the owner's word — editor_layout.cfg still listed it, last written 16:10).
## Seen in the shop bar (nothing edited)
1. Odds row, Lv 1: "100%" ends ~7 px before the green gem, the other columns have ~26 px (fixed column width).
2. Light theme: empty slot frames are bright white, louder than the cards. The apply does not touch slot frames.
3. Reroll / Lock: faint 1-px black dots near the cut corners (339zp button 2), still there.
4. English: only Lock is translated here; สุ่มใหม่ and รอบหน้า have no text in ui_en.json and fall back to Thai.
5. 667x375: Lock 157x22, card names 5.5 px, next-round text 9.4 px. Outside the bar: gear + side icons 22x22; light theme "3" on the boss icon is dark on dark.
## Round 2 (owner: "ทำภาพตัวอย่างเลย" = findings 1-3; PIL mocks only, game not edited) — s339zq-2-samples.png, r2_mock.py
1. Odds row. Cause: prep.gd _fill_odds gives every number the width of "100%" (owner B1, set 325 step 8), so "0%" leaves free space and "100%" none. A1 = keep equal columns, +7 px (1600 wide) between them, tag +28 px. A2 (recommended) = same visible gap (18 px) everywhere, tag width unchanged; columns then move a little when the shop level changes → this changes the B1 rule, the owner must pick.
2. Light theme empty slot. Cause: line colour arena-line = #b9cbd5 in light, #34505e in dark (data/tone.json), while the plate is dark in both now. Mock = the dark colour in light too. Port: shop slots only; the token is shared with battle_view.gd and slot_cell.gd, leave those.
3. Dots. Place: the seam between corner piece and edge piece of the button frame (x 134-135 and 478 at 1600). The frame picture itself is clean there, so it comes from how the pieces are drawn (nine_frame.gd); exact mechanism NOT proven yet → prove with a test render before the fix.
critique / tells: ไม่ได้ตรวจ (small colour + spacing mock).
## Correction (owner, 22 Dec: "เคยเลือกเป็นแบบที่มันจะปรับขนาดตามตัวเลขไปละมั้ยนะ" = right)
Item 1 was ALREADY picked in set 339y (21 Dec, ../s339y/notes.md spot 1): **O2 + plate A** = equal gaps by the real number width AND the plate as wide as its content (Lv.1 about 22 px shorter, Lv.14 about 24 px longer at 1920), "Lv" keeps its x, the divider sits in the middle of the first gap, snapped to whole pixels. It was an outside sample only, never built into s342h/g. So A1 / A2 of round 2 are void: do not ask again. Claude's miss: grepped the code comment (set 325 B1), not the 339 notes.
## Next
1. List every shop-page pick in ../s339x .. ../s339zo notes that is not in s342h/g yet (known: 339y spot 1 odds strip, 339y spot 2 shield icon A) and show the list to the owner, so nothing is asked twice.
2. Items 2 + 3 of round 2 (light empty slot, seam dots): owner has not answered yet.
3. Build into s342h/g only on the owner's word → then the other buttons.
