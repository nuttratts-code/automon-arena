# UX Spec: Prep / Shop screen (หน้าร้านค้า)

> **Template:** ux-spec (3A)
> **Author:** ux-designer (CCGS /team-ui trial)
> **Status:** draft v6, 1 Dec 2026 (set 328: shop-part gap check — card sheet E14 sub-grid §5.8, sheet placement under the shop, tap-outside keeps a shop selection, one disabled look, rough motion §10, bench-full drag hint, 2-step sell for 2★+, R-7 closed; owner answers S1…S6). Earlier: v5, 1 Dec 2026 (R1 findings G1–G7 + owner R-1 V3 · R-3 menu · R-4 lift); v4, 1 Dec 2026. The owner answered OQ-1…OQ-10, H1, I1, K1, L1 and M1 (set 327). This version fixes the round 1 and round 2 ux-review findings (production/ui/shop-screen/ux-review.md).
> **Scope (owner, set 327, OQ-1): PC first.** Required sizes: 1920×1061 (reference) and 1366×768. Phone columns stay as reference only, marked **DEFERRED — phone layout not decided (owner, OQ-1)**. Phone Basic+ failures are a DEFERRED list (§12.3), not blockers.
> **Base (owner C1):** the set 325 step 8 build (`automon-scratch/r38port`) plus the set 326 R1 sample picks (`claude/preview-set326/R1-new.png`).
> **Related:** design/ux/hud.md · design/ux/interaction-patterns.md (IP-xx) · design/accessibility-requirements.md (AX-xx) · claude/shop-merge-rules.md S-1…S-3, S-6, S-7, S-11 · claude/ui-patterns.md §2–§4, §9–§11.
> **Marks:** (A-n) = an assumption, tracked in §15.2 · (inferred) = read from code behaviour · R1 Δ = distance from the R1 sample at 1920×1061 (R1 itself was measured by eye, ±2 px).

### Why this spec exists (owner pains → what attacks them)
| Pain | Answer |
|---|---|
| 1 Looks AI-made | Painted pieces only (§5.5, §17). LOCKED look (§16). AC-30…AC-39 check glow, code lines, fonts, contrast and the §4 tell count. |
| 2 Placement has no system | Every element has an anchor, a named line, a size and a gap, all in base units (§5.2). Hand-nudged build values are replaced. |
| 3 Too many fix rounds | Every assumption is numbered in §15.2. Every element that moves away from R1 is marked ✗ with its delta in §5.3, so the owner sees it before the sample. |
| 4 Build ≠ sample | One tolerance table (§14.0). One measuring method (pixel scan of painted edges). The sample and the build are both rendered from §5. |

---

## 1. Purpose & Player Need
The player arrives wanting to turn this round's gold into a stronger team: read 5 offers, then buy, sell, merge and place, then start the fight. There is one main action, **Fight**. The board stays visible during every action (ui-patterns §2 DO 1).

## 2. Player Context on Arrival
- **Round 1:** gold 10, shop Lv.1 (100 % common), empty bench and board, no tribes.
- **Late game (Lv.11+):** Lv2–3 units, legends possible, up to 6 tribes (steel, fire, bolt, wind, spirit, fiend — colours.json), full bench, 5 non-zero odds. Stress-case shot: `out/s326ui/1920x1061-prep-late.png`.
- Prep is untimed (S-1).

## 3. Navigation Position
Run loop: … → result / rune offer → **prep** → fight → result → …
Popups opened from prep: unit card sheet, tribes, odds, runes, legend, menu.

## 4. Entry & Exit Points
| | From / to | Trigger | Notes |
|---|---|---|---|
| Entry | result or rune offer | round start | Income added. Shop level set (S-11) with the toast "ร้านขึ้นเป็นระดับ n". Unlocked slots rerolled. |
| Entry | resume | load save | Same state as saved. Shown only after the state has loaded; no partial screen (A-17). |
| Exit + return | popups (sheet, tribes, odds, runes, legend, menu) | IP-01 / 13 / 14 / 18 | Prep stays underneath. Closing a popup returns to the same state. |
| Exit | fight | IP-15 | Team locked. Z1, Z3 and Z4 slide out (`slide(p)`). |
| Exit | run end / new run | menu ⋯ (two-step) | — |

---

## 5. Layout Specification

### 5.0 Units
- `bu` = base unit of the 854×480 canvas.
- `s = min(W/854, H/480)`. Screen px = bu × s. `W_L = W/s`.
- Named lines: **TL** y 12 · **BL** y 468 · **EL** x 12 · **ER** x W_L−12 · **CL** x W_L/2 · **SB** y 104 (shop plate bottom).

| Size | s | W_L | CL (bu) | Status |
|---|---|---|---|---|
| A 1920×1061 | 2.2104 | 868.6 | 434.3 | **required** |
| P 1366×768 | 1.5995 | 854.0 | 427.0 | **required** |
| B 844×390 | 0.8125 | 1038.8 | 519.4 | DEFERRED — phone layout not decided (owner, OQ-1) |
| C 740×330 | 0.6875 | 1076.4 | 538.2 | DEFERRED (OQ-1) |
| D 667×375 | 0.7810 | 854.0 | 427.0 | DEFERRED (OQ-1) |

All positions in this spec are **visible painted edges**. A visible edge is the first screen pixel, scanning inward, whose colour differs from the flat debug background by an RGB distance > 48 (Euclidean, 0–255 per channel). How they are measured: §14.0.

### 5.1 ASCII Wireframe (bu, size A; names in [ ] are piece/icon files in godot/data/ui_shop/)
```
y12  ┌──────────────────────── E1 SHOP PLATE [plate] 740×92, centred on CL, pad 5 ───────────────┐
     │E3a [coin]31      รอบหน้า +25 ┆ ┌E4──┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐                          │
     │E3b [btn_reroll] สุ่มใหม่ [coin]1 [icon_reroll] ┆ │96× │ 5 cards 96×82, gap 6             │
     │E3c [btn_lock]   ล็อก     [icon_lock_open]     ┆ │82  │                                  │
     │E3d Lv.12 [gem]10% [gem]20% …                 ┆ └────┘ … └────┘                          │
y104 └────────────────────[E8 toast on plate chip, centred on CL, width = text]──┬─E9 info 132×20─┤
y116 ┌E10 [plate] 49 wide┐                                                         └────────────────┘
     │ [disc] 2          │                 [badge_merge]  ← E15b above a merge-ready unit's head
     │ [disc] 2          │          Z2  BOARD (3D): units on tiles, E15a tile rim tint per state
     │ [divider]         │
     │ [disc] 1          │
     └───────────────────┘
y403                     ┌──── E11 BENCH TRAY [bench_tray] 309×65, centred on CL, pad 5 ┐
y420                     │ [bench_socket]×5  55×55  gap 6                            │  ┌E13 [fight_btn] 152×48┐
y438 ┌E12 [plate] รอบ 12 [divider] [icon_trophy]7/10 [icon_heart]5┐                   │  │ [swords] เริ่มสู้      │
y468 └──────────────────── 189×30 ─────────────────────┘└────────────────────────────┘  └──────────────────────┘ ← BL
     EL 12                                    CL                                                   ER
```

### 5.2 PLACEMENT GRID
**Inner pads (LOCKED):**
- **5 bu** for the shop plate E1, the tribes panel E10 and the bench tray E11. This is the LOCKED exception to the A2 pad of 8 (owner, set 327, OQ-2 + L1).
- The 4 bu gaps inside the shop's left column (E3a→E3b, E3c→E3d) are also allowed (L1).
- **E8 toast, E9 info plate, E12 round box:** horizontal pad 8 (E9 = three edge-to-edge 44 × 20 tap cells; content centred in each cell). Their height is fixed by the table below; text inside is centred vertically by ink.

