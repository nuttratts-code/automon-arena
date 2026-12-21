# set 339zd (21 Dec 2026, PC) — lives number vs first bench card · battle result button corners (samples only, s342h/g untouched)
Continues ../s339zc/notes.md "Next" 2. Both fixes were set at run time by the shot script, then rendered by the real sample game (no PIL drawing).
Sheets: s339zd-1-lives.png (1600, TH + EN, now / K1 / K2) · s339zd-2-result-button.png (1920, TH + EN, x2 + corners x5).
## 1. Lives number (worst case: round 14, 10 wins, 5 lives, 5 bench cards)
- Cause: bench_hand.gd info_path = RoundBox/Lives, the heart ICON; the number right of it (339x G2) came later and is not counted, so the 24 px gap runs over the number.
- Visible gaps at 1600 (number-card / card-card): now TH 10 / 18, EN 5 / 14 · K1 (info_path = LivesNum, same gap 10.86) TH 29 / 8, EN 29 / 2 · K2 (LivesNum, left gap 5.43) TH 19 / 14, EN 19 / 7. Card art = card rect minus 9 px each side.
- 4 cards or fewer: K1 does not move them (worst4 measured at both sizes).
- Port note: LivesNum is made at run time by round_box.gd → bench_hand must fall back to Lives when it is missing (editor). K2 needs its own left gap; the gap to Fight stays 10.86.
## 2. Battle result button
- Cause: battle.gd PB.button margin 70, but in fight_btn.png the gold cut ends at row 90 and the INNER blue line at row 103. 339x's proposed 92 fixes the gold and leaves a small bend in the blue line.
- M1: margin 104, same scale 13.9 / 70. Clean at 1600 + 1920, TH + EN, normal + hover. The shop's Fight button is not affected.
## Seen, not touched
- EN screens show Thai: round_box.lang is never set by prep.gd (stays "th"); data/ui_en.json has 43 of the 395 keys, no n_prep. "Next round" in the EN sample = sample text; ROUND was switched on by the shot script.
## Checks
4 runs (1600x900, 1920x1080 = real 1920x1061; TH + EN), 0 SCRIPT ERROR. Zoom viewed ✓ · tells: no new look · design-critique ไม่ได้ตรวจ (not in this session) · phone sizes not checked.
## Rebuild
s339zd_shot.gd.txt as .gd: `godot --path <s342h/g> --resolution <WxH> -s s339zd_shot.gd -- <root>/<WxH> <th|en> <WxH> 104`, own LOG=<root>/r-<WxH>-<lang>.log per run (parallel runs share the default log name) → `python s339zd_sheet.py <root> <out>`.
## Next
Owner picks K1 / K2 and M1 → then the painted-pieces brief for the popup plates (339zc Next 3). No port until the owner orders it.
