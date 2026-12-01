# UX Spec: Prep / Shop screen (หน้าร้านค้า)

> **Status:** draft v2 — owner answered OQ-1…OQ-10 (set 327). CCGS /team-ui trial, 1 Dec 2026, ux-designer.
> **Scope (owner, set 327, OQ-1): PC first.** Required sizes now: 1920×1061 (reference) and 1366×768. Phone columns are kept for later but marked **DEFERRED — phone layout not decided (owner, OQ-1)**; phone Basic+ failures are a DEFERRED list (§12.2), not blockers.
> **Base (owner C1):** the newest shop on the r38 arena — set 325 step 8 build (`automon-scratch/r38port`) + set 326 R1 sample picks (`claude/preview-set326/R1-new.png`). NOT the old shop in this worktree's `godot/`.
> **Related:** design/ux/hud.md (units, lines, zones) · design/ux/interaction-patterns.md (IP-xx) · design/accessibility-requirements.md (AX-xx) · claude/shop-merge-rules.md S-1…S-3, S-6, S-7, S-11 · claude/ui-patterns.md §2–§4, §9–§11.
> **Marks:** (assumed) = not decided by the owner · (inferred) = read from behaviour, not stated in code/docs · (R1 ≈ n) = measured on the R1 sample at 1920×1061, ±2 px.

### Why this spec exists (owner pains → what attacks them)
| Pain | Answer in this spec |
|---|---|
| 1 Looks AI-made | §5 keeps the owner's painted pieces + LOCKED list §16; §14 AC-30…AC-38 check the tells (glow, code lines, fonts). |
| 2 Placement has no system | §5.2 every element = anchor + named line + size + gap, in base units; build values like `-360.22` / `grow 9.08` are replaced by table values. |
| 3 Too many fix rounds | Every open point was asked (§15, all answered set 327); the next sample is rendered FROM §5 numbers. |
| 4 Build ≠ sample | §14 acceptance checklist: the same numbers measured on the sample and on the build, with tolerances. |

---

## 1. Purpose & Player Need
Between fights the player turns gold into a stronger team: read the 5 offers, buy, sell, merge, place, then start the fight. One main action: **Fight**. The board stays visible during every action (ui-patterns §2 DO 1).

## 2. Player Context on Arrival
- Round 1: gold 10, shop Lv.1 (100 % common), empty bench and board, no tribes (design/player-journey.md Phase 1).
- Late game (Lv.11+): Lv2–3 units, legends possible, 4–6 tribes, full bench, 5 non-zero odds (stress case = `out/s326ui/1920x1061-prep-late.png`).
- Untimed (S-1).

## 3. Navigation Position
Run loop: … → result / rune offer → **prep** → fight → result → … Popups from prep: unit card sheet, tribes, odds, runes, legend, menu.

## 4. Entry & Exit Points
| | From / to | Trigger | Notes |
|---|---|---|---|
| Entry | result or rune offer | round start | income added, shop level set (S-11, "ร้านขึ้นเป็นระดับ n" toast), unlocked slots rerolled |
| Entry | resume | load save | same state as saved |
| Exit | fight | IP-15 | team locked; Z1/Z3/Z4 slide out (existing `slide(p)`) |
| Exit | run end / new run | menu ⋯ (two-step) | — |

---

## 5. Layout Specification

### 5.0 Units (from design/ux/hud.md §2)
`bu` = base unit of the 854×480 canvas. `s = min(W/854, H/480)`. Screen px = bu × s. `W_L = W/s`. Lines: **TL** y 12 · **BL** y 468 · **EL** x 12 · **ER** x W_L−12 · **CL** x W_L/2 · **SB** y 104 (shop bottom).
| Size | s | W_L | CL (bu) | Status |
|---|---|---|---|---|
| A 1920×1061 | 2.2104 | 868.6 | 434.3 | **required** |
| P 1366×768 | 1.5995 | 854.0 | 427.0 | **required** (positions = D × 2.048) |
| B 844×390 | 0.8125 | 1038.8 | 519.4 | DEFERRED — phone layout not decided (owner, OQ-1) |
| C 740×330 | 0.6875 | 1076.4 | 538.2 | DEFERRED — phone layout not decided (owner, OQ-1) |
| D 667×375 | 0.7810 | 854.0 | 427.0 | DEFERRED — phone layout not decided (owner, OQ-1) |

All positions are of the **visible painted edge** (what a screenshot shows), not the Control rect. nine_frame `grow_*` = one value per piece type (§5.5), never hand-nudged.

