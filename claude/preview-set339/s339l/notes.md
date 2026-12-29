# set 339l — round / trophy / lives box (prep screen, shop only) · sample loop DONE (owner OK E4, 4 Dec)

Source shot: r38port/out/s339j4/1708x960-dark-prep-slots5.png (1708×960, dark). PIL mocks only — no Godot code changed.

## Agreed look (E4) — to port into r38port at ทำจริง
- Place: bottom-left, SAME spot as now (box was x 21..397, y 851..940; text strip x 38..386, y 873..917 — keep the text positions).
- NO box frame (no painted plate, no gold rim).
- Soft dark fade from the bottom-left screen corner: 470×150 px area at 1708×960, colour (8,14,20), alpha = 170 · (1−(x/470)²) · (1−((150−y')/150)²), blurred 6 px — no edge, no line.
- Text + icons: NO drop shadow; thin black outline 1 px (colour ≈ (6,8,10)), smooth/anti-aliased (Godot font outline_size ≈ 1–2 at this size, check the shot).
- Trophy icon recoloured to the "0/10" yellow (≈ 249,207,120).
- Two BLACK dividers (no outline): after "รอบ 1" (as now, x 146..148) and NEW after "0/10" (x 297..299, centred in the 0/10 → heart gap: ink 286 | heart 310).
- Gaps around dividers not equalised (first 14/10 px, second 11/11) — owner did not ask; check at port.
- Rule followed: same spot as now (owner), new divider = centre of the gap (system rule 5c ⑥).

## Rounds (all images in this folder or the scratchpad)
1. A1–A4 (top centre · with fight button · bottom-left reshaped · Lv row) → s339l-sheet.png
2. research (SAP, TFT, Underlords, Backpack Battles) → A5a/b/c, A6, A1b/c → s339l-sheet2.png
3. owner: bottom-left, no frame → B1 bare / B2 halo / B3 fade → s339l-sheet3-zoom.png
4. B3 + black outline C1 1 px / C2 2 px / C3 darker fade
5. C1 without the text's own drop shadow (it made the outline thicker bottom-right) → D1 (fade) / D2 (no fade); owner D1
6. smooth outline (4× work, soft dilation) → E1
7. trophy yellow + divider after 0/10 → E2 · 8. no outline on dividers → E3 · 9. dividers black → **E4 OK** (s339l-sheet9-zoom.png top = E3, bottom = E4; s339l-E4.png full)

Rebuild: tools/ scripts chain by exec (mocks → more → bare → b3o → e). Final: `RECOLOR=1 NODIVOL=1 DIVBLACK=1 python -I tools/s339l_e.py <shot> <outdir>` (paths inside expect the scripts in one folder; the grass under the old box is a mirror patch — mock only).

critique: skipped (owner-driven small-part rounds) · tells: not counted.

---

(from main, same file name)

# s339l (8 Dec, PC) — notes
- Owner A1 (339l before the 342 port) · B1 R8k notes committed to r38port (3e5c43a8) · C1 main merged into r38port (0791738f, pushed) · E1 box contents unchanged.
- **D2 done (sample only, s342h/g, not in git):** chips V3 (s342zp B3b, the smallest) in `scripts/ui/shop_card.gd` consts: CHIP_H/ICON 8.45 · ICON_X 1.6 · NUM_X 10.514 · NUM_Y 1.1223 · PAD 2.474 · CHIP_DOT 0.65 · new CHIP_H0 9.555 keeps the V0 row bottom in px_snap. Backup `shop_card.gd.bak-s339l`. Shots: `tools/card3d_test/s339l_v3_shot.gd` (shop4 · shop7 · bench + board) → sheet s339l-v3-chips-x3.png (1600 + 1920). Long numbers (999 / 1.2K / 12K / x10 / 99) NOT tested yet → at the r38port port.
- **Placement mocks:** first round used the r38port 4 Dec shot → owner: "old version, use only the newest" → deleted. Owner B1: the newest sample's bottom-left box (no frame, รอบ over 1, big trophy + heart) is the agreed look.
- Second round on r1600x900_shop4.png (newest sample) failed as a mock: hiding `Prep/Layout/Tray/Info` does NOT remove the visible box (diff only grass sway) → the visible box is another node; PIL patching the old spot left a visible block. **Next:** find the node that draws the visible round/trophy/heart box in s342h/g, take a Godot shot with it hidden (clean base) + one on a plain colour (clean cut-out), then PIL the 4 ideas (top centre on the status row · with Fight · bottom-left vertical · tab under the shop plate) at readable size.
- Method already written: ui-preview SKILL.md line 38 (set 335 layers: render the box ALONE on a transparent picture, root.transparent_bg, hide other CanvasItems) — use it.
