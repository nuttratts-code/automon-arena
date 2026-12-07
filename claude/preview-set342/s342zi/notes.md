# s342zi — level-up star style 2 picked + landing jump fixed + board stat chips wrap to 2 rows (SAMPLE, automon-scratch/s342h/g)

Owner (8 Dec): style 2 (big over the head) · "when it comes down and stops the stars seem to bounce left once" · support units
with 2 stat-chip rows → stars move up to row 3. B (back-row big stars over the message strip) + C (star size/spot) not answered
→ kept as they were. Backups *.bak-s342zi (board_star_fx.gd, prep.gd).

## ① Landing jump (owner A1) — cause measured first
- Seen: last effect frame vs first frame of the real row (x6 crop s342zi_jump_before_x6.png): both stars move LEFT ≈1.0 UI px
  (≈2 px at 1600×900).
- Cause: Godot draws Label text from the box's LEFT edge; the effect computed the landing spot as if the glyphs were centred in
  the row box (★★ box 27 wide, glyphs 22) and centred each effect star in its own box (★ box 14, glyph 11) → landing 1 px right
  of the real glyphs. Same cause: the normal board star row sat ≈2.5 px left of the chip row's centre.
- Fix A1: horizontal_alignment CENTER on the real row (make_row) and on the effect stars → measured jump after: PT-2 0.03 / -0.19,
  PL-7 -0.01 / -0.04 UI px (colour-threshold noise). Normal star row now centred on the chips (moved ≈2 px right).
- Style 2 = default (static var style := 2); F3/F4 still cycle/replay.

## ② Board stat chips wrap like the card (owner B1)
- prep._unit_chips: same rule as shop_card._chips (row wider than ROW_MAX 96 → rest on a new row, first chips on the upper row,
  ROW_STEP 10.46). The lowest row stays at the feet (where the single row was); upper rows stack above (meta "up").
- Stars (normal + effect landing) sit on top of the upper row = row 3 (_place_unit_chips subtracts "up"; the effect reads the
  real row every frame, no change needed). Overflow-slot label under the chips unchanged (lowest row still at the feet).
- Only PL-7 wraps today (4 chips, width 97 > 96, every level; 48 characters checked). Sheet s342zi_rows_x3.png: PT-2 one row ·
  PL-7 two rows + ★★ on top.

## Checked / not checked
- Probe s342zi_probe.gd (copy; run: <godot> --path . --resolution 1600x900 -s <probe> -- <out> <PT-2|PL-7>): style 2 Lv2
  buy-merge on a board unit, frames on the effect clock at 0.1× → landing measured as above.
- NOT checked: real mouse play, phone size, Lv3 landing on PL-7 (same code path), card ↔ board chip order on PL-7 by the owner.

## Open for the owner
- Play 342zi: style 2 landing + PL-7 two rows OK? · B / C still open if the owner wants changes.
- Later (real rule, after the sample): shop-merge-rules S-3 "drag out only", JS core parity, bot.gd (from 342zh).