### 5.1 ASCII Wireframe (bu, size A)
```
y12  ┌────────────────────────── E1 SHOP PLATE 740×92 (centre on CL, pad 5) ──────────────────┐
     │E3a ◉31        รอบหน้า +25 ┆ ┌E4─┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐                               │
     │E3b [สุ่มใหม่ ◉1        ⟳ ] ┆ │96 │ │   │ │   │ │   │ │   │  5 cards 96×82, gap 6        │
     │E3c [ล็อก              🔒] ┆ │×82│ │   │ │   │ │   │ │   │                               │
     │E3d Lv.12 ◆10% ◆20% …      ┆ └───┘ └───┘ └───┘ └───┘ └───┘                               │
y104 └──────────────────────────────────────[E8 toast, centred, fit text]────┬─E9 info 111×20─┤
y116 ┌E10┐                                                                    └────────────────┘
     │◉ 2│ tribes
     │◉ 2│ 49 wide                 Z2  BOARD (3D) — no HUD inside y 116…391
     │───│
     │◎ 1│
     └───┘
y403                       ┌──── E11 BENCH TRAY 309×65 (5 sockets) on CL ┐
y420                       │ [55] [55] [55] [55] [55]   gap 6            │    ┌─E13 FIGHT 152×48─┐
y438 ┌E12 รอบ 12 │🏆7/10 ♥5┐│                                             │    │ ⚔  เริ่มสู้        │
y468 └──────── 189×30 ──────┘└─────────────────────────────────────────────┘    └──────────────────┘   ← BL
     EL 12                                    CL                                         ER
```

### 5.2 PLACEMENT GRID (numbered; every element)
Shop plate pad `P` = **5 bu** (LOCKED exception to A2 pad 8 — owner, set 327, OQ-2).

