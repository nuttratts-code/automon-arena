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

## Patterns

### IP-01 Tap to inspect
- **Trigger:** tap on a cell that holds a thing (`tapped(ref, node)`).
- **Feedback:** card sheet (`unit_card.gd`, width min(330, screen − 16) bu) opens beside the item; for a shop card it prefers above, but the shop is at the top so it lands at the side, vertically centred on the card, clamped 8 bu from the edges, 10 bu gap. Bench/board unit gets the "picked" ring (`sel` colour, 3 bu). Shop card gets **no** ring (set 325 D4). Merge targets of the inspected unit get the gold ring (3 bu).
- **States:** closed · open (one at a time; tapping another item swaps the sheet).
- **Touch/mouse:** identical. **Never buys** (ui-patterns §10 I3).

### IP-02 Dismiss
- Tap outside the sheet and not on another filled cell → sheet closes, selection cleared. Tap on an empty cell also closes. Starting a drag closes it.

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
- While an owned unit is dragged, the shop dock shows the **sell hint** (text in `bad` colour, Mitr 16 bu: `g_sell_hint` with the refund) and the dock outline turns red when the pointer is over it. Drop = sell. No confirm (cheap, reversible by re-buy — §9 C3; 3★ sell confirm is NOT in the build — see gaps).

### IP-09 Sell from card sheet
- Button label carries the refund ("ขาย n"). Same result as IP-08.

### IP-10 Reroll
- Tap → new cards in all unlocked slots (S-6). Price on the button (coin + 1); free rerolls show their count instead and hide the coin. Disabled when gold < cost and no free reroll, or the run is over.

### IP-11 Lock / unlock whole shop
- Tap → if every card is locked, unlock all; else lock all. Label reads **ล็อก** / **ปลดล็อก**; padlock icon open/closed. Locked cards survive reroll and the next round.

### IP-12 Lock one card
- Card sheet lock button toggles one slot; the sheet stays open. A shop-card padlock tap target (`LockTap`) is supported by `slot_cell.gd` but the set 323 card scene has no such node (inferred: per-card padlock removed).

### IP-13 Odds popup
- The Lv/odds row is a flat button → `open_shop_pop()` (shop level, next level, odds table).

### IP-14 Tribes popup
- The whole tribes panel is one flat button → tribe popup. Rows themselves are not separate targets (whole-parent rule, §9 A8).

### IP-15 Fight
- Tap → fight. Empty board (or unworn runes) → first tap changes the label to the confirm text, second tap fights (two-step, no dialog). Disabled when the run is over; 70 % opacity while the board is empty. Boss round → label "สู้บอส…".

### IP-16 Toast
- One line in the message bar, joined with " · ". Normal 2.6 s, error 3.5 s (error style). A new message replaces the old one. Opening a card sheet hides it.

### IP-17 Drag feedback set
- Ghost: the creature at 48 bu, 85 % opacity, drawn a little above the finger (−24, −29).
- Source: stays in place at 35 % opacity (board source: 3D sprite dimmed).
- Targets: merge targets gold ring 3 bu; the one cell under the pointer that accepts = green ring 3 bu (only one at a time); board tiles light their rune rim instead of a 2D ring; board column labels and tile rims show only during a drag.
- End: everything restored; a cancelled drag restores the source opacity.

### IP-18 HUD utility buttons
- Runes (count · "not worn n" warning), foe strength % / boss name, replays (hidden until a match was played), legend "?", menu "⋯" (new run two-step within 3 s, log, rename, credits). In R1 these appear as the info plate (book 1 · skull 100 % · note) under the shop's right end — mapping unverified (shop-screen OQ-4).

## Animation Standards (from ui-patterns §2 DO 40, §10 M1–M4; mostly not yet in the build)
Press answer < 100 ms (sink 2 bu on Fight) · panels 0.15–0.22 s ease-out · cards slide in with 30–50 ms stagger · gold ticks over ~150 ms with a floating "−n" (inferred: not built) · at most one looping motion (Fight when ready).

## Sound Standards
(inferred) none wired on the prep screen yet; §10 M6 press/release pair is the target.

## Gaps & Patterns Needed (rule says yes, build says no)
1. **Tap-to-move** (S-6 "แตะเลือกแล้วแตะปลายทาง", Basic+ AX-6): tapping a unit then an empty/other cell does not move it — it opens/closes the sheet. Needed: IP-19 "select then tap destination" for move/swap/merge/place.
2. **3★ / costly sell confirm or undo** (§9 C3): none.
3. **Bench-full buy feedback** on drag: drop rejected with toast only (inferred); no pre-drag hint.
4. **Locked-card mark** on the card face (AX-3) — removed in set 325 D4, see shop-screen OQ-3.

## Open Questions
See design/ux/shop-screen.md §15.
