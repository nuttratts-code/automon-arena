# Plan — hub "ทำตามขั้น" panel (Derek Yu basics order) replaces the set 310 step check (set 312, 29 Nov 2026)

**Result (set 318 doc audit):** merged to main 4acbe62 (set 312) → plan closed (steps never ticked), moved to claude/archive/.

Owner verdict on the set 310 "ตรวจตามขั้นตอน" panel: hard to use, no use → rebuild around the WORKFLOW of
Derek Yu "Pixel Art Tutorial: Basics" (derekyu.com/makegames/pixelart.html; paraphrased in claude/pixel-art-tips.md).
Our stills already have lines + colour (PixelLab), so the owner re-makes a creature step by step from its ★ still.

Prototype (all algorithms, run on SF-3 form 3 ★ = `art/hub/files/SF-3/still_f3_2026-11-22_d76bc3f4.png`, 56×56):
`claude/preview-set312/steps.py` → `python -I steps.py <still> <outdir> 6` writes s1…s7 + sheet.png (local).
Round 1 auto-shading from shape = bad (noisy, too light) → dropped. Round 2 = shade copied from the original = good.

## Owner picks (set 312, all answered — run straight to the end)
- Build it as the real panel in the Hub now (no more sample rounds), replacing the set 310 panel.
- Each step uses the picture from the step before (the editor picture); the ★ still is only a reference.
- Step 1 result = becomes the picture being edited, with the ★ still at ~30 % behind it (switch on/off).
- Saving = the owner presses save as today → new still round (never starred for them). The round remembers
  which step it reached so it can be reopened and continued (store e.g. `rounds[].dstep`, server validates).
- Old panel: remove all its UI; the ขาวดำ switch goes back to the zoom row (where it was before set 310).
  Keep `PXC` functions in check.js that other code uses (eyecheck queue, tests) — grep before deleting.
- Extra step chosen: Selout (program draft). NOT chosen: final check buttons, dither, idle warning.

## Steps of the new panel (third column of the pixel editor)
1. **แปลงเป็นเส้น** — button: line art from the ★ still = silhouette edge (opaque px with an empty 4-neighbour)
   + black inner lines thinned to 1 px (Zhang-Suen), all pure black on empty. Owner then fixes/adds lines by hand.
2. **เก็บเส้น** — auto at once (one undo step): drop floating specks; drop L-corner doubles (pixel-perfect: 2
   orthogonal neighbours forming an L, no pixel at their diagonal). Jaggies: walk each line, list run lengths;
   straight/diagonal = runs must repeat a steady pattern (2-2-2, 1-2-1-2), curve = runs grow or shrink steadily
   (1-1-2-3-4); a break (2-2-3-2, 3-1-3) = mark + proposed fix shown → owner accepts point by point (รับจุดนี้ /
   ข้าม / ยกเลิก). Never auto-fix jaggies (some are intended: brows, horns).
3. **ลงสีพื้น** — owner fills by hand. Panel shows the creature's colour families from the ★ still as swatches
   (group by hue like steps.py `ramps`, sorted dark → light; middle tone = suggested flat colour). Click = pick colour.
4. **ลงเงา** — (a) ball sheet: one shaded ball per colour family (Derek's ball: light from top-front, dark /
   mid / light / highlight + cast shadow) + the ramp strip incl. one extra darker shade for selout;
   (b) button "ลอกเงาจากภาพเดิม" = draft: each filled px takes the tone its ★ pixel has in its own ramp
   (lightest tone left for highlights; black fill in ★ = darkest tone) — steps.py step 4. Preview → accept → owner fixes.
5. **AA ในตัว** — propose: fill px with line px on two orthogonal sides forming a corner → one ramp step darker.
   Never on the outer edge (background unknown). Preview (blink) → accept all / per point.
6. **Selout** — draft: inner lines → one shade darker than the darkest ramp tone (Derek's extra shade; ×0.55
   of darkest in the prototype — without it legs melt together); outer outline on the lit side (outward
   normal · light > 0.3, light = top-front) → darkest ramp tone; back/bottom stays black. Preview → accept → owner fixes.
- Step 7 of the prototype (put back the ★'s lightest px = eyes, nose, glints) = fold into step 6 draft or a
  small "ใส่จุดสว่างจากภาพเดิม" button — decide while building (small thing: decide + tell the owner).
- Every program action = propose → see → accept, one undo step; only ★ colours + the one extra selout shade.

## Build notes
- Files: tools/asset-hub/app.js (+ html/css), check.js, server.mjs (round field), README "Step check" section
  → rewrite as "ทำตามขั้น"; tests: replace e2e_stepcheck.py + check_unit.mjs parts of the removed checks.
- Skills: ui-work (owner sees it) → merge-code (setup → gate once → main) · HARD 8 ripple (README, plan-hub-pixel-check.md
  → archive, pixel-art-tips.md pointer) · HARD 9 security: no new packages, local PNG only, validate `dstep`.
- Desktop + phone shots of the panel on SF-3 before merge; send the owner one shot per step.

## Security line (HARD RULE 9)
No outside code/assets; hub stays local (127.0.0.1); server validates every new round field; no secrets.