| # | Element (node in r38 build) | Anchor → line | Size (bu) | Position (bu) | Gap to neighbour |
|---|---|---|---|---|---|
| E1 | Shop plate (`Top/ShopPlate`, plate.png) | top-centre → TL, CL | 740 × 92 (R1 204 px) | x CL−370…CL+370, y 12…104 | TL edge 12 |
| E2 | Shop content box | inside E1 | 730 × 82 | inset 5 | pad 5 |
| E3 | Control column | left of E2 | 202 × 82 | x CL−365…CL−163 | gutter 24 to E4 |
| E3a | Gold row: coin + gold (ShopGold 15) left · "รอบหน้า +n" (ShopNext 12) right-aligned | top of E3 | 202 × 14 | y 17…31 | 4 to E3b |
| E3b | Reroll (`Top/Reroll`, btn_reroll.png, 3-slice): "สุ่มใหม่" + coin + cost left · reroll icon right (matte) | E3 | 202 × 22 | y 35…57 | 6 to E3c (same type) |
| E3c | Lock (`Top/Lock`): "ล็อก"/"ปลดล็อก" left · padlock right; width fits "ปลดล็อก" | E3 | 202 × 22 (= E3b) | y 63…85 | 4 to E3d |
| E3d | Lv + odds row (`Top/ShopOdds`, button): "Lv.n" + 5 × (gem + %), each % slot as wide as "100%", Lv slot as wide as "Lv.88" | E3 bottom | ≤ 202 × 10 visible; **tap rect y 85…104** (19 bu, reaches the plate edge) | y 89…99 | pad 5 to plate edge |
| E3e | Gutter divider (`Top/Gut`) — painted (AC-31) | centre of the 24 bu gutter | 1 × 70 | x CL−151, y 23…93 | 12 each side |
| E4 | Shop card k = 0…4 (`Top/Dock/Shop`, shop_card.tscn) | E2 right | 96 × 82 | x CL−139+102·k, y 17…99 | 6 between cards |
| E4L | Locked latch (new painted piece, ASSET-1) | card top-right corner, under the price row (assumed) | 9 × 10 (assumed) | x card right − 5 − 9, y card top + 18 (assumed — first sample decides) | 5 inset |
| E4C | Cannot-afford mark: empty-coin piece replaces the price coin (ASSET-2) | = price coin slot | 11 × 11 | = coin (§5.6) | — |
| E5 | Bought slot (replaces E4 when sold): bench_socket.png as 9-slice at card size (ASSET-3) | same rect as E4's painted body | 96 × 82 | = E4 | = E4 |
| E6 | "อัปดาว" tag on E4 | centred on E4 top edge | 48 × 16 | centre x = card centre, centre y = card top | — |
| E7 | Sell hint (in dock while dragging an owned unit) | centred in the 5-card area | fit text, Mitr 16 | centre x CL+114, centre y 58 | — |
| E8 | Toast / message bar (`Top/MsgBar`) | top-centre → CL, under SB | width = text + 2×8 pad, max 500; height 20 | centre x CL, y 110…130 | 6 under SB · ≥ 9 to E9 |
| E9 | Info plate: book = runes held · skull % = enemy strength · note = log/menu (assumed) | right-aligned to E1 right edge, under SB | 111 × 20 (R1 246 × 43 px); 3 equal tap cells 37 × 20 | x CL+259…CL+370, y 110…130 | 6 under SB |
| E10 | Tribes panel (`Field/TribeRow`): active rows first, rule, inactive dimmed | left → EL | 49 × (10 + rows·26 − 6 + 7 if rule) | x 12…61, top y 116 | 12 under SB |
| E10a | Tribe row: flat disc 18 + count (TribeCount 14) | inside E10 | 39 × 20 | row k top = 121 + 26·k (+7 after the rule) | 6 between rows |
| E10b | Active / inactive rule (painted) | between groups | 39 × 1 | 3 below last active row | 3 + 3 |
| E11 | Bench tray (`Tray/BenchTray`, bench_tray.png) — 5 sockets | bottom-centre → BL, CL | 309 × 65 | x CL−154.5…CL+154.5, y 403…468 | BL edge 12 |
| E11a | Bench socket k = 0…4 (`bench_socket.tscn`): recessed, no gold | inside E11 | 55 × 55 | x CL−149.5+61·k, y 408…463 | 6 between sockets |
| E11b | Creature in socket | socket centre | fits 45 × 41 (R1 100 × 90 px), hub scale + mirror | centred x; feet at socket bottom − 13 (assumed) | — |
| E11c | Star row in socket | socket bottom | 9 bu stars | centre y = socket bottom − 8 in every socket | — |
| E12 | Round box (`Tray/Info`): "รอบ n" (HudBig 18) · rule · trophy w/10 · heart h | bottom-left → EL, BL | 189 × 30 | x 12…201, y 438…468 | BL edge 12 |
| E13 | Fight (`Tray/Fight`, fight_btn.png): swords left, "เริ่มสู้" (FightTitle 18) | bottom-right → ER, BL | 152 × 48 | x W_L−164…W_L−12, y 420…468 | BL edge 12 |
| E14 | Card sheet (`unit_card.gd`) | beside the tapped item | w = min(330, W_L − 24) | side of item, centre y = item centre, clamped 12 from edges (build 8/10 → A2 12/12) | 12 to item |

**Free space check (bu, W_L 854 = 1366×768):** E12 right 201 → E11 left 272.5 = 71.5 · E11 right 581.5 → E13 left 690 = 108.5 · E10 starts below SB (E1 left 57). (If bench ever becomes 6 sockets via balance-import, the tray is 370 wide and still fits: gaps 41 / 78.)

