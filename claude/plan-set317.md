# Plan set 317 (29 Nov 2026, cloud) — cloud sweep: tests + hub code review + pending bundle

Owner picks (set 317): A2 code review at max (subagents OK) · B1 hub only (tools/asset-hub) · C1 fix proven bugs that change nothing the owner sees and no game values; visible ones → ask · D1 no publish (a src/ change → "publish pending" in the Relay).

Steps (tick when done + pushed):
1. [x] Lock line + this plan → main (docs only).
2. [x] Godot full tests on latest main: `godot/tools/get_godot.sh` (SHA-512 pinned) → `node lab/golden.mjs` → import → `run.gd -- --require-golden` → check: last line `GODOT TESTS: PASS n/n`.
3. [x] Parity fuzz: golden rebuilt with 3 other base seeds (local edit of FULL.seed 191, never committed) → Godot replay each. Mismatch → find-cause (HARD RULE 5) → fix with JS as the reference → skill port-parity. Check: PASS per seed; standard golden rebuilt afterwards.
4. [x] Hub code review (max) on tools/asset-hub + security pass on server.mjs + `node tools/asset-hub/tests/check_unit.mjs`. Findings + evidence → claude/archive/reviews/review-2026-11-29-hub-code.md (A/B for visible ones). C1 fixes on the branch, each with a check that fails before and passes after.
5. [x] Pending bundle: `.gitignore` += `godot/tools/idle_preview/*.import` · GitHub Actions → Node 24 majors (checkout, setup-node, setup-python, upload-artifact, cache) → CI on the branch first.
6. [x] merge-code: setup → gate → merge (ripple line) → CI green → Relay line.
7. [x] handoff.md trim (≤ 9 KB; old Relay entries → archive/relay/) → close-out.

Security: no secrets (grep before each commit) · Godot binary checked by its pinned SHA-512 · action bumps = official actions/* only, major tags as now · no new packages · hub tests only on a scratch test copy, never the owner's hub.

Not in this set (PC only): hub e2e_hide (owner pictures are not in git) · shop screen ทำจริง (4 Dec) · r38 arena port (14 Dec) · itch.io Draft (21 Dec) · the real GPT run · hub 1100 px canvas 224 (needs the owner's layout pick).
