# set 339m — bench tray (prep screen) · sample loop OPEN (PIL mocks only, no Godot code)

Source shot: r38port/out/s339j4/1708x960-dark-prep-slots5.png (1708×960, dark) + E4 round box pasted from s339l. Units cut from r38port/out/s339f/1920x1061-prep-bought.png (real game = hub settings applied).

## Measured (1708×960, as now)
- Tray x 528..1233, y 768..940 (centre x 880; screen/shop plate centre 854–855). Gaps: round box 131 · Fight 136 (Fight x 1369..1682, y 800..936).
- Sockets 116×122 (gold rim 555+134i .. 670+134i, y 793..914), 19 px between rims, tray margin 23–25.
- Art pixel: shop card 4 px · bench now 2.7 px (1920 shot 3 px × 960/1061) → shop size = ×1.47.

## Rounds
1. A0/V1/V1b/V2/V2b/V3/V5 at keep (x 880) and centre (x 854) → s339m-sheet1-keep.png / -centre.png. All: "+" brighter (236,238,240) + smooth 1 px black outline (E4 4× method). Owner: V5 (single gold tray frame, black-rim sockets).
2. V5 with 2 bought units, filled-socket rim black vs gold, keep x 880 → s339m-sheet2-V5-units.png. Owner: units must be shop size.
3. Shop size (3-px art blocks → 4-px, crisp): A overflow · B sockets+tray ×1.35 (9-slice mock, tray x 420..1336 y 725..941, side gaps 34/33 = centred between round-box ink end 386 and Fight 1369) · C clipped → s339m-sheet3-shopsize.png. Owner: **B**, black rims only.
4. B + stat chips + tribe emblem placed as on the shop card (emblem top-left +7, chips bottom-centre 8 px up, sprite feet 9 px into the chips, star top-right +9; chips/emblem cut from shop cards 1–2, emblem = white glyph + 1 px black) · 5 slots ×1.35 vs 6 slots ×1.10 (socket 132×139, tray x 422..1334 y 756..941, gaps 36/35) → s339m-sheet4-B-5vs6.png. **Waiting for the owner's look.**

5. Owner: 6 slots = default for the samples, round box + Fight hidden (to see the space), no tribe emblem, units shop size → (a) socket = shop card size 194×168, shop step gap 12: tray x 217..1491 = 1274 px (75 % of the width), y 727..941 = 214 px (22 %) · (b) B socket 162×170: tray x 308..1400 = 1092 px (64 %), y 725..941 (22 %); tray centred on x 854 → s339m-sheet5-6slots-full.png. **Waiting for the owner's look** (next: where the round box + Fight go back with 6 slots).

## Open / to ask next chat
- Bench 6 = ค่าเสนอ set 302 (shop-merge-rules S-7 line 55), NOT in the game: 6 slots needs its own balance-import set (HARD RULE 6) before ทำจริง.
- 6 slots at shop-size units: Pangofan (140 px) is wider than the ×1.10 socket inner → sticks out a little.
- B at ทำจริง: check the m338 socket/tray pieces 9-slice as cleanly as the mock (mock stretches the shot crop).
- Mock-only artefacts: floor under the old tray = mirrored stone.

Rebuild (scripts in tools/, E4 base from s339l): `RECOLOR=1 NODIVOL=1 DIVBLACK=1 python -I ../s339l/tools/s339l_e.py <shot> <out>` → `python -I tools/s339m_bench.py <shot> <out>/s339l-E4.png <out>` (r1) → `s339m_units.py … <1920 prep-bought>` (r2) → `s339m_big.py …` (r3) → `s339m_b6.py …` (r4) → `s339m_r5.py …` (r5). Scripts chain by exec and must sit in one folder.
critique: skipped (owner-driven part rounds) · tells: not counted.

5b. Full screen with board units (real shot r38port/out/s339f/1920x1061-prep-late.png, bench mock scaled by height 1061/960, round box + Fight hidden) → s339m-R5a-board-full.png / s339m-R5b-board-full.png. In (a) the tray top (y ≈ 805 of 1061) sits right under the front-row feet (≈ 785).

6. Owner after 5b: "cramped, remove the frames" → 4 frameless ideas, owner asked for many variants of spacing and of I3, bench low at the bottom (B1). Native on prep-late 1920×1061 (units/chips/star from the 1708 mock ×1061/960 LANCZOS, as 5b), round box + Fight hidden, old bench covered with floor stone from the right side (mock only). Chips bottom = LH − 18. I1 floor pads (a oval shadow + thin light ring · b shadow only · c cyan battle-style ring) + E4-like bottom fade · I2 dark see-through squares with the 2 cut corners (a 37 % · b 55 % · c darker to the bottom) · I3 stone (a one long slab · b one slab per slot · c ledge with darker front face; real = new painted piece) · I4 units only (empty = a faint + · b small shadow dot · c faint slot number). Spacing pitch a 206 / b 176 / c 156 (1708 units; ×1.105 native). Files: s339m-R6-overview.png (4 ideas full screen), s339m-R6-I1..I4-sheet.png, s339m-R6-spacing-sheet.png, s339m-R6-I*a-full.png. **Waiting for the owner's pick.**
- Mock artefacts: grass bottom-left = mirrored (round box hidden); floor under the old bench = stone patch from the right side.
- Rebuild r6: `python -I tools/s339m_r6.py <1708 slots5> ../s339l/s339l-E4.png . <1920 prep-bought> <1920 prep-late>` (run inside s339m/).

