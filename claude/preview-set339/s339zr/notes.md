# set 339zr (22 Dec 2026, PC) — shop bar: 4 owner-picked spots built into s342h/g
Owner's picks this round (buttons): A1 shop bar only (odds strip + shield on the cards) · B1 light theme empty slot = dark-theme colour, shop slots only · C1 fix the button dots, cause first · D1 the prep_layout tab is closed.
Sheet: s339zr-1-before-after.png. Undo = the *.bak-s339zr files beside each changed file.

## List: shop-page picks of 339x–339zo against s342h/g (read from the code, 22 Dec)
| # | Spot | Pick | State |
|---|---|---|---|
| 1 | Odds strip | 339y O2 + plate A | **built 339zr** |
| 2 | Shield on the steel cards | 339y A | **built 339zr** (detail panel uses the same picture, so it follows) |
| 3 | Shield in the left tribe column, 4 tiers | 339z A (../s339z/emb/*_A.png) | open |
| 4 | Fight: swords + text centred as one group | 339z A1 | open |
| 5 | Fight texts EN: Fight · Fight boss · Confirm · Move the extra unit first | 339z B1 | open |
| 6 | Empty board: full-colour button, no standing label, warn only on press | 339z order | open |
| 7 | Message plate over Fight (empty board, rest slot): silver, icon left | 339zc E1 F1 J1, 339za D1 | open |
| 8 | Wins / lives hover box: silver plate | 339zc | open (scene style Style339_tip) |
Already in: panel C1, strip frame S1, Q1 band, K2 gap, tribe strip L1, card footers, quiet "รอบหน้า" + 0 %, popups over cards.
Other pages (their turn later): give-up window, old popups, rune offer, tribe icons in popups, battle + result.
Never picked: EN words for สุ่มใหม่ / รอบหน้า (samples used Reroll / Next round).

## How (apply.py, run on the test copy s339zp/g first, then s342h/g; both hold the same files)
1. prep.gd `_place_odds`: "Lv" keeps its x (4.84 UI from the tag edge = under the button names) · gap 9 UI everywhere · divider in the middle of the first gap · plate ends as far after the last % as it starts before "Lv". It runs after the row's own sort. Claude's small choice: pairs and divider sit on whole screen pixels, so gaps can differ by 1 px.
   Plate width at 1600, right end: Lv.1 562, Lv.14 601, was 580 at every level.
2. glyphol_steel.png = ../s339y/shield/glyphol_A.png.
3. prep.gd empty shop slot: line = tone.json dark `arena-line` in both themes; the token itself is untouched (battle_view.gd uses it).
4. Dots: **cause proven** — nine_frame.gd draws 9 pieces, each with Godot's UV clamp (clip_uv, default on); at a seam the clamp makes the GPU pick another mipmap, so the outer row draws dark there. Same run, only this switched off: 7 pixels change around the two buttons and the dots are gone. Fix = new NineFrame property `open_seams`, on for Reroll + Lock only. Other NineFrames keep the old drawing until their page's turn.

## Checks
- UI + project tests 39/39; 7 SCRIPT ERROR lines in the log, the same number as before this round. My first version added errors (get_viewport() before the screen is in the tree); fixed, then everything was re-run.
- shots.gd 1366x768 dark EN · 1366x768 light TH · 667x375 light TH: 0 SCRIPT ERROR, MOVE CHECK PASS ×3, no clipped part. s339zr_shot.gd 1600x900 dark + light on s342h/g; 1920x1080 and 667x375 dark on the test copy (before the get_viewport fix, which does not change the drawing).
- ไม่ได้ตรวจ: design-critique, tell count, full gate, the owner's running editor / game.

## Next
Owner looks at the sheet / the game (restart it, the running one is from before this change) → spots 3–8, still the shop page → next page.
