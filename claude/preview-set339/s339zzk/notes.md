# set 339zzk (23 Dec 2026, PC): no blue ring on any card · a floor ring lights only where the drop is taken · sample only · COMPLETE WITH NOTES (waits for the owner's play)
Order: the blue ring on a bench card said "yes" for a shop card on a full bench, then the buy was refused → "try it for real first, then fix".
Pictures: s339zzk-1-found.jpg (before the fix, seen with mouse events) · s339zzk-2-before-after.jpg (8 states).
Picks: **A2** the blue drag ring off for every card (real swaps too) · **B2** the blue ring of the tribe look-up off too (the other tribes fade to 35 %) · **C1** the same wrong "yes" on the board fixed as well.
Sample: D:/GitHub/automon-scratch/s339zzf/g. No repo code, no values, no gate, no publish. Rebuild: s339zzg p1–p6 → s339zzh p7 → s339zzi p8 → s339zzj p9 → `p10.py` here (a second run starts from the *.bak-s339zzk files). Undo = put the *.bak-s339zzk files back.

## Seen in the running game before the fix (mkprobe.py = mouse events, 1920x1061)
| Held → over | Light before | Letting go | Now |
|---|---|---|---|
| shop card → another card, full bench | ring | refused, **ring stayed lit** (still there 3 s later) | none |
| shop card → same kind, 2 copies only, full bench | ring | refused | none |
| bench card → bench card · board unit → full bench | ring | swaps | none (A2), still swaps |
| shop card → another board unit | tile lit | refused, **tile stayed lit** | not lit |
| shop card → same kind on the board, 3rd copy | gold tile | merges | same |
| bench card → board unit · anything → empty tile | tile lit | taken | same |
| tribe look-up | ring on that tribe | – | none, the other tribes fade |

Causes: ① `slot_cell._can_drop_data` lit every place where `can_drop` is true; for a shop card that is every place, `drop_on` refuses later (can_drop stays true so the message "ซื้อลงช่องที่มีตัวอยู่ไม่ได้…" shows). ② `_drop_data` and DRAG_END set drop_ok = false without a redraw, and a refused drop renders nothing → the light stayed until the next change.

## Built
- prep.gd `lands(from, to)`: a shop card on a taken place lands only as a merge (same list as the merge marks, `shop_merge_targets`).
- slot_cell.gd: light = can_drop and lands and not bench_add · `_unlight()` clears + redraws at the drop and at the end of a drag · look() writes no ring for cards.
- The 339zzj ring part is gone: card3d.gd set_ring, 5 lines in shop_card3d.gd. data/ui_shop/s339zzj_ring.png is not used any more (left in the sample for undo).

## Checked
- The new checks fail on the old code (6 in click.gd, 1 in test_ui) and pass now.
- click.sh (s339zzh): TH 1920x1061 205/205 · EN 1366x768 205/205 · TH headless 204/204 · no script error.
- Suites ui + project + credits 46/46, the same 6 script errors in the log as before.
- Headless only: letting go of a shop CARD over the bench reads the last drawn frame (prep._drag_fly_rect) and there is none → script error in the test, not in the game. The headless run skips that one release, game code not touched.

## Not checked
- A hand on a real mouse · phone (owner: skip).

## Left as it was, told to the owner
- While anything is held, all 6 tiles show the thin guide ring, also under a unit a shop card cannot go on; only the brighter "drop here" light is gone there.
- The tribe look-up still lights the tiles of that tribe's units on the board (read in slot_cell.look, not shot; B asked about cards only).

## Port
Carry: slot_cell.gd · prep.gd `lands` · click.gd + test_ui.gd parts. Do NOT carry from 339zzj: s339zzj_ring.png, card3d.gd set_ring, the 5 lines in shop_card3d.gd.
