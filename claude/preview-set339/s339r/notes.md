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

## Next (339s) — owner order at the end of this chat (not started: chat at 176k)
- Owner asked: do other games unlock on reroll? Found (thin, partly general knowledge, unverified): TFT = one lock for the whole shop, reroll = new shop + lock off; Hearthstone BG freeze = refresh replaces the tavern (wiki silent on frozen + refresh); Super Auto Pets = per-slot freeze survives a roll. Ours = per-card like SAP; the button flip was only "not every card locked".
- **Owner order:** "ตอนกดล็อคจะให้เลือกตัวก่อน ว่าอยากล็อคตัวไหน พอกดรีโร ก็ค้างล็อคไว้แบบนั้น รวมถึงปุ่มด้วย" = pressing ล็อก first lets the player pick which cards to lock; a reroll keeps those locks AND the button stays in its locked look.
- Clashes to show first (CLAUDE.md conflict check): s339q owner C / L3 "lock button works as before, nothing added" · set 325 step 8 C1 (lock all → button reads ปลดล็อก) · lock-all behaviour of prep._lock_all. Probably UI only (core shop.gd toggle_lock + reroll already keep per-card locks) — check SH.toggle_lock / reroll before saying so.
- Unsure points to ask (one AskUserQuestion round): ① pick mode: press ล็อก → tap cards → press again / ✓ to finish, or each tap locks at once? ② keep direct tap on a card to lock (without the mode)? ③ bought slot refilled on reroll: new card unlocked (button still locked look) or auto-locked? ④ when does the button/locks end: manual only, or next round? ⑤ button words/look in pick mode (TH + EN) · ⑥ 3D locked card chips dim like the flat card?