### 5.3 Screen-px table (visible edges, x-left…x-right / y-top…y-bottom)
Required: A and P. Columns B/C/D: **DEFERRED — phone layout not decided (owner, OQ-1)**; kept for reference only.
| # | A 1920×1061 | P 1366×768 | B 844×390 (DEFERRED) | C 740×330 (DEFERRED) | D 667×375 (DEFERRED) |
|---|---|---|---|---|---|
| E1 | 142.1…1777.8 / 26.5…229.9 (1635.7 × 203.4) | 91.2…1274.9 / 19.2…166.3 (1183.6 × 147.2) | 121.4…722.6 / 9.8…84.5 | 115.6…624.4 / 8.3…71.5 | 44.5…622.5 / 9.4…81.2 |
| E3 left / width | 153.2 / 446.5 | 99.1 / 323.1 | 125.5 / 164.1 | 119.1 / 138.9 | 48.4 / 157.8 |
| E3b reroll y (h) | 77.4…126.0 (48.6) | 56.0…91.2 (35.2) | 28.4…46.3 (17.9) | 24.1…39.2 (15.1) | 27.3…44.5 (17.2) |
| E3c lock y (h) | 139.3…187.9 (48.6) | 100.8…136.0 (35.2) | 51.2…69.1 | 43.3…58.4 | 49.2…66.4 |
| E3d tap rect h | 42.0 | 30.4 | 15.4 | 13.1 | 14.8 |
| E4 card 0 left · w × h · pitch | 652.7 · 212.2 × 181.3 · 225.5 | 460.7 · 153.6 × 131.2 · 163.1 | 309.1 · 78.0 × 66.6 | 274.5 · 66.0 × 56.4 | 224.9 · 75.0 × 64.0 |
| E4 y | 37.6…218.8 | 27.2…158.4 | 13.8…80.4 | 11.7…68.1 | 13.3…77.3 |
| E8 y | 243.1…287.3 | 176.0…207.9 | — | — | — |
| E9 | 1532.5…1777.8 / 243.1…287.3 | 1097.4…1274.9 / 176.0…207.9 | 632.4…722.6 / 89.4…105.6 | 548.1…624.4 / 75.6…89.4 | 535.8…622.5 / 85.9…101.5 |
| E10 x / top / disc | 26.5…134.8 / 256.4 / 39.8 | 19.2…97.6 / 185.5 / 28.8 | 9.8…49.6 / 94.3 / 14.6 | 8.3…41.9 / 79.8 / 12.4 | 9.4…47.6 / 90.6 / 14.1 |
| E11 | 618.5…1301.5 / 890.8…1034.5 | 435.9…930.1 / 644.6…748.6 | 296.5…547.5 / 327.4…380.3 | 263.8…476.2 / 277.1…321.8 | 212.8…454.2 / 314.7…365.5 |
| E11a socket | 121.6 | 88.0 | 44.7 | 37.8 | 43.0 |
| E12 | 26.5…444.3 / 968.2…1034.5 | 19.2…321.5 / 700.6…748.6 | 9.8…163.3 / 355.9…380.3 | 8.3…138.2 / 301.1…321.8 | 9.4…157.0 / 342.1…365.5 |
| E13 | 1557.4…1893.4 / 928.4…1034.5 | 1103.7…1346.8 / 671.8…748.6 | 710.8…834.3 / 341.3…380.3 | 627.3…731.8 / 288.8…321.8 | 538.9…657.6 / 328.0…365.5 |

R1 cross-check (A): E1 R1 143…1778 / 30…232 ✓ · E4 R1 213 × 180 ✓ · E11 R1 613…1307 / 883…1030 (Δ ≤ 6 px from socket gap 6) · E12 R1 30…447 / 963…1030 ✓ · E13 R1 1555…1890 / 925…1030 ✓ · E10 top moves from R1 302 to 256 (owner, OQ-5).

### 5.4 Text sizes (bu → screen px), AX-2 floor (10 px) — PC required, phones DEFERRED
| Style (shop_theme.tres) | bu | A | P 1366 | AX-2 on PC | B / C / D (DEFERRED) |
|---|---|---|---|---|---|
| OddsLv, OddsPct, CardPrice | 9 | 19.9 | 14.4 | pass | 7.3 / 6.2 / 7.0 |
| PillNum | 10 | 22.1 | 16.0 | pass | 8.1 / 6.9 / 7.8 |
| CardName, อัปดาว | 11 | 24.3 | 17.6 | pass | 8.9 / 7.6 / 8.6 |
| ShopNext | 12 | 26.5 | 19.2 | pass | 9.8 / 8.3 / 9.4 |
| RerollCost, TribeCount | 14 | 30.9 | 22.4 | pass | 11.4 / 9.6 / 10.9 |
| ShopTitle, ShopGold | 15 | 33.2 | 24.0 | pass | 12.2 / 10.3 / 11.7 |
| HudBig/Wins/Hearts, FightTitle | 18 | 39.8 | 28.8 | pass | 14.6 / 12.4 / 14.1 |

### 5.5 Painted pieces (LOCKED look; numbers fixed once)
| Piece | Texture | Mode | `grow` |
|---|---|---|---|
| Main plate (E1, E9, E10, E12) | plate.png | 9-slice, corner scale by role (panels = main cut, chips = half) | one value, measured once from the texture's soft edge (assumed equal on 4 sides) |
| Bench tray (E11) | bench_tray.png | 9-slice | same rule |
| Socket (E11a) **and bought slot (E5)** | bench_socket.png | 9-slice; E5 = same texture at card size (owner, OQ-8) | same rule |
| Reroll / Lock (E3b/c) | btn_reroll.png / btn_lock.png | 3-slice | same rule |
| Fight (E13) | fight_btn.png | 3-slice, thin glow edge (B1) | 2 (as built) |
| Card body + rarity frame (E4) | ui_shop card pieces | 9-slice | as built (card inset 3 / 2) |
| Latch (E4L), empty coin (E4C), dividers (E3e, E10b, E12 rule) | new / painted (§17 ASSET LIST) | plain texture | 0 |
Default corner = cut top-left + bottom-right; square only where the owner picks it.

