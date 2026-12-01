# Set 327 trial — CCGS /team-ui on the Godot shop screen (1 Dec 2026)

Stopped after Phase 1 by owner choice (P1). Phases 2–5 (visual design, implementation, review, polish) not run.

## What it produced (branch claude/try-team-ui)
- design/gdd/game-concept.md, design/player-journey.md, design/accessibility-requirements.md (Basic+, PC scope), design/ux/hud.md, design/ux/interaction-patterns.md (19 patterns, incl. new IP-19 tap-then-tap)
- design/ux/shop-screen.md v4 (~44 KB): placement grid in base units (854×480) for 14 elements on 6 named lines, px tables for 1920×1061 + 1366×768 (phones DEFERRED, OQ-1), ~40 measurable acceptance items (one tolerance table, colour-distance edge scan, grow per piece, AI-tell count ≤ 2), data/event tables, contrast targets, asset list (latch, empty coin, ring, merge badge, reused socket/plate, painted dividers), LOCKED owner decisions, 19 tracked assumptions.
- production/ui/shop-screen/ux-review.md: round 1 NEEDS REVISION (4 blocking) → round 2 NEEDS REVISION (1 blocking) → round 3 APPROVED.

## Cost
- Owner questions: 23 across 7 AskUserQuestion calls (4 setup, 10 OQ, 3 review-1, 4 review-2, 1 stop/go).
- Tokens (context sizes, approx): main chat ~175k · ux-designer agent ~255k · ux-review agent ~200k. Billed total is several times higher (every call re-reads its context).

## The 4 owner pains (judged on the spec only — no sample or build made)
1. Looks AI-made: partly addressed on paper — checks for one glow, painted pieces only, fonts, AI-tell count. The skill itself creates no look; it cannot judge taste.
2. Placement without system: addressed best — every element on a named line or stated gap, with numbers.
3. Too many fix rounds: the review loop itself took 3 rounds; open items now few and isolated (R-1, R-2, R-3, R-4, R-7). Unproven until a sample round uses the tables.
4. Build ≠ sample: made testable (acceptance checklist + tolerance + scan method), but the layout-dump/scan tool does not exist yet.

## Findings beyond the spec
- Current r38 prep build: code-drawn dividers/rings, cyan glowing reroll icon, hand-nudged values (-360.22 …) → port = re-layout from the tables.
- Unchecked: sell `paid` vs S-2 refund for merged units.
- project.yaml `targets: pc` makes the skill expect keyboard nav; docs now say not required.
