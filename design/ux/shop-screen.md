# UX Spec: Prep / Shop screen (หน้าร้านค้า)

> **Status:** draft for owner review (CCGS /team-ui trial, 1 Dec 2026, ux-designer)
> **Base (owner C1):** the newest shop on the r38 arena — set 325 step 8 build (`automon-scratch/r38port`) + set 326 R1 sample picks (`claude/preview-set326/R1-new.png`). NOT the old shop in this worktree's `godot/`.
> **Related:** design/ux/hud.md (units, lines, zones) · design/ux/interaction-patterns.md (IP-xx) · design/accessibility-requirements.md (AX-xx) · claude/shop-merge-rules.md S-1…S-3, S-6, S-7, S-11 · claude/ui-patterns.md §2–§4, §9–§11.
> **Marks:** (assumed) = not decided by the owner, chosen to make the grid complete · (inferred) = read from behaviour, not stated in code/docs · (R1 ≈ n) = measured on the R1 sample at 1920×1061, ±2 px.

### Why this spec exists (owner pains → what attacks them)
| Pain | Answer in this spec |
|---|---|
| 1 Looks AI-made | §5 keeps the owner's painted pieces + LOCKED list §16; §14 AC-30…AC-36 check the tells (glow, code lines, fonts). |
| 2 Placement has no system | §5.2 every element = anchor + named line + size + gap, in base units; build values like `-360.22` / `grow 9.08` are replaced by table values. |
| 3 Too many fix rounds | Open points are questions (§15) instead of guesses; the next sample is rendered FROM §5 numbers. |
| 4 Build ≠ sample | §14 acceptance checklist: the same numbers measured on the sample and on the build, with tolerances. |

---

## 1. Purpose & Player Need
Between fights the player turns gold into a stronger team: read the 5 offers, buy, sell, merge, place, then start the fight. One main action: **Fight**. The board stays visible during every action (ui-patterns §2 DO 1).

## 2. Player Context on Arrival
- Round 1: gold 10, shop Lv.1 (100 % common), empty bench and board, no tribes (design/player-journey.md Phase 1).
- Late game (Lv.11+): Lv2–3 units, legends possible, 4–6 tribes, full bench, 5 non-zero odds (stress case = `out/s326ui/1920x1061-prep-late.png`).
- Untimed (S-1). The player may stay as long as they want.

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

### 5.0 Units (from design/ux/hud.md §2 — repeated because the checklist depends on it)
`bu` = base unit of the 854×480 canvas. `s = min(W/854, H/480)`. Screen px = bu × s. `W_L = W/s`. Lines: **TL** y 12 · **BL** y 468 · **EL** x 12 · **ER** x W_L−12 · **CL** x W_L/2 · **SB** y 104 (shop bottom).
| Size | s | W_L | CL (bu) |
|---|---|---|---|
| A 1920×1061 | 2.2104 | 868.6 | 434.3 |
| B 844×390 | 0.8125 | 1038.8 | 519.4 |
| C 740×330 | 0.6875 | 1076.4 | 538.2 |
| D 667×375 | 0.7810 | 854.0 | 427.0 |
| (1366×768) | 1.5995 | 854.0 | 427.0 — positions = D × 2.048 |

All positions below are of the **visible painted edge** (what a screenshot shows), not the Control rect. nine_frame `grow_*` must therefore be one value per piece type taken from §5.5, not hand-nudged.

### 5.1 ASCII Wireframe (bu, size A)
```
y12  ┌────────────────────────── E1 SHOP PLATE 740×92 (centre on CL) ─────────────────────────┐
     │E3a ◉31        รอบหน้า +25 ┆ ┌E4─┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐                               │
     │E3b [สุ่มใหม่ ◉1        ⟳ ] ┆ │96 │ │   │ │   │ │   │ │   │  5 cards 96×82, gap 6        │
     │E3c [ล็อก              🔒] ┆ │×82│ │   │ │   │ │   │ │   │                               │
     │E3d Lv.12 ◆10% ◆20% …      ┆ └───┘ └───┘ └───┘ └───┘ └───┘                               │
y104 └───────────────────────────────────────────────────────────────────────┬─E9 info 111×20─┤
y116 ┌E10┐                                                                    └────────────────┘
     │◉ 2│ tribes
     │◉ 2│ 49 wide                 Z2  BOARD (3D) — no HUD inside y 116…391
     │───│
     │◎ 1│
     └───┘
y403                       ┌──── E11 BENCH TRAY 309×65 (n=5) on CL ────┐
y420                       │ [55] [55] [55] [55] [55]   gap 6          │      ┌─E13 FIGHT 152×48─┐
y438 ┌E12 รอบ 12 │🏆7/10 ♥5┐│                                           │      │ ⚔  เริ่มสู้        │
y468 └──────── 189×30 ──────┘└───────────────────────────────────────────┘      └──────────────────┘   ← BL
     EL 12                                    CL                                         ER
```

