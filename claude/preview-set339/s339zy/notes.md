# set 339zy (22 Dec 2026, PC) — sell box: the shop shows through again · BUILT in the sample game, waits for the owner's look
Continues ../s339zx/notes.md (cause, picks A2 + B2, build steps). Picture: s339zy-1-built.png.

## Owner (22 Dec)
- A2 creature in front of the box, box in the middle, shop faintly visible · B2 build into s342h/g, then stop.
- **Phone screen: "ข้ามไปก่อน ยังไม่ใช้"** = no phone shots or phone checks in set 339 until the owner asks for them (neither C1 nor C2). ui.md "Phone audit" itself is not changed; before a release the phone check is still open.

## Built (s339zp/g and s342h/g, the same files)
- `data/ui_shop/s339zx_panel_line.png` 556x636, mipmaps on (bake_line.py): the panel's gold line only, middle alpha 0.
- prep.gd `_sell_hint`: `_sell_edge` uses it (NINE, margin 150, corner 1/4.5, open_seams; grow values still copied from ShopPlate) · box grow left = right = 7.7 · text colour = pop_skin.gd INK.
- test_ui.gd `test_prep_set213_parts`: the border copy's picture must be see-through in the middle.
- Veil values, z order, box place: not touched.
Rebuild: ../s339zw/apply.py → bake_line.py (test copy: --import, mipmaps/generate=true, --import again) → apply.py <game> [<game that already imported it>]. Undo = *.bak-s339zx.

## Checked
- New test on the old code: FAIL 1/39 (the guard catches the bug) · new code: PASS 39/39 in both games, 7 SCRIPT ERROR lines as before.
- Real drag, 0 SCRIPT ERROR: s339zp/g 1920 TH + EN dark, 1366 TH light · s342h/g 1920 TH dark. Lift → sell zone → left → back → drop: sold, gold 9 → 12, shop back to normal.
- Against the 339zx sample (1920 TH dark, in the zone): the line, veil and box are the same; only the swaying shop cards and the moving scene differ. x3 zoom of 4 corners + box: line even, no dark dots, text sharp.
- Box text: Thai 15 px left / 17 px right, English 16 / 16 (1920).

## Not checked
Phone sizes (owner: skip) · full gate (sample folder) · critique (skill not in this session) · the owner's own editor run.

## Port note
r38port has the same bug (ShopPlate = the same picture, 339zn): carry picture + prep.gd + test with the port.

## Shop card (owner asked 22 Dec: "anything to adjust on the card itself?") — looked at only, nothing changed
Shots real-sold (1920 dark) + lth-sold (1366 light), zoom x3 / x4: frame, name, price, chip digits clean; the cream / orange rim + sway on Steerhino and Crowash = owned-copy marker (prep.gd 1736), not a flaw.
One thing to pick: the stat chips cover the bottom of the picture (Steerhino's feet, Snaitle's base, Eelect's belly). No owner decision about the feet found in the 339 notes (r4, 9 Dec: "chips may overlap the card frame" = detail card).
- D1 leave as is · D2 samples outside first (picture up / a little smaller / chips lower), the creature art itself untouched.

## Verdict: COMPLETE WITH NOTES — waits for the owner's look

## Next
After the owner's OK + card pick D1 / D2: windows page = ../s339zw/notes.md "Next (339zx)" points 2 + 3 (pop.gd + popups.gd, 12 windows, sample first).
