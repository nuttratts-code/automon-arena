# Set 364b sample loop — hub cut-out (HL-1 form 3 ★)

Page: `r1.html` (open by double-click; state kept in the browser's localStorage key `s364b-hl1-r1`).
Rebuild: `python -I guess.py <star.png> guess-hl1.json` → `python -I build.py <star.png> guess-hl1.json r1-src.html r1.html`
Star: `art/hub/files/HL-1/still_f3_2026-12-15_a071b51c.png` (56×56).

## Owner picks (16 Dec)
- A1 full cut-out set · B2 Claude guesses parts first · fill automatic, switch on/off + highlight (B1) · C1 frame 1 = ★ exactly · D1 sample first, no ทำจริง question.
- Set 364b chat: A2 cut-out sample before the hub layout redo · B1 layout redo = pixel editor only · C1 step mode ("ทำตามขั้น") gets a hide/show button, hidden by default, remembered · E1 full sample in one round.

## Round r1 (16 Dec)
- guess.py fix: lowest rows can be one run (HL-1 rows 48–49 = one lower foot) → skip ≤ ¼ height of single-run rows, band = rows with ≥ 2 runs, legs = pieces in the rows with the most runs (42–49), grown up through the band inside their own columns (40–41). Neck needs a thicker head in front (HL-1 had picked the horn gap at x 47 → now front 35 %, x 36). Result: tail 50 · legs 54/119/63 · body 633 · head 304 px.
- Page: parts list (rename, front/back order, delete, + new), tools ดู / ระบายใส่ชิ้น (brush 1–3, frame 1) / ตั้งจุดหมุน; auto pivot = mean of the part's pixels touching another part (body = bottom centre).
- Table parts × frames, one value type at a time (ขึ้น-ลง / ซ้าย-ขวา / หมุน °), frame 1 locked 0. Rotation = RotSprite (Scale2x ×3, centre sampling) around the part's pivot.
- Wave helper per row: amplitude + lag; ping-pong → ease 0→A (frame 1 stays 0), loop → sine. Preset from the HL-1 idle note: body + head up 1 px together, tail wags 8° one frame late, legs still.
- Fill: hole = ★ pixel now empty with colour on both sides (x or y, within 2 px); filled with the most common 4-neighbour colour (4 passes); magenta marks + count per frame in the strip.
- Player: ms, ไป-กลับ, hold frame 1, frame count 4–12; strip ×1 + ×3 preview. "⋯ เพิ่มเติม": download rig.json, reset to guess.
- Checks: headless Chromium click-through (preset, frames, angle tab, play, one paint click 50→51 px), no page errors.