### 5.2 PLACEMENT GRID (numbered; every element)
Shop plate pad `P` = **5** (R1 ≈ 5.3) pending OQ-2; values with `P = 8` (A2) in brackets where they differ.

| # | Element (node in r38 build) | Anchor → line | Size (bu) | Position (bu) | Gap to neighbour |
|---|---|---|---|---|---|
| E1 | Shop plate (`Top/ShopPlate`, plate.png) | top-centre → TL, CL | 740 × 92 (R1 204 px) | x CL−370…CL+370, y 12…104 | TL edge 12 |
| E2 | Shop content box | inside E1 | 730 × 82 [724 × 76] | inset P | pad P |
| E3 | Control column | left of E2 | 202 × 82 [196 × 76] | x CL−365…CL−163 | gutter 24 to E4 |
| E3a | Gold row: coin + gold (ShopGold 15) left · "รอบหน้า +n" (ShopNext 12) right-aligned | top of E3 | 202 × 14 | y 17…31 | 4 to E3b |
| E3b | Reroll (`Top/Reroll`, btn_reroll.png, 3-slice): "สุ่มใหม่" + coin + cost left · reroll icon right | E3 | 202 × 22 (R1 ≈ 22.6) | y 35…57 | 6 to E3c (same type) |
| E3c | Lock (`Top/Lock`): "ล็อก"/"ปลดล็อก" left · padlock right | E3 | 202 × 22 (= E3b; R1 ≈ 20.4) | y 63…85 | 4 to E3d |
| E3d | Lv + odds row (`Top/ShopOdds`, button): "Lv.n" + 5 × (gem + %), every % slot as wide as "100%", Lv slot as wide as "Lv.88" | E3 bottom | ≤ 202 × 10 | y 89…99 | pad P to plate edge |
| E3e | Gutter divider (`Top/Gut`) | centre of the 24 bu gutter | 1 × 70 | x CL−151, y 23…93 | 12 each side (A2 group gap) |
| E4 | Shop card k = 0…4 (`Top/Dock/Shop`, shop_card.tscn) | E2 right | 96 × 82 (R1 ≈ 96 × 81.5) | x CL−139+102·k, y 17…99 | 6 between cards (same type) |
| E5 | Bought slot (replaces E4 when sold) | same rect as E4's painted card body | 96 × 82 | = E4 | = E4 |
| E6 | "อัปดาว" tag on E4 | centred on E4 top edge | 48 × 16 | centre x = card centre, centre y = card top | — |
| E7 | Sell hint (in dock while dragging an owned unit) | centred in the 5-card area | fit text, Mitr 16 | centre x CL+114, centre y 58 | — |
| E8 | Toast / message bar (`Top/MsgBar`) | top-centre → CL, under SB (assumed; build = full-width strip at y 124) | fit text, max 500 × 20 | centre x CL, y 110…130 | 6 under SB · ≥ 9 to E9 |
| E9 | Info plate: book · skull % · note (R1; mapping = OQ-4) | right-aligned to E1 right edge, under SB | 111 × 20 (R1 246 × 43 px) | x CL+259…CL+370, y 110…130 | 6 under SB (same-group) |
| E10 | Tribes panel (`Field/TribeRow`): active rows first, rule, inactive dimmed | left → EL | 49 × (2P + rows·26 − 6 + 7 if rule) | x 12…61, top y 116 (OQ-5; build/R1 ≈ 137) | 12 under SB |
| E10a | Tribe row: flat disc 18 + count (TribeCount 14) | inside E10 | 39 × 20 | row k top = 116 + P + 26·k (+7 after the rule) | 6 between rows |
| E10b | Active / inactive rule | between groups | 39 × 1 | 3 below last active row | 3 + 3 |
| E11 | Bench tray (`Tray/BenchTray`, bench_tray.png) | bottom-centre → BL, CL | n=5: 309 × 65 · n=6: 370 × 65 | x CL ± w/2, y 403…468 | BL edge 12 |
| E11a | Bench socket k (`bench_socket.tscn`): recessed, no gold | inside E11 | 55 × 55 | x CL − w/2 + P + 61·k, y 408…463 | 6 between sockets |
| E11b | Creature in socket | socket centre | fits a 45 × 41 box (R1 100 × 90 px), hub scale + mirror | centred x; feet at socket bottom − 13 (assumed) | — |
| E11c | Star row in socket | socket bottom | 9 bu stars | centre y = socket bottom − 8, same in every socket | — |
| E12 | Round box (`Tray/Info`): "รอบ n" (HudBig 18) · rule · trophy w/10 · heart h (HudWins/Hearts 18) | bottom-left → EL, BL | 189 × 30 (R1 417 × 67 px) | x 12…201, y 438…468 | BL edge 12 |
| E13 | Fight (`Tray/Fight`, fight_btn.png): swords left, "เริ่มสู้" (FightTitle 18) | bottom-right → ER, BL | 152 × 48 (R1 335 × 105 px) | x W_L−164…W_L−12, y 420…468 | BL edge 12 |
| E14 | Card sheet (`unit_card.gd`) | beside the tapped item | w = min(330, W_L − 24) | side of item, centre y = item centre, clamped 12 from edges (build: 8 / 10, proposed A2 12 / 12) | 12 to item |

