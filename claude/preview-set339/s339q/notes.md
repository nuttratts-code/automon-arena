# s339q (8 Dec, PC) — lock button: L4 cause · R1 · locked-card look mocks (sample s342h/g only · r38port untouched · values same · no gate/publish)

## A1 L4 "reroll unlocks by itself" — cause found (display, not game rule)
- Probe s342h/g/tools/card3d_test/s339q_l4.gd (1600×900, seed 4242). Kept every lock: lock→reroll (also real mouse clicks), lock→new round, lock→free reroll ×2.
- **Reproduced with the owner's order (buy → lock all → reroll):** the bought slot is empty, reroll fills it with a new UNLOCKED card → `lock_all_on()` false → button back to ล็อก + open padlock, while the other 4 cards stay locked (E3: `["SF-2", "PL-1*", "WN-2*", "SF-2*", "WN-2*"]`). With L1 (no mark on cards) it reads as "everything unlocked".
- Owner C (L3): lock button works as before, nothing added → L4 is answered by the locked-card mark (A3), no game-rule change (core shop.gd untouched).
- Probe note: Input.parse_input_event needs window px (`root.get_final_transform() * canvas pos`); canvas px clicked the wrong button.

## A2 R1 (owner B1) — done in sample
- prep.gd (backup prep.gd.bak-s339q): `shop_full_locked()` = every slot holds a locked card (empty slot → false); `btn_reroll.disabled |= shop_full_locked()` (paid and free). Price colour untouched.
- Probe s339q_r1.gd: start off=false · all locked off=true · free=1 + all locked off=true · buy one (empty slot) off=false · reroll fills off=false · lock again off=true · unlock all off=false. 1600 + 1920. Sheet s339q-r1-sheet.png.
- UI only: `app.do_reroll()` itself is not blocked (no other path calls it).
- **Found: the off look never shows.** nine_frame.gd `colour_now()` returns ×0.62 when the button is disabled, but the frame redraws only on mouse enter/exit/down/up — not when `disabled` changes (probe s339q_dim.gd: colour_now 0.62 but 0 px change; forced queue_redraw → 23,984 px change). Same for the 339p gold-short state. Fix waits for the owner.

## A3 locked-card look — research + mock
- Research (web results thin; visuals partly from general knowledge): TFT = one lock button for the whole shop, padlock closes; Hearthstone Battlegrounds / Super Auto Pets = "freeze" (frozen cards get an ice look and stay); Backpack Battles = reserve per item via its price tag (guide). Ice look avoided (our own look, no frost-tribe clash).
- Mock s339q-lockcard-mock.png (cards 2 + 4 locked, game padlock icon_lock_s336t.png): M1 round badge top-right · M2 tab hanging on the card's top edge · M3 card darker + big padlock. No gold ring (set 325 step 8 D4: owner no gold lock ring on shop cards).
- Next: owner picks → one ChatGPT second opinion (owner D1) → put in the sample.

## Owner pick (end of chat, 170k → close-out)
- Locked-card look = **M3** (card darker + big padlock centred). Frame off-dim fix: owner did not answer yet → ask in 339r.
- Next 339r: ChatGPT second opinion on M3 (owner D1, shot + brief) → M3 into the sample (3D shop card) → check 1600 + 1920 + ×3 zoom.
