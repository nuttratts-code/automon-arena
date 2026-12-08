# s339o (8 Dec, PC) — gold float looked choppy: cause + fix (sample s342h/g only · r38port untouched · values same · no gate/publish)

## Cause (find-cause, evidence s339o-cause.png)
- Probe `s342h/g/tools/card3d_test/s339o_strip.gd <out> <tag> <shots|real>`: shots = `--fixed-fps 60`, every frame a shot + twin with the float hidden → ink diff; real = real time, per-frame delta + y px.
- **1 (main):** the float is a Label (Control); the viewport has `gui_snap_controls_to_pixels` on, so each Control origin is rounded to whole UI units (1 unit = 1.87 px @1600, 2.25 px @1920). Exact y moves ~0.6 px per frame, drawn ink holds 3–11 frames then jumps exactly 1 unit (ink centroid steps −1.87 / −2.25 px) → the 16 px rise is drawn as 7–9 jumps, longest holds in the ease-out tail.
- **2:** in real time the 2nd frame after buy / reroll takes 53–91 ms (normal 16.7) → the tween's first step jumps ~3 frames of rise.
- **Digits (probe `s339o_digits.gd`):** float x came from the value's width before the change → 9→13 and 95→103 overlap the float by 5–6 px ink; 13→9 leaves a 28–34 px gap.

## Owner picks
- **A1** float on whole screen px (not units) · **B1** rise starts after the heavy frame · **E1** float follows the digits, x from the wider of the old / new value text.

## Fix (s342h/g/scripts/ui/prep.gd, backup prep.gd.bak-s339o)
- `_gold_float(d, g)`: Label "GoldFloat" now under a Node2D "GoldFloatHold" in Top (Node2D origins are not snapped); tween drives `_gf_place(y)` = holder at (x, y) Top units rounded to whole screen px via `SHOP_CARD_GD.px_xform(top_hold)`.
- B1: float shows at its start spot, waits ≥ 2 frames then the first frame < 40 ms (max 5) before the tween starts; `_gf_run` token cancels an older waiting float (A1 one float at a time) and the hidden-prep / new-run path.
- E1: x = value rect right + max(0, width(new text) − width(old text)) (font string size, scaled to Top units) + GF_GAP.

## After (out_339o2, sheet s339o-after.png)
- Real time: y steps of 1 px (one 2 px step at the start), no unit jumps; rise starts 0.11–0.13 s after the action (waits out the 48–69 ms frame; told the owner ~0.05 s before measuring).
- Digits: 9→13 / 95→103 gap 11–14 px after the count, never overlapping; 13→9 float stays right of the old "13" (28–33 px after the count down).
- **Owner OK (8 Dec):** "โอเค ใช้แบบนี้" — A1 · B1 · E1 kept in the sample. Port only on the owner's order.