**Free space check (bu):** D (W_L 854): E12 right 201 → E11 left 272.5 = 71.5 · E11 right 581.5 → E13 left 690 = 108.5 · n=6: 41 / 78. E10 (x ≤ 61) vs E1 left 57: E10 starts below SB, no overlap. A, B, C are wider — all gaps grow.

### 5.3 Screen-px table (visible edges, x-left…x-right / y-top…y-bottom; P = 5)
| # | A 1920×1061 | B 844×390 | C 740×330 | D 667×375 |
|---|---|---|---|---|
| E1 | 142.1…1777.8 / 26.5…229.9 (1635.7 × 203.4) | 121.4…722.6 / 9.8…84.5 (601.3 × 74.8) | 115.6…624.4 / 8.3…71.5 (508.8 × 63.3) | 44.5…622.5 / 9.4…81.2 (577.9 × 71.9) |
| E3 left / width | 153.2 / 446.5 | 125.5 / 164.1 | 119.1 / 138.9 | 48.4 / 157.8 |
| E3b reroll y (h) | 77.4…126.0 (48.6) | 28.4…46.3 (17.9) | 24.1…39.2 (15.1) | 27.3…44.5 (17.2) |
| E3c lock y (h) | 139.3…187.9 (48.6) | 51.2…69.1 (17.9) | 43.3…58.4 (15.1) | 49.2…66.4 (17.2) |
| E3d odds row h | 22.1 | 8.1 | 6.9 | 7.8 |
| E4 card 0 left · w × h · pitch | 652.7 · 212.2 × 181.3 · 225.5 | 309.1 · 78.0 × 66.6 · 82.9 | 274.5 · 66.0 × 56.4 · 70.1 | 224.9 · 75.0 × 64.0 · 79.7 |
| E4 y | 37.6…218.8 | 13.8…80.4 | 11.7…68.1 | 13.3…77.3 |
| E9 | 1532.5…1777.8 / 243.1…287.3 | 632.4…722.6 / 89.4…105.6 | 548.1…624.4 / 75.6…89.4 | 535.8…622.5 / 85.9…101.5 |
| E10 x / top / disc | 26.5…134.8 / 256.4 / 39.8 | 9.8…49.6 / 94.3 / 14.6 | 8.3…41.9 / 79.8 / 12.4 | 9.4…47.6 / 90.6 / 14.1 |
| E11 (n=5) | 618.5…1301.5 / 890.8…1034.5 | 296.5…547.5 / 327.4…380.3 | 263.8…476.2 / 277.1…321.8 | 212.8…454.2 / 314.7…365.5 |
| E11a socket | 121.6 | 44.7 | 37.8 | 43.0 |
| E12 | 26.5…444.3 / 968.2…1034.5 | 9.8…163.3 / 355.9…380.3 | 8.3…138.2 / 301.1…321.8 | 9.4…157.0 / 342.1…365.5 |
| E13 | 1557.4…1893.4 / 928.4…1034.5 | 710.8…834.3 / 341.3…380.3 | 627.3…731.8 / 288.8…321.8 | 538.9…657.6 / 328.0…365.5 |