### 5.6 Card sub-grid (E4, relative to the 96 × 82 card; as built in shop_card.tscn, R1 restyle noted)
| Part | Position / size (bu) | R1 / set 327 change |
|---|---|---|
| Name bar | y 0…16.6; tribe coin 11.7 at x 5, y 4; name x 20…w−21.5 (CardName 11, IBM Plex Sans Thai SemiBold) | square bar |
| Price | coin 11 at right −17.5…−6.5; price right −22.5…−2.5 (CardPrice 9, tabular) | cannot afford: price red **+ coin → empty-coin mark** (OQ-7) |
| Picture | x 24 %…w−5, y 20…h−14.7; feet on body glow; hub scale + mirror | body = tribe picture 45 % colour, 62 % brightness |
| Stat pills | column x 8.5…34.5, from y 24.5; order hp · atk · multi · burn · shock · armor · heal; zeros hidden | square tags |
| Owned mark | 4 × 4, bottom-right inset 5, gold | — |
| Latch | E4L (locked only) | new (OQ-3) |
| อัปดาว | E6 | — |

### 5.7 Information Hierarchy (squint test)
1 board/creatures · 2 Fight · 3 card pictures + prices · 4 gold · 5 reroll/lock · 6 tribes · 7 round box · 8 odds row / info plate.

---

## 6. States & Variants
| State | Trigger | What changes (only these) |
|---|---|---|
| S1 Round 1 | new run | gold 10 · Lv.1 + odds 100/0/0/0/0 · 5 sockets show "+" · tribes panel not drawn while no rows (assumed) · Fight at 70 % until a unit is on the board |
| S2 Late game | Lv.11+ | up to 8 tribe rows (116 + 10 + 8·26 − 6 + 7 = 335 < 403) · odds 5 non-zero · legends (gold rarity frame, price 15) · board units 2★/3★ |
| S3 Bench full | 5 sockets filled | buy (IP-03/05/19) → error toast, no charge; buy+merge (IP-04/06) still allowed; drag onto shop shows refund (IP-08) |
| S4 Cannot afford | price > gold | price red + empty-coin mark (E4C); card NOT faded (owner set 320 A1); still tappable; buy → error toast |
| S5 Locked | IP-11/12 | latch piece on each locked card (E4L); Lock reads ปลดล็อก + closed padlock when all are locked |
| S6 Bought slot | after a buy | E5 = bench socket art at card size, cut TL/BR, no text |
| S7 Merge-ready | buying this card completes a star-up | gold "อัปดาว" tag (E6); during drag / selection, merge targets get the gold ring |
| S8 Dragging | IP-17 | ghost, faint source, target rings, tile rims, sell hint in the dock |
| S9 Selected (tap 1) | IP-19 | picked ring on the unit; valid destinations lit (empty = drop ring, merge = gold ring) |
| S10 Card sheet open | IP-01 | sheet beside item |
| S11 Error message | failed command | toast, error style 3.5 s, centred under the shop (E8) |
| S12 Empty-board confirm | IP-15 first tap | Fight label → confirm text |
| S13 Boss round | round 5/10/15 | round box "บอส", Fight "สู้บอส: name" (S-10) |
| S14 Run over | over | Reroll, Lock, Fight disabled |
| S15 Free rerolls | rune | reroll shows free count, coin hidden |
| Light / dark | mode | one look in both; both shots checked |

## 7. Interaction Map
| Input | Target | Pattern |
|---|---|---|
| Tap | shop card | IP-01 sheet → IP-03/04/12; with the card selected, tap a slot → IP-19 buy there |
| Tap | own unit (bench/board) | IP-19 select; tap the same unit again → IP-01 sheet (IP-09 sell) |
| Tap (with selection) | empty cell / other unit / same-kind unit | IP-19 move / swap / merge |
| Tap | elsewhere | IP-02 cancel |
| Drag | shop card → empty slot / matching unit | IP-05 / IP-06 |
| Drag | own unit → cell / shop strip | IP-07 / IP-08 |
| Tap | Reroll · Lock · odds row · tribes panel · Fight · info plate cells | IP-10 · IP-11 · IP-13 · IP-14 · IP-15 · IP-18 |
| Hover (mouse) | painted buttons | brighten ×1.12, no information |

