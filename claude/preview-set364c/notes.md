# Set 364c sample loop — pixel editor layout redo (hub)

Sample = a COPY of tools/asset-hub served on a COPY of the hub data (never the owner's hub on 5177).
Rebuild: `cp -r <hub364>/tools/asset-hub <S>/asset-hub` → `python -I r1-patch-layout.py <S>/asset-hub` → server from the copy with `HUB_PORT=5190 HUB_ROOT=<test root>` (README "Testing on a test copy"; GAME_JSON is read from `<S>/../godot/data`, copy game.json + labels.json there) → `python -I shoot_r1.py <outdir>`.

## Owner picks
- 364b: A2 cut-out sample before the layout · B1 redo the PIXEL EDITOR only (fewer menus, orderly, easy) · C1 "ทำตามขั้น" hide/show button, hidden by default, remembered.
- 364c (16 Dec): A1 cut-out r1 OK → layout sample · B1 sample = real hub code copy · C1 cut-out = a mode inside the editor, button next to ย้ายส่วน, same canvas.

## Round r1 (16 Dec) — critique ✓ (self) · Godot tells n/a (hub tool page)
References: Aseprite (tools left, timeline under the canvas, colours + layers at the side) · Pixaki (one tool rail, context bar for the tool in use).
- Header: title (old note moved into its tooltip) · ย้อน / ทำซ้ำ · "แผงข้าง" switches ภาพร่างเส้น + ทำตามขั้น · บันทึก · ปิด.
- Left rail: the 7 tools in one column (same order), line, "ตัดชิ้น · ขยับ" (dashed yellow; pressed → "← กลับไปวาด").
- Above the canvas: one option bar = hint text + ส่วนที่เลือก buttons (+ move / float rows when they apply).
- Under the canvas: view bar = ซูม · เส้นตาราง · ขาวดำ · พื้นหลัง · สลับปุ่ม.
- Right: current colour → สีในภาพ → สีที่เพิ่มเอง → เลเยอร์ → เมนูแก้ไข (no scrolling at 1600×900; the old tools column ran to y 1030).
- ทำตามขั้น: 4th column, hidden by default, switch remembered in localStorage `pxedSteps`; ภาพ ★ จางๆ stays inside it; the sketch switch moved to the header.
- Sketch box: same place as set 313 (beside the picture), untouched.
- Cut-out mode (placeholders, values from r1/guess-hl1): paint tools dimmed, option bar = ดู / ระบายใส่ชิ้น / ตั้งจุดหมุน + หัวแปรง 1–3; right panel = ชิ้นส่วน list + เติมรู + เพิ่มเติม; timeline under the canvas = ▶ เล่น, value type, ไป-กลับ, parts × frames table, ตัวช่วยแกว่ง; zoom refits (×4 at 1600×900).
- Critique notes for the owner: ① cut mode leaves the canvas at ×4 because the table takes ~300 px · ② the lone "ภาพจริง" tab only matters when a copied piece is open.
- Checks: headless Chromium (default / steps on / cut mode), no page errors, `pxedSteps` = 0 after switching off.

## Round r2 (16 Dec, set 364d) — owner A1 B1
Rebuild: r1 steps, then `python -I r2-patch-fold.py <S>/asset-hub` → `python -I shoot_r2.py <outdir>`.
- Cut-out mode: switch "ตาราง ชิ้น × เฟรม" at the right end of the player row (after ไป-กลับ / speed). Off = only the player row stays; the table + ตัวช่วยแกว่ง fold away (A1).
- Closed the first time, then remembered in localStorage `pxedCutTab` (B1, same as `pxedSteps`).
- Canvas refits on every switch: 1600×900 → table closed ×9 (was ×4) · open ×4 · paint mode ×10.
- Checks (headless Chromium): first entry closed, open → stored '1', reload keeps it open, off → '0', no page errors. Shots R2-1-cut-closed / R2-2-cut-open.
- Owner: r2 OK (16 Dec).

## Round r3 (16 Dec, set 364d) — owner A1 (critique ② of r1)
Rebuild: r2 steps, then `python -I r3-patch-tabs.py <S>/asset-hub` → `python -I shoot_r3.py <outdir>`.
- The lone "ภาพจริง" tab is gone; the tab row (ภาพจริง · ชิ้นที่ก๊อป) shows only while a copied piece is open.
- Zoom at 1600×900: paint ×11 (was ×10) · cut table open ×5 (was ×4) · cut table closed ×9 (same, width-bound).
- Checks: tab row hidden on open, shown after select + Ctrl+C, r2 fold checks again, no page errors. Shots R3-0-paint / R3-1-cut-closed / R3-2-cut-open / R3-3-piece-open.
- Owner: r3 OK (16 Dec).

## Round r4 (16 Dec, set 364d) — owner A1: cut-out right panel tighter
Rebuild: r3 steps, then `python -I r4-patch-side.py <S>/asset-hub` → `python -I shoot_r4.py <outdir>`.
- "+ ชิ้นใหม่" moved up beside the "ชิ้นส่วน" label (small button).
- Part rows lower (40 px pitch, was 46), small ▲▼.
- เติมรู switches + the old "เพิ่มเติม" buttons (ดาวน์โหลด rig.json · กลับไปค่าที่เดา) = one box "เติมรู · อื่นๆ", no fold-out. Panel ends at y≈572 (was ≈620).
- Checks: same as r3 (zoom ×11 / ×9 / ×5, tab row, fold remembered), no page errors. Shots R4-1-cut-closed / R4-2-cut-open.

## Round r4b (16 Dec, set 364d) — owner A2: drag instead of ▲▼
Rebuild: r4 steps, then `python -I r4b-patch-drag.py <S>/asset-hub` → `python -I shoot_r4b.py <outdir>`.
- ▲▼ gone; each part row has a ⋮⋮ grip on the left; drag it up/down to reorder (pointer events on window — mouse, pen, touch). Row pitch 32 px (was 40). Dragged row glows yellow.
- Pitfall: setPointerCapture on the grip got no pointermove in headless Chromium → listeners on window instead.
- Sample only: the table rows do not follow the new list order yet.
- Checks: drag หาง (last) to top → [หาง, หัว, ตัว, ขา 3, ขา 2, ขา 1]; r3 checks again; no page errors.

## Round r5 (16 Dec, set 364e) — owner A3 B1 C1: cut-out mode becomes real
Rebuild: r4b steps, then `python -I r5-patch-real.py <S>/tools/asset-hub <home>/art/hub/files/HL-1/still_f3_2026-12-15_a071b51c.png ../preview-set364b/guess-hl1.json` (engine = `r5-cut.js`, the 364b engine with the ★ + guessed parts embedded) → server from the copy: launch entry `hub-sample-364e` (port **5191**; 5190 was still taken by an older server) with `HUB_ROOT=<T>` → `python -I shoot_r5.py <outdir>`. Copy layout: `<S>/tools/asset-hub` + `<S>/godot/data/{game,labels}.json` (server reads `HERE/../../godot/data`).
- Cut mode draws on its own canvas over the stage (the editor canvas hides); zoom −/+ and fit work on it; leaving cut mode stops ▶.
- Picture = HL-1 form 3 ★ (B1) whatever picture the editor opened (sample only). Frame 1 = ★ exactly.
- First values = HL-1 idle note (C1): body + head (+ tail) up 1 px from frame 5, tail wags 0→8° one frame late, legs still; ping-pong on.
- ▶ เล่น / ⏸ หยุด · frame label shows the frame + filled-hole count · click a frame number in the table header = view that frame.
- Table rows = parts list order (top = front); dragging ⋮⋮ reorders both; value tabs ขึ้น-ลง / ซ้าย-ขวา / หมุน ° switch the table; typed values redraw at once (−90…90).
- Swing helper: the dim text became boxes (แถว <part> · ระยะ [ ] px/° · ช้ากว่า [ ] เฟรม) + ใส่ในแถวนี้ / ค่าเริ่มตามโน้ต HL-1; sign hint at the row end.
- ระบายใส่ชิ้น: parts tinted (chosen part stronger), brush 1–3, paints on frame 1 · ตั้งจุดหมุน: pivots shown as crosshairs, click = pivot of the chosen part (row says "หมุนตั้งเอง") · ดู: no tint, brush boxes hidden.
- เติมรูอัตโนมัติ / โชว์จุดที่เติม switches, ดาวน์โหลด rig.json, กลับไปค่าที่เดา all live; state remembered in localStorage `s364e-hl1`.
- Checks (headless Chromium, shoot_r5.py): 19/19 — play changes the picture, stop holds, rows follow the list after a drag, C1 values, หมุน tab, header → frame 8, typed value moves the head, swing helper, paint 54→72 px, pivot, reload keeps order + pivot, leaving cut mode, no page errors. Shots R5-1…R5-5.
- Seen in the shots: 36–38 filled holes on frames 5–8 (the 1 px seam where body rises above the still legs) — same as 364b.
- Owner: r5 OK (16 Dec).

## Round r6 (16 Dec, set 364f) — owner A1 B1 C1 D1: ✕ delete part + cut-mode undo / redo
Rebuild: r5 steps, then `python -I r6-patch-undo.py <S>/tools/asset-hub` → (same server, port 5191) → `python -I shoot_r6.py <outdir>`.
- B1: ✕ at the end of every parts-list row except ตัว (an empty gap keeps the px column straight); hover = red. C1: the part's pixels go back to ตัว, its table row goes, a chosen part that is deleted hands the choice to ตัว.
- D1: cut mode keeps its own history (in memory, max 200 steps, starts fresh when the editor opens): paint stroke (one stroke = one step) · pivot · typed table value · row-order drag · add / ✕ part · เติมรู switch · ไป-กลับ · ตัวช่วยแกว่ง · ค่าเริ่มตามโน้ต · กลับไปค่าที่เดา. Not in it (view only): โชว์จุดที่เติม, value tab, which part is chosen by itself.
- While cut mode is on, the header ย้อน / ทำซ้ำ and Ctrl+Z / Ctrl+Y (Ctrl+Shift+Z) work on the cut history and grey out at its ends; ← กลับไปวาด = they work on the drawing again. Ctrl+Z inside a table box is the box's own text undo (same as the editor).
- Checks (headless Chromium, shoot_r6.py): 20/20 — ✕ rows, delete → px to ตัว + table row gone, header ย้อน / Ctrl+Y / Ctrl+Z, typed value undo/redo, paint stroke 304→313→304, pivot undo, drag undo, delete chosen → ตัว, paint-mode header = drawing history, cut history kept after leaving, no page errors. Shots R6-1…R6-3.
- Owner: r6 OK (16 Dec).

## Round r7 (16 Dec, set 364g) — owner A2+A3 (r7 = A3 first) · B1 C1 D1
Rebuild: r6 steps, then `python -I r7-patch-open.py <S>/tools/asset-hub` (engine part `r7-guess.js` = JS port of preview-set364b/guess.py, label-for-label equal on HL-1 f3 / HL-4 f1 flip / WY-1 f3 / SF-1 f1 flip) → server from the copy: launch entry `hub-sample-364g` (port **5192**, copy in this chat's scratchpad `s364g`, same HUB_ROOT hubtest) → `python -I shoot_r7.py <outdir>`.
- Cut mode takes the picture open in the editor at the moment ตัดชิ้น · ขยับ is pressed (all visible layers of the main tab; the copied-piece tab switches back to the main tab first; a frames sheet = the frame being edited). Pixels drawn since the last visit join ตัว.
- Parts are guessed in the page per picture; parts with 0 px are left out (ตัว always stays).
- B1: head side from hub ⇋ (a mirrored picture has its head on the file's left) + "หัวอยู่อีกด้าน" in the เติมรู · อื่นๆ box (guess again with the other side; keeps speed / ไป-กลับ / fill; one undo step). The cut canvas is mirrored like the editor canvas; ซ้าย-ขวา and หมุน values are what the screen shows.
- C1: HL-1 starts from its idle note, every other picture from 0. D1: state per picture in localStorage `s364g:<item>:<round>:<frame|s>`; the r5/r6 HL-1 f3 state (`s364e-hl1`) carries over once.
- rig.json names the real file (+ frame, mirrored, side).
- Pitfall: the hidden 1×1 helper canvas must be resized per picture (first build drew nothing).
- Checks (headless Chromium, shoot_r7.py): 13/13 — HL-1 guess + note values, SF-1 (⇋) own parts + mirrored canvas + all 0, key per picture, หัวอยู่อีกด้าน + undo, +3 ซ้าย-ขวา moves the head right on screen, HL-1 keeps its own state, old state carried over, no page errors. Sheet R7-sheet.png (HL-1, SF-1, SF-1 other side, WY-1, SF-3).
- Seen: the guess is made for standing four-legged side views (HL-1 good). Sitting creatures (SF-1, WY-1): head = whole front half, legs a few px, tail mostly ตัว · SF-3: no legs found. Fix by painting.
- Found in passing (NOT fixed): HL-4's page in the hub (real hub too) breaks in the still step — `brief.idle.okT` is a number (1797335868518) instead of a date text, `fmtDate` calls `.slice` → TypeError, step content stays empty. Writer unknown (the page writes ISO text).
- Owner: r7 OK (16 Dec). HL-4 bug → handoff งานรอรวม (owner).

## Round r8 (16 Dec, set 364g) — owner A2 · E1 F1 G1: บันทึกเป็นเฟรม
Rebuild: r7 steps, then `python -I r8-patch-bake.py <S>/tools/asset-hub` → (same server, port 5192) → `python -I shoot_r8.py <outdir>` (writes 2 new frames rounds into the TEST hub copy; copy of hub.json before r8: this chat's scratchpad `hubtest-hub-before-r8.json`).
- Button "บันทึกเป็นเฟรม" at the end of the cut-mode player row (after the table switch, yellow outline).
- Bakes every frame (frame 1 = the picture exactly) into one sheet like the clone button: pad 12/12/12/2 (CLONE_PAD), `meta = {cols: N, rows: 1, fw, fh, n: N, ms, pad, pingpong}` from the cut-mode player (G1); auto-filled holes are baked in when เติมรูอัตโนมัติ is on. Saved through `saveSheet` (same as โคลนภาพ ★): new `frames` round of the picture's form, move idle, NOT starred (E1), `flip` = the picture's mirror, file `cut_<N>_from_<item>-f<form>[-fr<k>].png`, note `ตัดชิ้น · ขยับ จาก… · <parts> ชิ้น · <N> เฟรม · <ms> ms · ไป-กลับ · เติมรู <n> จุด`.
- F1: the editor closes (the usual "ยังไม่ได้บันทึก" question when the drawing has unsaved edits — answering no keeps the editor open, the round is saved anyway) → hub opens the frames step of that form with the new round chosen.
- Checks (headless Chromium, shoot_r8.py): 18/18 — HL-1 f3 + SF-1 f1 (⇋): button place, editor closed, one new round, frames + form + not starred, pad / 8 frames / 150 ms / ไป-กลับ / sheet size, frame 1 = ★ pixel-exact, HL-1 frame 8 moved, flip follows the picture, hub on the frames step with the round chosen, no page errors. Sheet R8-sheet.png.
