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

## ② Style-2 bounce not centred (owner, 8 Dec: "the 2-star bounce isn't in the centre?") → A1
- Measured (probe tools/card3d_test/s342zj_bounce.gd, PL-7 Lv2 buy-merge, frames on the effect clock at 0.2×): the big stars
  held at x 435.9 while the feet / chips / real star row sat at 449.5–449.7 UI px → −13.9 UI px (≈26 px at 1600×900), then slid
  right while shrinking.
- Cause: _s2 centred the big stars on `head` = centre of the creature's drawn picture (frame 0, whole bbox incl. the peacock's
  tail fan, set in s342zh prep._star_fx) while the landing row + chips are centred on the feet point. Symmetric art = no gap.
- Fix A1 (board_star_fx.gd _s2, backup .bak-s342zj): top.x = the real row's centre ((dst[0] + dst[n-1]) / 2, read every frame),
  height unchanged (head.y − 20); the glow follows. After: group − row = 0.0 in every frame (s342zj-bounce-before-after-x2.png).
- Not changed: style 1 / 3, landing, the bounce height (still over the message strip on a front-row unit = owner question B).

## ③ Star colours — listed (s342zj-star-colours.png), owner picks for 342zk
- Now: Lv2 ★★ warm white #FFF0D1 (shop_card STAR_SILVER: bench/shop card stars + word, board row, level-up fx, switch light) ·
  Lv3 ★★★ gold #FFDB1F (STAR_GOLD, same 4 spots) · Lv1 light silver #9EB8E6 (switch light only, drag_card FX_COL[0]) ·
  battle/popup stars old gold #FFD94D (unit_view STAR) · outline #14120F size 6 + shadow 60 %. drag_card FX_COL = a 2nd copy of
  the Lv2/Lv3 values. Not star: merge orbs / summon / merge card = tribe colour; shop duplicate glow #FFCC6B.
- Owner (8 Dec): A = SWAP Lv1 (no star) ↔ Lv2 colours · B1 = option sheet (4–6 per group, on the real card + board) · C1 = the
  switch light uses the star colours (one value, no 2nd copy).
- ⚠ Conflict to confirm in 342zk BEFORE editing: s342zb G1 (owner swapped: ★ light silver · ★★ warm white) and s342zc C1
  (★★ silver → warm white) — the swap reverses both.

## Open for the owner
- Play: F6 → buy card 1 onto PL-7 → centred bounce + landing + 2 rows OK? · B / C from s342zi still open.
