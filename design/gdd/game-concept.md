# Game Concept: Automon Arena (short form)

> Status: draft (CCGS /team-ui trial, 1 Dec 2026). Built from CLAUDE.md, claude/shop-merge-rules.md, claude/ui-patterns.md. Source of truth stays in claude/ docs; this page only summarises them.

## What it is
An original creature auto-battler. The player buys creatures in a shop, merges three copies into a stronger one, places up to 6 on a board, and watches the fight resolve on its own. Inspired by the genre (Batomon Showdown, Super Auto Pets, TFT) but original: no names, characters, art, frames or text from other games.

## Core loop (one round)
1. Prep (untimed): income → shop level rises with the round → buy / sell / reroll / lock → merge → place on board, rest on bench → press Fight.
2. Fight: automatic, team locked.
3. Result: win/lose → trophies / hearts → next round (rune reward card after a win).
A run ends at 10 wins or 0 hearts (5 hearts at start); bosses at rounds 5 · 10 · 15.

## Pillars (as used for UX decisions)
- **Board first** — the arena and the team are the hero; UI is quiet furniture around it (ui-patterns §2 DO 1, R3).
- **Hand-made look** — painted pieces with one light direction, never default boxes (pain point "looks AI-made").
- **Readable decisions** — every number that changes a buy is on the card, same place every time.
- **One system, no nudging** — every placement comes from a written grid (owner rule "placement has a system").

## Platforms and input
| | |
|---|---|
| Engine | Godot 4.7, GDScript (MVP1.5 port of the web game v132) |
| Targets | PC (Windows) · web · phone in LANDSCAPE |
| Input | Touch + mouse (tap, drag, tap-then-tap). Keyboard navigation not required. No gamepad |
| Base canvas | 854×480, stretch `canvas_items`, aspect `expand` (godot/project.godot) |
| Reference shot | 1920×1061 (owner's sample size) |
| Required now (prep/shop screen) | **PC first**: 1920×1061 + 1366×768 (owner, set 327, OQ-1) |
| Phone checks | 844×390 · 740×330 · 667×375 — **DEFERRED for the prep/shop screen**: phone layout not decided (owner, set 327, OQ-1) |

## Audience
Players who like short, readable strategy sessions on phone or PC; comfortable with merge/auto-battler basics; Thai-language UI (Latin creature names). Single player, offline.

## Scope
- MVP1 (done): web game v132.
- **MVP1.5 (now): Godot port, same scope, target 31 Dec 2026.** No new systems.
- MVP2 (later): ghost battles + online. Not in any MVP1.5 UX spec.
- Art: AI-assisted pixel creatures from the asset hub (every hub setting applied), painted UI pieces in godot/data/ui_shop/.

## Screens in MVP1.5 (for orientation)
Name → hub/resume → **prep/shop** → fight → result → rune offer → run end. Popups: unit card, tribes, shop odds, runes, legend, menu.
