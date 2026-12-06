# Set 342h — hover card lift + slight shake (ui-preview, sample copy automon-scratch/s342h/g from r38port 9c066755)
Owner picks (6 Dec): A1 three lift levels · B3 both shake kinds · C1 short clips · D1 drop shadow grows with the lift. No glow. Phone = only while held/dragged (already in card3d.gd).
## R1
- Levels (UI units; screen 1600×900 → ×1.87): L1 up 4 + scale 3 % · L2 up 5 + 4 % · L3 up 6 + 5 %. Drop shadow = Card/Shadow copy under the view, alpha 0.55 × ease, down 0.6 × lift, grows 1 × lift each side.
- Shake (clips at L2): clip0 lift only · clip1 = B1 soft sway while hovered (smooth 2-sine noise, ±0.5° / ±0.5 unit) · clip2 = B2 settle wobble after the lift (0.45 s decay, faster noise ×2 amplitude).
- Placement rule: lift is straight up from the slot centre, scale around the card centre; L3 still inside the shop plate (top gold line not crossed), neighbour gap kept.
- look round — art-look §1 checklist at phase end (motion only, no new parts).
Rebuild: cp -r r38port/godot g (drop MCPRuntimeServer line) → python r1-patch-lift.py g → copy r1-s342h_lift_shot.gd.txt to g/tools/card3d_test/s342h_lift_shot.gd → run with --resolution 1600x900 --fixed-fps 30 → r1-sheet.py + ffmpeg (crop 700,0,1310,236).