| # | Element (node in r38 build) | Anchor → line | Size (bu) | Position (bu) | Gap to neighbour |
|---|---|---|---|---|---|
| E1 | Shop plate (`Top/ShopPlate`) | top-centre → TL, CL | 740 × 92 | x CL−370…CL+370, y 12…104 | TL edge 12 |
| E2 | Shop content box | inside E1 | 730 × 82 | inset 5 | pad 5 |
| E3 | Control column | left of E2 | 202 × 82 | x CL−365…CL−163 | gutter 24 to E4 |
| E3a | Gold row: [coin] + gold (ShopGold 15), left; "รอบหน้า +n" (ShopNext 12), right-aligned | top of E3 | 202 × 14 | y 17…31 | 4 to E3b (L1) |
| E3b | Reroll (`Top/Reroll`, [btn_reroll], 3-slice). Inner pad 8. Left: label, gap 6, [coin] 10, gap 3, cost. Right: [icon_reroll] 14 × 14, matte. | E3 | 202 × 22 | y 35…57 | 6 to E3c |
| E3c | Lock (`Top/Lock`, [btn_lock]). Inner pad 8. Left: "ล็อก" / "ปลดล็อก". Right: [icon_lock_open] / [icon_lock] 14 × 14. Width fits "ปลดล็อก". | E3 | 202 × 22 | y 63…85 | 4 to E3d (L1) |
| E3d | Lv + odds row (`Top/ShopOdds`). "Lv.n" + 5 × ([gem] + %). Each % slot = [gem] 9 + 2 + width of "100%"; the Lv slot is as wide as "Lv.88"; the 5 leftover gaps are equal (gap = (202 − Lv slot − 5 slots) / 5, one after the Lv slot and after each slot but the last). | E3 bottom | ≤ 202 × 10 visible; **tap rect y 85…104** | y 89…99 | pad 5 |
| E3e | Gutter divider, painted ([divider], ASSET-7) | centre of the 24 bu gutter | 1 × 70 | x CL−151, y 23…93 | 12 each side |
| E4 | Shop card k = 0…4 (`Top/Dock/Shop`, shop_card.tscn) | E2 right | 96 × 82 | x CL−139+102·k, y 17…99 | 6 between cards |
| E4L | Locked latch ([latch], ASSET-1) | card bottom-left, outside the picture box (owner, set 328, R-1 V3) | 9 × 10 | x card left + 5…+14, y card bottom − 15…− 5 | inset 5 |
| E4C | Cannot-afford mark ([coin_empty], ASSET-2), replaces the price coin | price-coin slot | 11 × 11 | = coin (§5.6) | — |
| E5 | Bought slot: [bench_socket] as a 9-slice at card size (ASSET-3) | E4's painted body rect | 96 × 82 | = E4 | = E4 |
| E6 | "อัปดาว" tag | centred on E4's top edge | 48 × 16 | centre = (card centre x, card top) | — |
| E7 | Sell hint, on a dark plate (`sell_hint`) while an owned unit is dragged | centred on the 5-card area | text (SellText 16) + 8 pad | centre x CL+113, centre y 58 | — |
| E8 | Toast (`Top/MsgBar`) on a **dark plate**: [plate] chip at half cut, same tint as E1 | top-centre → CL, under SB | width = text + 16 (pad 8), max 458 (keeps ≥ 9 to E9); height 20 | centre x CL, y 110…130 | 6 under SB · ≥ 9 to E9 |
| E9 | Info plate, 3 tap cells of 44 × 20: book = runes held · skull % = enemy strength · note = log/menu (A-6) + the "?" legend inside that menu (owner, set 328, R-3). Cell content: icon 11 × 11, gap 2, number (OddsPct 9), centred in the cell; painted [divider] 1 × 12 between cells. | right-aligned to E1's right edge, under SB | 132 × 20 | x CL+238…CL+370, y 110…130 | 6 under SB |
| E10 | Tribes panel (`Field/TribeRow`). Active rows first, then a rule, then inactive rows dimmed. | left → EL | 49 × (10 + rows·26 − 6, + 7 if there is a rule) | x 12…61, top y 116 | 12 under SB |
| E10a | Tribe row: flat [disc] 18 + count (TribeCount 14) | inside E10 (pad 5) | 39 × 20 | row k top = 121 + 26·k (+ 7 after the rule) | 6 between rows |
| E10b | Active / inactive rule ([divider]) | between the two groups | 39 × 1 | 3 below the last active row | 3 + 3 |
| E11 | Bench tray (`Tray/BenchTray`), 5 sockets | bottom-centre → BL, CL | 309 × 65 | x CL−154.5…CL+154.5, y 403…468 | BL edge 12 |
| E11a | Bench socket k = 0…4 ([bench_socket]). Recessed, no gold. | inside E11 (pad 5) | 55 × 55 | x CL−149.5+61·k, y 408…463 | 6 between sockets |
| E11b | Creature in socket | socket centre | fits a 45 × 41 box (hub scale + mirror) | centred in x; feet at socket bottom − 13 (A-7); **selected: sprite 2 bu higher, ring stays** (owner, set 328, R-4; board units: sprite 2 bu higher too) | — |
| E11c | Star row in socket | socket bottom | 9 bu stars | centre y = 455 (socket bottom − 8) in every socket | — |
| E11d | State ring on a socket ([ring], ASSET-4): selected / drop-ok / merge-ready (+ [badge_merge] centred on the ring's top edge) | socket edge, grown by 1 bu | 57 × 57, stroke 1.1 bu | x socket ± 1, y 407…464 | — |
| E15a | **Board unit state (owner, set 327, K1):** the existing 3D tile rim (`stage.tint`) tinted per state: selected = gold · drop-ok = green · merge-ready = gold. A colour tint of the rim material only, **no emission / bloom / halo** (only Fight glows). | the unit's 3D tile | tile as built | — | — |
| E15b | **Board merge badge (K1):** [badge_merge] (ASSET-5) as a 2D overlay above a merge-ready unit | **head point H** = screen projection of the unit's hub feet point, moved up by the drawn sprite height (hub `scale3` × opaque height of the ★ frame, fixed per creature; not per animation frame) | 12 × 12 | badge bottom edge 2 bu above H (centre y = H − 8 bu), centred on H in x; does not bob (AX-9); clamped so the badge top stays ≥ 116 (board band top) (A-19) | — |
| E12 | Round box (`Tray/Info`): "รอบ n" (HudBig 18) · [divider] · [icon_trophy] w/10 · [icon_heart] h. Pad 8; gap 6 each side of the divider (1 × 21); icons 16 × 14, icon → number 3, number → next icon 8. | bottom-left → EL, BL | 189 × 30 | x 12…201, y 438…468 | BL edge 12 |
| E13 | Fight (`Tray/Fight`, [fight_btn]): [swords] on the left, "เริ่มสู้" (FightTitle 18) | bottom-right → ER, BL | 152 × 48 | x W_L−164…W_L−12, y 420…468 | BL edge 12 |
| E14 | Card sheet (`unit_card.gd`), inner grid §5.8 | **shop card: under the shop**, centred on the tapped card in x · **own unit (bench / board): above the unit**, centred on it in x (owner, set 328, S1) | w 330 (P and A) · h = content, max 261 | shop: top y 136 (6 under E8/E9's bottom 130) · own unit: bottom = unit top − 12, top ≥ 136; if it does not fit above → beside the unit on the side with more room · x clamped to EL…ER | 12 to the unit · 6 under E9 |

**Free space check (bu, W_L 854 = size P):**
- E12 right edge (201) → E11 left edge (272.5): 71.5.
- E11 right edge (581.5) → E13 left edge (690): 108.5.
- E10 (x ≤ 61) starts below SB, so it does not overlap E1 (left edge 57).
- If balance-import ever makes the bench 6 sockets (S-7 proposal), the tray becomes 370 wide and still fits: gaps 41 and 78.

### 5.3 Screen-px table (visible edges: x-left…x-right / y-top…y-bottom)
| # | A 1920×1061 | P 1366×768 | B 844×390 (DEFERRED) | C 740×330 (DEFERRED) | D 667×375 (DEFERRED) |
|---|---|---|---|---|---|
| E1 | 142.1…1777.8 / 26.5…229.9 | 91.2…1274.8 / 19.2…166.3 | 121.4…722.6 / 9.8…84.5 | 115.6…624.4 / 8.3…71.5 | 44.5…622.5 / 9.4…81.2 |
| E3 left / width | 153.2 / 446.5 | 99.2 / 323.1 | 125.5 / 164.1 | 119.1 / 138.9 | 48.4 / 157.8 |
| E3b y (h) | 77.4…126.0 (48.6) | 56.0…91.2 (35.2) | 28.4…46.3 | 24.1…39.2 | 27.3…44.5 |
| E3c y (h) | 139.3…187.9 (48.6) | 100.8…136.0 (35.2) | 51.2…69.1 | 43.3…58.4 | 49.2…66.4 |
| E3d tap rect h | 42.0 | 30.4 | 15.4 | 13.1 | 14.8 |
| E4 card 0: left · w × h · pitch | 652.7 · 212.2 × 181.3 · 225.5 | 460.7 · 153.6 × 131.2 · 163.1 | 309.1 · 78.0 × 66.6 | 274.5 · 66.0 × 56.4 | 224.9 · 75.0 × 64.0 |
| E4 y | 37.6…218.8 | 27.2…158.4 | 13.8…80.4 | 11.7…68.1 | 13.3…77.3 |
| E8 / E9 y | 243.1…287.3 | 176.0…207.9 | 89.4…105.6 | 75.6…89.4 | 85.9…101.5 |
| E9 x | 1486.1…1777.8 | 1063.7…1274.8 | 632.4…722.6 | 548.1…624.4 | 535.8…622.5 |
| E10 x / top | 26.5…134.8 / 256.4 | 19.2…97.6 / 185.5 | 9.8…49.6 / 94.3 | 8.3…41.9 / 79.8 | 9.4…47.6 / 90.6 |
| E11 | 618.5…1301.5 / 890.8…1034.5 | 435.9…930.1 / 644.6…748.6 | 296.5…547.5 / 327.4…380.3 | 263.8…476.2 / 277.1…321.8 | 212.8…454.2 / 314.7…365.5 |
| E11a socket (y) | 121.6 (901.8…1023.4) | 88.0 (652.6…740.6) | 44.7 | 37.8 | 43.0 |
| E15b badge | 26.5 × 26.5, bottom edge 4.4 px above H | 19.2 × 19.2, bottom edge 3.2 px above H | — | — | — |
| E12 | 26.5…444.3 / 968.2…1034.5 | 19.2…321.5 / 700.6…748.6 | 9.8…163.3 / 355.9…380.3 | 8.3…138.2 / 301.1…321.8 | 9.4…157.0 / 342.1…365.5 |
| E13 | 1557.4…1893.4 / 928.4…1034.5 | 1103.7…1346.8 / 671.8…748.6 | 710.8…834.3 / 341.3…380.3 | 627.3…731.8 / 288.8…321.8 | 538.9…657.6 / 328.0…365.5 |

**R1 cross-check at A.** Tolerance is ±1 bu (= ±2.2 px). ✓ = within tolerance. ✗ = the element moves by that delta (+ = right/down, − = left/up).
| # | R1 (eye-measured) | Spec | Result |
|---|---|---|---|
| E1 | 143…1778 / 30…232 | 142.1…1777.8 / 26.5…229.9 | x ✓ · top ✗ −3.5 · bottom ✓ −2.1 |
| E4 | 648… / 40…220, 213 × 180 | 652.7… / 37.6…218.8, 212.2 × 181.3 | size ✓ · left ✗ +4.7 · top ✗ −2.4 · bottom ✓ |
| E9 | 1532…1778 / 247…290 | 1532.5…1777.8 / 243.1…287.3 | x ✓ · top ✗ −3.9 · bottom ✗ −2.7 |
| E10 | 30…138 / top 302 | 26.5…134.8 / 256.4 | left ✗ −3.5 · right ✗ −3.2 · top ✗ −45.6 (owner OQ-5) |
| E11 | 613…1307 / 883…1030 | 618.5…1301.5 / 890.8…1034.5 | left ✗ +5.5 · right ✗ −5.5 (tray 11 px narrower: socket gap snapped to 6) · top ✗ +7.8 · bottom ✗ +4.5 |
| E12 | 30…447 / 963…1030 | 26.5…444.3 / 968.2…1034.5 | left ✗ −3.5 · right ✗ −2.7 · top ✗ +5.2 · bottom ✗ +4.5 |
| E13 | 1555…1890 / 925…1030 | 1557.4…1893.4 / 928.4…1034.5 | left ✗ +2.4 · right ✗ +3.4 · top ✗ +3.4 · bottom ✗ +4.5 |

What the owner will see in the next sample (every ✗ above):
- The whole bottom row moves **down 4.5 px** to the 12 bu bottom margin = 26.5 px (owner, set 327, M1, LOCKED). R1 measured 31 px; the R1 caption said 28 px.
- The bench tray is 11 px narrower (5.5 px each side) and its top moves down 7.8 px.
- The shop cards move **right 4.7 px** (and up 2.4 px).
- The info plate moves **up 3.9 px** (bottom up 2.7 px).
- The shop plate top moves up 3.5 px.
- The left and right edges move out about 3 px to the 12 bu edge line (round box, Fight, tribes panel).
- The tribes panel moves up 45.6 px (owner OQ-5).

### 5.4 Text sizes (bu → screen px). AX-2 floor = 10 px. Required at A and P.
| Style | bu | A | P | B / C / D (DEFERRED) |
|---|---|---|---|---|
| OddsLv, OddsPct, CardPrice | 9 | 19.9 | 14.4 | 7.3 / 6.2 / 7.0 |
| PillNum | 10 | 22.1 | 16.0 | 8.1 / 6.9 / 7.8 |
| CardName, อัปดาว | 11 | 24.3 | 17.6 | 8.9 / 7.6 / 8.6 |
| ShopNext | 12 | 26.5 | 19.2 | 9.8 / 8.3 / 9.4 |
| Msg (toast) | 13 | 28.7 | 20.8 | 10.6 / 8.9 / 10.2 |
| RerollCost, TribeCount | 14 | 30.9 | 22.4 | 11.4 / 9.6 / 10.9 |
| ShopTitle, ShopGold | 15 | 33.2 | 24.0 | 12.2 / 10.3 / 11.7 |
| SellText (sell hint) | 16 | 35.4 | 25.6 | 13.0 / 11.0 / 12.5 |
| HudBig/Wins/Hearts, FightTitle | 18 | 39.8 | 28.8 | 14.6 / 12.4 / 14.1 |

### 5.5 Painted pieces and `grow`
Visible edge = node rect grown by `grow` = `nine_frame.frame_rect()`. This holds only if the texture has no transparent margin. The colour-distance scan in §14.0 confirms it once per texture (A-2).

The build's per-side nudges are deleted and the rect is moved instead. Examples of the nudges: plate L 9.08 / T 5.2 / R 2.87 / B 5.0; tray 9.81 / 10 / 10.18 / 10.11; odds tag 4.93 / 8 / 2.72 / −9.3.

| Piece | Texture | Mode | `grow` (bu, all 4 sides) | Source |
|---|---|---|---|---|
| Main plate (E1, E9, E10, E12) + toast chip (E8) | plate.png | 9-slice; corner scale by role (panels = main cut, chips = half) | **0** | new value (A-2) |
| Bench tray (E11) | bench_tray.png | 9-slice | **0** | new value (A-2) |
| Socket (E11a) and bought slot (E5) | bench_socket.png | 9-slice (E5 at card size, owner OQ-8) | **−0.79** | as built, already symmetric |
| Card body + rarity frame (E4) | ui_shop card pieces | 9-slice | **−1.5** | as built, already symmetric |
| Reroll / Lock (E3b/c) | btn_reroll.png / btn_lock.png | 3-slice | **0** | as built |
| Fight (E13) | fight_btn.png | 3-slice, thin glow edge (B1) | **+2** | as built |
| State ring (E11d, card/dock rings) | ring.png (ASSET-4) | 9-slice | **0**: its rect is already the target rect + 1 | new |
| Latch, empty coin, merge badge, dividers | ASSET-1/2/5/7 | plain texture | **0** | new |

Default corner shape = cut top-left + bottom-right. Square only where the owner picks it per spot.

### 5.6 Card sub-grid (E4, relative to the 96 × 82 card)
| Part | Position / size (bu) | Change from the build |
|---|---|---|
| Name bar | y 0…16.6, drawn last (on top of the frame). Tribe coin 11.7 at x 5, y 4. Name x 20…w−27.3 (CardName 11, §13 overflow). | square bar (R1) |
| Price | price right-aligned at w−2.5 (CardPrice 9, tabular figures); coin 11 sits 1.5 left of the price ink, so it moves with the number. Worst case "88": coin at right −25.8…−14.8, name slot ends 1.5 before it | cannot afford: red price **and** [coin_empty] (OQ-7) |
| Picture | x 24 %…w−5, y 20…h−14.7; feet on the body glow; hub scale + mirror. **Draw order: body → picture → stat pills → frame → name bar** (the picture box overlaps the pill column; pills stay on top) | body = tribe picture at 45 % colour, 62 % brightness (R1) |
| Stat pills | column x 8.5…34.5, from y 24.5, each 12 high, pitch 14; order hp · atk · multi · burn · shock · armor · heal; zeros hidden | square tags (R1) |
| Owned mark | 4 × 4, bottom-right inset 5, gold | — |
| Latch | E4L, only when locked | new (OQ-3) |

### 5.8 Card sheet sub-grid (E14, relative to the sheet; owner, set 328, S1 — rough, shop part first)
Frame = [plate] 9-slice, main cut (TL + BR), same dark C1 tint as E1, `grow` 0. Replaces the build's StyleBox panel + shadow (AC-31). Content = the build's content (`unit_card.gd`), laid on this grid. Inner pad 8 (A2). Inner width 314.
| Part | Position / size (bu) | Content (as built) |
|---|---|---|
| H Header | x 8…322, y 8…56 (48 high) | — |
| H1 Picture | x 8…56, 48 × 48 box | creature: hub ★ frame, scale + mirror; feet at box bottom − 4 |
| H2 Name line | x 64…322, top y 10, CardName 15 (Mitr) | "id name" + gap 6 + rarity (13, rarity colour). §13 overflow |
| H3 Tribe line | x 64…322, top y 30, 13 mute, wraps to ≤ 2 lines | [disc] 11 + tribe (+ extra tribes) · row hint |
| K Skills | x 8…322, from y 62 (header + 6); 13, one block per skill group, gap 4 | skill text at the viewed level; a group that does not apply at that level = mute |
| L Lv tabs | 8 under the last skill line; 3 tabs, each (314 − 8) / 3 = 102 × 22, gap 4 | [btn_lock] 3-slice; "Lv1…Lv3" (+ "ตอนนี้" on an own unit's level); the viewed tab = lighter tint (+ text bold), not colour alone |
| M Stats | 6 under L; 4 columns of 78.5 × 16, row gap 2 | name (13 mute) · value (13 bold) · (+perm) gold · (±rune) purple; zero burn/shock/armor/heal hidden; startArmor cell last |
| M2 Colour key | 4 under M, only when a bracket shows; 13 | "(+n) = ถาวร" gold · "(±n) = รูน" purple |
| N Actions | 8 under M / M2, height 24, bottom pad 8 | left: "คำศัพท์" flat text (accent). Right-aligned, gap 6, painted [btn_lock] 3-slice, inner pad 8: **shop** = [ล็อก / ปลดล็อก] · [ซื้อ+รวม n] (only if buy-merge ok) · [ซื้อ n] · **own** = merge hint (13 mute, wraps) · [ขาย n] (red #ff8f86) |
| Height | 8 + 48 + 6 + skills + 8 + 22 + 6 + stats (+ key) + 8 + 24 + 8; **max 261** (= 403 − 6 − 136). Taller → the skills block (K) scrolls; header, tabs, stats and actions stay | — |
- Disabled buttons (buy when gold < price, buy-merge likewise) use the one disabled look (S16). The buy label stays "ซื้อ n (มี g)" as built.
- Sell on a 2★ or 3★ unit = two taps (S17). The sheet stays open between them.
- Text sizes: 13 bu = 20.8 px at P, 15 bu = 24.0 px: above the AX-2 floor.

### 5.7 Information Hierarchy (squint test)
1 board and creatures · 2 Fight · 3 card pictures and prices · 4 gold · 5 reroll / lock · 6 tribes · 7 round box · 8 odds row and info plate.

---

## 6. States & Variants
| State | Trigger | What changes (only these) |
|---|---|---|
| S0 Loading | resume | Nothing is drawn until the state has loaded (A-17). |
| S1 Round 1 | new run | Gold 10. Lv.1 with odds 100/0/0/0/0. 5 sockets show "+". Tribes panel not drawn while it has no rows (A-8). Fight at 70 % until a unit is on the board. |
| S2 Late game | Lv.11+ | Up to 6 tribe rows (panel bottom 116 + 10 + 156 − 6 + 7 = 283 < 403). 5 non-zero odds. Legends (gold rarity frame, price 15). |
| S3 Bench full | 5 sockets filled | Buy (IP-03/05/19) → error toast, no charge. Buy+merge (IP-04/06) still allowed. Dragging onto the shop shows the refund (IP-08). **Dragging / selecting a shop card while the bench is full (owner, set 328, S6):** only cells that can take it light up — empty board tiles (green) and matching Lv1 units (gold + badge); the full bench gets no ring, so the player sees the problem before dropping. |
| S4 Cannot afford | price > gold | Red price + [coin_empty] (E4C). Card NOT faded (owner set 320 A1). Still tappable. Buying → error toast. |
| S5 Locked | IP-11/12 | [latch] on each locked card. Lock reads ปลดล็อก with the closed padlock when every card is locked. |
| S6 Bought slot | after a buy | E5 = socket art at card size, cut TL/BR, no text. |
| S7 Merge-ready (shop) | buying this card completes a star-up | gold "อัปดาว" tag (E6) |
| S8 Dragging | IP-17 | Ghost and faint source. Bench targets: **drop-ok = plain [ring], green** · **merge target = [ring], gold, + [badge_merge]** (I1). Board targets: **drop-ok = green rim tint** · **merge target = gold rim tint + [badge_merge] above the head (E15b)** (K1). Sell hint plate in the dock; the dock gets the [ring] in red (A-13). |
| S9 Selected (IP-19 first tap) | IP-19 | Source on the bench = [ring] in gold, no badge, 1.1 bu stroke. Source on the board = gold rim tint, no badge (K1). Destinations lit as in S8. |
| S10 Card sheet open | IP-01 | Sheet at E14 (§5.8): under the shop for a shop card, above an own unit. Toast hidden while it is open (IP-16). A shop card stays selected (IP-19) while the sheet is open; its destinations are lit as in S8. |
| S11 Message / error | any command | Toast on its dark plate, centred under the shop. Normal 2.6 s, error 3.5 s. |
| S12 Empty-board confirm | first tap of IP-15 | Fight label → confirm text. |
| S13 Boss round | round 5 / 10 / 15 | Round box shows "บอส". Fight shows "สู้บอส: name" (S-10). |
| S14 Run over | over | Reroll, Lock and Fight in the disabled look (S16); Fight glow off. |
| S16 Disabled (one look) | reroll with gold < cost and no free reroll · buy / buy-merge with gold < price · run over | The whole button (piece + text + icon) at **50 % opacity**; Fight's glow off. Still tappable: a tap shows the reason as an error toast (e.g. เงินไม่พอ). Not colour alone: the label stays and the toast says why (owner, set 328, S3). |
| S17 Sell confirm | sell (sheet button) on a 2★ or 3★ unit | First tap: the button reads "ยืนยันขาย n"; second tap sells. Tap elsewhere / 3 s → back to "ขาย n". Same two-step as IP-15 (no dialog). Drag-to-sell (IP-08) stays one step (owner, set 328, S6). |
| S15 Free rerolls | rune | Reroll shows the free count; coin hidden. |
| Light / dark | mode | One look in both; both shots are checked. |

## 7. Interaction Map
| Input | Target | Pattern |
|---|---|---|
| Tap | shop card | IP-01 sheet → IP-03/04/12. While the card is selected, tap a slot → IP-19 buy there. |
| Tap | own unit | IP-19 select. Tap the same unit again → IP-01 sheet (with IP-09 sell). |
| Tap (with a selection) | empty cell / other unit / same kind + level | IP-19 move / swap / merge |
| Tap | elsewhere | IP-02 cancel |
| Drag | shop card → empty slot / matching unit | IP-05 / IP-06 |
| Drag | own unit → cell / shop strip | IP-07 / IP-08 |
| Tap | Reroll · Lock · odds row · tribes panel · Fight · info cells | IP-10 · IP-11 · IP-13 · IP-14 · IP-15 · IP-18 |
| Hover (mouse) | painted buttons | brighten × 1.12, carries no information |

## 8. Data Requirements
Every value is owned by game logic. The UI only reads it.
| Element | Source (r38 build) | Owner | Update trigger | Empty / missing display |
|---|---|---|---|---|
| Gold (E3a) | `P()["gold"]` | app.gd run state (shop.gd rules) | round start, buy, sell, reroll | always a number; 0 shows "0" |
| Next income (E3a) | `SH.base_income_at(round + 1)` | shop.gd + game.json | round start | always a number |
| Reroll cost / free count (E3b) | `R.RULES()["shop"]["rerollCost"]`, `P()["rn"]["free"]` | rules.gd / runrunes.gd | reroll, rune change, round start | free = 0 → cost + coin; free > 0 → free count, coin hidden |
| Shop slots (E4/E5) | `P()["shop"][i]` {id, locked} | shop.gd | round start, reroll, buy, lock | id = null → E5 bought slot |
| Shop level + odds (E3d) | `SH.shop_lv_of(st)` + S-11 table (game.json) | shop.gd | round start | every rarity shown, 0 % included |
| Card data (E4) | `app.cm[id]` (price, tribe, stats) | characters (game.json) | shop change | unknown id → slot shown as E5 and logged (A-18) |
| Creature picture / mirror / scale | `shop_card.gd unit_pic / mirror_of` ← hub export `godot/data/unit_shadows.json` | asset hub (owner) | load | missing hub entry → no picture; the owner is told before a sample ships (hub rule) |
| Bench / board units | `P()["bench"]`, `unit_at(board)` | shop.gd | buy, sell, move, merge | empty → "+" socket / empty tile |
| Tribe counts + steps (E10) | `T.count_tribes(SH.team_entries(st), cm)`, `T.tribe_steps` | team.gd | any board change | no rows → panel not drawn (A-8) |
| Round, wins/10, hearts (E12) | `P()["round"]`, `["wins"]`, `S["winsToFinish"]`, `["hearts"]`, `["extra"]` | app.gd run state | round start | extra match → wins without "/10" |
| Boss (E12, E13) | `app.run_boss_at()` | app.gd / rules | round start | null → normal labels |
| Runes held / unworn (E9 book) | `P()["rn"]["bag"]`, `RR.rn_unworn(st)` | runrunes.gd | rune pick, wear | 0 → "0", no warning |
| Enemy strength (E9 skull) | `BT.foe_want_pct(extra)` / boss name | botteams.gd | round start | always a % (or the boss name) |
| Replays / log (E9 note, A-6) | `app.replays` | app.gd | after a fight | 0 → note still opens log/menu (A-6) |
| Merge targets (rings) | `merge_targets(u)`, `shop_merge_targets(id)` | prep.gd from shop.gd rules | drag start, selection | none → no rings |
| Messages (E8) | `show_msg(list, err)` | app.gd commands | any command | none → toast hidden |

## 9. Events Fired
| Player action | Event / command |
|---|---|
| Buy / buy+merge / sell | `do_buy` / `do_buy_merge` / `do_sell` |
| Move / swap / merge | `do_move` |
| Reroll · lock one · lock all | `do_reroll` · `do_lock(i)` · `_lock_all` → `do_lock` per slot |
| Fight | `fight` signal |
| Tribes · odds · runes · foe · legend · menu | `open_tribes` · `open_shop_pop` · `open_runes` · `open_diff` · `open_legend` · `menu_pick` |
| IP-19 select / cancel · sheet open / close · hover | no event (UI-only state) |

## 10. Transitions & Animations
- Prep ↔ fight: Z1 slides up, Z3 left, Z4 down (existing slide).
- Press answer < 100 ms. Panels 0.15–0.22 s ease-out.
- Only Fight may loop (when ready), at ≤ 3 visible changes per second (AX-7).
- **Shop motion, rough (owner, set 328, S4; values to tune at build, none > 0.22 s):**
  - Gold change: the number ticks to the new value over 0.15 s; a floating "−n" / "+n" rises 6 bu above the gold and fades in 0.15 s.
  - Reroll: each new card slides in from 6 bu above + fades in, 0.15 s, 0.04 s stagger left → right. Locked cards do not move.
  - Buy: the card fades into the E5 bought slot in 0.15 s (E5 never moves, AC-47); the creature fades in at its slot.
  - Sell: the unit fades out 0.12 s; gold ticks up with "+n".
  - Sheet: opens with fade + 4 bu slide toward its place, 0.15 s; closes 0.1 s.

## 11. Input Method Completeness
- [x] Touch: every action.
- [x] Mouse: every action, plus hover brighten.
- [x] Every drag has a tap path (IP-03/04/09/12/19).
- [ ] Keyboard navigation: **not required (touch + mouse)**. Enter/Space = tap is a bonus.
- [ ] Gamepad: not required.

## 12. Accessibility (Basic+)
### 12.1 Required now (A and P)
- **AX-1 tap targets:** E3b/E3c 35.2 px at P ✓ · E3d tap rect 30.4 ✓ · E9 cells 32 ✓ · cards, sockets and Fight ≥ 44 ✓ · E10 is one button ✓.
- **AX-2 text:** every style ≥ 14.4 px at P ✓.
- **AX-3 not colour alone:**
  - tribe = disc glyph · rarity = frame + price figure · owned = mark · locked = latch · cannot afford = empty coin: all ✓
  - merge target vs drop-ok = badge vs no badge ✓, on the bench (ring, I1) and on the board (rim tint + head badge, K1)
  - selected = gold ring with no badge, always on the source unit, and the sprite lifted 2 bu (owner, set 328, R-4), so selected vs drop-ok differ by colour **and** shape.
- **AX-5:** Lock width fixed to "ปลดล็อก". Thai labels that clip need a rect ≥ 1.3 × font size.
- **AX-6:** IP-19 covers every drag.
- **AX-7:** the Fight loop ≤ 3 changes per second.

### 12.2 Contrast (AX-10)
Targets: small text ≥ 4.5:1; large text (≥ 24 px regular at P) and non-text marks ≥ 3:1. Measured on light and dark shots at P (AC-38b).

| Pair | Size at P | Target | Note |
|---|---|---|---|
| Red price on the card name bar, over each tribe body: steel #6e7d8c · fire #d9542b · bolt #d6a11a · wind #2f9c7b · spirit #7d62c6 · fiend #a92f48 (light-mode values; dark-mode values in colours.json) | 14.4 px | **≥ 4.5:1 on all 6** | **LOCKED (owner, set 327): one lighter red in both modes** (the #ff8f86 class); #b3261e is retired on the shop. On the dark name bar (≈ #1b2633, A-14) #ff8f86 ≈ 6.9:1; #b3261e would be ≈ 2.3:1. Fire and fiend bodies are the risk if the bar lets the body show through — AC-38b measures it. |
| White card name on the name bar | 17.6 px | ≥ 4.5:1 | — |
| Stat pill numbers on pill colours | 16 px | ≥ 4.5:1 | — |
| Odds % in rarity colours on the plate | 14.4 px | ≥ 4.5:1 | common grey and rare blue are most at risk |
| Sell hint (red, Mitr 16) on its dark plate | 25.6 px (large) | ≥ 3:1, aim 4.5:1 | plate stated in E7 |
| Toast text (13) on its dark plate; the error toast too | 20.8 px | ≥ 4.5:1 | dark plate stated in E8 |
| Rings, latch, empty coin, badge vs what is under them | non-text | ≥ 3:1 | — |

### 12.3 DEFERRED — phone layout not decided (owner, OQ-1)
Text of 9–13 bu renders 6.2–10.6 px on B/C/D · E3b/E3c 15–18 px tall · E3d tap rect 13–15 px · E9 cells 14–16 px · owned mark ≈ 3 px · Fight 33–39 px (< 44 px aim) · tribe count 9.6 px at C.

## 13. Localization and text limits
- Thai UI, Latin creature names.
- Fixed-width slots: "Lv.88", "100%", "ปลดล็อก". Gold up to 3 digits (A-9), price up to 2 digits.
- Overflow rule: shrink down to the AX-2 floor at P (9 bu), then ellipsis. Never wrap a single-line label.
  - Card name: ≤ 48.7 bu (x 20…w−27.3): ≈ 8 Latin characters at 11 bu; "Bhameleon" fits only at the 9 bu floor.
  - Fight label (incl. "สู้บอส: name" and the confirm text): ≤ 110 bu at 18 bu.
  - Toast: ≤ 458 bu (≥ 9 to E9), about 55 characters.
- Thai line breaking needs the ICU data in the export (§10 T2).

---

## 14. ACCEPTANCE CHECKLIST (build must equal sample)

### 14.0 Method and tolerance (the only tolerance table; hud.md points here)
- **Shots:** sizes A and P. States S1, S2, S4, S5, S6, S8, S9. Light and dark mode.
- **Primary measurement:** pixel scan of the visible painted edges. A debug-only flat background (#ff00ff, never shipped, HARD RULE 9 ④) replaces the 3D scene. The edge = the first pixel whose RGB distance from that background is > 48 (§5.0). Compare with §5.3. Board items (E15) are measured on a normal shot.
- **Secondary measurement:** dump `frame_rect()` (nine_frame.gd) and Label font sizes. A disagreement with the scan means that texture's `grow` is wrong (A-2).
- **Who checks:** the next sample is rendered from the same §5 numbers, so the sample and the build go through the same check.

| What | Tolerance |
|---|---|
| Positions and sizes against §5.3 | ±1 bu (= ±2.2 px at A, ±1.6 px at P) |
| Equalities: same line (CL, BL, TL, EL, ER), same size, same gap | ±0.5 bu, never below ±2 px (two edges each round to a whole pixel; set 328 R1 gap 12.0 vs 13.3 px) |
| Text centred by ink | ±0.5 bu |
| Contrast | at or above the target (§12.2), no tolerance |

### Placement
- [ ] AC-01 E1 edges match §5.3 at A and P.
- [ ] AC-02 E1 and E11 are centred on CL. The bench has exactly 5 sockets.
- [ ] AC-03 E11, E12 and E13 all have their bottom edge on BL.
- [ ] AC-04 E1 top = TL. E12 left = EL. E13 right = ER. E10 left = EL.
- [ ] AC-05 The 5 E4 cards are identical in size, with 6 bu gaps. The shop plate pad is 5 bu on all 4 sides.
- [ ] AC-06 The 5 sockets are identical, with 6 bu gaps and the E11 pad at 5. The star-row centre is at y 455 in every socket.
- [ ] AC-07 E3b and E3c are the same size. The E3 rows sit at the §5.2 y values. The E3d tap rect spans y 85…104.
- [ ] AC-08 E9's right edge = E1's right edge. E8 and E9 tops = SB + 6. E8 is centred on CL, with width = text + 16 bu (max 458).
- [ ] AC-09 E10 top = 116, with a 5 bu pad and a 26 bu row pitch.
- [ ] AC-09b E15b: the merge badge is 12 × 12 bu, centred on the head point H in x, bottom edge 2 bu above H, top ≥ 116; it stays still while the unit idles.
- [ ] AC-10 No two HUD rects intersect. Nothing sits inside the board band y 116…391 except E8, E9, E10 and overlays.
- [ ] AC-11 Every nine_frame `grow` equals the §5.5 value on all 4 sides. No hand-tuned decimals remain in prep_layout.tscn.
- [ ] AC-12 One grid at every size: no per-size offsets in code.

### Size floors (PC)
- [ ] AC-20 Every tappable rect is ≥ 24 px at A and P. Fight, cards and sockets are ≥ 44 px.
- [ ] AC-21 Every text is ≥ 10 px at P (stars exempt).
- [ ] AC-22 Thai labels that clip have a rect ≥ 1.3 × font size. "ที่ น้ำ ปู่ ญี่ปุ่น" is unclipped.
- [ ] AC-23 Nothing is off-screen or scrolling at A and P.
- [ ] AC-24 Long texts follow the §13 overflow rule (test with the longest creature name, the longest boss name and a 60-character toast).

### Look (anti-"AI-made")
- [ ] AC-30 Only E13 Fight glows. The reroll icon is matte (today's cyan icon fails). The board tile-rim states are a tint with no emission, bloom or halo (K1).
- [ ] AC-31 No code-drawn lines anywhere. Not allowed: ColorRect lines (`Gut`, `OddsDiv`, `Div`), StyleBox borders (bought-slot Panel, slot_cell rings, dock outline). Every ring and divider is a §17 piece. The 3D tile rims are arena material and are outside this check (A-16).
- [ ] AC-32 Fonts: Mitr for titles, gold, HUD and Fight. IBM Plex Sans Thai SemiBold for names and numbers. Tabular figures for prices and gold.
- [ ] AC-33 Text is centred by visible ink, within ±0.5 bu.
- [ ] AC-34 Card body = tribe picture at 45 % colour, 62 % brightness. Name bar and stat tags are square.
- [ ] AC-35 Tribes: one panel, flat discs, active first, a thin painted rule, inactive dimmed. Trophy and heart one tone, no gloss.
- [ ] AC-36 Every creature uses ALL hub settings. Socket sprites fit 45 × 41 bu.
- [ ] AC-37 Light and dark shots both pass AC-30…AC-35.
- [ ] AC-38 In a greyscale shot, these are still tellable: locked (latch), cannot afford (empty coin), owned (mark), merge target (badge) vs drop-ok (no badge) — on the bench AND on the board.
- [ ] AC-38b Sampled contrast meets every §12.2 target on both the light and the dark shot.
- [ ] AC-39 E5 uses bench_socket.png as a 9-slice at exactly the E4 body rect. Latch, empty coin, rings, badge and dividers are §17 textures.
- [ ] AC-39b **AI-tell count:** walk the ui-patterns §4 table on the final light and dark shots. **Pass = ≤ 2 tells per shot.** Owner-picked items are excluded (Fight glow, any other LOCKED §16 item). List every tell found.

### Behaviour
- [ ] AC-40 Tapping a shop card never buys directly; it opens the sheet.
- [ ] AC-41 IP-03: the buy goes to the first free socket; bench full → toast, gold unchanged.
- [ ] AC-42 IP-19, own unit: tap the unit, then:
  - empty cell → move
  - other unit → swap
  - same kind + level → merge (a third copy is needed, otherwise a message)
  - the same unit again → sheet
  - elsewhere → cancel
- [ ] AC-42b IP-19, shop card: with a shop card selected, tap a slot → buy there; tap a matching Lv1 unit → buy + merge.
- [ ] AC-43 IP-05/06: dropping a shop card on an empty slot buys there; on a matching Lv1 unit with a third copy available, it buys + merges; on any other unit, it shows a toast and charges nothing.
- [ ] AC-44 IP-08/09: the sell hint and the sheet's sell button show the S-2 refund (merged unit: sum − one price, never below 0). Check that `paid` equals this.
- [ ] AC-45 IP-10/11: reroll changes only unlocked slots and is disabled when gold < cost and there is no free reroll. Lock-all toggles, and the label flips ล็อก / ปลดล็อก.
- [ ] AC-46 IP-15: an empty board needs a second tap, with the confirm label in between.
- [ ] AC-47 Targets do not move while the player aims: buying leaves E5 in place, and cards never shift.
- [ ] AC-48 Press feedback appears < 100 ms after the tap at P. The Fight loop is ≤ 3 changes per second.
- [ ] AC-49 Card sheet (§5.8): shop card → top at y 136, centred on the card, x inside EL…ER; own unit → above it with a 12 gap. Frame is the [plate] piece (no StyleBox). Height ≤ 261; taller content scrolls in the skills block only.
- [ ] AC-50 IP-19 with the sheet open: tap a lit slot → buy there; tap elsewhere → sheet closes, selection and lit slots stay; tap elsewhere again → cancel.
- [ ] AC-51 Disabled look (S16) = 50 % opacity on piece + text + icon, Fight glow off; a tap shows the reason toast and changes nothing.
- [ ] AC-52 Bench full: dragging or selecting a shop card lights only empty board tiles and matching Lv1 units; no bench ring. Sheet sell on 2★/3★ needs two taps (S17); drag-sell stays one step.

---

## 15. OPEN ITEMS
OQ-1…OQ-10, H1, I1, K1, L1 and M1 are answered (set 327) and moved to §16. R-5 (pads) = L1 and R-6 (bottom margin) = M1 are closed.

### 15.1 Questions for the owner — first sample round
- **R-2** IP-19 means info on your own units takes a second tap. Is that acceptable after a play-through?
- **R-8** (set 328 G6) bench_socket.png has a gold rim, but E11a says "recessed, no gold"; the gold selected / merge ring reads weakly against it. Repaint the socket without gold, or keep it and make the ring stronger?
- ~~R-7~~ answered: the odds popup counts (owner, set 328, S5) → §16.
- **R-9** Light mode: no light palette exists, but AC-37 / AC-38b ask for light + dark shots. Design a light palette, or one dark look in both modes? (parked by the owner: shop behaviour first, set 328)

### 15.2 Assumptions (tracked; each is a "decide and inform" item unless the owner objects)
- **A-1** Safe-area insets = 0 on the PC sizes.
- **A-2** Initial `grow` = 0 for plate, tray, reroll/lock and the toast chip. Confirm with one colour-distance scan per texture.
- **A-3** Latch size 9 × 10 bu, bottom-left of the card, inset 5 (owner R-1 V3, set 328).
- **A-4** The latch is a mark, not a tap target (locking goes through the sheet or the Lock button).
- ~~A-5 toast plate~~: decided (dark plate, E8).
- **A-6** Info "note" icon = log/menu.
- **A-7** Creature feet sit at socket bottom − 13 bu.
- **A-8** The tribes panel is not drawn while it has no rows (round 1).
- **A-9** Gold shows up to 3 digits.
- **A-10** Dividers are painted strips cut from plate.png's inner line (ASSET-7).
- **A-11** Bench rings sit 1 bu outside the target edge. The bench merge badge is centred on the ring's top edge.
- **A-12** One ring texture, tinted per state (gold / green / red).
- **A-13** The sell-over dock uses the ring in red; the sell-hint text is the non-colour signal.
- **A-14** The name bar colour for the contrast estimate is ≈ #1b2633 (measure it on R1).
- ~~A-15~~ replaced: sheet under the shop for a shop card, above an own unit (owner, set 328, S1; E14).
- **A-16** The 3D board tile rims are arena material, not 2D lines, so they are outside AC-31 (their tint rule is K1).
- **A-17** On resume, the screen appears only after the state has loaded.
- **A-18** An unknown shop id is shown as an empty slot and logged.
- **A-19** Board badge (E15b): 2 bu gap above the head point; head point from the ★ frame's opaque height × hub `scale3`; clamp top ≥ 116.
- **A-20** Edge threshold for the scan = RGB distance 48 from a #ff00ff debug background.

## 16. LOCKED decisions (never change without the owner)
**Set 327 answers**
- PC first: 1920×1061 + 1366×768 are required. Phone columns are kept but DEFERRED; phone failures are a DEFERRED list (owner, set 327, OQ-1).
- Inner pad = 5 bu, an exception to A2's 8, for **the shop plate E1, the tribes panel E10 and the bench tray E11**; the 4 bu gaps inside the shop's left column are allowed (owner, set 327, OQ-2 + L1).
- Bottom margin = 12 bu (26.5 px at 1920×1061); the bottom row moves 4.5 px down from R1 (owner, set 327, M1).
- One lighter red (#ff8f86 class) for price / sell hint / errors on the shop in both light and dark mode; #b3261e retired on the shop (owner, set 327).
- Board units show state by the existing 3D tile rim tinted per state (selected / drop-ok / merge-ready) — a tint, not a glow halo; merge-ready adds the painted star + up-arrow badge floating above the unit's head (E15b) (owner, set 327, K1).
- Locked card = small painted latch; no ring; not colour alone (owner, set 327, OQ-3).
- Info plate under the shop's right end: book = runes · skull % = enemy strength · note = log/menu (A-6) (owner, set 327, OQ-4).
- Tribes panel top = 12 bu under the shop = y 116 (owner, set 327, OQ-5).
- Bench = 5 sockets (owner, set 327, OQ-6).
- Cannot afford = red price + empty-coin mark; card not faded (owner, set 327, OQ-7).
- Bought slot = bench socket art as a 9-slice at card size; no new piece (owner, set 327, OQ-8).
- Toast centred under the shop, width = text (owner, set 327, OQ-9). On a dark plate (review fix).
- Tap-then-tap move / place / merge, IP-19 (owner, set 327, OQ-10).
- State rings (drop-ok, merge-ready, selected) are painted pieces made outside, not code-drawn (owner, set 327, H1).
- The merge-ready ring carries a small star + up-arrow badge on top. The drop-ok ring is plain (owner, set 327, I1).

**Set 328 answers (R1 sample)**
- Shop part, rough spec first; the rest of the screen is close to done (owner, set 328).
- S1 Card sheet: shop card → under the shop, centred on the card; own unit → above it; painted [plate] frame, content as built (§5.8).
- S2 Shop card selected + sheet open: a tap on a lit slot buys there; a tap anywhere else closes the sheet but KEEPS the selection; a second tap elsewhere cancels (IP-19).
- S3 Disabled = 50 % opacity, glow off, tap shows the reason (S16).
- S4 Shop motion written roughly now (§10).
- S5 R-7: the odds popup (IP-13: shop level, next round's level, odds table) counts as "the shop shows next round's level".
- S6 Bench-full drag/selection lights only usable cells (S3); selling a 2★/3★ from the sheet is two taps (S17).
- Latch = 9 × 10 bu at the card's bottom-left, inset 5, outside the picture box (owner, set 328, R-1 V3).
- The "?" legend lives in the ⋯ / note menu; the info plate keeps 3 cells (owner, set 328, R-3 V1).
- Selected unit (bench and board) is lifted 2 bu; its ring / rim tint stays in place (owner, set 328, R-4 V2).

**Earlier decisions**
- Shop as built (set 323, eq11): painted 9-slice pieces with corner scale (godot/data/ui_shop/, nine_frame.gd): main plate · Lv/odds tag · bench tray · sockets · card body (tribe colour) + rarity frame · 3-slice pills and Fight.
- Card: tribe coin left of the name; coin + price on the right (red when unaffordable); creature picture in the right 3/4 with feet on the body glow; stat pills in a left column (hp atk multi burn shock armor heal); owned = small gold mark; star-up = gold "อัปดาว" tag. The set 323 "locked = gold ring" is replaced by the latch (OQ-3).
- Fonts: Mitr + IBM Plex Sans Thai SemiBold (tabular price figures). Text centred by visible ink. One look in light and dark.
- Spacing A2: screen edge 12 · group gap 12 · same-type gap 6 · inner pad 8 (bu). Pad 5 for shop plate, tribes panel, bench tray (OQ-2 + L1).
- Set 325 step 8: bought slot = empty frame at card size, cut TL/BR, no "ขายแล้ว" text; Lv tag one width (Lv.88 + five 100%); the lock button reads ปลดล็อก when locked; no picked/lock ring on shop cards (D4).
- Set 326 R1 (palette C1, Fight B1):
  - Shop plate: 204 px tall at 1061; edges kept; Lv + odds row inside it.
  - Reroll and lock are matte.
  - Bought slots are recessed sockets.
  - Card body: tribe picture at 45 % colour and 62 % brightness; square name bar and stat tags.
  - Tribes panel: one panel, flat discs, active first, a thin rule, inactive dimmed.
  - Bottom row: one baseline, 12 bu margin (M1).
  - Bench: centred; recessed sockets, no gold; selected socket edge 2.5 px at 1920 = **1.1 bu** painted ring stroke.
  - Sprites fit 100 × 90 px at 1920 = 45 × 41 bu, with the hub mirror; stars in the same spot in every socket.
  - Trophy and heart one tone, no gloss.
  - Fight: thin edge, the only glowing thing.
- Owner standing rules: default box = cut TL + BR; no code-drawn lines; characters from the hub with every setting; Thai line height ≥ 1.3 where overflow is hidden; never copy another game.
- Basic+ (D1): tap ≥ 24 px (aim 44); text ≥ 10 px; colour never the only signal; nothing off-screen. Applied at PC sizes now (OQ-1). Keyboard navigation not required (touch + mouse).
- Game rules S-1…S-3, S-6, S-11 (untimed prep; merge 3 → next level, max Lv3; buy+merge on a matching Lv1; 6-slot board, rest on bench; bench full = sell first; lock across rounds; the sell button shows the refund; 5 rarities; odds by shop level; tap-select then tap-destination).

## 17. ASSET LIST (visual phase: owner's outside sample loop first, then godot/data/ui_shop/)
| ID | Piece | Source size / 9-slice | Size on screen (bu → px at A / P) | Notes |
|---|---|---|---|---|
| ASSET-1 | [latch]: locked-card mark | plain, 36 × 40 px source (A-3) | 9 × 10 → 20 × 22 / 14 × 16 | NEW. Same light direction and line weight as the card frame. Must pass the black-silhouette test and read in greyscale. |
| ASSET-2 | [coin_empty]: cannot-afford mark | plain, 44 × 44 px source | 11 × 11 → 24 × 24 / 18 × 18 | NEW. Same outline as coin.png, hollow centre. |
| ASSET-3 | Bought slot | REUSE bench_socket.png, 9-slice margin 34 px, corner_scale 0.24 (as built) | 96 × 82 card rect | No new art. Check that the cut matches the card's cut. |
| ASSET-4 | [ring]: state ring (selected / drop-ok / merge / sell-over) | 9-slice, **96 × 96 px source, margin 32 px, corner_scale 0.25** → corner 8 bu; stroke 4.4 px source → **1.1 bu**; outer cut TL/BR; light grey so it can be tinted (A-12) | socket 57 × 57 · card 98 × 84 · dock 506 × 84 (target + 1 bu each side); stroke 2.4 px at A / 1.8 px at P | NEW. One texture, tints: gold (selected, merge), green (drop-ok), red (sell-over, A-13). `grow` 0. |
| ASSET-5 | [badge_merge]: star + up arrow, sits on the merge ring | plain, 48 × 48 px source | 12 × 12 → 26.5 / 19.2 px | NEW. Bench: centred on the ring's top edge (A-11). Board: floating above the unit's head (E15b, K1). Passes the silhouette test. This shape is what tells merge from drop-ok (I1, K1). |
| ASSET-6 | Toast / sell-hint plate | REUSE plate.png, chip cut (half the main cut) | E8: (text + 16) × 20 · E7: (text + 16) × 24 | No new art. Dark tint as E1. |
| ASSET-7 | [divider]: painted strips for E3e, E10b and the E12 rule | 1 bu wide strip cut from plate.png's inner line (A-10) | 1 × 70 · 39 × 1 · 1 × 21 | Replaces the `Gut`, `OddsDiv` and `Div` ColorRects (AC-31). |
