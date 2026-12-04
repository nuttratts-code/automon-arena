
## S336v (3 Dec) p1 font samples (owner A1 B1-B4 C1 D2)
- `gui327/tests/s336v_fonts.gd` loads p1_shop.tscn, swaps Label fonts in memory (file untouched; PillNum/px_num kept; outlines kept), `--resolution 1920x1080` → out/s336v/{now,B1..B4}.png.
- B1 Mitr Medium all · B2 Mitr headline/names + Plex for NextGold/RerollCost/Price/OddsLv/Pct · B3 IBM Plex SemiBold all · B4 Mitr SemiBold all. Sizes unchanged.
- Sheets `claude/preview-set336/S336v/S336v-fonts-sheet.png` + `-zoom.png`. Seen: Plex digits sit higher than Mitr (B2 reroll "1" floats up); Plex Thai = thin + loopless-ish, Mitr = round/heavy. Waiting owner pick.

## S336w (3 Dec) owner B3 + A1 + B2: IBM Plex SemiBold on the whole shop screen
- `gui327/data/ui_shop/shop_theme.tres`: every `ExtResource("1_mitr")` use → `2_plexb` (19 refs: Button, FightTitle, Hud*, ShopTitle, TribeCount*, RerollCost + base_font of tnum/lockup/rerollup/goldup/oddsup). Backup `shop_theme.tres.bak-s336w`. Hidden SellText (embedded Mitr in p1) not touched; prep_layout / s333_shop share the theme.
- Shots `claude/preview-set336/S336w/` before-all / after-all (ALL scene, 1920×1080) + `S336w-before-after.png`.
- Seen: Plex text sits ~2–3 px (1080) higher than Mitr did → สุ่มใหม่ / ล็อก / tribe counts / รอบ 12 look raised vs their icons; the "up" FontVariations were tuned for Mitr. Next fix if owner OKs: re-centre (variation spacing_top / offsets).

## S336x (3 Dec) centre Plex text + card name/price off-white + measure the whole shop (owner A1 B1 C1 D1)
- Cause of the float: Plex hhea 1116/−534 vs Mitr 1150/−420 → digit ink sits 0.066 em higher in a centred line box.
- `shop_theme.tres` (backup `.bak-s336x`): new FontVariation_plexc (spacing_top +1 / bottom −1 = glyph 1 unit down, same line height) on every direct Plex ref; +1/−1 added to tnum/rerollup/goldup/oddsup; lockup = top 2 / bottom 0; TribeCount(Off) = plexc2 (+2/−2). CardPrice colour = Label off-white (0.9608, 0.9569, 0.9294) → card name + price.
- Measure tool `gui327/tests/s336x_measure.gd` (renders s333_shop_all shown / labels hidden → ink diff + rects → out/s336x/measure.json; K = 1061/480) + `out/s336x/an.py · an2.py · an3.py`.
- After: text vs icon/box centre within ±1.4 px @1080 everywhere (tribe counts −2.3 → 0, ล็อก −2.9 → +0.1).
- Left for owner (S336x-issues.png): 1 lock icon 4.4 px above box centre, right pad 30 vs reroll 19.5 · 2 two-digit prices: coin gap 5 vs 2–3, right pad 23 vs 27 · 3 gold "3" bottom 4 px below "รอบหน้า +25" (centre-aligned, sizes 15/12) · 4 "รอบ 12" 2.5 px lower than 7/10 · 5 bench n_4 2.2 px wider · 6 tribe groups gap 38 vs 7 (likely intended).

## S336y (3 Dec) fix issues 1–5 of S336x (owner 1A 2A 3A)
- p1 (backup `p1_shop.tscn.bak-s336y`): LockIcon offsets → (-27.66, 4.55, -12.66, 24.55) = centre x same as reroll icon, centre y = lock box centre (dy 0) · NextGold top/bottom +1.81 → baseline = gold "3" (bottom-line dy 0) · 5 Price labels offset_left 86 → 80 (box wide enough for 2 digits) → coin gap 2–3 on all, right pad 27/25 (≤ 2 px left, tnum glyph).
- p5 (backup `.bak-s336y`): Bench HBox offsets -152.5 / 178.7 (width 331.2 = 5×63 + 4×4) → all slots 139.3 px (was n_4 +2.2 from expand remainder).
- Item 4 (รอบ 12) = measure artefact: digits "12" / "5" ink 976–1005 same; Thai body skewed the centre. Not moved.
- Shots `claude/preview-set336/S336y/` after-all + `S336y-before-after.png`.
