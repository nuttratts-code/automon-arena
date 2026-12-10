# s342zh — overflow slot closed to the player + board level stars with 3 level-up effects (SAMPLE, automon-scratch/s342h/g)

Owner (7 Dec): 342zf + 342zg hand test = pass (A1). Orders: ① overflow slot ("ช่องพัก") closed, opened by the system only ·
② on a level-up the board shows stars too, eye-catching first, then normal like the card. Ideas pass + Gemini second opinion
(Gemini 4 Hydrogen (High), 16,373 tokens, judged from a description: E3 burst-out + N1, better idea "the orb burst itself
splits into the stars" → became style 1). Owner picks: B2 drag out only · C1 empty slot stays hidden · D "show several" → 3 styles.

## ① Overflow slot, owner B2 (shop.gd + prep.gd, backups *.bak-s342zh)
- Nothing goes ONTO the slot by hand: no drop, no swap, no merge onto it, no buy-merge onto it (shop.gd XS_IN; prep can_drop
  false → no drop ring). Buy-merge targets skip it (prep shop_merge_targets), the copy there still counts.
- Its unit may go OUT: to an empty board/bench slot, onto a same id + level unit (merge), or sold. Onto another unit = refused
  (a swap would put that unit in; shop.gd XS_SWAP).
- Empty slot stays hidden (C1, unchanged). Fight stays grey + warning while it holds a unit (unchanged).
- Probe: can_drop board/bench/shop → slot all false; slot → empty bench true, → other unit false, → shop (sell) true; moves
  refused with the 2 texts; slot → empty bench OK (xs null, Fight back to normal).

## ② Board level stars (new scripts/ui/board_star_fx.gd + prep.gd)
- Normal (N1): every board / overflow unit Lv2+ has the bench card's star row (13 px, ★★ warm white, ★★★ gold, dark outline +
  shadow, star_shine left → right) centred on top of its stat-chip row (3 px into it). Lv1 = none. Sheet s342zh_board_stars_normal.png.
- Level-up: the star row stays hidden until the merge light (style 2 orb burst, after the flying copies arrive), then:
  - style 1 orb → stars: stars pop out of the burst big (2.5×), row over the head, hold, drop one after another into the row (~0.75 s after the burst)
  - style 2 big over the head: one by one 3× with a glow, hold ~0.5 s, shrink + glide down (~1.1 s after the burst)
  - style 3 stamp: one by one at the row, 2.2× + white flash → 1× with a spark ring (~0.65 s after the burst)
- Head point = the creature's drawn pixels (frame 0 used rect), not the picture frame (first try floated at the top UI).
- Keys (sample): F3 = next style + play on the first Lv2+ board unit · F4 = play again (title shows the style). F2 cheat still makes ★★★.

## Checked
- tools/card3d_test/s342zh_probe.gd (shots on the effect's own clock, slow motion 0.2×; first try on the wall clock shot
  everything before the effect) → s342h/out_zh3: board-target Lv2 + Lv3 for all 3 styles, bench-target path (hidden → stars after reveal), full board.
- Sheets: s342zh_star_styles.png (6 rows × 0.25–1.5 s) · s342zh_board_stars_normal.png · s342zh_backrow_and_out.png (top: back-row
  unit, styles 1/2 big stars sit over the message strip for ~0.5 s · bottom: overflow unit moved to the bench, Fight normal).
- NOT checked: real mouse drag, phone size, two merges at once.

## Open for the owner
- Pick a style (1 / 2 / 3) or a mix · back-row big stars over the message strip: keep / keep them below it · star size / spot OK?
- For the real rule (after the sample): shop-merge-rules S-3 text for "drag out only", JS core parity, bot.gd.
