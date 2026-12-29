# set 339x (21 Dec 2026, PC) — E1 F1 G2 H built in the sample s342h/g (no port)

Backup: automon-scratch/s342h/bak339w (6 files + .import). Rebuild: `python s339x_patch.py <g>` on the backup state → headless `--import`. Checked: backup + patch = the sample, byte for byte.
- E1: data/ui_shop/fight_btn.png = s339w/fight_F1.png (same size + alpha; shop Fight + battle result Next).
- F1: prep.gd — board empty, no overflow unit, run not over → fight_warn with key fight_warn_empty (TH "บอร์ดว่าง จะแพ้ทันที" · EN "Empty board = loss"). Fade 0.7 + two presses unchanged; the overflow text wins.
- G2: round_box.gd — WinsNum / LivesNum made at run time (scene file untouched), size 18, icon rect right + 2, icons' middle line; Div2 = number ink end + gap; water + hover tip kept.
- H: prep.gd _reroll_look — name, coin, icon x0.62 whenever Reroll is off (no gold AND all locked); red price stays bright, a non-red price dims too. self_modulate, because _press_look restores modulate after the click that spends the last coin.

Checks 1600x900 + 1920x1080 (real 1920x1061): zoom of normal / hover / held / off / overflow / menu open · last coin spent by a real click stays dim · shop taptest 30/30 ×2 + drags · battle btap 60/60 ×2 · EN 1600 · no SCRIPT ERROR. Shots: s339x_shot.gd.txt. Hover tip checked by calling _tip() (pushed mouse events do not move the polled mouse). Not checked: phone sizes. critique ✓ (inline).

## Found, NOT changed (older than this round) — owner decides
1. Battle result button: bent corners. battle.gd PB.button margin 70, but the corner cut in fight_btn.png is 90 px tall (alpha: first opaque x = 0 at row 90) → rows 70–90 are stretched. Fix = margin 92, same scale (s339x-8).
2. "ยืนยันสู้" (after the first press) runs into the swords.
3. The overflow label is lighter blue than the empty-board label: _place_fight_warn divides by the button's modulate, but a top_level label does not inherit it (x1.8 there).
4. Worst case round 14 + 10 wins + 5 bench cards: ~8 px from the lives number to the first card (1600). Normal rounds ~47 px.

## 339y (owner, 21 Dec): "start over, fix one spot at a time" — spot 1 = the top shop panel (NOT started, no edits; chat at the 200k limit)
Do not batch: one spot → outside sample → owner OK → next spot. The 4 found spots above were not answered; bring each up when its spot comes.
Measured on the owner's shot (1409 px wide crop):
- Odds strip under the panel: gap 100% → green gem = 7 px, every other gap = 27 px. Cause: prep.gd _fill_odds gives each number a slot as wide as "100%" (set 325 owner B1, so nothing moves when the odds change), text left-aligned. Options: O1 same slots, larger separation · O2 width by content, equal gaps (changes set 325 B1: gems move when odds change).
- Tribe icons on the cards: white ones read well, the shield on the grey Steel card reads weakly. Check at x3 in the sample before proposing.
- Fine: card gaps 12 px ×4, card / button bottoms on one line, 15 px both sides of the divider.
