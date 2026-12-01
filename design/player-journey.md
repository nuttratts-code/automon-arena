# Player Journey Map: Automon Arena (short form, prep/shop focus)

> Status: draft (CCGS /team-ui trial, 1 Dec 2026). Numbers from claude/shop-merge-rules.md S-6, S-7, S-11. Inferred feelings are marked (inferred).

## Journey Overview
A run is ~10–20 rounds. Every round passes through the prep/shop screen, so the player sees it 10–20 times per run. It must be instantly readable on the 1st visit and fast on the 15th.

## Target Player Archetype
Knows the merge-3 idea from other auto-battlers (inferred), plays in short sessions. Reads Thai UI; creature names are Latin.
- **For the prep/shop screen now: PC first** (1920×1061, 1366×768; mouse, and touch on touch-screen PCs) — owner, set 327, OQ-1.
- Phone in landscape (two thumbs at the bottom corners) stays a target of the game but its prep layout is **DEFERRED** (not decided); the phone pass gets its own journey check.

## Journey Phases (condensed to what matters for prep)

### Phase 1: First Contact — round 1 prep (0–2 min)
- State: gold 10, shop Lv.1 (100 % common, price 3), empty bench and board, no tribes, 5 hearts, 0/10 trophies.
- Wants: "what do I buy, where does it go, how do I start?"
- Screen must: show 5 cards with price on each, an empty bench with "+" sockets, a Fight button that is clearly the main action. Tribes panel is empty (nothing to explain yet).
- Risks: buying by mistake (tap opens the card sheet, never buys directly — kept on purpose, ui-patterns §10 I3); not knowing drag exists (card sheet "ซื้อ" is the tap path).

### Phase 2: Orientation — rounds 2–5
- State: gold 13–22, shop Lv.2–5 (uncommons appear, rare 5 % at Lv.5), first 2★ merges, first boss at round 5.
- Wants: find copies to merge; understand tribes.
- Screen must: mark owned cards (gold mark), show "อัปดาว" when buying completes a merge, light merge targets while dragging, count tribes on the left panel (active first).

### Phase 3: Mastery — rounds 6–10
- State: gold 25/round (+2 per win), Lv.6–10, rares/epics, bench near full, choosing what to sell.
- Wants: compare quickly, sell the right unit, lock a good shop.
- Screen must: show sell refund while dragging onto the shop, keep bench full rule visible (error toast "sell first"), lock button reads ปลดล็อก when locked.

### Phase 4: Late game — rounds 11–15+ (Lv2–3 units, legends)
- State: Lv.11+ (legend 1 % → 25 % at Lv.15), price 15 legends, board of 2★/3★, 4–6 tribes on the panel, runes worn, boss rounds 10/15.
- Wants: chase one legend copy, finish a 3★, read the odds row to decide reroll vs save (gold does not carry over — S-7 — so spending is always right; inferred: players reroll a lot here).
- Screen must: hold the most information without growing — late shot (out/s326ui/1920x1061-prep-late.png) is the stress case: tribes panel with 6 rows, full bench, odds row with 5 non-zero numbers, Lv.12.

## Critical Moments on the prep screen
| Moment | Need |
|---|---|
| First buy | Tap → card sheet → ซื้อ; or drag to a socket. Gold ticks down at the gold number. |
| First merge (2★) | "อัปดาว" tag before buying; star change visible on the socket/board after. |
| Bench full | Clear error, sell path obvious (drag onto shop shows refund). |
| Boss round | Round box says boss; Fight label "สู้บอส". |
| Last heart | (inferred) no extra UI on prep; result screen carries it. |

## Anti-Patterns to Avoid
Shop covering the board · moving habit buttons between sizes · tap-to-buy mis-buys · late-game text shrinking below the floor · popups under the finger.

## Open Questions
- Is there a first-run hint layer? (none in the build; ui-patterns §9 B9 says only where a tester got stuck — needs a playtest first.)
