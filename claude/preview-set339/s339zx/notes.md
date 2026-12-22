# set 339zx (22 Dec 2026, PC) — sell zone: the shop must show through again · sample OK, NOT built yet
Continues ../s339zw/notes.md "2 Sell text box". The owner: box in the middle is fine, "but wasn't the background see-through, the shop faintly visible, at first?" → yes (342w B1 / 342y A1 / 342z, owner F5 OK 7 Dec; picture ../../preview-set342/s342z/s342z-sheet.png).

## Owner's picks (22 Dec, buttons) — approved, build it
- **A2** creature in FRONT of the box (as now, no z_index change). S1 / S2 / S3 of 339zw are closed: the box stays in the middle.
- **B2** build into s342h/g, then STOP and wait for the owner's look before the windows page.

## Cause (proved)
prep.gd `_sell_hint` lays `_sell_edge` = a copy of Top/ShopPlate over the dark veil, so the border stays bright (342z A3). Then ShopPlate was an empty border picture (middle alpha 0). Since 339zp it is `s339zm_panel.png`, body + line in one picture (middle alpha 251 of 255) → the copy hides the whole shop. Test: only `_sell_edge` hidden → the shop shows again. The veil values never changed (0.42 while lifted, 0.62 in the sell zone).

## Sample — s339zx-1-see-through.png
s339zx_sell.gd.txt (real drag, run-time swap, no game file changed) in the test copy s339zp/g, bake_line.py → line-only picture, sheet_bg.py. Seen: dark 1920 TH + EN, light 1366 TH, dark 844x390 TH, 0 SCRIPT ERROR. Red line at 1920: now 141 / line-only 141 (top), 46 / 59 (bottom), x3 zoom clean. With no copy at all the line is the same at 1920, a little dimmer at 844 (64 against 76).

## Build steps (nothing of this is in a game folder yet)
1. Line picture: do not ship the 3516x636 one (~12 MB in memory). Same picture with the middle squeezed sideways: columns 0–150 + 150..w-150 resized to 256 + last 150 = 556x636, `data/ui_shop/s339zx_panel_line.png`, mipmaps on.
2. prep.gd `_sell_hint`, after the loop that copies ShopPlate's values into `_sell_edge`: texture = that picture · mode NINE (0) · margin_px 150 · corner_scale 1/4.5 · open_seams true (339zr). Grow values stay copied. Compare x3 with the sample.
3. Box: both NineFrames grow_left = grow_right = 7.7 (was 9.4 / 6.0) · `_sell_lbl` font_color = pop_skin.gd INK (before `_sell_lbl2` is duplicated).
4. apply.py like ../s339zw/apply.py (one() asserts, *.bak-s339zx, 2nd argument = copy .import + .godot/imported from the test copy, no headless import beside the owner's open editor).
5. s339zp/g → `TESTS_ONLY=ui,project` (39/39, 7 SCRIPT ERROR lines = normal) → shots → s342h/g → same → owner presses Play again.
6. Port note: r38port has the same bug (ShopPlate = the same picture, 339zn) → carry this fix with the port.

## Not checked
The built version (not built) · 667x375 · full gate · critique (skill not in this session).

## Owner's question: why is a phone screen in the tests?
The phone shot is the same shop page at 844x390, not another page. Why: ui.md "Phone audit" (set 159 A2) + build-plan "playable on phone and PC". Not decided: keep phone shots every round, or only once when a page is finished. No rule changed.

## Verdict: NEEDS WORK — sample approved, build not started (chat at 186k)

## Next (339zy)
1. Build steps above, then stop for the owner's look (B2).
2. After the owner's OK: windows page = ../s339zw/notes.md "Next (339zx)" points 2 + 3.
