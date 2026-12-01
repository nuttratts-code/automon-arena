# Accessibility Requirements — tier "Basic+"

> Status: draft v2 (CCGS /team-ui trial, 1 Dec 2026; owner answers set 327). Owner decision D1: tier = Basic+, built from existing rules (claude/ui-patterns.md §9 A1–A12, §10 T1/T3, CLAUDE.md owner rules). Nothing here is new policy; it restates those rules as checkable items.
> **Scope now (owner, set 327, OQ-1): PC first** — checks are required at 1920×1061 and 1366×768. Phone sizes (844×390, 740×330, 667×375) are **DEFERRED — phone layout not decided**; their failures are listed below, not blockers.

> **Input:** touch + mouse. **Keyboard navigation not required (touch + mouse)** — no Tab focus order, no keyboard-only path is checked; gamepad not required. (Enter/Space = tap on a cell exists as a bonus only.)

## Accessibility Tier Definition
**Basic+** = the Game Accessibility Guidelines basic tier cut to our input (tap/drag only, no voice), plus three project additions: Thai line height, tap alternative for every drag, and a hard per-size text floor.

## Units used in every check
- `bu` = base unit of the 854×480 base canvas. `s = min(W/854, H/480)`. Screen px = bu × s.
- Required: 1920×1061 s = 2.210 · **1366×768 s = 1.600 (worst required)**.
- DEFERRED: 844×390 s = 0.8125 · 740×330 s = 0.6875 · 667×375 s = 0.781.

## Criteria (each is pass/fail)
| ID | Criterion | How to check | Floor in bu at 1366×768 |
|---|---|---|---|
| AX-1 | Tap targets ≥ 24 screen px (hard). Aim 44 px for main actions (Fight, cards, sockets). A small part may rely on its whole parent being the target (§9 A8). | Node rect dump | 24 px = 15 bu · 44 px = 27.5 bu |
| AX-2 | Text ≥ 10 screen px. Star badges exempt. | Font size × s | 10 px = 6.3 bu |
| AX-3 | Colour is never the only signal for a decision-changing state (tier, tribe, owned, locked, affordable, merge target, selected). | Greyscale screenshot | — |
| AX-4 | Nothing off-screen, clipped, overlapping or page-scrolling on the required sizes. | Screenshot, late-game state | — |
| AX-5 | Thai text with hidden overflow has line height ≥ 1.3 × font size; "ที่ น้ำ ปู่ ญี่ปุ่น" shows no clipped marks. | Label rect ÷ font size | — |
| AX-6 | Every drag has a tap alternative (tap item → tap destination, or a card-sheet button). | Play-through without any drag | — |
| AX-7 | No element flashes > 3 times / s; no large saturated-red flash. | Frame capture | — |
| AX-8 | Tappable things look tappable; plain text/icons are never secretly tappable. | Visual review | — |
| AX-9 | Targets stay still while the player may aim. | Play-through | — |
| AX-10 | Contrast: small text ≥ 4.5:1, large text (≥ 24 px regular) and non-text marks ≥ 3:1; text over the 3D scene has a plate or 1 px dark outline. Per-pair targets for the shop (red price on all 6 tribe cards, sell hint, toast on its dark plate, odds %, rings): design/ux/shop-screen.md §12.2. | Sample pixels on light + dark shots at 1366×768 | — |
| AX-11 | Price/gold digits use tabular figures. | Visual | — |
| AX-12 | Settings are remembered between sessions. | Restart test | — |

## How the set 327 answers close the old violations (PC)
| Was | Now (owner, set 327) |
|---|---|
| Locked card had no signal (D4) | painted latch on the card (OQ-3) → AX-3 pass |
| Cannot afford = red price only | red price + empty-coin mark (OQ-7) → AX-3 pass |
| No tap-to-move in Godot | tap-then-tap move/place/merge, IP-19 (OQ-10) → AX-6 pass |
| Merge vs drop ring = colour only | merge ring carries a star/up-arrow badge, drop ring plain (owner, set 327, I1) → AX-3 pass |
| Rings drawn by code | painted ring piece (owner, set 327, H1); selected edge = 1.1 bu stroke |
| Contrast not specified | AX-10 per-pair targets in shop-screen §12.2; toast on a dark plate; one lighter red (#ff8f86 class) in both modes, #b3261e retired on the shop (owner, set 327) |
| Board merge vs drop undefined | 3D tile rim tint per state + merge badge above the unit's head (owner, set 327, K1) → AX-3 pass on the board |
| Odds row 10 bu tall (16 px at 1366) | tap rect extended to the plate edge, 19 bu = 30 px (spec E3d) → AX-1 pass |
| Lock / reroll / info plate size | 22 bu = 35 px, info cells 20 bu = 32 px at 1366 → AX-1 pass |

## DEFERRED — phone layout not decided (owner, set 327, OQ-1)
Revisit with the phone layout; not blockers now.
| Where | 844×390 · 740×330 · 667×375 | Floor |
|---|---|---|
| Card price, odds row (9 bu) | 7.3 · 6.2 · 7.0 px | 10 px |
| Stat pills (10 bu) | 8.1 · 6.9 · 7.8 px | 10 px |
| Card name, อัปดาว (11 bu) | 8.9 · 7.6 · 8.6 px | 10 px |
| ShopNext (12 bu) | 9.8 · 8.3 · 9.4 px | 10 px |
| Tribe count / reroll cost (14 bu) | ok · 9.6 · ok | 10 px |
| Reroll / Lock (22 bu tall) | 17.9 · 15.1 · 17.2 px | 24 px |
| Odds tap rect (19 bu) | 15.4 · 13.1 · 14.8 px | 24 px |
| Info plate cells (20 bu) | 16.3 · 13.8 · 15.6 px | 24 px |
| Owned mark (4 bu) | ≈ 3 px | visible mark |
| Fight (48 bu) | 39 · 33 · 37.5 px | 44 px aim |
Floors in bu for the phone layout: text 12.3 / 14.6 / 12.8 bu · tap 29.5 / 34.9 / 30.7 bu.

## Not in scope for Basic+ (intentional)
Remapping (no keyboard/gamepad input), screen reader, subtitles (no voiced lines), colour-blind palettes (AX-3 covers the need), text-size setting (later, §9 A12).

## Per-Feature Matrix (prep screen, PC)
| Feature | AX-1 | AX-2 | AX-3 | AX-6 |
|---|---|---|---|---|
| Shop cards | pass | pass | latch, empty coin, owned mark: pass | sheet + IP-19: pass |
| Reroll / Lock | pass | pass | Lock text changes: pass | n/a |
| Bench sockets | pass | stars exempt | merge = badge, drop = no badge, on bench (ring) and board (rim tint + head badge, K1): pass · selected vs drop on a filled cell (open: R-4) | IP-19: pass |
| Fight | pass | pass | n/a | n/a |
| Tribes panel | pass (one button) | pass | disc glyph + order: pass | n/a |

## Open Questions
- R-4 (shop-screen §15): is a 2.5 px gold edge enough as the selected-socket signal, or add a 2 bu lift?
