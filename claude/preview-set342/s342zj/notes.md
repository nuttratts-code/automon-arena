# s342zj — F6 test key for the 2-row board stat chips (SAMPLE, automon-scratch/s342h/g)

Owner (8 Dec): "a test button for the 2-row stats" → A1 (unit straight on the board) · B1 (keyboard F6) · C1 (2nd copy on the
bench, because a Lv2 merge needs 3 copies — mergeCount 3). Backup prep.gd.bak-s342zj.

## What F6 does (prep.gd _cheat_two_rows, sample only, never port)
- PL-7 Lv1 → first empty board slot (front row first, top lane first) · PL-7 Lv1 → first empty bench slot · shop card 1 → PL-7 ·
  gold +50. Buy card 1 onto the board PL-7 → 3 copies → Lv2 → level-up stars (style 2) land on a 2-row unit.
- No empty board slot or bench slot → red message, nothing changes. PL-7 = the only creature whose chips wrap (s342zi).

## Checked
- Headless check tools/card3d_test/s342zj_f6.gd (sample copy; <godot> --path . --resolution 1600x900 -s <it> -- <out>):
  after F6 PL-7 board r0 l0 + bench 0, shop0 = PL-7, gold 10 → 60 · do_buy_merge(card 0 → board) ok → Lv2 on the board,
  chips on 2 rows + ★★ on top (s342zj_f6_lv2.png).
- NOT checked: the key pressed by hand in the editor-run game window, the star landing frames on PL-7 (same code as s342zi).

## Open for the owner
- Play: F6 → buy card 1 onto PL-7 → landing + 2 rows OK? · B / C from s342zi still open.
