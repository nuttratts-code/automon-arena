# s342zm — stat chips on whole screen px (SAMPLE, automon-scratch/s342h/g · no gate · values unchanged · backups *.bak-s342zm)

Owner picks (8 Dec): **A1** = D1 on board + cards, measure every gap in px before the zoom sheet · **Y1** = rows too.

## Cause (refined from 342zl)
- Not only fractional px: Godot rounds every Control's origin to a whole unit of its parent (gui_snap_controls_to_pixels;
  card3d._snap_pos / _drawn_xform copy this since sets 342b/c). Chip x = whole 854×480 units, 1 unit = 1.874 px at
  1600×900 → the designed 0.904 gap (two 0.452 outlines that touch) became 0.4–1.4 units = 0.8–2.6 px → 1 dark px,
  2 dark px, or dark + ground + dark. Proof: at exact positions the two outlines touch, so ground could never show.

## Change (sample only)
- shop_card.gd: `px_holder` (each chip in a Node2D holder — Node2D origins are not rounded) · `px_xform` (drawn
  transform in viewport px, Control origins rounded up the chain) · `px_snap(box, anchor_px)`: left / top edges on whole
  px, plate width + height rounded to whole px, gap = 2 × round(0.452 × scale) px (two outlines that touch → never
  ground; 2 px at 1600×900 and 1920×1061), rows centred on the anchor x, bottom row top = round(anchor y), the row above
  = plate height + gap higher. `_chips` → holders + snap; `_process` re-snaps only when the box's px transform changes
  (card moved / resized / card3d viewport re-scaled).
- prep.gd: `_unit_chips` → holders; `_place_unit_chips` → px_snap(row, feet point in px) (centre = feet x, bottom row top = feet y).
- card3d.gd: `_snap_pos` counts the Node2D holders; `chip_vp = _vp(false)` so the plate copies (tilt light) sit on the exact spot.
- Board Lv2/Lv3 stars (Label) unchanged: whole units (text).

## Measured (s342zm_probe.gd + zm_measure.py on the rendered pixels; sheet s342zm_gaps.png)
- 1600×900 and 1920×1061 (1920×1080 asked; the taskbar clamps the window): every chip rect on whole px (max offset
  0.000); every gap 2 px with the pattern bevel · D D · bevel on every middle row — board 4 chips, 7 chips (F6), Lv2;
  shop + bench card pictures (card3d vp_lo texels) the same; row gap 2 px.
- Extra dark px next to a few row gaps = icon / digit outlines touching the plate top or bottom (checked by column:
  heal icon cols 13–18, digit cols 30–34), not gaps.

## Found, not changed (owner decides)
- Resting shop / bench cards are drawn by the 3D card (card3d): its flat picture (vp_lo) lands on screen at a fractional
  spot (shop y 13.875, bench y 690.172, x .118–.237) at 0.9997–1.0015 screen px per texel, through a linear-filter
  shader → the whole resting card is soft and each gap blends a little differently on screen (dark 22/31 in one gap,
  34/21/192 in another). Pre-existing (sets 342e/j meant "resting card = the still card's pixels"). Possible next:
  put the resting 3D card picture on whole screen px at exactly 1 px per texel (whole card sharp, not only the chips).
- 4-chip row vs the card frame's inner edge (342zl) — still open.

## Not checked
- Tilted / hovered / dragged 3D card (oversampled vp grid, re-snapped per frame) — only resting pictures measured.

## Owner next
- The game window started from the editor still runs the old scripts → stop it, F5 again → F6 → buy the PL-7 card.
