# Interaction Pattern Library — prep/shop (from the real r38 build)

> Status: draft (CCGS /team-ui trial, 1 Dec 2026). Owner decision B1: built from what the prep screen ALREADY does, read from `automon-scratch/r38port/godot/scripts/ui/prep.gd`, `slot_cell.gd`, `unit_card.gd`, `scenes/prep_layout.tscn`. Anything not seen in code is marked **(inferred)**. Gaps against rules are listed at the end, not silently added.

## Overview
### How to Use This Library
Specs reference patterns by id (IP-xx). A screen may not invent a new tap/drag behaviour without adding it here first. Same gesture = same result on every screen (ui-patterns §9 B1).

### Input model (applies to all patterns)
- Touch and mouse share one path: Godot built-in drag-and-drop (`_get_drag_data` / `_can_drop_data` / `_drop_data`). A press + release with no drag = **tap**. Drag starts after Godot's built-in drag threshold (inferred: engine default; not tuned in code).
- Mouse extra: hover brightens painted buttons (`hover_gain = 1.12`). Hover never carries information that touch cannot get (tooltips duplicate visible text).
- Keyboard bonus (not required): Enter/Space on a focused cell = tap; Esc closes the ⋯ menu. Buttons have `focus_mode = 0`.
- No long-press anywhere. No double-tap anywhere.

## Pattern Catalog Index
| ID | Pattern | Trigger | Where |
|---|---|---|---|
| IP-01 | Tap to inspect (card sheet) | tap shop card / bench socket / board tile with a unit | shop, bench, board |
| IP-02 | Dismiss by tapping elsewhere | tap outside card sheet / empty cell | all |
| IP-03 | Buy from card sheet | card sheet "ซื้อ" | shop card sheet |
| IP-04 | Buy + merge from card sheet | card sheet buy-merge button (shown when a merge is ready) | shop card sheet |
| IP-05 | Drag shop card → empty slot = buy there | drag | shop → bench/board |
| IP-06 | Drag shop card → matching Lv1 unit = buy + merge | drag | shop → bench/board |
| IP-07 | Drag own unit → cell = move / swap / merge | drag | bench ↔ board |
| IP-08 | Drag own unit → shop strip = sell | drag | bench/board → shop dock |
| IP-09 | Sell from card sheet | card sheet "ขาย n" | unit card sheet |
| IP-10 | Reroll | tap Reroll | shop column |
| IP-11 | Lock / unlock whole shop | tap Lock | shop column |
| IP-12 | Lock / unlock one card | card sheet lock button | shop card sheet |
| IP-13 | Open odds popup | tap Lv/odds row | shop column |
| IP-14 | Open tribes popup | tap tribes panel | left panel |
| IP-15 | Fight (with empty-board confirm) | tap Fight | bottom-right |
| IP-16 | Toast message | any command result / error | under shop |
| IP-17 | Drag feedback set | any drag | all drag sources/targets |
| IP-18 | HUD utility buttons | tap runes / foe / legend / menu | info plate / HUD row |
| IP-19 | Tap-then-tap move / place / merge / buy-to-slot (NEW, owner, set 327, OQ-10) | tap source, then tap destination | bench, board, shop |

## Patterns

### IP-01 Tap to inspect
- **Trigger:** tap on a cell that holds a thing (`tapped(ref, node)`).
- **Feedback:** card sheet (`unit_card.gd`, painted [plate] frame) opens at spec E14 / §5.8 (owner, set 328, S1): **shop card → under the shop** (top y 136 bu), centred on the card in x · **own unit → above it**, 12 bu gap, top ≥ 136 (no room → beside, on the side with more room); width 330 bu, x clamped to the 12 bu edge lines. The build's `_place_card` (beside, 8 / 10 / screen − 16) is replaced. Selected unit: on the bench = gold ring piece; on the board = gold tint of the 3D tile rim (no glow). Shop card gets **no** ring (set 325 D4). Merge targets: bench = gold ring + badge; board = gold rim tint + badge above the unit's head (IP-17, owner set 327 K1).
- **States:** closed · open (one at a time; tapping another item swaps the sheet).
- **Touch/mouse:** identical. **Never buys** (ui-patterns §10 I3).
- **Changed by IP-19 (set 327):** for an own unit (bench/board) the first tap now SELECTS; the sheet opens on a second tap on the same unit. For a shop card the first tap still opens the sheet (and selects the card for IP-19).

