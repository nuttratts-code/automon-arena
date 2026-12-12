# Plan set 349c — bosses separated in /pick, hub and art/library (owner A1 B1 C1 D1, 12 Dec)

Owner picks: A1 separation first, then B4–B6 · B1 own "บอส" tab on /pick · C1 bosses get hub items, IDs B1–B6 = game ids
(replaces set 349 C1 "bosses outside the hub") · D1 art/library/bosses/<ID>/.

Shape: boss = hub item `kind: 'character'` + `boss: true` (every character tool — ★, shadow, size, flip, frames,
export — works unchanged); lists split by `boss`. Names = game names (src/core/stage-user.js), owner can rename.

1. [ ] server.mjs: validate `boss` (true/false) · ★ copy → `bosses/<ID>/` for boss items · /api/stillbatches: batch.json
   `boss` → `boss` field + ID locked to that hub item when it exists · items list carries `boss`.
2. [ ] pick.js/.html: tab "บอส" holds every boss batch (tribe tabs drop them, no ร่าง seg there) · tribe menus skip boss items.
3. [ ] app.js + index.html: tab "บอส" (board + rail grouped by tribe) · ตัวละคร tab, team tab, cards tab skip bosses.
4. [ ] hub.json: items B1–B6 (tribe from stage-user.js).
5. [ ] docs: art/library/README.md folders · tools/asset-hub/README.md · char-idle SKILL step 3 · handoff decision.
6. [ ] tests: hub e2e_pick (+ boss tab) · e2e_basic · e2e_cards · check_unit → setup → gate → merge-code (ripple line).
Security: no new deps; `boss` validated as boolean; batch.json boss id checked with ID_RE.
