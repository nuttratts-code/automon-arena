# s342zn — resting 3D card picture 1:1 on screen px (SAMPLE automon-scratch/s342h/g · no gate · values unchanged · backups *.bak-s342zn)

Owner picks (8 Dec): **A1** (resting card only; hover/drag = eye check) · **B3** (4-chip row vs frame edge: decide after the sharp zoom) · **C yes** (fix plan) · **D1** (window far layer: show a zoom first, no change yet).

## Cause (measured, s342zn_probe.gd cause + zn_map.py, sheet s342zn_cause_1920.png)
- vp_lo size = round(plane × k), canvas scale = size / plane → 0.998–1.0015 screen px per texel; texel 0 already landed on a whole px
  (882.0000 / 1285.0000 — 342zm's "y 690.17" was the old probe ignoring snap_shift), but the read drifted off the texel
  centres across the card: up to 0.43 texel (1920 bottom), 0.33 (bench, 1600) → linear filter mixed neighbours.
- Flat cards: screen = bilinear model 97–98 %, ≠ nearest-texel copy on 19–38 % of px (max 85).

## Change
- card3d.gd `_oversample`: k per axis (kv), vp_lo canvas scale = kv exactly, size = ceil(plane × kv) + 1, shader param lo_uv = plane × kv / size; re-pick when kv changes (_ks).
- card_tilt.gdshader: uniform lo_uv; the 3 card_lo_tex reads use cuv × lo_uv; chip_lo dilation step uses lo_uv.
- s342zn_probe.gd (tex0 now minus snap_shift, per = k / vp_lo scale) · zn_map.py reads lo_scale.

## Measured after (out_zn2, 1600×900 + 1920×1061, a_4chips)
- Every flat 3D card: 1.00000 px per texel, every read exactly on texel centres, **0 px differ from the 1:1 copy (max diff 0)**.
- Duplicate / up-star cards sway ~6° all the time (s342n owner design) → never flat → stay soft while swaying (not changed).

## Not done yet (next round 342zo)
- Chip gaps measured on the SCREEN for the 3D cards (zm_measure measured vp_lo texels; flat = 1:1 now, so expected 2 px) + zoom sheet.
- D1 window zoom: idea = probe shot with the 3D card hidden and the still card shown (shop_card3d.gd l.128–170 sets cn/c3 modulate) → diff window px 3D vs still.
- Eye check hover + drag still work. · B3 decision on the zoom.