R1 cross-check (A): E1 R1 143…1778 / 30…232 ✓ · E4 R1 card 213 × 180 ✓ · E11 R1 613…1307 / 883…1030 (spec 618.5…1301.5, Δ ≤ 6 px from snapping socket gap to 6) · E12 R1 30…447 / 963…1030 ✓ · E13 R1 1555…1890 / 925…1030 ✓ · E10 top R1 302 vs spec 256 (OQ-5).

### 5.4 Text sizes (bu → screen px) — today's theme values, AX-2 floor check
| Style (shop_theme.tres) | bu | A | 1366 | B | C | D | AX-2 (≥ 10 px) |
|---|---|---|---|---|---|---|---|
| OddsLv, OddsPct, CardPrice | 9 | 19.9 | 14.4 | 7.3 | 6.2 | 7.0 | fail B C D |
| PillNum | 10 | 22.1 | 16.0 | 8.1 | 6.9 | 7.8 | fail B C D |
| CardName, อัปดาว | 11 | 24.3 | 17.6 | 8.9 | 7.6 | 8.6 | fail B C D |
| ShopNext | 12 | 26.5 | 19.2 | 9.8 | 8.3 | 9.4 | fail B C D |
| RerollCost, TribeCount | 14 | 30.9 | 22.4 | 11.4 | 9.6 | 10.9 | fail C |
| ShopTitle (สุ่มใหม่/ล็อก), ShopGold | 15 | 33.2 | 24.0 | 12.2 | 10.3 | 11.7 | pass |
| HudBig/Wins/Hearts, FightTitle | 18 | 39.8 | 28.8 | 14.6 | 12.4 | 14.1 | pass |
Floor in bu: B 12.3 · D 12.8 · C 14.6. Resolution = OQ-1.

### 5.5 Painted pieces (LOCKED look; numbers to be fixed once)
| Piece | Texture | Mode | One `grow` value per piece (proposed, replaces per-side nudges) |
|---|---|---|---|
| Main plate (E1, E9, E10, E12) | plate.png | 9-slice, corner scale by role (S1: panels = main cut, chips = half) | measured once from the texture's soft edge (assumed equal on 4 sides) |
| Bench tray (E11) | bench_tray.png | 9-slice | same rule |
| Socket (E11a) + bought slot (E5) | bench_socket.png (E5: OQ-8) | 9-slice | same rule |
| Reroll / Lock (E3b/c) | btn_reroll.png / btn_lock.png | 3-slice | same rule |
| Fight (E13) | fight_btn.png | 3-slice, thin glow edge (B1) | 2 (as built) |
| Card body + rarity frame (E4) | ui_shop card pieces | 9-slice | as built (card inset 3 / 2) |
Default corner shape = cut top-left + bottom-right; square only where the owner picks it per spot.

### 5.6 Card sub-grid (E4, relative to the 96 × 82 card; as built in shop_card.tscn, R1 restyle noted)
| Part | Position / size (bu) | R1 change |
|---|---|---|
| Name bar | y 0…16.6; tribe coin 11.7 at x 5, y 4; name x 20…w−21.5 (CardName 11, IBM Plex Sans Thai SemiBold) | square bar |
| Price | coin 11 at right −17.5…−6.5; price right −22.5…−2.5 (CardPrice 9, tabular), red when gold < price | — |
| Picture | x 24 %…w−5, y 20…h−14.7; feet on body glow; hub scale + mirror | body = tribe picture 45 % colour, 62 % brightness |
| Stat pills | column x 8.5…34.5, from y 24.5; order hp · atk · multi · burn · shock · armor · heal; zero values hidden | square tags |
| Owned mark | 4 × 4, bottom-right inset 5, gold | — |
| อัปดาว | E6 | — |