## 8. Data Requirements
gold · next income · reroll cost / free count · shop slots (id, locked) · shop level + odds · bench (5) · board 6 · tribe counts + steps · round, wins/10, hearts · runes held/unworn · foe % or boss · hub data per creature (picture, mirror, scale, feet, icon, frames).

## 9. Events Fired
buy · buy_merge · sell · move/swap/merge · reroll · lock(i) · lock_all · fight · open_tribes · open_shop_pop · open_runes · open_diff · open_legend · menu_pick.

## 10. Transitions & Animations
Prep ↔ fight: Z1 up, Z3 left, Z4 down (existing slide). Press answer < 100 ms; panels 0.15–0.22 s ease-out; only Fight may loop (when ready). Gold tick + floating "−n" (ui-patterns §10 M4) — not built (inferred).

## 11. Input Method Completeness
Touch ✓ · mouse ✓ · keyboard optional (Enter/Space = tap) · gamepad not required. Every drag has a tap path: buy ✓ (sheet or IP-19), buy+merge ✓, sell ✓, lock ✓, move/place/merge owned units ✓ (IP-19, owner OQ-10).

## 12. Accessibility (Basic+, design/accessibility-requirements.md)
### 12.1 Required now (PC: 1920×1061, 1366×768)
- AX-1 tap ≥ 24 px: E3b/E3c 35.2 px at P ✓ · E3d tap rect 30.4 px ✓ · E9 cells 32 px tall ✓ · cards, sockets, Fight ≥ 44 px ✓ · E10 panel ✓.
- AX-2 text ≥ 10 px: all styles ≥ 14.4 px at P ✓.
- AX-3 colour: tribe = disc glyph ✓ · rarity = frame + price figure ✓ · owned = gold mark (6.4 px at P) ✓ · locked = latch ✓ · cannot afford = red + empty coin ✓ · selected socket = 2.5 px gold edge (shape + colour; see §15 remaining).
- AX-5: Lock label width fixed to "ปลดล็อก"; Thai labels with clip need rect ≥ 1.3 × font.
- AX-6: IP-19 covers every drag.
### 12.2 DEFERRED — phone layout not decided (owner, OQ-1)
Not blockers now; revisit with the phone layout: text 9–12 bu renders 6.2–9.8 px on B/C/D · E3b/E3c 15–18 px tall · E3d tap rect 13–15 px · E9 cells 14–16 px · owned mark 3 px · Fight 33–39 px (< 44 aim) · tribe count 9.6 px at C.

## 13. Localization
Thai UI, Latin creature names. Fixed-width slots: Lv "Lv.88", odds "100%", lock "ปลดล็อก", gold up to 3 digits (assumed), price up to 2 digits. Thai line breaking needs ICU data in the export (§10 T2).

---

## 14. ACCEPTANCE CHECKLIST (build must equal sample)
**Method (proposed):** for sizes A and P and each state shot (S1 round 1, S2 late, S4 cannot afford, S5 locked, S6 bought, S8 dragging, S9 selected; light + dark): (1) a debug-only layout dump (node path → visible rect, font size, text; never shipped, HARD RULE 9 ④) compared with §5.2/§5.3; (2) a screenshot with the named lines drawn on it for the owner. The next sample is rendered from the same §5 numbers. Tolerance ±2 px at A, ±1.5 px at P. Phone sizes: DEFERRED (OQ-1).

Placement
- [ ] AC-01 E1 visible edges match §5.3 at A and P.
- [ ] AC-02 E1 centre x = CL and E11 centre x = CL (±1 px); bench has exactly 5 sockets.
- [ ] AC-03 Bottoms of E11, E12, E13 equal BL (±1 px).
- [ ] AC-04 E1 top = TL; E12 left = EL; E13 right = ER; E10 left = EL.
- [ ] AC-05 All 5 E4 cards identical w × h (±1 px), card gap 6 bu; shop plate pad 5 bu on all four sides.
- [ ] AC-06 All 5 sockets identical, gap 6 bu, star-row centre at socket bottom − 8 bu in every socket.
- [ ] AC-07 E3b and E3c same size; E3 rows at the §5.2 y values; E3d tap rect y 85…104.
- [ ] AC-08 E9 right edge = E1 right edge; E8 and E9 top = SB + 6; E8 centre x = CL, width = text + 16 bu (max 500).
- [ ] AC-09 E10 top = SB + 12 = 116 bu; row pitch 26 bu.
- [ ] AC-10 No two HUD rects intersect; nothing inside the board band y 116…391 except E10 / E9 / E8 / overlays.
- [ ] AC-11 nine_frame `grow_*` = one value per piece type (§5.5); no hand-tuned decimals (e.g. `-360.22`, `9.08`) remain in prep_layout.tscn.
- [ ] AC-12 Same grid at every size: no per-size offsets in code.

