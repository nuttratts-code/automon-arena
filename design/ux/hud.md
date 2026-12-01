# HUD Design — prep/shop screen region budget (short form)

> Status: draft (CCGS /team-ui trial, 1 Dec 2026). Full element grid lives in design/ux/shop-screen.md §5. This page sets the units, the lines and the region budget every prep element must sit in.

## 1. HUD Philosophy
The 3D arena and the team are the hero. HUD = quiet painted furniture on the four edges; only Fight glows. Persistent HUD ≤ 25 % of the screen (ui-patterns §10 R3). Habit buttons never move between sizes (§2 DO 3).

## 2. Units and scaling (the one rule everything follows)
- Base canvas 854×480, stretch `canvas_items`, aspect `expand` → **all layout numbers are in `bu` (base units)**.
- `s = min(W/854, H/480)`; screen px = bu × s; logical width `W_L = W/s`, logical height 480 (667×375: W_L 854, H_L 480.1).
- Nothing is placed in screen px. Nothing is nudged per size. If a size fails, the fix is a rule change written here, never a one-off offset.

| Check size | s | W_L (bu) | 1 bu = |
|---|---|---|---|
| 1920×1061 (reference) | 2.2104 | 868.6 | 2.21 px |
| 1366×768 | 1.5995 | 854.0 | 1.60 px |
| 844×390 | 0.8125 | 1038.8 | 0.81 px |
| 740×330 | 0.6875 | 1076.4 | 0.69 px |
| 667×375 | 0.7810 | 854.0 | 0.78 px |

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

Spacing A2 (LOCKED): screen edge 12 · group gap 12 · same-type gap 6 · inner pad 8 (shop plate pad = OQ-2).

### 3.1b Zone diagram (bu, 1920×1061 logical 868.6 × 480)
```
TL 12 ┌────────────────── Z1 SHOP STRIP (centred on CL, 740 × 92) ──────────────────┐
      │ [gold · next] [สุ่มใหม่ ◎1  ⟳] [ล็อก 🔒] [Lv odds]  │ card card card card card │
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
| Z3 Tribes panel | active tribes first, rule, inactive dimmed | left, EL | 49 × (rows × 26 + pad) from y 116 (OQ-5) | ≤ 2.5 % |
| Z4 Bench tray | 5 sockets (6 if S-7 value is imported) | bottom, CL, BL | 309 × 65 (n=5) · 370 × 65 (n=6) | 4.8 % |
| Z5 Info plate | book 1 · skull 100 % · note (meaning = OQ-4) | right of Z1, under SB | 111 × 20 | 0.5 % |
| Z6 Round box | รอบ n · trophy w/10 · heart h | bottom-left, EL, BL | 189 × 30 | 1.4 % |
| Z7 Fight | main action | bottom-right, ER, BL | 152 × 48 | 1.7 % |
| Overlays | card sheet, popups, toast | see shop-screen §5 | — | contextual |
Total persistent ≈ 27 % (over the 25 % aim by ~2 %; mostly Z1 — flagged, not changed: Z1 height is an owner pick).

## 5. HUD States by Context
Prep: all zones. Fight: Z1, Z3, Z4 slide out (existing `slide(p)`); Z6 stays (status strip DO 25). Card sheet open: board stays visible (sheet beside the tapped item).

## 9. Platform Adaptation
One layout, scaled by s. Width grows on phones (W_L up to 1076) — extra width goes to the board; edge-anchored zones follow EL/ER, centred zones follow CL. Phone-only re-flow is undecided (shop-screen OQ-1).

## 10. Accessibility
Per design/accessibility-requirements.md (Basic+). Floors in bu at the worst size: tap 34.9 bu (740×330) / 30.7 bu (667×375); text 14.6 bu / 12.8 bu.

## 12. Acceptance Criteria (HUD level)
- Every visible painted edge lies on a named line or a stated gap from a neighbour (±1 bu).
- Bottom edges of Z4, Z6, Z7 equal (BL) within 1 screen px at every size.
- Z1 and Z4 centres equal CL within 1 screen px.
- No HUD rect intersects another at any check size.

## 13. Open Questions
See design/ux/shop-screen.md §15 (OQ-1 phone floors, OQ-5 tribes panel top).
