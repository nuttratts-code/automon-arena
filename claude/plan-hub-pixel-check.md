# Plan — hub step check ("ตรวจตามขั้นตอน") in the pixel editor (set 309, 29 Nov 2026)

Owner order (turn 6): use the pixel-art tips (claude/pixel-art-tips.md) to design a step-by-step checker on the PC asset hub; the hub checks what a program can really check, the rest is a human tick list ("ไม่ต้องฝืน"). Owner picks: **I1** design only this round (code next round, after the owner OKs this plan + the mock) · **J1** a panel in the pixel editor, next to the ขาวดำ switch.

**Built set 310 (owner picks A1 ticks saved per round · B2 PMD calibration now · C1 editor only · D1 accept = into the picture, save as usual).** As built: legs = info only (PMD p25 = 0); orphan helper one point at a time (no accept-all, set 298 texture rule); step 6 = flicker · feet · volume (newcol for the frame being edited sits in step 3); merge warns below PMD p10 3.2, its helper aims for ≥ 8. Details: tools/asset-hub/README.md "Step check" · calibration claude/ref-idle-timing-size.md §4b.

## What already exists (reuse, do not rebuild)
- `tools/asset-hub/check.js` (set 296/298, calibrated on the PMD reference): `edge` (outline closed / light gaps) · `olblack` (outline pure black) · `corner` (L-corner doubles) · `speck` (floating px) · `orphan` (single odd px, warn > PMD p90) · `value` (lightness spread) · `grey` (shadow made by plain grey) · `light` (light from below) · frames: `flicker` · `feet` · `newcol` (colour not in ★).
- app.js pixel editor (`pixelEditor`, set 309 `ขาวดำ` switch) + look-at views `pxView` (grey · silhouette · real size) + red boxes over the picture (`pts`).
- `.claude/skills/char-idle/sprite_audit.py`: partial alpha · off-palette vs ★ (CLI only).

## The steps (order from the tips) — ✓ = exists · ＋ = new auto check · 👁 = owner ticks
Each step = a few views (buttons that change what the stage shows) + auto checks (ok / warn / bad, click = red boxes) + a human tick list. Steps are a guide, not a lock: any step can be opened any time.

### 1 ทรง (silhouette)
- Views: เงาดำ (solid black) · ขนาดจริง 1× · กลับข้าง (flip).
- ＋ `thin1` ส่วนยื่นบาง 1 เม็ด — a run of ≥ 2 body pixels whose both side neighbours (left+right, or up+down) are empty (chunky pixel rule, tip 11). Warn, marks on the run.
- ＋ `legs` ขาติดเป็นก้อน — bottom 30 % of the body: count background gaps between body columns; no gap ≥ 1 px wide = warn (set 309 HL-1 note: 4 legs read as one block). Threshold (ค่าเสนอ).
- ✓ size + feet = hub shadow3 feet/scale (shown, not judged).
- 👁 อ่านออกว่าเป็นตัวอะไรจากเงาดำอย่างเดียว · ทรงหลักมีบุคลิก (shape theory) · ช่องว่างระหว่างขา/หาง/หัวชัด.

### 2 เส้นขอบ (outline)
- Views: เส้นขอบอย่างเดียว (outline pixels on grey) · ภาพจริง.
- ✓ `edge` · ✓ `olblack` · ✓ `corner` (doubles) · ✓ `speck`.
- ＋ `alpha` เม็ดโปร่งครึ่ง — 0 < alpha < 255 = bad (port of sprite_audit check 1).
- ＋ `jaggy` เส้นสะดุด — walk the outer outline, list straight run lengths; a run between two longer runs on a curve that should grow/shrink steadily (e.g. 3-1-3) = warn (tip 3). Info level first, threshold tuned on the PMD reference like set 298.
- 👁 เส้นสะดุดที่ตั้งใจไว้ (คิ้ว เขา) โอเค · เส้นในตัวไม่รกเกิน.

### 3 สีแบน (flat colour)
- Views: สีแบน (each colour ramp drawn as its middle colour — ramps grouped by hue like set 309 grey2col / value_recolour) · จานสี.
- ＋ `ncol` จำนวนสี — count (info) + warn above the ★ count + 4 (A2).
- ＋ `twin` สีคล้ายจนแยกไม่ออก — two palette colours with ΔE < 6 (ค่าเสนอ) = warn (tip 4).
- ✓ `newcol` (★ colours) — today frames only → also run on a still against its ★.
- 👁 แต่ละสีมีหน้าที่ชัด · ไม่ใช้สีทื่อ (เขียวล้วน เทาล้วน) · สีสดใช้เฉพาะจุดเด่น.

