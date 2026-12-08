# s339m round 1 (8 Dec, PC) — gold float number (sample s342h/g, PIL sheet only · values same)
- Owner order: when gold goes down / up, a floating number: −n red, +n green, designed.
- Owner picks: **A1** float at the gold chip only (ui-patterns C1) · **B1** round-start income = one sum (+n) · **C1** gold value ticks to the new value ~0.15 s (ui-patterns M4) · **D1** list sheet of looks first (ui-preview 3b), in-game only after the pick.
- Gold changes in the sample: down = buy, buy+instant merge, reroll, rune buy · up = sell, round-start income (income + win bonus + rune gold).
- Pattern check: refs = ui-patterns M4 (gold ticker + small "−2" float) and M5 (damage numbers: 1 px dark outline, pop then fade). Decisions: ① digits = px_num glyphs (same as stat chips) not a new font, ② start right of the value at its centre line, rise up, never over the value, ③ sign carries the meaning (+ / −), colour is extra (colour-blind safe, §9 A3).
- Sheet `s339m_goldfloat_sheet.py <base 1920x1061 shot> <out> <s342h/g/data/fonts>` on the newest sample shot (`automon-scratch/out/s339l_long/r1920x1080_hp2_a_4chips.png`); gold value "79" measured at x 217–251, y 47–69 (1920). Float x = value right + 8 px.
- Looks: 1 px digits dot 2 · 2 px digits + small coin · 3 px digits dot 3 · 4 IBM Plex Sans Thai SemiBold 22 + 2 px dark outline. Green (96,222,104) · red (255,84,72) · bottom 2 rows ×0.78 like px_num.
- Motion (sheet only): appear → rise ~24 px in 0.7 s → fade. Found: at 24 px the number reaches the panel's gold frame line (motion strip last frame) → ask owner: stop inside the frame (~16 px) or cross it.
- critique/tells: small-part list sheet round (3b) — tells counted at the in-game round.
# round 2 (8 Dec)
- Owner E: **look 4, dark outline removed, matched to the gold value** · F1 rise 16 px (stops inside the panel frame).
- `s339m_goldfloat_r2.py` (same args): IBM Plex Sans Thai SemiBold, gold Label shadow (0,0.02,0.06,0.85) y+1 unit = 2 px, no outline · 4 looks = size 33 px (= value, 15 × 1061/480) / 26 px (0.8) × bright / soft colours (soft red 255,128,112 · soft green 150,232,140). PIL draws crisp text; the game draws the value through vp_lo, so in-game the float will look like the value (slightly soft).