### IP-02 Dismiss
- Tap outside the sheet and not on another filled cell → sheet closes, selection cleared. Tap on an empty cell also closes. Starting a drag closes it.
- **Exception — shop card selected (owner, set 328, S2):** a tap on a lit destination buys there (IP-19); a tap anywhere else closes the sheet but keeps the selection and the lit slots (so slots that were under the sheet can be tapped); the next tap elsewhere cancels.

### IP-03 Buy from card sheet
- Buys into the first free bench slot (S-6). Card leaves the shop → bought slot (empty recessed frame). Gold number updates. Bench full → error toast, nothing spent (inferred text; S-2 rule "sell before buying").

### IP-04 Buy + merge from card sheet
- Visible only when `buy_merge_ok` (a Lv1 copy + enough copies for a merge). Pays and merges onto the first merge target at once, even with a full bench (S-3, set 106).

### IP-05 Drag shop card → empty slot
- Drop on an empty bench socket or board tile = buy into that exact slot. Drop on another shop slot = nothing. Drop on an occupied cell of a different unit = error toast (`buy_occupied`), nothing spent.

### IP-06 Drag shop card → matching unit
- Drop on a Lv1 unit of the same id = `do_buy_merge`: pay + merge immediately if a third Lv1 exists anywhere; otherwise message, no charge (S-3).

### IP-07 Drag own unit → cell
- Empty cell = move. Different unit = swap. Same id + same level = merge if a third copy exists anywhere (result stays on the target cell); else message, no merge (S-6). Board full still allows merge.

### IP-08 Drag own unit → shop strip = sell
- While an owned unit is dragged, the shop dock shows the **sell hint** on a dark plate (red text, Mitr 16 bu: `g_sell_hint` with the refund, contrast ≥ 3:1) and, when the pointer is over the dock, the painted ring piece in red tint around the card area (owner, set 327, H1; replaces the code-drawn StyleBox outline). Drop = sell. No confirm on drag (owner, set 328, S6: the drag itself is the deliberate act).

### IP-09 Sell from card sheet
- Button label carries the refund ("ขาย n"). Same result as IP-08.
- **2★ / 3★ unit (owner, set 328, S6):** two taps — the first changes the label to "ยืนยันขาย n", the second sells; tap elsewhere or 3 s → back. Same two-step as IP-15, no dialog (shop-screen S17).

### IP-10 Reroll
- Tap → new cards in all unlocked slots (S-6). Price on the button (coin + 1); free rerolls show their count instead and hide the coin. Disabled when gold < cost and no free reroll, or the run is over — disabled look = 50 % opacity, still tappable, the tap shows the reason toast (owner, set 328, S3; shop-screen S16).

### IP-11 Lock / unlock whole shop
- Tap → if every card is locked, unlock all; else lock all. Label reads **ล็อก** / **ปลดล็อก**; padlock icon open/closed. Locked cards survive reroll and the next round.

### IP-12 Lock one card
- Card sheet lock button toggles one slot; the sheet stays open. A shop-card padlock tap target (`LockTap`) is supported by `slot_cell.gd` but the set 323 card scene has no such node (inferred: per-card padlock removed).
- **Feedback (owner, set 327, OQ-3):** a locked card shows a small painted latch piece on its frame (ASSET-1); no ring, not colour alone. The latch is a mark, not a tap target (assumed).