7. Owner: "other ideas from other games" → Claude + ChatGPT (Codex, gpt-6.2-sol, 18.8k tokens, shot 5b) listed N1–N6; owner: "do them all", spacing b (A1), N5 button bottom-left (B1). N1 floor row in front of the board (Auto Chess / Underlords: soft darker tile + lighter inside, units get board-like oval shadows) · N2 painted sideline + 6 ticks (LoR; real = floor decal, not a code line) · N3 card hand, shop cards ×0.78 in a shallow arc, card 1 raised = picked (Hearthstone) · N4 round icon row, hub units_icon ×3 nearest on dark discs + chips (XCOM 2 roster / Clash Mini) · N5 "ม้านั่ง 2/6" button bottom-left, closed / open = I1a row (FE Heroes reserve) · N6 stat chips only, empty = short faint dash (Pokémon TCG Pocket). Files s339m-R7-sheet1.png (N1–N4), s339m-R7-sheet2.png (N5–N6), s339m-R7-*-full.png. **Waiting for the owner's pick (I1–I4 + N1–N6).**
- Rebuild r7: `python -I tools/s339m_r7.py <1708 slots5> ../s339l/s339l-E4.png . <1920 prep-bought> <1920 prep-late> ../../../godot/data/units_icon`.

8. Owner liked N3 (card hand) → "many card variants". Owner: keep the name + price bar (that spot will show the SELL price later). Layouts on spacing b, shop card ×0.78 (L5 ×0.6), card 1 raised 22 px = picked: L1 straight · L2 shallow arc · L3 tilted fan 3.2°/card (BICUBIC rotate = slight blur) · L4 overlapping (step 0.66 card, ×0.9) · L5 mini ×0.6. Empty slots on L1: E1 dark card + "+" · E2 very faint card shadow · E3 no empty slots, text "ม้านั่ง 2/6". Files s339m-R8-layouts.png, s339m-R8-empty.png, s339m-R8-*-full.png. **Waiting for the owner's pick.**
- Rebuild r8: same args as r7 → `python -I tools/s339m_r8.py …`.

9. Owner: "same size as the shop" (cards ×1.0 = 219×188 native, was ×0.78), all layouts L1–L4 (A1), "many spacings", empty = E3 (no empty slots, "ม้านั่ง 2/6" right of the last card). Spacing (1708 px): S1 shop pitch 205 (row 1354 native) · S2 190 · S3 b 176 (edge overlap) · S4 160 (big overlap); L2 arc / L3 fan at S1 + S3; L4 overlap 0.66 / 0.80 card. Files s339m-R9-spacing.png (L1 S1–S4), s339m-R9-layouts.png (L2/L3/L4), s339m-R9-*-full.png. **Waiting for the owner's pick.**
- Rebuild r9: same args as r7 → `python -I tools/s339m_r9.py …`.

10. Owner: L2 shallow arc that GROWS with the count — centred, 1 card middle, 2–5 at shop pitch (no overlap), max width = 5-card hand (A1) so only 6 overlaps; count "ม้านั่ง n/6" centred under the hand; round box + Fight hidden (C1); no raised card. Measured (1920×1061 native, card 219×188, pitch 227 = gap 8): 1 = 219 px (11 %) · 2 = 446 (23 %) · 3 = 673 (35 %) · 4 = 900 (46 %) · 5 = 1127 (58 %) · 6 = 1127, step 182, overlap 37 px per card. Arc lift of the middle = 7·c² → 0/2/7/16/28/44 px. Found: at 6 the overlap covers the right end of each price bar (the sell-price spot) except the last card. Files s339m-R10-grow-1to3.png, -4to6.png, s339m-R10-n1..n6-full.png. 6th card = Firasheep again (shop has 5). **Waiting for the owner's look.**
- Rebuild r10: same args as r7 → `python -I tools/s339m_r10.py …`.

11. Owner: the card under the mouse lifts and shows whole (sell price visible); lift 24 vs 90 px (A3), neighbours stay (B1) vs move aside (B2 = every card left of it −37, right +37), same size (C1). Hovered = card 3. Measured: stay = width 1127 (58 %), push = 1202 (62 %); hovered top y 767 (lift 24) / 701 (lift 90) on 1061 — at 90 it covers the front-row feet. Files s339m-R11-hover.png, s339m-R11-L24/L90-stay/push-full.png. Phone has no hover (tap / long-press = ask at ทำจริง). **Waiting for the owner's pick.**
- Rebuild r11: same args as r7 → `python -I tools/s339m_r11.py …`.
- 11b. Owner: no lift, every card stays in place, the hovered card just comes to the top (full card + price visible). Shown for cards 2 / 3 / 5 → s339m-R11b-hover-flat.png, s339m-R11b-h2/h3/h5-full.png. Width 1127 (58 %). Side effect: the hovered card now hides the LEFT 37 px of its right neighbour (tribe emblem + start of the name). **Waiting for the owner's look.** Rebuild: `R11B=1 python -I tools/s339m_r11.py …`.

