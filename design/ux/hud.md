# HUD Design — prep/shop screen region budget (short form)

> Status: draft (CCGS /team-ui trial, 1 Dec 2026). Full element grid lives in design/ux/shop-screen.md §5. This page sets the units, the lines and the region budget every prep element must sit in.

## 1. HUD Philosophy
The 3D arena and the team are the hero. HUD = quiet painted furniture on the four edges; only Fight glows. Persistent HUD ≤ 25 % of the screen (ui-patterns §10 R3). Habit buttons never move between sizes (§2 DO 3).

## 2. Units and scaling (the one rule everything follows)
- Base canvas 854×480, stretch `canvas_items`, aspect `expand` → **all layout numbers are in `bu` (base units)**.
- `s = min(W/854, H/480)`; screen px = bu × s; logical width `W_L = W/s`, logical height 480 (667×375: W_L 854, H_L 480.1).
- Nothing is placed in screen px. Nothing is nudged per size. If a size fails, the fix is a rule change written here, never a one-off offset.

| Check size | s | W_L (bu) | 1 bu = | Status |
|---|---|---|---|---|
| 1920×1061 (reference) | 2.2104 | 868.6 | 2.21 px | required |
| 1366×768 | 1.5995 | 854.0 | 1.60 px | required |
| 844×390 | 0.8125 | 1038.8 | 0.81 px | DEFERRED — phone layout not decided (owner, set 327, OQ-1) |
| 740×330 | 0.6875 | 1076.4 | 0.69 px | DEFERRED (OQ-1) |
| 667×375 | 0.7810 | 854.0 | 0.78 px | DEFERRED (OQ-1) |

## 3. Layout Zones
### 3.1 Lines (named, used by every element)
| Line | Position (bu) | Meaning |
|---|---|---|
| TL | y = 12 | top edge (A2 screen edge 12) |
| BL | y = 468 | bottom baseline: round box, bench tray and Fight bottoms all sit on it (R1 "one baseline") |
| EL | x = 12 | left edge |
| ER | x = W_L − 12 | right edge |
| CL | x = W_L / 2 | vertical centre line: shop plate and bench tray are centred on it |
| SB | y = 104 | shop plate bottom (TL + 92) |
| safe | + `DisplayServer.get_display_safe_area()` inset is added to TL/BL/EL/ER (assumed 0 on the check sizes) |

Spacing A2 (LOCKED): screen edge 12 · group gap 12 · same-type gap 6 · inner pad 8. Exception (LOCKED, owner, set 327, OQ-2 + L1): inner pad 5 for the shop plate, tribes panel and bench tray; 4 bu gaps allowed inside the shop's left column. Bottom margin 12 bu (M1).

### 3.1b Zone diagram (bu, 1920×1061 logical 868.6 × 480)
```
TL 12 ┌────────────────── Z1 SHOP STRIP (centred on CL, 740 × 92) ──────────────────┐
      │ [coin gold · next] [btn_reroll] [btn_lock] [Lv gem odds] │ card card card card card │
SB 104└───────────────────────────────────────────────────────────────[Z5 info plate]┘
  Z3  ┌─┐                                                         
 tribe│ │            Z2 BOARD / ARENA (3D, untouched by HUD)       
 panel└─┘                                                         
BL 468[Z6 round box]        [Z4 BENCH TRAY on CL]          [Z7 FIGHT on ER]
```

### 3.2 Zone Specification Table
| Zone | Holds | Anchor | Box (bu) | Share of 868.6×480 |
|---|---|---|---|---|
| Z1 Shop strip | gold, next income, reroll, lock, Lv + odds, 5 cards | top, CL | 740 × 92 at TL | 16.3 % |
| Z2 Board | 6 tiles + units (3D), drop targets | 3D camera | y 116 … 391 band kept clear of HUD | — |
| Z3 Tribes panel | active tribes first, rule, inactive dimmed (max 6 tribes) | left, EL | 49 × (10 + rows × 26 − 6 + 7), from y 116 = SB + 12 (owner, set 327, OQ-5); pad 5 (L1) | ≤ 2 % |
| Z4 Bench tray | 5 sockets (owner, set 327, OQ-6) | bottom, CL, BL | 309 × 65 (pad 5, L1) | 4.8 % |
| Z5 Info plate | book = runes · skull % = enemy strength · note = log/menu (assumed) (owner, set 327, OQ-4) | right of Z1, under SB | 132 × 20 (set 328) | 0.5 % |
| Z8 Toast | message, centred, width = text (owner, set 327, OQ-9) | CL, under SB | ≤ 458 × 20 at y 110 (set 328) | contextual |
| Z6 Round box | รอบ n · trophy w/10 · heart h | bottom-left, EL, BL | 189 × 30 | 1.4 % |
| Z7 Fight | main action | bottom-right, ER, BL | 152 × 48 | 1.7 % |
| Overlays | card sheet, popups, toast | see shop-screen §5 | — | contextual |
Total persistent ≈ 27 % (over the 25 % aim by ~2 %; mostly Z1 — flagged, not changed: Z1 height is an owner pick).

## 5. HUD States by Context
Prep: all zones. Fight: Z1, Z3, Z4 slide out (existing `slide(p)`); Z6 stays (status strip DO 25). Card sheet open: board stays visible (shop card → sheet under the shop; own unit → sheet above it; shop-screen E14 / §5.8, set 328).

## 9. Platform Adaptation
PC first (owner, set 327, OQ-1): one layout scaled by s for 1920×1061 and 1366×768. Edge-anchored zones follow EL/ER, centred zones follow CL. Phone layout DEFERRED — not decided.

## 10. Accessibility
Per design/accessibility-requirements.md (Basic+), required at PC sizes. Floors at 1366×768: tap 15 bu (24 px), aim 27.5 bu (44 px); text 6.3 bu (10 px). Phone floors (DEFERRED): tap 29.5–34.9 bu, text 12.3–14.6 bu.

## 12. Acceptance Criteria (HUD level)
Tolerances and the measuring method live in ONE place: design/ux/shop-screen.md §14.0 (positions ±1 bu, equalities ±0.5 bu, measured by a colour-distance scan of visible painted edges against a flat debug background). This page uses the same values:
- Every visible painted edge lies on a named line or a stated gap from a neighbour (±1 bu).
- Bottom edges of Z4, Z6, Z7 equal BL (±0.5 bu) at 1920×1061 and 1366×768.
- Z1, Z4 and Z8 centres equal CL (±0.5 bu).
- No HUD rect intersects another at the required sizes.

## 13. Open Questions
OQ-1…OQ-10, H1, I1 answered (set 327). Phone layout DEFERRED. Remaining: design/ux/shop-screen.md §15.1 (R-2, R-8, R-9; R-1/R-3/R-4/R-7 answered set 328) and assumptions §15.2.
