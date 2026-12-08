# s342zk — star colour swap Lv1 ↔ Lv2 (SAMPLE, automon-scratch/s342h/g · no gate · values unchanged)

Owner (8 Dec, from s342zj ③): A = swap Lv1 (no star) ↔ Lv2 colours · B1 = option sheet · C1 = switch light uses the star
colours (one source). Confirmed in 342zk: the swap reverses s342zb G1 (switch light ★ silver / ★★ warm white) and s342zc C1
(★★ chip + UPGRADE word warm white). Extra answers: sheet = 2 groups (★★ + Lv1) · A1 = battle/popup stars take the level
colour · A2 = keep the front-row big-star bounce over the message strip as is.

## Sheets (real renders, option colours applied at shot time)
- tools/card3d_test/s342zk_sheet.gd (sample copy): modes prep (A shop UPGRADE · FX level-up style 2 at t 0.75 · B board row +
  bench ★★ card · gold ref) · sw1/sw2/sw3 (switch light peak t 0.5 both ways, the dragged unit at that level) · battle (empty:
  FLOOR_MARKS off since set 325 B1 → no foot stars in this sample). Composed with PIL (scratchpad zk_sheet.py).
- s342zk-sheet-lv2.png: ★★ options s1 #9EB8E6 · s2 #B4C8EE · s3 #C8D4E8 · s4 #8AA6E0 · s5 #D6DCE4 (+ now + gold ref).
- s342zk-sheet-lv1.png: Lv1 switch light options w1 #FFF0D1 · w2 #FFFFFF · w3 #FFE4B0 · w4 #F4EEE6 · w5 #F0C090.
- Seen: the switch light's card edge saturates to white with any pale colour (same as s342zb); only the halo tints —
  w1–w4 look nearly the same, w5 differs.
- Owner picked **★★ = s1 silver-blue #9EB8E6 · Lv1 = w5 light copper #F0C090** (★★★ gold #FFDB1F unchanged).

## Applied (backups *.bak-s342zk: shop_card, drag_card, unit_view, stage3d, board_star_fx)
- shop_card.gd: STAR_SILVER = Color(0.62, 0.72, 0.90) · new STAR_LV1 = Color(0.941, 0.753, 0.565) · new static
  star_col(level) = the one colour per level.
- drag_card.gd: FX_COL = [SC.STAR_LV1, SC.STAR_SILVER, SC.STAR_GOLD] (no 2nd copy; static only so shot scripts can try options).
- unit_view.gd: stars(level) uses star_col(level) (old gold STAR #FFD94D kept, unused) · stage3d foot stars use UV.star_col(n)
  (off while FLOOR_MARKS is false) · board_star_fx.star_col → SC.star_col.
- Check tools/card3d_test/s342zk_uv.gd (headless): lv1 f0c090 · lv2 9eb8e6 · lv3 ffdb1f — popup = shop = switch = board.
- Before/after on the real screens: s342zk-after.png.
- Not visible in this sample: battle/popup stars (foot stars off; the old bench socket row with UV.stars hidden since 339q).
  At the r38port carry-over: check battle_team.gd badges there use the level colour too.

## Open for the owner
- Play in the editor (F5): new colours on cards / board / level-up / switch light · still waiting: F6 (PL-7 2 rows) +
  centred style-2 bounce (s342zj).

## Files here
- s342zk_sheet.gd + s342zk_uv.gd = copies of the sample scripts (automon-scratch/s342h/g/tools/card3d_test/) · zk_sheet.py = the PIL composer (args: <frames dir> <out dir> <font ttf>).
