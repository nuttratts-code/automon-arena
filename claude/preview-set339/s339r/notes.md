# s339r (8 Dec, PC) — A1 frame off-dim fixed · M3 locked-card look in the shop (sample s342h/g only · r38port untouched · values same · no gate/publish)

Owner: A1 yes (fix) · "ทำเลยไม่ต้องถาม GPT" → no ChatGPT opinion this round (A2 GPT step dropped by the owner) · M3 on flat + 3D card (as proposed, D1).

## A1 button frame dims when the button is off
- nine_frame.gd `_enter_tree`: also `_btn.draw.connect(queue_redraw)` (+ disconnect in `_unhook`) → the button redraws when `disabled` changes, the frame follows (×0.62 `disabled_tint`, unchanged).
- Measured (probe s339r_m3.gd): reroll button area vs the on state = 23,854 px changed at 1600 (32,871 at 1920), mean colour (51,64,65) → (39,46,46), both off cases (all locked · gold 0). Matches the s339q forced-redraw number (23,984). Text + icon stay bright (only the painted frame dims — as before).

## M3 locked shop card (owner pick s339q)
- shop_card.gd `fill(..., locked := false)`: `Card.modulate = LOCK_DIM` (0.6, measured on the s339q mock) + `LockBig` visible. LockBig = new TextureRect in scenes/shop_card.tscn (child of ShopCard, outside Card so it is not dimmed), game padlock icon_lock_s336t.png, anchors x 0.375–0.625, y 0.22–0.62, keep aspect centred — editable in the editor.
- The 3D hover card shows it too (card3d.gd `fill_card` + shop_card3d.gd `fill_from` pass `locked`, last_fill[7]); prep.gd `_fill_shop` passes `s.locked`.
- Backups `*.bak-s339r` beside each file (nine_frame.gd, shop_card.gd, shop_card.tscn, card3d.gd, shop_card3d.gd, prep.gd).
- Shots (probe tools/card3d_test/s339r_m3.gd, seed 4242, 1600×900 + 1920×1061): s339r-1600-rows.png · s339r-1920-rows.png (none · lock 2+4 · hover 3D · all locked · gold 0) · s339r-{1600,1920}-zoom3.png (locked rest · locked 3D · unlocked).
- Seen on the 3D card: stat chips stay full bright (the 3D card lights its chips from its own copy, chip_vp), the flat locked card's chips are dim. Not changed — owner call.
