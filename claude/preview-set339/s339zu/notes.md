# set 339zu (22 Dec 2026, PC) — shop page: Reroll + Lock light streaks + line (sample)
Continues ../s339zt/notes.md "Next (339zu)". Owner's paste-message: **A1** one straight line through both buttons · **B1** the shop panel's line on both (N1) · **C1** words + window height OK · **D1** next page = rune / food offer after a win. Sample first, then build in s342h/g; ask about the prep_layout tab before the build.

## Sample (run-time swap on the test copy s339zp/g; s342h/g not touched)
Sheets: s339zu-1-streak-line.png (now / new, red check line) · s339zu-2-states.png (lock held, no gold, narrow buttons).
- `s339zu_bake.py <game> <out>`: the Reroll's fill is unchanged. The Lock's streak moves to the Reroll's line: 50.0° → 57.7° (Reroll 57.6°), edge at mid height 554.5 → 450.6 texture px (wanted 450.6). Only the smooth light moves, colours + grain stay.
- Borders = the 339zt N1 recipe (2.2 px at 1920, L1 colours), same size + cut corners.
- Narrow pair (shop with 6+ slots, m339_*_icon_*): same border, fill = the wide fill squeezed as before, so the streak is one line there too.
- `s339zu_shot.gd.txt` → 6 shots at 1920x1080 dark TH, 0 SCRIPT ERROR. `sheet.py` = the sheets.
- ไม่ได้ตรวจ: other window sizes, light theme, English, hover.

## Found: the Lock's pictures are shared
m338_lock_{fill,border}.png are also drawn by the game menu (sys_menu.gd) and the battle screen (battle.gd + battle_team.gd via plate_bake.gd). Overwriting them changes those pages too (the owner's rule: one page at a time). Advice: new picture names for the shop, 3 lines in prep_layout.tscn (Reroll border, Lock fill, Lock border); the m339_*_icon_* pictures are used by the shop only (prep.gd) → same names.

## Round 2 — owner: "ขนานกันไม่ได้ให้เส้นต่อกัน" (parallel, not joined) → A1 turned down, **A2**
Sheets: s339zu-3-parallel.png · s339zu-4-states.png (1 + 2 = the old A1 sample). `s339zu_bake.py <game> <out> a2` (now the default).
- Lock streak 50.0° → 57.7° (Reroll 57.6°), top point kept (601.8 → 601.7 texture px), so both streaks start at the same x on their own top edge. B1 border + narrow pair as before. 0 SCRIPT ERROR, same 6 shots.
- Owner: "ปิดแท็บแล้ว ใส่เลย" = A2 + B1 OK, F1 (shop only), tab closed.

## Built (apply.py: test copy s339zp/g, then s342h/g) — s339zu-5-built.png (1920 dark TH = s342h/g · 1366 light EN + 844x390 dark TH = test copy)
- New pictures s339zu_{reroll_border,lock_fill,lock_border}.png + 3 path lines in prep_layout.tscn. m339_{reroll,lock}_icon_{fill,border}.png replaced under the same names. Game menu + battle screen still use m338_lock_* = unchanged. Undo = *.bak-s339zu.
- s342h/g got the .import files + imported textures copied from the test copy, so no headless import ran beside the owner's open editor.
- Built vs sample at 1920: same line, only its inner row is a little lighter (sum 176 → 257; the importer's fix_alpha_border, the sample was loaded raw) = nearer to the panel's own line.
- UI + project tests 39/39 in s342h/g, 7 SCRIPT ERROR lines in the test log = same as before. Shots: 0 SCRIPT ERROR.
- ไม่ได้ตรวจ: hover with the real pointer, 1600x900, full gate, the owner's running editor (its title still read prep_layout.tscn after "ปิดแท็บแล้ว").

## Verdict: COMPLETE WITH NOTES
Claude's own calls: the narrow buttons (6+ slots) got the same look (shown in both samples).

## Next (339zv)
1. The owner looks at the shop page in Godot → OK = shop page done.
2. Next page (owner D1): the rune / food offer after a win. Look picked in 339zo B1, built in r38port → bring into s342h/g + English words. Check there: rune_offer.gd `_fit` (first-open window height, see ../s339zt round 2 L1). Sample first.
3. For the port: carry the s339zu_* pictures + the 3 scene lines + the 4 m339 icon pictures.
