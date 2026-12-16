# Plan set 378 — cut mode: grid grows past the picture edge (hub pixel editor)

Owner order (16 Dec, chat 1): "ตอนตัดชิ้นให้ตารางตัวละครใหญ่ขึ้นอีกไม่มีจำกัดเลย และเอาขึ้นเลย" — clarified: the grid around the character in ตัดชิ้น · ขยับ must widen when a part moves / turns past the picture edge.
Owner picks: **E1** grows by itself, no cap (always keeps empty room around the furthest part; the picture stays put on screen) · **F1** บันทึกเป็นเฟรม makes each frame big enough for every part (nothing cut), real pad written to `meta.pad` · **G1** thin dashed line marks the old picture edge · **D1** GATE: PASS → merge to main → bring the home folder up to date (do not touch the owner's uncommitted art/hub/hub.json + art/library/INDEX.csv) → open the hub in the app's browser pane.
Skipped (moot): zoom cap questions B / C (zoom stays ×24).

Cause today (read 16 Dec): `CUT` module in tools/asset-hub/app.js (~line 3009–3470) works in picture size `CW×CH` everywhere — frame(), hole fill, patch, draw grid, cell(), bake (`frames.forEach(putImageData(F.img, f*fw+l, t))`) — so a pixel moved past the edge is dropped (`if (X < 0 … >= CW) continue`, ~line 3154). Cutting from a still = 0 px room; from a clone sheet = 12 px.

Steps (branch `claude/cut-grow-378` from latest main; worktree outside the home folder):
1. Read CUT fully; design an extended area E = picture + margin [l, t, r, b]; keep `S.labels` / `S.patch` / saved state in PICTURE coords (state key + length check unchanged → old saves still load). · check: old localStorage state opens.
2. frame(f) renders into E (offset l, t); margin = max over all frames of the parts' extent past the edge + room (ค่าเสนอ 4 px), recomputed on every table change; only grows while the editor is open? → decide by evidence, never shrink under a part. · check: part moved ขึ้น-ลง +20 on a still stays whole.
3. draw: canvas = E × zoom, picture stays at the same screen spot (scroll compensates when l / t grow), dashed old-edge line (G1). cell(), pickAt, pivot, เทสีชิ้น, ระบายใส่ชิ้น, per-frame pen / eraser (line ~414 doc `{W: CW, H: CH}`) map E ↔ picture coords; painting in the margin on frames 2+ allowed? → ask owner only if unclear in code.
4. Hole fill + patch (`patchAt`) work in E. · check: e2e_cutout 78/78 unchanged.
5. Bake (F1): fw / fh = E size ⊇ CLONE_PAD; `meta.pad` = real pad; rig.json w/h + offset. Check hub per-frame feet / shadow and "รีเฟรมเฟรม N จาก" read `meta.pad` (not 12/12/12/2 literals) — grep CLONE_PAD + `pad` users.
6. New checks in tests/e2e_cutout.py (grow on a still, picture stays put, dashed line, bake has no cut pixels + meta.pad) + e2e_fixedpos still 11/11; all 18 hub suites + check_unit (README step 6c ports).
7. README cut lines + art-style / ui note (version bump), ui-work skill steps (design skill, shots 1600/1100/390, critique).
8. merge-code: setup → gate once → merge (ripple line) → CI → home folder ff (D1) → open hub in the pane → Relay + close-out.
Security: no new dependency / asset; hub local only, no publish; secret grep before each commit.

## Chat 2 status (16 Dec, stopped at 239k tokens — HARD RULE 1)
Owner chat 2 picks: A1 do the whole set (gate → main → home ff → hub in the pane) · B1 rail tools may draw in the margin · C1 ROOM = 4 px.
Done on `claude/cut-grow-378` ff039a19 (worktree D:/GitHub/automon-scratch/cut378): steps 1–5 coded in app.js CUT — area = picture + margin OX/OY on BOTH sides (symmetric: picture stays centred, ⇋ safe), `need()`/`grow()` (grow-only while open, reset at open, ROOM kept round the furthest pixel incl. the picture itself → HL-1 f3 still opens with OX 3), rotated parts as flat lists (not cut), frames in area coords, hole fill mapped, `S.patch` keys = picture index or "x,y" outside, settleCf/openCf/labFloat/cell/pickAt/pivot in area coords, scroll anchor keeps the picture put, dashed old edge `edge()` on both canvases (G1), bake = bbox ⊇ CLONE_PAD + meta.pad real (frame source = its pad + l/t/r/b, no source pad = none), rig.json `margin`, canvas `data-m` for tests. Step 6 partly: e2e_cutout helpers margin-aware; new 378 section (12 checks) written, not run.
- [ ] 6a. FIND CAUSE: e2e_cutout `376 D1 F1` (eye hides row → canvas hash changes) fails on branch, passes on main (78/78). Reproduce, measure zoom before/after hideRow; fix only with evidence.
- [ ] 6b. Run e2e_cutout incl. the new 378 checks + e2e_fixedpos 11/11 + all 18 hub suites + check_unit (README 6c: ports 5190/5191/5192, launch.json copy restored after).
- [ ] 7 · 8 as above. Claude's own calls to show the owner (ask): symmetric margin · room also added at open when the still already has < 4 px · grow-only while open · frame-source pad = source pad + new pad · pivot may sit in the margin.
