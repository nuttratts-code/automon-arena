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
## Next
Owner says what to change in the bar → outside sample first → then the other buttons.