### 5.7 Information Hierarchy (squint test, ui-patterns §10 R4)
1 board/creatures · 2 Fight · 3 card pictures + prices · 4 gold · 5 reroll/lock · 6 tribes · 7 round box · 8 odds row / info plate.

---

## 6. States & Variants
| State | Trigger | What changes (only these) |
|---|---|---|
| S1 Round 1 | new run | gold 10 · Lv.1 + odds 100/0/0/0/0 · bench sockets show "+" · tribes panel hidden (no rows; panel not drawn — assumed) · Fight at 70 % until a unit is on the board |
| S2 Late game | Lv.11+ | up to 8 tribe rows (fits: 116 + 8·26 + 7 + 2P ≈ 341 < 403) · odds 5 non-zero · legends (gold rarity frame, price 15) · board units 2★/3★ |
| S3 Bench full | all sockets filled | buy (IP-03/05) → error toast, no charge; buy+merge (IP-04/06) still allowed; drag onto shop shows refund (IP-08) |
| S4 Cannot afford | price > gold | price figure red; card NOT faded (owner set 320 A1); still tappable for info; buy → error toast. Second signal = OQ-7 |
| S5 Locked | IP-11/12 | Lock reads ปลดล็อก + closed padlock when all locked; card-face signal = OQ-3 (set 323 gold ring vs set 325 D4 none) |
| S6 Bought slot | after a buy | E5 recessed frame, card size, cut TL/BR, no text (set 325 A1 + R1); painted piece made outside first (OQ-8) |
| S7 Merge-ready | buying this card completes a star-up | gold "อัปดาว" tag (E6); while dragging/inspecting, merge targets get the gold ring |
| S8 Dragging | IP-17 | ghost, faint source, target rings, tile rims, sell hint in the dock |
| S9 Card sheet open | IP-01 | sheet beside item; picked ring on bench/board unit only |
| S10 Error message | any failed command | toast error style 3.5 s (IP-16) |
| S11 Empty-board confirm | IP-15 first tap | Fight label → confirm text |
| S12 Boss round | round 5/10/15 | round box "บอส", Fight "สู้บอส: name" (S-10) |
| S13 Run over | over | Reroll, Lock, Fight disabled |
| S14 Free rerolls | rune | reroll shows free count, coin hidden |
| Light / dark | mode | one look in both (LOCKED); both shots checked |

## 7. Interaction Map
| Input | Target | Pattern |
|---|---|---|
| Tap | shop card / socket / board unit | IP-01 → IP-03/04/09/12 from the sheet |
| Tap | elsewhere | IP-02 |
| Drag | shop card → empty slot / matching unit | IP-05 / IP-06 |
| Drag | own unit → cell / shop strip | IP-07 / IP-08 |
| Tap | Reroll · Lock · odds row · tribes panel · Fight · info plate | IP-10 · IP-11 · IP-13 · IP-14 · IP-15 · IP-18 |
| Hover (mouse) | painted buttons | brighten ×1.12, no information |
**Gap:** tap-to-move (S-6, AX-6) is missing — IP-19 needed (interaction-patterns.md "Gaps").

## 8. Data Requirements
gold · next income · reroll cost / free count · shop slots (id, locked) · shop level + odds row · bench (n = 5 now, 6 proposed in S-7 — game value, HARD RULE 6) · board 6 · tribe counts + steps · round, wins/10, hearts · runes held/unworn · foe % or boss · hub data per creature (picture, mirror, scale, feet, icon, frames).

## 9. Events Fired
buy · buy_merge · sell · move/swap/merge · reroll · lock(i) · lock_all · fight · open_tribes · open_shop_pop · open_runes · open_diff · open_legend · menu_pick (as in prep.gd signals/app commands).

## 10. Transitions & Animations
Prep ↔ fight: Z1 up, Z3 left, Z4 down (existing slide). Press answer < 100 ms; panels 0.15–0.22 s ease-out; only Fight may loop (when ready). Gold tick + floating "−n" (ui-patterns §10 M4) — not built (inferred).

