# set 339zzh (23 Dec 2026, PC): name + continue pages could not be clicked, bent main button · sample only · COMPLETE (waits for the owner's play)
Owner's report: the continue page takes no click · the frame of เล่นต่อ is bent. Picks: A1 (fix all) · B1 (also ไปรอบถัดไป after a fight, set 347 button) · C1 (copy answers on the continue page).
Sample: D:/GitHub/automon-scratch/s339zzf/g (s342h/g not edited). No repo code, no values, no gate, no publish. Rebuild: s339zzg patches p1–p6, then `p7.py` here (paths are literal) + `click.gd.txt` → tests/click.gd.

## Causes (all from 339zzg except the last two)
- **No click:** resume.gd + name_screen.gd put the dark fade in a `top_level` node with mouse STOP. Godot gives a top_level node the mouse before its parent's own children, although it is drawn behind them. All 4 buttons of the continue page, the field + button of the name page. → the fade ignores the mouse; the page itself still stops it (checked at 7 empty spots).
- **Why it was not seen:** test_ui.gd emits the page's signals itself, and 339zzg used mouse events only for drags in the shop.
- **Bent frame:** fight_btn.png is 9-sliced with a 70 px corner cell, but its cut needs 85 × 101 px (inner line); the rest was in the stretched middle. → 104 px (`PB.FIGHT_M`), same corner size on screen. Other plates measured (info, lock, silver, slot, small button): their cuts fit their cells.
- **Script error at the run end:** the hover code of the main button kept a frame that a second render had freed. → looks the frame up, connected once.
- **ไปรอบถัดไป** (battle.gd, set 347): same 70 px cell, bent less (3.6 px of the baked picture, เล่นต่อ 20.1).
- **Copy on the continue page:** the answer went to the shop's hidden message plate, in s342h/g too. → `_say_code` uses the page's own line.

## Checked
- New test tests/click.gd (mouse events on the running game, every page + window): unfixed 28/171 FAIL (every fault above seen), fixed 168/168 PASS: TH headless, TH 1920x1061, EN 1366x768. Run: `click.sh` here.
- Suites ui + project + credits 46/46, the same 6 script errors in the log as before. One normal start of the game with a saved run: no error.
- Corners of the main button looked at ×6 on 5 pages, TH 1920 + EN 1366.

## Not checked
- A hand on a real mouse (the test sends mouse events) · hover brightness of the main button by eye · x3 zoom of slot outline, silver clock, credits plate, message plate (only their corner sizes were measured).
- English: the copy answer is still Thai text (part of #15, owner's wording).

## Port
tests/click.gd should go to godot/tests with the port and into the gate: it runs headless in ~20 s.