### 4 แสงเงา (value) — the core step (set 309 run 3)
- Views: ขาวดำ (exists) · เบลอ/หรี่ตา (grey + blur ≈ 1.5 px, squint test) · ขาวดำ + ลูกศรทิศแสง.
- ✓ `value` · ✓ `light` · ✓ `grey`.
- ＋ `merge` วัสดุกลืนกันในขาวดำ — two materials (ramps) whose mid colours differ < 8 L* = warn (run 3: armour L45 ≈ body L42).
- ＋ `pillow` เงาหมอน — mean lightness of the ring 1–2 px inside the outline vs the centre, per side (top-left vs bottom-right): all sides darker by about the same = warn (tip 6).
- ＋ `band` เงาเป็นแถบขนาน — a shade that follows the outline ≥ 6 px in a row at a fixed distance (parallel to it) = warn (tip 7). Info level first.
- ＋ `black` สัดส่วนดำ — share of body pixels that are pure outline black inside the body (run 3: 38 %) = info, warn above a PMD-calibrated value.
- 👁 ดูเป็นก้อนมีปริมาตร (ดินน้ำมัน) · แสงมาจากทางเดียว (บนซ้าย) · วัสดุอ่านออก (เกราะโลหะมีไฮไลต์ ผิวด้าน).

### 5 เก็บงาน (finish)
- Views: กลับข้าง · ขนาดจริงบนสีพื้นลาน (2–3 arena ground colours).
- ✓ `orphan` · ✓ `speck`.
- 👁 ไฮไลต์อยู่ถูกที่ · รายละเอียดไม่บังทรงใหญ่ · กลับข้างแล้วสัดส่วนยังดี · พักแล้วกลับมาดูอีกรอบ.

### 6 ท่าขยับ (frames only — hidden for a still)
- ✓ `flicker` · ✓ `feet` · ✓ `newcol`.
- ＋ `volume` ปริมาตรคงที่ — body pixel count change between frames > 8 % (ค่าเสนอ) = warn (squash/stretch keeps volume).
- 👁 เคลื่อนเป็นโค้ง · หู/หางหยุดช้ากว่าตัว (overlap) · จังหวะช้า-เร็วตรงท่าหลัก (slow in/out) · first + last frame = ★ (V2.7).

## Fix helper (owner K1, turn 9) — "เสนอ → ดูก่อน → กดรับ"
- Only for outline cleanup: `corner` (remove the extra L-corner pixel when the line stays joined — set 298 rule) + `speck` (remove floating pixels). Shown as blinking proposed pixels; owner accepts one by one or all; saved as a new round like the pixel editor today (old picture kept).
- Jaggies (`jaggy`) and inner AA: mark only, no proposal (shape changes / intentional jaggies / blur risk at 56 px). Outer AA: never (rule set 298 + unknown arena ground). AA on the black outline: never (set 298 B).

## More fix helpers (owner L, turn 10 — picked L1 + L4 + L6 + L7; same propose → preview → accept, ★ colours only)
- **L1 `merge`** วัสดุกลืนกัน → propose shifting the whole armour (or body) ramp one step lighter/darker inside its own ★ ramp until the two materials' mid L* differ ≥ 8; whole-sprite preview before accept.
- **L4 `twin`** สีคล้ายกัน → propose merging the two colours into the more used one.
- **L6 `orphan`** เม็ดเดี่ยว → propose the majority neighbour colour per point (owner rejects eyes / glints).
- **L7 `flicker`** (frames) → A→B→A pixel goes back to A.
- Not picked (mark only for now): L2 pillow fix (lit-side edge +1 step) · L3 inner black lines → darkest shade of the neighbouring material (needs a set 298 rule check: outline vs inner lines) · L5 experimental full relight (height from silhouette + top-left light → ramp shades; set 309 fake-gradient test changed 44 px).

## Not checked on purpose (rules win — pixel-art-tips.md last table)
Selective / coloured outline (set 298 B pure black) · hue shifting (G1) · dithering (none at 56 px) · CRT look.

## UI (J1)
Pixel editor side menu (260 px) gets a "ตรวจตามขั้นตอน" section under the ขาวดำ switch: a 6-dot step bar (colour = worst result of that step) → the open step shows its view buttons, auto checks (dot + Thai text + count, click = red boxes on the stage) and tick boxes. Mock: automon-scratch/set309/stepcheck/mock.png (illustrative numbers).

## Questions for the code round (ask up front)
- Ticks saved per round in hub.json (new field `checks`) or not saved (reset each open)?
- New checks start at info level and get calibrated on the PMD reference (as set 298) before they warn — OK?
- Step bar also on the creature card (a small "ตรวจแล้ว 4/6") or editor only?

## Build notes (code round)
Pure functions in check.js (no DOM, like now) + a unit test per new key in tools/asset-hub/tests; app.js only draws. Merge via merge-code (setup → gate); ripple: check keys in README + e2e tests.

## Security line (HARD RULE 9)
Local PC hub only · no new package, script or font · the picture never leaves the PC · textContent only for texts · no change to files outside tools/asset-hub + docs.
