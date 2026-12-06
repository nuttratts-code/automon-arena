# Set 342h — hover card lift + slight shake (ui-preview, sample copy automon-scratch/s342h/g from r38port 9c066755)
Owner picks (6 Dec): A1 three lift levels · B3 both shake kinds · C1 short clips · D1 drop shadow grows with the lift. No glow. Phone = only while held/dragged (already in card3d.gd).
## R1
- Levels (UI units; screen 1600×900 → ×1.87): L1 up 4 + scale 3 % · L2 up 5 + 4 % · L3 up 6 + 5 %. Drop shadow = Card/Shadow copy under the view, alpha 0.55 × ease, down 0.6 × lift, grows 1 × lift each side.
- Shake (clips at L2): clip0 lift only · clip1 = B1 soft sway while hovered (smooth 2-sine noise, ±0.5° / ±0.5 unit) · clip2 = B2 settle wobble after the lift (0.45 s decay, faster noise ×2 amplitude).
- Placement rule: lift is straight up from the slot centre, scale around the card centre; L3 still inside the shop plate (top gold line not crossed), neighbour gap kept.
- look round — art-look §1 checklist at phase end (motion only, no new parts).
Rebuild: cp -r r38port/godot g (drop MCPRuntimeServer line) → python r1-patch-lift.py g → copy r1-s342h_lift_shot.gd.txt to g/tools/card3d_test/s342h_lift_shot.gd → run with --resolution 1600x900 --fixed-fps 30 → r1-sheet.py + ffmpeg (crop 700,0,1310,236).
## R2 (6 Dec, find-cause on the sample copy s342h/g — owner F5 in the editor)
- Owner: after leaving a card the TEXT jerks/sways a little; the drop shadow jerks too. Card position itself does not jump (frame dumps, best shift 0,0).
- Causes (measured): (a) leave = 2 look changes of the text (2x picture -> 1x picture by tilt -> still card) · (b) the card-viewport pixel fraction (vfr) changes every frame while the card shrinks/lowers → glyphs hop ½ screen px · (c) drop shadow = Control → snapped to whole UI units (~1.9 screen px steps).
- Test fix in s342h/g (r2-card3d.gd.txt / r2-shop_card3d.gd.txt; `static var one_step`, key T toggles old/new in F5): hi_mix stays 1 while leaving (one cross-fade 2x → still) · lift/drop finish before the cross-fade (LIFT_FADE 0.27) · vfr held while lifted/moving · drop shadow under a Node2D holder (not snapped) · L2 lift on by default (lift 0.04, lift_px 5, drop 0.55) · shots: force_point 99999 so the real mouse is ignored.
- Measured: name text steps smoother (old spikes +0.56/+0.48 → one +0.51, rest even); shadow measure inconclusive (strip metric). Owner verdict in F5 still open.

## R3 (6 Dec, set 342j — owner: "research first, stop trial fixes")
- Research: moving/scaling text re-rasterised each frame lands on new sub-pixel spots (Godot forum threads); our font import = subpixel Auto (off at large raster sizes); standard card games move ONE cached picture, no picture swap.
- Measured (s342j_frames.gd.txt: 60 fps fixed frames of a leave, card 3; s342j_ana.py.txt phase-correlation): old + new both: name steps alternate big/small (+0.80 +0.24 +0.84 …) and sharp/soft every frame; at F20 the still card turns on 100 % under a 96 % 3D card → double shadow (mass jump). Sheet s342j-leave-frames.png.
- Owner A1 (measure) B1 (one picture) C1 (whole-pixel lift) → sample fix (r3-*.txt): every shop card = its own Card3D always (viewports frozen when settled, woken on refill/resize), no still-card swap; lift cut into N = lift px steps, name row on whole px; drop shadow whole px; 2x→vp_lo hand-back in place over 0.1 s once down+flat; vp_lo at exact screen scale. Re-measure: steps 0.96–1.14 px, sharp every frame, no shadow jump. Key T no longer meaningful. Rest card vs old still: same to the eye, creature columns/bg differ by 1 px in spots. VRAM ~+60 MB for 8 cards (check on phone at port).
- Owner F5: better, but the NAME still jerks a little on leave. Candidates (not measured yet): (a) uneven step timing — quantised smoothstep gives steps at F04 F07 F10 F14 F16 F18 F24 (gaps 3,3,4,2,2,6) + one 2 px step at F07; (b) the 0.1 s 2x→1x hand-back at the end (text bold→softer, F24–F29); (c) scale 1.04 changes glyph size at each step.

## R4 (6 Dec, set 342j — owner A1: measure a/b/c, then one fix)
- Measured (s342k_frames.gd.txt: leave frames + per-frame scale/pos/hi_mix; s342k_ana.py.txt; sheet s342k-leave-name.png, top = lift 0.04, bottom = lift 0):
  - (c) the 4 % grow is the jerk: name dy steps +0.99 +1.95 (F07) +1.01 −0.53 (F12, back UP) …, and dx hops −2.1 px at F07 and back at F12 (only y is snapped to whole px; the left-edge name is pushed out by the centre scale). With lift 0: every step exactly 1.00 px, one direction, dx 0.
  - (b) 2x→vp_lo hand-back after landing (F24–F29): sharpness 96→100 %, width 102→100 %, resid 8.5→0 over 5 frames, after the card stopped.
  - (a) step gaps 2–3 frames, no 2 px step without the scale → not a cause on its own.
- Owner C1 (scale off: lift 0.04 → 0; replaces s342i C1 "L2 on", back to round 8 B2 scale off) + B1 (on leave, hi_mix follows the tilt instead of being held at 1 while e > 0 → the hand-back runs during the drop). Sample r4-card3d.gd.txt. Re-measure: 1.00 px steps, dx 0, after landing resid 0.27→0.01 (was 8.5→0.06). Waiting for owner F5.
