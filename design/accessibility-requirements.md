# Accessibility Requirements — tier "Basic+"

> Status: draft (CCGS /team-ui trial, 1 Dec 2026). Owner decision D1: tier = Basic+, built from existing rules (claude/ui-patterns.md §9 A1–A12, §10 T1/T3, CLAUDE.md owner rules). Nothing here is new policy; it restates those rules as checkable items.

## Accessibility Tier Definition
**Basic+** = the Game Accessibility Guidelines basic tier cut to our input (tap/drag only, no voice), plus three project additions: Thai line height, tap alternative for every drag, and a hard per-size text floor.

## Units used in every check
- `bu` = base unit of the 854×480 base canvas. `s = min(W/854, H/480)`. Screen px = bu × s.
- s per check size: 1920×1061 = 2.210 · 1366×768 = 1.600 · 844×390 = 0.8125 · **740×330 = 0.6875 (worst)** · 667×375 = 0.781.

## Criteria (each is pass/fail)
| ID | Criterion | How to check | Floor in bu (worst size) |
|---|---|---|---|
| AX-1 | Tap targets ≥ 24 screen px on every check size (hard). Aim 44 px for main actions (Fight, cards, sockets). A small part may rely on its whole parent being the target (§9 A8). | Node rect dump at each size | 24 px = 34.9 bu at 740×330 · 30.7 at 667×375 · 29.5 at 844×390 |
| AX-2 | Text ≥ 10 screen px on the smallest phone. Star badges exempt. | Font size × s | 10 px = 14.6 bu at 740×330 · 12.8 at 667×375 · 12.3 at 844×390 |
| AX-3 | Colour is never the only signal for a decision-changing state (tier, tribe, owned, locked, affordable, merge target, selected). A shape, mark, icon or number is always added. | Greyscale screenshot: every state still tellable | — |
| AX-4 | Nothing off-screen, clipped, overlapping or page-scrolling on 1366×768, 844×390, 740×330, 667×375 (and 1920×1061). | Screenshot at each size, late-game state | — |
| AX-5 | Thai text with hidden overflow has line height ≥ 1.3 × font size; test string "ที่ น้ำ ปู่ ญี่ปุ่น" shows no clipped marks. | Label rect height ÷ font size | — |
| AX-6 | Every drag has a tap alternative (tap item → tap destination, or a card-sheet button). | Play-through without any drag | — |
| AX-7 | No element flashes > 3 times / s; no large saturated-red flash. | Frame capture of hits/merge | — |
| AX-8 | Tappable things look tappable (frame, plate, press state); plain text/icons are never secretly tappable. | Visual review | — |
| AX-9 | Targets stay still while the player may aim (no reorder/resize during prep except after the player's own action). | Play-through | — |
| AX-10 | Contrast: small text ≥ 4.5:1, big text/icons ≥ 3:1 against what is behind; text over the 3D scene has a plate or 1 px dark outline. | Sample pixels | — |
| AX-11 | Price/gold digits use tabular figures (no jitter). | Visual | — |
| AX-12 | Settings (speed, sound, later text size) are remembered between sessions. | Restart test | — |

## Known violations (build of set 323/325, before this spec)
| Where | Now | Floor | Fails at |
|---|---|---|---|
| Card price, odds row (9 bu) | 7.0 px @667×375 · 6.2 px @740×330 | 10 px | all phones |
| Stat pills (10 bu) | 7.8 / 6.9 px | 10 px | all phones |
| Card name (11 bu) | 8.6 / 7.6 px | 10 px | all phones |
| Lock button (29 bu tall; R1 ≈ 20) | 22.7 px @667×375 | 24 px | all phones |
| Reroll button (38 bu; R1 ≈ 22) | R1 height = 15–18 px on phones | 24 px | all phones (R1) |
| Info plate icons (R1 ≈ 20 bu) | 14–16 px | 24 px | all phones |
| Owned mark (4 bu square) | 2.8–3.2 px | visible mark | all phones |
| Locked card (D4: no ring) | no signal on the card | AX-3 | everywhere |
| Unaffordable = red price only | colour only | AX-3 | everywhere |
| Tap-to-move (S-6 "แตะเลือกแล้วแตะปลายทาง") | not in the Godot build — tapping another cell opens its card | AX-6 | everywhere |
These are owner decisions to make (see design/ux/shop-screen.md OPEN QUESTIONS), not silent fixes.

## Not in scope for Basic+ (intentional)
Remapping (no keyboard/gamepad input), screen reader, subtitles (no voiced lines), colour-blind palettes (AX-3 covers the need), text-size setting (later, §9 A12).

## Per-Feature Matrix (prep screen)
| Feature | AX-1 | AX-2 | AX-3 | AX-6 |
|---|---|---|---|---|
| Shop cards | pass (card is the target) | fail on phones | locked/unaffordable fail | buy via card sheet: pass |
| Reroll / Lock | fail on phones | Reroll 14 bu, Lock 15 bu: fail at 740×330 | Lock text changes: pass | n/a |
| Bench sockets | pass (55 bu) | stars exempt | selected = gold edge + ? | move: fail (no tap-move) |
| Fight | pass (48 bu; < 44 px aim on phones) | 18 bu: pass | n/a | n/a |
| Tribes panel | pass (whole panel is one button) | count 14 bu: fails only at 740×330 | disc glyph + order: pass | n/a |

## Open Questions
- Should 740×330 be a required size or best-effort? It is the only size where AX-2 forces text ≥ 14.6 bu (≈ 32 px at 1920). See shop-screen OQ-1.
