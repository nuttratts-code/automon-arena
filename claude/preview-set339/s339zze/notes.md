# set 339zze (23 Dec 2026, PC) — a drop on the bench ADDS while a slot is free · BUILT in the sample game, waits for the owner's play
Continues ../s339zzd/notes.md. Picture: s339zze-1-bench-light.png (add = whole bench lit | merge = one ring | full bench = one ring, swap; s342h/g 1920x1061).

## Owner (23 Dec)
- "กดย้ายการ์ดเข้าร้านใบที่ 6 ไม่ได้" → then "ย้ายเข้าม้านั่งได้ละ แต่ทำงานยาก ... กลายเป็นการสลับตัว หรือถ้าตัวเดียวกันกลายเป็นรวมร่าง".
- **A1** free slot → letting go ANYWHERE on the bench = add (board unit or shop card). Swap = drag the bench card up onto the board unit. Full bench swaps as before.
- **B1** merge only when the copies are complete AND it is let go on that very card; anywhere else, or not complete = add.
- **C1** the whole bench lights up instead of a ring on one card; cards do not move (keeps s339u4r5 B1 of 10 Dec).
- **D1** build it in the sample game, then show the picture.

## Cause (measured, real mouse drags, 60 points across the bench, 1920)
| cards | added before | swapped before | added now |
|---|---|---|---|
| 3 | 43 % | 57 % | 100 % |
| 4 | 25 % | 75 % | 100 % |
| 5 | 7 % | 93 % | 100 % |

With 5 slots, 5 cards = full, so the small room never mattered. Slot 6 (339zzd) opened the case; dragging was ไม่ได้ตรวจ there.

## Built (s339zp/g first, then s342h/g; same files) — apply.py <game> test, then fix
- prep.gd: `bench_add(from, to)` (one rule for can_drop, drop_on, ring, light) · `bench_adds_now()` · `_drag_at` = pointer from the input events (mouse or finger; get_global_mouse_position is the real mouse only, a simulated drag never moves it) · `_drag_fly_rect` guard outside a live tree (test noise only).
- slot_cell.gd: the green ring stays for swap / merge, not for add.
- bench_hand.gd + new bench_light.gd: soft mint light behind the cards, same room left and right. Premultiplied, not pure add: pure add went white on the pale stones; a bright core line looked like a drawn box → removed.
- tests/test_ui.gd: `test_bench_add_drop` (11 cases).
- shop.gd, game.json, saves, bots: not touched. The rule lives in the screen only, so no golden change at the port.
Undo = *.bak-s339zze + delete scripts/ui/bench_light.gd.

## Checked
- Test: FAIL on the old code ("board unit over a card, slot 6 free: bench … PL-5 in slot 3"), PASS on the new. My first merge expectation was wrong (a merge result goes to the board, owner 7 Dec) → test corrected, not the code.
- ui + project + credits PASS 46/46 in both games, 6 SCRIPT ERROR lines (7 before).
- Real mouse, 0 SCRIPT ERROR: s339zp/g 1920x1061 TH dark + 1600x900 EN light, s342h/g 1920x1061 TH dark: add, merge, full-bench swap, shop card, above the bench (nothing).
- ChatGPT second opinion (gpt-6.3-astra, 6,955 tokens): same A1 + whole-bench light; for merging it preferred a 350 ms hold (B2), owner picked B1.
- ไม่ได้ตรวจ: 1366x768 · phone + finger (owner: skip) · dragging out of the overflow slot by real mouse · golden suites (no core file changed) · full gate (sample folder).

## Port note
prep.gd / slot_cell.gd / bench_hand.gd / bench_light.gd + the test. No src/core change. Web page = frozen v132, not changed. shop-merge-rules V12.11 has the rule; drop "อยู่ในเกมตัวอย่าง" there at the port.

## Seen, not touched
In the English run the floor labels หลัง / กลาง / หน้า are still Thai.

## Verdict: COMPLETE WITH NOTES (owner has not played it yet)
check.sh / run.sh use this chat's scratchpad as APPDATA → put the new chat's own there. s339zze_scan.gd.txt = the 60-point scan, s339zze_shot.gd.txt = the shots.