Size floors (PC)
- [ ] AC-20 Every tappable rect ≥ 24 px at A and P (AX-1); Fight, cards, sockets ≥ 44 px.
- [ ] AC-21 Every text ≥ 10 px at P (AX-2), star badges exempt.
- [ ] AC-22 Thai labels with clipping: rect height ≥ 1.3 × font size; "ที่ น้ำ ปู่ ญี่ปุ่น" unclipped.
- [ ] AC-23 Nothing off-screen or scrolling at 1920×1061 and 1366×768.

Look (anti-"AI-made")
- [ ] AC-30 Only E13 Fight has a glow; reroll icon and everything else matte (today's cyan reroll icon fails).
- [ ] AC-31 No code-drawn lines: no ColorRect used as a line (`Gut`, `OddsDiv`, `Div` today), no StyleBox border frames (bought-slot Panel, state rings today) — painted pieces only, or an owner exception.
- [ ] AC-32 Fonts: Mitr for titles/gold/HUD/Fight; IBM Plex Sans Thai SemiBold for names and numbers; prices/gold tabular.
- [ ] AC-33 Text centred by visible ink ±0.5 bu (flat black shot).
- [ ] AC-34 Card body = tribe picture 45 % colour, 62 % brightness; name bar and stat tags square.
- [ ] AC-35 Tribes: one panel, flat discs, active first, thin rule, inactive dimmed; trophy + heart one tone, no gloss.
- [ ] AC-36 Every creature (cards, sockets, ghost) uses ALL hub settings; socket sprite fits 45 × 41 bu.
- [ ] AC-37 Light and dark shots both pass AC-30…AC-35.
- [ ] AC-38 Greyscale shot: locked (latch), cannot afford (empty coin), owned (mark), merge target, selected all still tellable.
- [ ] AC-39 E5 bought slot uses bench_socket.png as 9-slice at exactly the E4 body rect; E4L latch and E4C empty coin are texture pieces (ASSET-1/2), not code-drawn.

Behaviour
- [ ] AC-40 Tap on a shop card never buys directly (opens the sheet).
- [ ] AC-41 IP-01…IP-19 behave as written in interaction-patterns.md.
- [ ] AC-42 IP-19: tap unit → tap empty cell moves; → other unit swaps; → same kind + level merges (third copy needed, else message); tap same unit again opens the sheet; tap elsewhere cancels. A selected shop card + tap on a slot buys there.
- [ ] AC-43 Sell hint and sheet sell button show the S-2 refund (merged unit: sum − one price, ≥ 0) — verify `paid` equals it.
- [ ] AC-44 Targets do not move while aimed at: buying leaves E5 in place, cards never shift.

---

## 15. OPEN QUESTIONS
All ten answered by the owner in set 327 → moved to §16 LOCKED. Remaining (new, small):
- R-1 Latch place and size on the card (E4L 9 × 10 bu, top-right under the price — assumed): settle in the first sample round.
- R-2 IP-19 changes IP-01 for own units: info now takes a second tap (tap = select first). Confirm in the sample play-through that this is acceptable.
- R-3 Note icon on E9 = log/menu is assumed; "?" legend has no place in R1 — confirm whether it lives in the ⋯ menu.
- R-4 Selected socket = 2.5 px gold edge only; is that enough as a non-colour signal, or add a 2 bu lift?

## 16. LOCKED decisions (never change without the owner)
**Set 327 answers**
- Scope = PC first: 1920×1061 + 1366×768 required; phone columns kept but DEFERRED, phone Basic+ failures = DEFERRED list (owner, set 327, OQ-1).
- Shop plate inner pad = 5 bu — written exception to the A2 pad 8 (owner, set 327, OQ-2).
- Locked card = small painted latch piece on the card; no ring; not colour alone (owner, set 327, OQ-3).
- Info plate under the shop's right end (R1): book = runes held · skull % = enemy strength · note = log/menu (assumed) (owner, set 327, OQ-4).
- Tribes panel top = 12 bu under the shop = y 116 (owner, set 327, OQ-5).
- Bench = 5 sockets (owner, set 327, OQ-6).
- Cannot afford = red price + empty-coin mark; card not faded (owner, set 327, OQ-7).
- Bought slot = bench socket art stretched to card size (9-slice); no new piece (owner, set 327, OQ-8).
- Message bar centred under the shop, width = text (owner, set 327, OQ-9).
- Tap-then-tap move / place / merge (S-6) is part of the port — IP-19 (owner, set 327, OQ-10).

**Earlier decisions**
- Shop as built (set 323, eq11): painted 9-slice pieces with corner scale (godot/data/ui_shop/, nine_frame.gd), not flat boxes: main plate · Lv/odds tag · bench tray · sockets · card body (tribe colour) + rarity frame · 3-slice pills and Fight.
- Card: tribe coin left of the name; coin + price right (red when unaffordable); creature picture right 3/4 with feet on the body glow; stat pills left column (hp atk multi burn shock armor heal). Owned = small gold mark; star-up = gold "อัปดาว" tag. (Set 323 "locked = gold ring" is replaced by the latch, OQ-3.)
- Fonts Mitr (titles, gold, HUD) + IBM Plex Sans Thai SemiBold (names, numbers, tabular price figures). Text centred by visible ink. One look in light and dark.
- Spacing A2: screen edge 12 · group gap 12 · same-type gap 6 · inner pad 8 (bu); shop plate pad 5 (OQ-2).
- Set 325 step 8 R1: bought slot = empty frame sized to the card, cut TL/BR, no "ขายแล้ว" text; Lv tag one width (Lv.88 + five 100%); lock button reads ปลดล็อก when locked; no picked/lock ring on shop cards (D4).
- Set 326 R1 (palette C1, Fight B1): shop height 204 px at 1061 (was 225), edges kept; Lv + odds row inside the shop; reroll + lock matte, no neon/sheen; bought slots = recessed sockets same size/cut as a card; card body tribe picture 45 % colour 62 % brightness; name bar + stat tags square; tribes in one panel, flat discs, active first, thin rule, inactive dimmed; bottom row shares one baseline (28 px at 1061 h — spec 12 bu = 26.5 px, within tolerance); bench centred, recessed sockets no gold, selected socket 2.5 px gold edge; sprites fit 100 × 90 box with hub mirror, star in the same spot every socket; trophy + heart one tone, no gloss; Fight = thin edge, the only glowing thing.
- Owner standing rules: default box = cut TL + BR (square per spot by owner pick); no code-drawn lines in the final look; characters from the asset hub with every hub setting; Thai line height ≥ 1.3 where overflow is hidden; never copy another game's names/art/frames/exact screen.
- Basic+ accessibility (D1): tap ≥ 24 px (aim 44); text ≥ 10 px on the smallest required size (stars exempt); colour never the only signal; nothing off-screen/scrolling — applied to PC sizes now (OQ-1).
- Game rules S-1…S-3, S-6, S-11: untimed prep; income → level by round + reroll → buy/sell/reroll → merge (3 → next, max Lv3; shop card dropped on a matching Lv1 merges at once if a third Lv1 exists) → 6-slot board, rest on bench → Fight locks the team. Bench full = sell before buying. Lock keeps the shop across rounds. Sell button shows the refund. 5 rarities; odds by shop level. Tap-select then tap-destination works like drag (S-6).

## 17. ASSET LIST (visual phase — owner's outside sample loop first, then godot/data/ui_shop/)
| ID | Piece | Size (bu → px at A / P) | Notes |
|---|---|---|---|
| ASSET-1 | Latch (locked card mark) | 9 × 10 → 20 × 22 / 14 × 16 (assumed) | painted, same light direction and line weight as the card frame; must pass the black-silhouette test; reads in greyscale; NEW |
| ASSET-2 | Empty-coin mark (cannot afford) | 11 × 11 → 24 × 24 / 18 × 18 | same outline as coin.png, empty/hollow centre; sits in the price-coin slot; NEW |
| ASSET-3 | Bought slot | 96 × 82 card rect | REUSE bench_socket.png as 9-slice (margins from the texture's cut + edge); no new art; check the cut-corner size matches the card's cut |
| (check) | Painted dividers for E3e, E10b, E12 rule | 1 × n | replace today's ColorRects (AC-31) — reuse a slice of plate.png's inner line if possible (assumed) |
