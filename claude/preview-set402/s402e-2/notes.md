# set 402e, spot 2 (22 Dec 2026, PC) — looping cards (duplicate / up-star): now / A1 / A2. Samples only, s342h/g and game code untouched
**PICKED: keep as now (owner, 22 Dec: "ไม่แก้เอาแบบนี้")** = duplicates keep swaying + glowing (342n stays), shop and bench both unchanged. Nothing to port for spot 2; do not re-propose. A1 / A2 below are kept only as a record.
Sheets: s402e-2-shop-{th,en}.png = whole panel 1:1 (1920x1080) · s402e-2-cards-zoom.png = cards 1–3 x2, two moments 1 s apart per variant · clip s402e-2-clip-th.mp4 (three variants stacked, 4 s x3, 30 fps) sent in the chat, not in the repo (size); rebuild below.
Base = spot 1 A1 footers + spot 3 A1 dim text. Catus, Craler = duplicates (1 owned) · Owleaper = up-star (need - 1 owned) · Spidlood, Elemoth = plain.
## Variants (section L's A2 "keep" = the row "now" here)
- now = duplicate and up-star both sway ±6° and glow at 55–100 % · A1 = duplicate: no sway, glow fixed at 78 % (the middle of the range) · A2 = duplicate: no sway, glow still breathes · up-star the same in all three.
- A1 and A2 differ because "still glow" in section L could be read both ways.
## Measured (1920, TH, 12 moments over 4 s; mean brightness change per pixel)
- Catus duplicate: now 26.6 · A1 0.0 · A2 1.8. Owleaper 20–21 in all three.
- Footer sharpness Catus: swaying 8.3 → A1 / A2 9.9 = same as a plain card (9.8). The up-star card stays soft while it sways.
## Findings for the owner
- The BENCH uses the same effect (prep.gd:1685, meta g3d): a unit with a twin sways + glows, a unit that can merge now gets the up-star glow. Not in the crops; unchanged too.
- The detail panel card sways too (detail_panel.gd:440, no glow): not touched.
## Port note
fill_card: `_sway_on = upstar`; A1 also needs a fixed glow for `_glow_kind == 1` in _process. The sample does both from outside (frame_pre_draw), no game file changed.
## Checks
4 runs (1920x1080, 1600x900; TH + EN): 4 DONE, 0 SCRIPT ERROR · x2 zoom looked at · tells: library §4 ไม่ได้ตรวจ (motion only) · design-critique ไม่ได้ตรวจ (skill not in this session) · hover, phone sizes ไม่ได้ตรวจ.
## Rebuild
`python mk2.py <s402e_shot.gd of spot 3> S/s402e2_shot.gd` → run.sh (S, plates, frames as in spot 3) → `python s402e2_sheet.py . out <IBMPlexSansThai-Bold.ttf> clip` → ffmpeg -framerate 30 -stream_loop 2 -i out/clip/%03d.png (libx264, crf 18, yuv420p).
