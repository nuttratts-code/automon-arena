# s342zl — stat chip rows follow set 326 G1 (SAMPLE, automon-scratch/s342h/g · no gate · values unchanged · backups *.bak-s342zl)

Owner (8 Dec): "row 1 must fill first, then row 2" — PL-7 Lv2 on the board showed 3 chips on top + 🔥4 alone at the feet.
Owner first asked "real or mock?": real — board chips = prep.card_vals(app.cm[id], level) = game.json base stats per level
(PL-7 Lv2 = 200 · 20 · ×2 · 4); no rune / tribe / perm bonus in the chips.

## Cause (evidence)
- Rule set 326 G1 (claude/preview-set326/notes.md:138, 1 Dec): chips 1–4 on the bottom row (next to the name band), 5+ on the row above, centred.
- shop_card._chips (since set 336/339) wrapped by WIDTH (ROW_MAX 96) and put the FIRST chips on the upper row; 342zi B1
  ("board chips wrap like the card") copied that into prep._unit_chips. PL-7's 4 chips = 96.73 wide > 96 → 3 top + 1 bottom.

## Change (owner A1 · B1 · C1)
- A1 = set 326 G1: shop_card.ROW_N 4 + static chip_rows(list) → rows bottom-first (1–4, 5–8). ROW_MAX removed.
- B1 = one source: shop_card._chips (shop + bench + drag card) and prep._unit_chips (board) both use chip_rows; board bottom
  row stays at the feet, upper row "up" 10.46, Lv2/Lv3 stars on top (row 2 or 3). Empty chip list → up 0 (guard).
- C1 = F6 also switches on DISPLAY-ONLY test stats (prep.chip_test / CHIP_TEST: PL-7 shock 2/4/8 · armour 3/6/12 · heal 2/4/8,
  only where the real value is 0) → 7 chips = 4 bottom + 3 above on shop / bench / board. Fight values unchanged (only card_vals reads them).

## Measured (probe s342zl_probe.gd, run in the sample)
- Today no creature at any level has 5+ chips (0 two-row cases). Widest row = PL-7 Lv1–3 4 chips 96.73 card units.
- Shop card frame 98 wide: the 4-chip row sits 0.24 left / 1.04 right inside the frame rect → chips reach the frame's inner
  edge (sheet part 3, x8). Not changed — owner decides.
- Board: 4 chips one row at the feet; after F6 two rows (up 10.46); Lv2 stars on top of row 2.

## Files (sample)
- scripts/ui/shop_card.gd (ROW_N, chip_rows, _chips) · scripts/ui/prep.gd (_unit_chips, card_vals chip_test, _cheat_two_rows)
- tools/card3d_test/s342zl_probe.gd (copy here) · sheet s342zl_rows.png

## Owner next
- Stop the running game in the open editor (PID 14596) and press F5 again (old scripts are loaded) → F6 → buy the PL-7 card.
- Decide: the 4-chip row touching the card frame's inner edge — keep, or shrink.

## Round 2 — owner: "chip 4 sits apart" (cause found, D1 picked, not fixed yet)
- Evidence (a_before_f6, y 468, sheet s342zl_gap_cause_x12.png): 1|2 = 2 dark px, no ground · 2|3 = 1 dark px · 3|4 = dark, ground (111,107,90), dark.
- Cause: viewport 854×480 stretched to 1600×900 (canvas_items) → 1 unit = 1.874 px; CHIP_GAP 0.904 = 1.69 px and chip x / widths
  (multiples of 0.452) land on fractional pixels → the same gap rasterises with 0 or 1 ground px. Old code had it too (3-chip rows).
- Owner D1: snap every chip left edge to a whole screen pixel + the same whole-pixel gap (round(0.904 × scale)), width rounded
  to whole px; board (prep._unit_chips) + cards (shop_card._chips; card3d renders in its own viewport → use its own scale).
  Check: probe prints every gap in px on board + card at 1600×900 (and one other window size); all equal before showing.
