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