## 11. Input Method Completeness
Touch ✓ · mouse ✓ · keyboard: optional (Enter/Space tap only) · gamepad: not required. Every drag needs a tap path: buy ✓ (sheet), buy+merge ✓, sell ✓, lock ✓, **move/place/merge owned units ✗** (gap).

## 12. Accessibility (Basic+, design/accessibility-requirements.md)
- AX-1 tap: E4 cards, E11a sockets, E13 Fight, E10 panel pass at every size. **E3b/E3c (22 bu), E3d (10 bu), E9 (20 bu) fail on all phones** (need 29.5 / 34.9 / 30.7 bu at B / C / D).
- AX-2 text: §5.4 — everything below 12.3 bu fails on phones.
- AX-3 colour: tribe = disc glyph ✓ · rarity = frame colour + price figure ✓ · owned = mark (too small on phones: 3 px) · locked ✗ (OQ-3) · unaffordable ✗ (OQ-7) · selected socket = 2.5 px gold edge only (add: lift 2 bu? assumed, part of OQ-3 answer).
- AX-5: Lock label width fixed to the longer "ปลดล็อก"; Thai labels with clip need rect ≥ 1.3 × font.

## 13. Localization
Thai UI, Latin creature names. Fixed-width slots: Lv "Lv.88", odds "100%", lock "ปลดล็อก", gold up to 3 digits (assumed), price up to 2 digits. Thai line breaking needs ICU data in the export (§10 T2).

---

## 14. ACCEPTANCE CHECKLIST (build must equal sample)
**Method (proposed):** for each size A, B, C, D (+1366×768) and each state shot (S1 round 1, S2 late, S6 bought, S8 dragging, light + dark): (1) a debug-only layout dump (node path → visible rect, font size, text; never shipped, HARD RULE 9 ④) compared with §5.2/§5.3; (2) a screenshot with the named lines drawn over it for the owner. The NEXT sample is rendered from the same §5 numbers, so sample and build are checked against one table. Tolerance: ±2 px at A, ±1 px at B/C/D, unless stated.

Placement
- [ ] AC-01 E1 visible edges match §5.3 at every size.
- [ ] AC-02 E1 centre x = CL and E11 centre x = CL (±1 px), for n = 5 and n = 6.
- [ ] AC-03 Bottoms of E11, E12, E13 equal BL (±1 px) at every size.
- [ ] AC-04 E1 top = TL; E12 left = EL; E13 right = ER; E10 left = EL.
- [ ] AC-05 All 5 E4 cards identical w × h (±1 px) and card gap = 6 bu; E5 bought slot rect = E4 painted body rect.
- [ ] AC-06 All bench sockets identical, gap 6 bu, star-row centre at socket bottom − 8 bu in every socket.
- [ ] AC-07 E3b and E3c same size; E3 rows at the §5.2 y values.
- [ ] AC-08 E9 right edge = E1 right edge; E9 and E8 top = SB + 6.
- [ ] AC-09 E10 top = SB + 12 (or the OQ-5 answer); row pitch 26 bu.
- [ ] AC-10 No two HUD rects intersect; no HUD rect inside the board band y 116…391 except E10 / E9 / overlays.
- [ ] AC-11 nine_frame `grow_*` = one value per piece type (§5.5); no hand-tuned decimals (e.g. `-360.22`, `9.08`) remain in prep_layout.tscn.
- [ ] AC-12 Same grid at every size: no per-size offsets in code.

Size floors (after OQ-1 is answered)
- [ ] AC-20 Every tappable rect ≥ 24 px at B, C, D (AX-1); Fight, cards, sockets ≥ 44 px at A and 1366.
- [ ] AC-21 Every text ≥ 10 px at the smallest required size (AX-2), star badges exempt.
- [ ] AC-22 Thai labels with clipping: rect height ≥ 1.3 × font size; "ที่ น้ำ ปู่ ญี่ปุ่น" unclipped.
- [ ] AC-23 Nothing off-screen or scrolling at 1366×768, 844×390, 740×330, 667×375.