12. Owner: round box + Fight back. Round = E4 text (s339l, no box) bottom-left, Fight at its old spot (cut from native prep-late). Measured native: E4 text ink right x 420 · Fight gold frame x 1546..1892, y 885..1036. A1 = old spots, hand as r10 (centred, max 5-card width): 6 cards x 396–1524 → covers the round text by 24 px (lives "5" hidden), 22 px from Fight. A2 = hand fits between (24 px each side, centred on x 983): max width 1078 → 5 cards still no overlap? NO: 5 cards need 1127 → overlap 12 px; 6 cards overlap 47 px (was 37). Cards 2 / 4 / 6 shown → s339m-R12-A1.png, s339m-R12-A2.png, s339m-R12-A*-n*-full.png. **Waiting for the owner's pick.**
- Rebuild r12: same args as r7 → `python -I tools/s339m_r12.py …`.

13. Owner: A2 (hand between the round text and Fight, 24 px each side) + lower ONLY the arc so the hand eats less of the field (cards unchanged), many levels. 6 cards, CURVE 7 / 5 / 3.5 (half, owner C2) / 2 / 0 → middle lift 44 / 31 / 22 / 12 / 0 px → hand top y 789 / 802 / 811 / 821 / 833 of 1061. Files s339m-R13-curve-a.png (7/5/3.5), -curve-b.png (2/0), s339m-R13-c*-full.png. **Waiting for the owner's pick.**
- Rebuild r13: same args as r7 → `python -I tools/s339m_r13.py …` (exec r12 → r10 → r8 → r7 → r6 → r5…).

14. Owner: arc CURVE 3.5 (r13 A1, middle lift 22 px at 6 cards) + confirm sheet 1–6 cards + mouse over one card (B1). A2 band x 444..1522 (1078 px, centre 983). Measured (1061 native): 1 = x 874–1092 · 2 = 760–1206 · 3 = 646–1320 · 4 = 533–1433 (gap 8) · 5 = 444–1522 overlap **4 px** (band 1078 < 5-card 1127 → owner's "no overlap up to 5" is broken by 4 px) · 6 = overlap 47. Hand top y 833/833/830/826/819/812. Hover (r11b, in place, drawn on top): 6 cards card 3 · 4 cards card 2. Files s339m-R14-n1to3.png, -n4to6.png, -hover.png, s339m-R14-n*-full.png. **Waiting for the owner's OK** (then: end of bench loop → carry-over question).
- Rebuild r14: same args as r7 → `python -I tools/s339m_r14.py …`.

15. (339n) Owner: r14 OK (curve 3.5, A2, 5 cards overlap 4 px OK = B1) + use the REAL cards (A1 = latest gui327 p1_shop, 339k tuned). Cards rendered by Godot from gui327 scenes/s333_parts/p1_shop.tscn on a transparent background (script tools/s339n_cards.gd, copy of gui327/tests/s339n_cards.gd; window 1748×982 = scale 219/107 so the ShopCard box incl. its own drop shadow = 219×188 like before) → gui327/out/s339n/cards_row.png. Only 5 distinct shop cards exist (Steerhino, Volcanmole, Owleaper, Ducool, Ultistaga) → card 6 = Volcanmole again. Layout = r14 unchanged. Files s339m-R15-n1to3.png, -n4to6.png, -hover.png, s339m-R15-n*-full.png. **Waiting for the owner's OK** (then end of bench loop → carry-over question).
- Rebuild r15: render `Godot --rendering-driver opengl3 --path gui327 --resolution 1748x982 -s res://tests/s339n_cards.gd`, then `CARDROW=<gui327>/out/s339n/cards_row.png python -I tools/s339m_r15.py …` (same args as r7).

---

(from main, same file name)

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
- Owner G: **ข4** = soft colours (red 255,128,112 · green 150,232,140), size 26 px at 1920 (0.8 × value = 15 × 0.8 = 12 theme units), Plex SemiBold, gold-value shadow, no outline, rise 16 px / 0.7 s then fade.
- Not started (chat at 142k, owner rule 200k): **next = in-game round in s342h/g**: Label at ChipGold right of Value (x = value right + 8 px at 1920 ≈ 3.6 units), shown on every gold change in prep.gd refresh (diff vs last shown gold; round-start income = one sum), Value ticks 0.15 s (C1); shots buy / reroll / sell / round start at 1600 + 1920, measure the float vs the frame line.