### IP-13 Odds popup
- The Lv/odds row is a flat button → `open_shop_pop()` (shop level, next round's level, odds table). This popup is how the shop shows next round's level (S-6; owner, set 328, S5 = R-7 closed). Its layout is specced later with the other popups.

### IP-14 Tribes popup
- The whole tribes panel is one flat button → tribe popup. Rows themselves are not separate targets (whole-parent rule, §9 A8).

### IP-15 Fight
- Tap → fight. Empty board (or unworn runes) → first tap changes the label to the confirm text, second tap fights (two-step, no dialog). Disabled when the run is over; 70 % opacity while the board is empty. Boss round → label "สู้บอส…".

### IP-16 Toast
- One line in the message bar, joined with " · ". Normal 2.6 s, error 3.5 s (error style). A new message replaces the old one. Opening a card sheet hides it.
- **Place (owner, set 327, OQ-9):** centred on CL just under the shop (y 110…130 bu), width = text + 16 bu, max 458 (set 328), on a dark plate (plate.png chip) so text over the 3D scene keeps ≥ 4.5:1 — replaces the build's full-width strip.

### IP-17 Drag feedback set
- Ghost: the creature at 48 bu, 85 % opacity, drawn a little above the finger (−24, −29).
- Source: stays in place at 35 % opacity (board source: 3D sprite dimmed).
- Targets (owner, set 327, H1 + I1): all rings are ONE painted 9-slice piece (spec ASSET-4, stroke 1.1 bu, 1 bu outside the target edge), tinted per state — never StyleBox borders. **Merge target = gold ring + star/up-arrow badge** (ASSET-5) · **drop-ok** (the one accepting cell under the pointer, one at a time) = **plain green ring** · selected source = plain gold ring. Merge vs drop differ by shape (badge), not colour only.
- Board (owner, set 327, K1): no 2D ring. The existing 3D tile rim is **tinted** per state — selected gold · drop-ok green · merge-ready gold — a tint of the rim material, never an emission/bloom halo (only Fight glows). A merge-ready board unit also gets the painted star + up-arrow badge (ASSET-5) floating above its head: anchor = head point H (screen projection of the hub feet point moved up by hub `scale3` × the ★ frame's opaque height), badge 12 × 12 bu, bottom edge 2 bu above H, centred on H, top clamped ≥ 116 bu, no bobbing (spec E15b). Column labels and tile rims show only during a drag or an IP-19 selection.
- **Bench full + shop card (owner, set 328, S6):** while a shop card is dragged or selected and the bench is full, only usable cells light (empty board tiles green, matching Lv1 units gold + badge); the bench gets no ring.
- End: everything restored; a cancelled drag restores the source opacity.

### IP-18 HUD utility buttons
- Runes (count · "not worn n" warning), foe strength % / boss name, replays (hidden until a match was played), legend "?", menu "⋯" (new run two-step within 3 s, log, rename, credits). On the info plate under the shop's right end (owner, set 327, OQ-4): book = runes held · skull % = enemy strength · note = log/menu (assumed). Each icon is its own tap cell (44 × 20 bu, set 328). The "?" legend lives in the note/menu (owner, set 328, R-3).

### IP-19 Tap-then-tap (NEW — owner, set 327, OQ-10; rule S-6 "แตะเลือกแล้วแตะปลายทาง")
- **Trigger:** tap a source, then tap a destination. Same results as the matching drag (IP-05/06/07), so touch players never need to drag (AX-6).
- **Own unit (bench/board):** tap 1 = select (bench: gold ring · board: gold rim tint). Valid destinations are lit exactly as in IP-17: drop-ok = plain green ring (bench) / green rim tint (board); merge = gold ring + badge (bench) / gold rim tint + head badge (board). Tap 2 on: empty cell → move · other unit → swap · same kind + level → merge (third copy needed anywhere, else message, no merge) · the same unit → open the card sheet (IP-01) · anywhere else → cancel.
- **Shop card:** tap 1 = sheet + card selected. Tap on: empty socket/tile → buy into that slot · matching Lv1 unit → buy + merge (IP-06 rules) · other unit → error toast, no charge · elsewhere → first tap closes the sheet and keeps the selection, a second tap elsewhere cancels (owner, set 328, S2).
- **States:** idle · selected (one source at a time) · done/cancelled. Starting a drag clears the selection.
- **Touch/mouse:** identical. No timer, no long-press.

## Animation Standards (from ui-patterns §2 DO 40, §10 M1–M4; mostly not yet in the build)
Press answer < 100 ms (sink 2 bu on Fight) · panels 0.15–0.22 s ease-out · cards slide in with 30–50 ms stagger · gold ticks over ~150 ms with a floating "−n" (rough values written in shop-screen §10, owner set 328 S4; not built) · at most one looping motion (Fight when ready).

## Sound Standards
(inferred) none wired on the prep screen yet; §10 M6 press/release pair is the target.

## Gaps & Patterns Needed (rule says yes, build says no)
1. ~~Tap-to-move~~ → now IP-19 (owner, set 327, OQ-10); still to build in Godot.
2. ~~3★ / costly sell confirm~~ → sheet sell on 2★/3★ = two taps (owner, set 328, S6, IP-09); drag-sell stays one step.
3. ~~Bench-full buy feedback~~ → only usable cells light (owner, set 328, S6, IP-17).
4. ~~Locked-card mark~~ → latch piece (owner, set 327, OQ-3, IP-12); asset still to paint.
5. **Info takes two taps for own units** under IP-19 (shop-screen R-2) — confirm in play-through.

## Open Questions
See design/ux/shop-screen.md §15.
