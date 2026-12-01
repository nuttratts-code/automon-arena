# Set 328 — shop screen sample from the written grid (trial of design/ux/shop-screen.md v4)

Question tested: does a sample drawn ONLY from the spec's placement tables need fewer owner fix rounds than set 307→326 (eye-placed)?
Method: PIL over the real r38 prep shot (base = set 326 no-UI shot), every rect = bu × s (s = 2.2104 at 1920×1061); painted pieces = the real godot/data/ui_shop textures as 9-/3-slice at the spec rects; pieces not made yet (latch, empty coin, ring, merge badge, dividers) = PIL mocks (owner C1, set 328).

## Rebuild
1. Godot copy `automon-scratch/gui326` + base shots `automon-scratch/out/s326ui/1920x1061-prep-late{,-noui}.png` (set 326 notes, steps 1–3).
2. `python claude/preview-set328/s328_r1.py ../gui326 <out>` → R1-main / R1-overlay / R1-v-latch / R1-v-legend / R1-v-lift + layers/ (each element alone on #ff00ff) + rects.json (~1 min).
2b. R2: `python claude/preview-set328/s328_r2.py ../gui326 <out>` (spec v5).
3. `python claude/preview-set328/s328_measure.py <out>` → measure.md (spec §14.0 edge scan, AC-01…AC-10).

## Round 1 (1 Dec) — owner picks before drawing: A1 main states · B1 one mode (C1 dark panels; light mode later) · C1 PIL mocks for missing pieces
- Shown states: 2 bought slots (E5) · locked card (latch V1) · cannot-afford card (red price + hollow coin) · selected socket 0 (gold ring) · merge-ready socket 2 (gold ring + badge) · toast · tribes 2 active + rule + 4 dimmed.
- Measure: **147 / 149 PASS**. The 2 FAILs = card gaps 1→2 and 3→4 measure 12.0 px vs 13.3 (tol ±1.1): every single edge is within 0.7 px; two-edge pixel rounding exceeds the ±0.5 bu equality tolerance.
- AI tells (ui-patterns §4): **1** — nested boxes (plate → buttons/cards, tray → sockets → rings). Fight glow excluded (owner B1). Pass (≤ 2).
- critique: not run (PIL mock; trial measures rounds, not looks).
- Not shown: board states E15a (3D rim tint) and E15b (badge over a 3D unit) — PIL can't draw the 3D rim; needs the Godot build.

### Spec findings while drawing (Claude, before the owner saw it) — type
| # | Finding | Type |
|---|---|---|
| G1 | Picture box (x 24 %…w−5) overlaps the pill column (x 8.5…34.5); the draw order is not written. Drew picture under pills. | grid missing |
| G2 | Latch default spot (w−14, top+18) is inside the picture box → covers the creature (see R1-v-latch V1/V2). | grid wrong |
| G3 | "price at right −22.5…−2.5" overlaps "coin at −17.5…−6.5"; order unclear. Drew coin then number. | grid unclear |
| G4 | Missing numbers, assumed: pill height 12 / pitch 14 · E3b/E3c inner pad 8 · odds slot spacing (spread evenly) · E12 inner gaps 6 / icon 16×14. | grid missing |
| G5 | E9 cells 37 bu with no pad: "100%" runs into the cell divider. | grid wrong |
| G6 | bench_socket.png has a gold rim, spec E11a says "no gold" → the gold selected/merge ring reads weakly against it. | grid vs asset |
| G7 | Equality tolerance ±0.5 bu (1.1 px) is below two-edge pixel rounding (up to 2 px) → false FAILs. Suggest ±1 px per edge, gaps ±2 px. | tolerance |
| G8 | Card name 54.5 bu: "Bhameleon" needs the §13 shrink (worked as written). | ok (grid held) |

### Owner corrections round 1 — type (grid wrong/missing · taste)
**0 corrections** (owner, set 328: "ไม่มี"). Picks only (choices the spec left open, not corrections): R-1 V3 latch bottom-left · R-3 V1 "?" in the menu · R-4 V2 lift 2 bu. Owner asked to fix G1–G7 in the spec and draw R2 (D1).

## Round 2 (1 Dec) — spec v5 (design/ux/shop-screen.md; ripple: hud.md Z5/Z8, interaction-patterns.md toast + info cells)
- Spec v5 fixes: G1 draw order written · G2 latch → bottom-left (R-1) · G3 price/coin rule · G4 missing numbers written (pills 12/14, button pad 8, odds gaps, E12 gaps) · G5 E9 cells 44 bu (plate 132, x CL+238; toast max 458) · G7 equality tolerance ≥ ±2 px · R-3 / R-4 into §16 · G6 → new owner question R-8 (socket gold rim).
- Script: `s328_r2.py` (copy of r1 with the v5 numbers; defaults latch V3, lift on) → R2-main / R2-overlay; measure with the same `s328_measure.py` (tolerance updated).
- Measure: **149 / 149 PASS**. AI tells: **1** (nested boxes), unchanged.
- Found while drawing R2 (Claude) — type:
  | # | Finding | Type |
  |---|---|---|
  | G9 | Price slot fixed at the width of "88" left a wide gap between the coin and a 1-digit price → coin now follows the price ink. | grid wrong |
  | G10 | Name slot 48.2 bu equalled "Bhameleon" at the 9 bu floor (48.24) → ellipsis; slot widened to 48.7 (name ends 1.5 before the coin). | grid wrong (rounding slack) |

### Owner corrections round 2 — type
**0 corrections.** Owner redirected (set 328): "rough spec, shop behaviour first; the rest is close — is the shop part complete?" → no R3 drawing yet.

## Spec v6 (1 Dec) — shop-part gap check (no sample)
Gaps Claude found in the shop BEHAVIOUR (grid had positions, not these rules) — type:
| # | Gap | Owner answer | Type |
|---|---|---|---|
| G11 | Card sheet E14: no inner layout; built placement (beside) covers other shop cards; frame = StyleBox (AC-31) | S1 under the shop / above own unit, [plate] frame, §5.8 bu table | grid missing |
| G12 | Sheet open + shop card selected, destination under the sheet | S2 tap outside closes sheet, keeps selection | grid missing |
| G13 | No disabled look (reroll / buy / run over) | S3 50 % opacity, glow off, tap shows reason | grid missing |
| G14 | Buy / reroll / sell motion "not built, inferred" | S4 rough values in §10 | grid missing |
| G15 | R-7 next-round level only in the odds popup | S5 popup counts | open item closed |
| G16 | Bench-full drag gives no hint; no sell confirm | S6 light only usable cells; sheet sell 2★/3★ = two taps | grid missing |
Parked by the owner (not shop behaviour): R-8 socket gold rim · R-9 light mode · R-2 after play. R3 drawing waits for the owner's look at v6.

### Trial tally so far
| Round | Owner corrections (grid / taste) | Claude-found spec gaps | Placement measure |
|---|---|---|---|
| R1 | 0 / 0 (+3 open picks) | 7 (G1–G7) | 147 / 149 (2 = pixel rounding) |
| R2 | 0 / 0 | 2 (G9, G10) | 149 / 149 |
| v6 (no sample) | 0 / 0 (owner answered 6 behaviour gaps) | 6 (G11–G16) | — |
Compare: sets 307→326 shop loop = many owner rounds mostly on placement (eq1…eq11).
