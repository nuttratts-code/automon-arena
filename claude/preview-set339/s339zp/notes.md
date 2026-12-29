# set 339zp (22 Dec 2026, PC) — shop page: back on the newest sample game, r38port shop look put in (test copy)
## Owner's answers this round
- One page at a time (A1 other pages stay as they are · B1 shop first · C2 merge to main only after all pages are OK).
- "ทำไมกลับมาใช้หน้านี้": Claude had opened r38port, which is behind the sample game s342h/g (no side icons + gear, trophy / lives numbers, speed chip, padlock on locked cards, detail panel, fx). **A1: shop work goes on in s342h/g; r38port rests.**
## Done (TEST COPY D:/GitHub/automon-scratch/s339zp/g; s342h/g itself NOT touched yet)
`python -I apply.py <game root>` = plates panel / odds / strip (scene blocks were identical to r38port before 339zn, checked by the script), Q1 band, K2 bench gap, darker card footers (set 402 spot 1), quiet "รอบหน้า" + 0 % (spot 3). Writes *.bak-s339zp. Left out: popups, rune offer, tribe icons, rune popup, symbols popup (other pages).
- Q1 band ends at the lives NUMBER + 9.5 UI (K2 gap 5.43 + card art inset 4.07) instead of heart + 14.93; bench_hand finds LivesNum at run time, falls back to the heart.
- The darker card frames are shared: every place that draws a shop card shows them.
Why a copy: the owner's editor (PID 8160) has scenes/prep_layout.tscn open (editor_layout.cfg); a Ctrl+S there would overwrite the change. Owner saves + closes that tab → run the script on s342h/g.
## Checks
shots.gd 1366x768 + 844x390 dark on the copy: exit 0, 0 SCRIPT ERROR, MOVE CHECK PASS ×2, no clip; `off` = card View only (also in the untouched sample). ×3 zoom looked at. Phone: Lock 163x23, gear / side buttons 23x23, card names 5.7 px (as before). ไม่ได้ตรวจ: 667x375, light, EN, 1920, ui tests, design-critique, tells.
## Buttons (owner asked "ตรงปุ่มกดมีจุดควรปรับมั้ย") — found, nothing edited
1. Start-fight with an empty board: alpha 0.7 (prep.gd:1571) → the ground shows through the plate. The all-locked state next to it already uses a solid dim (0.55).
2. Reroll: 1-px black dots under the bottom gold line near both cut corners (x 115 / 408 at 1366), in the untouched sample too. Cause not looked for.
3. Phone 844: Lock 23 px high, gear + 3 side icons 23x23 → hard to tap (floor 24).
Fine as is: text and icon of Reroll / Lock are centred within 1-2 px; locked cards show their padlock.
## Next
Owner looks at the copy → closes the prep_layout tab → apply to s342h/g → button fixes picked by the owner (sample first) → next page.
