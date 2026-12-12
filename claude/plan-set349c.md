# Plan set 349c — bosses separated in /pick, hub and art/library (owner A1 B1 C1 D1, 12 Dec)

Owner picks: A1 separation first, then B4–B6 · B1 own "บอส" tab on /pick · C1 bosses get hub items, IDs B1–B6 = game ids
(replaces set 349 C1 "bosses outside the hub") · D1 art/library/bosses/<ID>/.

Shape: boss = hub item `kind: 'character'` + `boss: true` (every character tool — ★, shadow, size, flip, frames,
export — works unchanged); lists split by `boss`. Names = game names (src/core/stage-user.js), owner can rename.

1. [x] server.mjs: validate `boss` (true/false) · ★ copy → `bosses/<ID>/` for boss items · /api/stillbatches: batch.json
   `boss` → `boss` field + ID locked to that hub item when it exists · items list carries `boss`.
2. [x] pick.js/.html: tab "บอส" holds every boss batch (tribe tabs drop them, no ร่าง seg there) · tribe menus skip boss items.
3. [x] app.js + index.html: tab "บอส" (board + rail grouped by tribe) · ตัวละคร tab, team tab, cards tab skip bosses.
4. [ ] hub.json: items B1–B6 — AFTER the merge, on the live hub: owner OK → stop hub server 5177 → `python -I tools/asset-hub/add_bosses_349c.py art/hub/hub.json` (home folder on main) → start server again → commit hub.json to main (art data). Tested on the copy (B1 still → ★ → lib/bosses/B1/ ✓).
5. [x] docs: art/library/README.md folders · tools/asset-hub/README.md · char-idle SKILL step 3 · handoff decision.
6. [~] tests: hub e2e_pick 46/46 · e2e_hide 44/44 · e2e_cards 31/31 · e2e_basic 56/56 · e2e_form3 15/15 ✓ · setup PASS 348/348 ✓ · NEXT: gate → hub e2e_pick (+ boss tab) · e2e_basic · e2e_cards · check_unit → setup → gate → merge-code (ripple line).
Security: no new deps; `boss` validated as boolean; batch.json boss id checked with ID_RE.