Look (anti-"AI-made")
- [ ] AC-30 Only E13 Fight has a glow; reroll icon and everything else matte (R1). Today's build has a cyan glowing reroll icon → fail.
- [ ] AC-31 No code-drawn lines in the final look: no ColorRect used as a line (`Gut`, `OddsDiv`, `Div` today), no StyleBox border frames (bought slot Panel, state rings today) — painted pieces only, or the owner OKs an exception.
- [ ] AC-32 Fonts: Mitr for titles/gold/HUD/Fight; IBM Plex Sans Thai SemiBold for names and numbers; prices/gold tabular figures.
- [ ] AC-33 Text centred by visible ink ±0.5 bu (flat black shot).
- [ ] AC-34 Card body = tribe picture at 45 % colour, 62 % brightness; name bar and stat tags square (R1).
- [ ] AC-35 Tribes: one panel, flat discs, active first, thin rule, inactive dimmed (R1); trophy + heart one tone, no gloss.
- [ ] AC-36 Every creature (cards, sockets, ghost) uses ALL hub settings: ★ picture/frames, mirror, scale, feet/shadow, icon, frame order; socket sprite fits 45 × 41 bu.
- [ ] AC-37 Light and dark mode shots both pass AC-30…AC-35.
- [ ] AC-38 Greyscale shot: locked, unaffordable, owned, merge target, selected all still tellable (AX-3).

Behaviour
- [ ] AC-40 Tap on a shop card never buys (opens sheet).
- [ ] AC-41 Each IP-01…IP-18 behaves as written in interaction-patterns.md; IP-19 (tap-to-move) exists once decided.
- [ ] AC-42 Sell hint and sheet sell button show the S-2 refund (merged unit: sum − one price, ≥ 0) — verify `paid` equals that value.
- [ ] AC-43 Targets do not move while aimed at (AX-9): buying leaves E5 in place, cards never shift.

---

