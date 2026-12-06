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
