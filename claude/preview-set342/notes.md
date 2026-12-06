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
- Owner F5 on R4: name still not smooth — "hover and rest look like two different pictures, the letters sit in different spots".
- Measured (s342k_vpdump.gd.txt + s342k_vpcmp.py.txt; s342k-vp-before.png top = vp 2x box-downscaled, bottom = vp_lo): name letters up to 1 px apart per 16-px block (≈2 px over the word), 2x name narrower + bolder. Cause: shop theme font = FontVariation(tnum) on IBMPlexSansThai-SemiBold FontFile with default hinting LIGHT + subpixel AUTO (whole raster px above ~20 px): vp lays the name out at oversampling 3.75, vp_lo at 1.87 → different advance/position rounding.
- Owner G1 (card fonts unhinted, quarter-pixel positions; G2 = 2x uses the 1x text, G3 = no tilt): card3d.gd _unhint() swaps each Label's font for a cached copy (FontVariation duplicated onto a FontFile copy with hinting NONE + subpixel ONE_QUARTER; fallbacks too), only inside the Card3D card + card_lo. Re-measure (s342k-vp-after.png): name blocks 0.0–0.5 px, word widths equal; 2x still a bit bolder (box downscale vs 1x raster). Sample r5-card3d.gd.txt. Waiting for owner F5.

## R6 (6 Dec, set 342j — owner F5 on R5: name smooth ✅, stats still flicker a little on leave)
- Measured: stat chips (heart 120 / sword 4) are pixel-art textures, not font text → G1 does not reach them. Positions match (≤ 0.5 px, s342k_vpcmp.py.txt at vp row 147, shot not kept), but the pixel pattern differs: vp_lo draws them at 1.87× (some art pixels 2 screen px, some 1 → hard uneven edges), vp at 3.75× then box-downscaled → grey blended edges. On leave hi_mix fades vp → vp_lo during the drop (F07–F27) = the chips "change texture" while moving. Leave frames k3 (stat crop 935–1045 × 128–165): aligned residual 19.5 → 0 smooth, no single-frame jump.
- Owner H1 (next chat): research first, then make the 2x picture draw the pixel-art layers (chips, icons, digits) from the same 1x pixel grid as vp_lo (e.g. pixel layers rendered at the 1x mapping then upscaled ×2 nearest, or per-texture snapped UV), sample only → F5 → port → merge-code. Chat closed at ~175k.

## R7 (6 Dec, set 342l — owner H1 → J1: chips from the 1x picture)
- Research: pixel art at a non-integer scale (1.87×) gets uneven pixel widths; the standard fix is one shared pixel grid (sharp-bilinear refs: godotengine.org/qa/72525, jorenjoestar.github.io/post/pixel_art_filtering). Nothing found on cross-fading two resolutions → own method.
- Only the stat chips are pixel art on the card (PxPlate + px12s icon NEAREST + PxNum); tribe glyphs are linear-mipmap art.
- Options: J1 over the chips the 2x picture reads vp_lo (mask = chip_tex plates, dilated 1 lo px, hard edge) · J2 draw the chips in vp on the 1x grid (3 draw codes + icon shader, ±½ px risk). Owner picked J1.
- Sample only (automon-scratch/s342h/g, backup card_tilt.gdshader.bak-s342l): card_tilt.gdshader `chip_lo` uniform + block after the hi/lo mix · card3d.gd static `chip_lo` (true) → shader · shop_card3d.gd key Y toggles chip_lo (T still toggles one_step).
- Check tools/card3d_test/s342l_chips.gd (leave frames + a landed card forced hi_mix 0 vs 1): chip band px differing 1x vs 2x: old 619 → new 0 inside the chips (sheet s342l-chips-1x-vs-2x.png); what is left = 1-px edges of the creature picture above the chips (not reported by the owner). Tilt light on the plates unchanged (applied after the mix). Trade-off: tilted chips are as sharp as the still card.
- **Next:** owner F5 (Y = old/new) → A1 port into r38port (ask first) → lift/shake level → merge-code · A2 still flickers → measure frames.

## R7b (6 Dec, set 342l — owner F5 J1 ✅ chips; owner: the creature (rhino) looks like another frame lifted vs placed)
- Measured (tools/card3d_test/s342l_all.gd, 5 shop cards HL-1 HL-2 PL-1 PT-1 SF-1, landed card forced hi_mix 0 vs 1): every card 4,468–5,306 px differ 1x vs 2x — creature (same grid cause as the chips), tribe glyph, frame outline, name/price/coin (2x sharper); sheet s342l-all-cards-1x-vs-2x.png, rhino s342l-rhino-1x-vs-2x.png.
- Owner M2: the WHOLE card reads the 1x picture (name too) → sample: card_tilt.gdshader `all_lo` (true) · card3d.gd static all_lo · key Y now toggles all_lo (off = J1 chips only). Result: lifted vs placed = 0 px on all 5 cards. Still card vs landed 1x = 0–27 px (not checked where; likely live sparks).
- Port note: with M2 the 2x viewport (vp, vp_mult) is unused for the picture → at the port drop vp's colour read or set vp_mult 1 (cheaper); keep frame/chip/win/mask viewports (tilt light, window cut). Trade-off: tilted text a little softer.
- **Next:** owner F5 (Y = old/new) → port into r38port (owner yes first) → lift/shake level → merge-code.

## R7c (6 Dec, set 342l — owner F5 on M2: "rhino still the same")
- Frames lc_rhino2/3 (sheet s342l-rhino-hover-frames-N1.png): with M2 the lifted picture = placed picture when flat; what differs while lifted = the TILT itself (card read through the 3D tilt, 0.1 rad at hover → perspective resample, linear filter → uneven/blurred art pixels). Owner N1: creature parallax slide off → sample parallax_px 0.0 (was 5.0) — frames show almost no change (slide was ~0.5 unit at this tilt), so N1 alone will not fix what the owner sees.
- **Next (new chat):** owner F5 with N1 to confirm; if still "another frame": options = O1 sharper tilt read for the creature (sharp-bilinear on card_lo_tex in card_tilt.gdshader: keep art pixels square, blend only ~1 px at edges) · O2 smaller hover tilt (max_rot) · O3 no tilt while lifted. Then port (owner yes first) → lift/shake level → merge-code.

- R7d (owner P1): N1 reverted — sample parallax_px back to 5.0; M2 (whole card 1x) + J1 kept. Next = O1–O3 question only if the owner still sees "another frame".

## R8 (6 Dec, set 342m — owner: rhino ✅ pass (M2 + J1 + parallax 5.0); timing)
- Owner A1: lift 0.30 → 0.18 s · drop 0.45 → 0.25 s (card3d.gd `lift_in_s` / `lift_out_s`, was hard-coded in the hover move_toward).
- Owner B1: hover bob, no rotation = new shake_mode 3 (default now): bob ±`bob_px` 1.0 SCREEN px x/y, rounded to whole screen px, only once fully lifted (e = 1) so the s342j C1 lift steps stay. Sample only (s342h/g, backup card3d.gd.bak-s342m), headless parse OK.
- **Next:** owner F5 → port M2 + J1 + R8 into r38port (owner yes first) → merge-code.
- R8b (owner: B1 bob jerky — whole-pixel 1-px jumps): owner C1 D1 → shake_mode 4 (default): light 3D tilt wobble added to the shader tilt only (`wob_deg` 1.2° of max 15°, `wob_hz` 3.0, second axis 0.7× at 0.77× speed), fades in with the lift; mode 3 kept but unused. Parse OK. Next: owner F5 → port (yes first) → merge-code.