## 15. OPEN QUESTIONS for the owner
| ID | Question | Options | Recommendation |
|---|---|---|---|
| OQ-1 | Phone floors vs R1 compact look: at B/C/D, 9–12 bu text renders 6–9 px and reroll/lock/odds/info buttons 7–18 px. How do we reach Basic+? | **A1** Phone re-flow inside the same zones (H < 500 px only): same corners/regions (DO 3 kept), but the control column changes inside — reroll + lock side by side at ≥ 31 bu tall, odds row becomes a "Lv.n ▸" chip that opens the odds popup, card text +3 bu. PC look unchanged. · **A2** Raise floors for every size (text ≥ 13 bu, buttons ≥ 31 bu): one layout, but the shop grows to ~117 bu (≈ 259 px at 1920 vs approved 204). · **A3** Keep R1 sizes, make 740×330 best-effort and accept failures on phones as an owner exception. | **A1** — keeps the approved PC look and the fixed button places; needs one sample round at 667×375 + 740×330 before code. |
| OQ-2 | Shop plate inner pad: R1 uses ≈ 5 bu; A2 says 8. | **B1** pad 5 inside the shop plate only (written A2 exception; matches R1) · **B2** pad 8, plate grows to 98 bu (217 px) · **B3** pad 8, plate 92, rows shrink (gold row 12, lock 18) | **B1** — the owner approved the R1 picture; difference elsewhere is nil. |
| OQ-3 | Locked card signal: set 323 says gold ring; set 325 D4 says no ring on shop cards. Today a locked card shows nothing (AX-3). | **C1** small painted latch on the card frame (ui-patterns §10 I1), no ring · **C2** gold ring back (set 323) · **C3** no per-card lock at all: only the whole-shop Lock button (remove the sheet's lock) | **C1** — a shape signal that does not fight the rarity frame or the merge ring. |
| OQ-4 | Info plate under the shop's right end (R1): what are book 1 · skull 100 % · note? | **D1** book = runes held, skull = foe strength %, note = log/menu; keep there, each ≥ tap floor · **D2** move them into one HUD row at top-right with "?" and "⋯" · **D3** drop the note icon, keep 2 | **D1** after the owner confirms the meanings (unverified in R1). |
| OQ-5 | Tribes panel top: build/R1 ≈ 137 bu (an offset with no rule). | **E1** SB + 12 = 116 (system) · **E2** keep 137 · **E3** centre in the board band | **E1**. |
| OQ-6 | Bench 5 or 6 sockets for the next sample? 6 is a proposed value in S-7 (needs balance-import, HARD RULE 6). | **F1** sample with 5 (game today), grid already fits 6 · **F2** sample with 6 | **F1**. |
| OQ-7 | Cannot-afford is red price only (colour-only, AX-3); owner set 320 A1 said no fading. | **G1** red price + the coin icon swapped to an empty/cracked coin mark · **G2** red price + small "ขาด n" under it · **G3** keep red only (owner exception) | **G1** — a shape, no fading, no extra text. |
| OQ-8 | Bought-slot frame: painted outside first (set 325) — own piece or the bench socket art at card size? | **H1** reuse bench_socket.png as 9-slice at card size (same family, R1 "recessed same cut") · **H2** a new painted piece | **H1**. |
| OQ-9 | Message toast place: build = full-width strip at y 124; spec assumes centred under the shop. | **I1** centred under SB, fit text (≤ 500 bu) · **I2** keep the full-width strip | **I1**. |
| OQ-10 | Tap-to-move (S-6, AX-6) is missing in Godot. Add it in this port? | **J1** yes: tap unit → tap destination moves/swaps/merges; tap the same unit again = sheet · **J2** yes, but only from the card sheet ("ย้าย" button then tap) · **J3** later | **J1** — it is already a written rule (S-6). |

## 16. LOCKED decisions (never change without the owner)
- Shop as built (set 323, eq11): painted 9-slice pieces with corner scale (godot/data/ui_shop/, nine_frame.gd), not flat boxes: main plate · Lv/odds tag · bench tray · sockets · card body (tribe colour) + rarity frame · 3-slice pills and Fight.
- Card: tribe coin left of the name; coin + price right (red when unaffordable); creature picture right 3/4 with feet on the body glow; stat pills left column (hp atk multi burn shock armor heal). Locked card = gold ring (**clashes with set 325 D4 → OQ-3**); owned = small gold mark; star-up = gold "อัปดาว" tag.
- Fonts Mitr (titles, gold, HUD) + IBM Plex Sans Thai SemiBold (names, numbers, tabular price figures). Text centred by visible ink. One look in light and dark.
- Spacing A2: screen edge 12 · group gap 12 · same-type gap 6 · inner pad 8 (bu). (Shop plate pad → OQ-2.)
- Set 325 step 8 R1: bought slot = empty frame sized to the card, cut TL/BR, no "ขายแล้ว" text, painted frame made outside first; Lv tag one width (Lv.88 + five 100%); lock button reads ปลดล็อก when locked; no picked/lock ring on shop cards (D4).
- Set 326 R1 (palette C1, Fight B1): shop height 204 px at 1061 (was 225), edges kept; Lv + odds row inside the shop; reroll + lock matte, no neon/sheen; bought slots = recessed sockets same size/cut as a card; card body tribe picture 45 % colour 62 % brightness; name bar + stat tags square; tribes in one panel, flat discs, active first, thin rule, inactive dimmed; bottom row shares one baseline (28 px margin at 1061 h — spec uses 12 bu = 26.5 px, within tolerance); bench centred, recessed sockets no gold, selected socket 2.5 px gold edge; sprites fit 100 × 90 box with hub mirror, star in the same spot in every socket; trophy + heart one tone, no gloss; Fight = thin edge, the only glowing thing. Info plate meaning unverified → OQ-4.
- Owner standing rules: default box = cut TL + BR (square per spot by owner pick); no code-drawn lines in the final look; characters from the asset hub with every hub setting; Thai line height ≥ 1.3 where overflow is hidden; never copy another game's names/art/frames/exact screen.
- Basic+ accessibility (D1): tap ≥ 24 px (aim 44); text ≥ 10 px on the smallest phone (stars exempt); colour never the only signal; nothing off-screen/scrolling on 1366×768, 844×390, 740×330, 667×375.
- Game rules S-1…S-3, S-11: untimed prep; income → level by round + reroll → buy/sell/reroll → merge (3 → next, max Lv3; shop card dropped on a matching Lv1 merges at once if a third Lv1 exists) → 6-slot board, rest on bench → Fight locks the team. Bench full = sell before buying. Lock keeps the shop across rounds. Sell button shows the refund. 5 rarities; odds by shop level.
