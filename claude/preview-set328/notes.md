# Set 328 — shop screen sample from the written grid (trial of design/ux/shop-screen.md v4)

Question tested: does a sample drawn ONLY from the spec's placement tables need fewer owner fix rounds than set 307→326 (eye-placed)?
Method: PIL over the real r38 prep shot (base = set 326 no-UI shot), every rect = bu × s (s = 2.2104 at 1920×1061); painted pieces = the real godot/data/ui_shop textures as 9-/3-slice at the spec rects; pieces not made yet (latch, empty coin, ring, merge badge, dividers) = PIL mocks (owner C1, set 328).

## Rebuild
1. Godot copy `automon-scratch/gui326` + base shots `automon-scratch/out/s326ui/1920x1061-prep-late{,-noui}.png` (set 326 notes, steps 1–3).
2. `python claude/preview-set328/s328_r1.py ../gui326 <out>` → R1-main / R1-overlay / R1-v-latch / R1-v-legend / R1-v-lift + layers/ (each element alone on #ff00ff) + rects.json (~1 min).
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
(waiting for the owner)

### Open in this round: R-1 latch (V1 spec / V2 12×13 / V3 bottom-left) · R-3 "?" (V1 in menu / V2 4th cell) · R-4 lift 2 bu (V1 none / V2 lift)
