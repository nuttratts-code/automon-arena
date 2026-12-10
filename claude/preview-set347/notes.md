# Set 347 — shop system menus, sample notes (ui-preview loop, outside first)

Plan: claude/plan-set347.md. Base = automon-scratch/s342h/g (newest sample, ui-preview §11).

## Agreed so far (owner picks, 10 Dec)
A1 sample group 1+2 · B1 gear top-right, "⋯" removed · C1 "give up run" (one modal confirm → run-end screen) replaces "new run, press twice" · D1 hotkeys R reroll · F lock · Space fight · Esc menu · E1 "?" stays = shortcut to How to play · F1 pause menu = centred box, scene dimmed · G1 round 1 = 4 mocks, How to play in round 2.

## r1 (10 Dec, PC) — PIL mocks, outside only · critique ✓ (inline) · tells 1 (placeholder gear glyph)
- Base: `tools/s347/s347_shot.gd` (copy: r1/s347_shot.gd.txt) → 1600×900 rest shop, seed 4242, MenuBtn hidden. Rects (screen px): ShopPlate 117.5,28.1 1376×180 (frame grow 9.08/5.2/2.87/5 UI) · Reroll 117.5,68.2 378×72 · Lock 117.5,145.2 378×54.6 · Fight 1284.9,753.2 288.5×123.8.
- Mocks: r1/s347r1_mock.py → 1 shop+gear+keys · 2 pause TH / EN · 3 settings · 4 give-up confirm. Pieces: m338_lock / m338_info fill+border 9-sliced (no code-drawn lines); keycap = m338_lock small, fill ×1.25–1.4; selected setting = fill ×1.7–2.1 + gold text.
- Placement rules: gear = Lock-height square (54.6), centred in the right margin column (shop frame right 1499 → screen 1600, centre 1549.5), top = shop frame top 18.4; Esc badge 6 px under it · R/F badges right edge 12 px left of the reroll/lock icon (x 425), on each button's middle line · Space badge inside Fight's top-right · menu buttons = Reroll/Lock width 378.1 + Lock height 54.6 + gap 5 (= Reroll→Lock gap), label inset 9.2 UI (= LockText) at 15 UI (= ShopTitle) · danger rows (give up, quit) after a 22 px break, red label · modals centred in the free area under the shop frame (217.5 → 900) · panel pad 24.
- Claude's calls (owner may change): quit = no confirm, footer "บันทึกอัตโนมัติแล้ว · เปิดเกมใหม่เล่นต่อได้" · give-up box replaces the pause menu (not stacked) · buttons: ยอมแพ้ left, ยกเลิก right (Esc).
- Critique notes: ① key badges ≈ 14 UI tall — fine on PC; hide them on touch/phone (no keyboard) · ② the "Space" badge sits close to the tone mark of "เริ่มสู้" · ③ 6 normal rows in the pause menu; Log / Rename / Credits are rare — could move to a smaller row later.
- Rebuild: s347_shot.gd → `python r1/s347r1_mock.py <base.png> <out>`.
