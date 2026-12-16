# Plan set 374 — hub cut mode gets every paint-mode tool (one engine for both pages)

Owner picks (16 Dec): A1 stack on claude/hub-cut-373 · B1 every left-rail tool uses ทุกเฟรม | เฉพาะเฟรมนี้ · C1 one tool set: rail live in cut mode, cut-bar ดินสอ/ยางลบ removed, full right panel above the parts list, swatch click = paint behaviour (colour + highlight) · D1 paint mode gets หัวแปรง 1–3 + ยางลบ · E1 ภาพร่างเส้น + ทำตามขั้น + ชิ้นที่ก๊อป work in cut mode (เล่นทุกเฟรม + frame bar stay paint-only) · G1 labels: ดินสอ / วาง = chosen part · ถังเท / แทนสี / ทำตามขั้น on an existing pixel = its part (empty → coloured = chosen part) · ย้าย / กลับด้าน / หมุน = the pixel's own part · H1 373 merges in the other chat; 374 merges on its own gate · P1 go. Pivot bug of 372d: owner says gone.

Design: the cut canvas (ccv) is used only by the cut tools (ดู / ระบายใส่ชิ้น / เทสีชิ้น / ตั้งจุดหมุน). A rail tool in cut mode = CUT tool `rail` → class `cutpaint` shows the paint canvas (cv + ov) and the REAL paint engine does the work.
- ทุกเฟรม: paint engine on the main doc (frame 1 view). `snapshot()` on main counts `snapN`; `CUT.settle()` (start of paint(), end of a stroke, before undo / step / bake / tool change) compares compose() with PX → labels by G1 (`cutPen` flag for pen strokes, `cutPlace` map from commitFloat with carried labels `float.lab` made in lift / moveLift, flipped in flipFloat, turned in rotF via rotImg on a label image) → `commit(k)` where hpx[n] = number of paint undo steps → goHist calls undoRaw / redoRaw that many times (main doc loaded for it).
- เฉพาะเฟรมนี้: doc `cf` = frame(fcur) as one layer; settle → S.patch[fcur] = pixels that differ from frame0(fcur) (0 = cleared). ◀ ▶ = place float + settle + new cf doc. Cut undo rebuilds cf.
- piece tab returns to `homeK` (main or cf).

Steps (tick when done + pushed):
1. [x] Paint engine: ยางลบ rail button, shared `brushN` row (pen / erase, + cut ระบายใส่ชิ้น), stamp in strokes + right click, hover box = brush · cur checks (`cur === 'main'` → picture doc) · undo routing · swatch click = spotClick always.
2. [x] CUT: tool `rail`, cutTools bar (4 cut tools + pf seg + hint), old pen code out, settle / settleCf / openCf / leaveCf / labFloat, goHist counts, stepF, play, bake + leave flush, Space pick + spot frames on ccv, keys (C/X/A/Delete guarded in cut tools, Ctrl+V → rail, arrows move a float).
3. [x] CSS: cutpaint shows cv/ov + mode + sel/move/float rows; paint side panel + sketch + steps visible in cut mode (playBox hidden); rail no longer dim.
4. [x] Tests: e2e_cutout.py — old .pxed-cutpen checks → rail pen; new: rail tools live, ถังเท label rule, ย้ายส่วน keeps part, เฉพาะเฟรมนี้ with rect+delete, undo across paint+cut, swatch = highlight, brush 3 + ยางลบ in paint mode. Other suites (e2e_basic, e2e_select, e2e_set364, e2e_steps…) still pass.
5. [x] README cut-mode section + paint tools line.
6. [x] Owner tries on a test copy (open the page for the owner) → OK.
7. [ ] git merge origin/main (373 merged by the other chat) → setup → gate → merge (ripple line) → Relay → close-out.

Security: local tool page only; no new dependency, no outside asset, no external input beyond the owner's own pictures (already validated by the hub).
