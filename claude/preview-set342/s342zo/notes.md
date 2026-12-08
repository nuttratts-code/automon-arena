# s342zo — measure only (SAMPLE automon-scratch/s342h/g · no gate · values unchanged · no game code changed)

Owner picks (8 Dec): **A1** hover/drag by simulated input (shop3d.force_at + Input.parse_input_event; the real mouse is never moved) · **B1** D1 window zoom on the resting card only.

## How (new files, sample only)
- g/tools/card3d_test/s342zo_probe.gd: ONE PL-7 copy (shop slot 0, then bought to bench 0) → no duplicate sway, the 4-chip
  card rests flat; F6 stats via `prep.chip_test` (7 chips) without a 2nd copy. Shots a_shop4 · b_shop7 · c_bench4 · d_bench7 ·
  e_after_hover · f_after_drag (+ card_lo json); `_still` = same frame with the 3D cards hidden + still cards shown (D1);
  hover frames (3 pointer spots × 0.05/0.15/0.35/0.9 s, then leave 0.05–2.0 s); drag n_0 → over the board → back → drop on its own slot.
- s342h/zo_measure.py (gaps on the SCREEN: card_lo rows + tex0 · 1:1 copy check · sheets) · s342h/zo_win.py (D1 split body / far layer).
- Run: `godot --path . --resolution WxH -s res://tools/card3d_test/s342zo_probe.gd -- <out> <tag>` → out_zo, logs s342zo_*.log.

## Measured (1600×900 + 1920×1061)
- Every resting 3D card (shop 4/7 chips, bench 4/7 chips, every other shop card): 1.000 px per texel, texel 0 on a whole px,
  **0 px differ from the 1:1 copy** — also after hover (e_after_hover) and after drag + drop (f_after_drag).
- **Chip gaps on screen: every gap 2 px, row gap 2 px**, pattern bevel · D D · bevel. Two "CHECK" lines = an icon outline
  touching the plate top next to the row gap (1600 d_bench7 col 16 of the lower chip; 1920 b_shop7 not checked by column).
- 4-chip row vs window (ClipMask) inner edges, px: 1600 shop left 2.2 / right 4.1 · bench 1.5 / 3.8 · 1920 shop 3.6 / 5.8 ·
  bench 3.5 / 5.4 → **the row sits ~1 px left of the window centre on every card** (found, not changed). B3 sheet: s342zo_*_B3_chips_x8.png.
- **D1 window (3D vs still, resting):** 1.2–4.6 % of window px differ > 8. Card body = name + price text only (rows 143–157 at
  1600: text drawn in vp_lo at the 3D card's scale ≠ the still card's text, max 88–164). Far layer: one full column at the
  window's right inner edge (col 182 shop / 168 bench at 1600) + faint fire-wisp spots (max 28–127). Sheet s342zo_r1600x900_D1_window_a_shop4.png.
- Hover: lifts + tilts toward the pointer, eases flat within ~0.9 s after leaving. Drag: card → creature over the board →
  card over the bench → drop back in slot; works. g_00 flash at pick-up = probe artefact (likely: drag_card._in_zone reads the
  real OS mouse on its first frame, before the probe sets force_want) — not confirmed.

## Owner decides next (342zp)
- B3 from the ×8 sheet: keep the 4-chip row as is / shrink it · the ~1 px left offset of the row (fix or keep)
- D1: the window right-edge column + name/price text difference — fix or leave
