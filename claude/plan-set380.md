# Plan set 380 — hub cut mode takes the whole frames sheet (owner A1 B1 C2 D1 E1, 17 Dec)

Goal: "ตัดชิ้น · ขยับ" opened on a frames sheet uses every frame of the sheet as that frame's own base (8 frames always: more → first 8, fewer → last frame repeated); parts painted once on frame 1 apply by spot to every frame (spots empty on frame 1 → ตัว); a switch "ทั้งแผ่น / เฉพาะเฟรมนี้" under the cut button (sheets only; default ทั้งแผ่น) keeps the old one-frame way.
Done = e2e_cutout new sheet checks pass + every hub suite + GATE: PASS + owner tries it on the hub.
Security: no outside code/asset; pictures only from the hub; state stays in localStorage.

1. [x] tools/asset-hub/app.js — CUT engine: `BX` per-frame bases, `base(f)`, partImg/partBox/rbox/rotated/need/frame0/hole fill per base frame · check: unit run in the browser on a test copy
2. [x] app.js — editor: switch (sheets only, remembered `pxedCutSheet`), open with bases (goFrame(0) first; edited frames as on screen), key `…:sheet`, note "จากชุด n เฟรม" · style.css row
3. [x] tests/e2e_cutout.py — sheet checks (8 / 6 / 10 frames, untouched frame = sheet frame exactly, moved part, bake meta.pad, switch off = old way) · e2e_fixedpos still green
4. [ ] README + art-style V4.2 + ripple grep ✓ · all hub suites ✓ (20 groups, 17 Dec, test copy deleted) · NEXT: code-review low → setup → gate → merge (ripple line) → CI → Relay COMPLETE → owner tries it on the hub
