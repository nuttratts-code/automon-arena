# Plan set 348 — hub-code fixes (owner picks 10 Dec A1 B1 C1 D1) + F1–F4, F6 + queued small code fixes

Branch `claude/hub-code-348` (worktree D:/GitHub/automon-scratch/hub348). Spec: claude/archive/reviews/review-2026-11-29-hub-code.md. Values unchanged.
Security line (HARD RULE 9): no new deps/assets; F3 narrows which Codex output file the server trusts; secret grep before each commit.

1. [ ] tools/asset-hub/check.js `lines()` — A1 (F5): small floating bits dropped by `minlen` keep the ★'s black pixels; only colour-border pixels go. Check: check_unit + a node case with a 1-px black eye dot.
2. [ ] app.js toast/saveFlash — B1 (F8): message moves into the open dialog (top layer) so it shows above the editor. Check: browser, editor open → toast visible.
3. [ ] app.js editor paint — C1 (F11): proposal marks (cyan / orange / yellow ring) drawn on an overlay canvas outside the grey filter. Check: browser, grey on → marks keep colour.
4. [ ] app.js sketch — D1 (F13): GPT error shows only after the run this page started, then clears (editor closed → one toast). Check: browser with a fake error job.
5. [ ] app.js `adoptHub()` — F1: skUpload / skStyle / sketch done take the whole server hub in place (open editor references kept), pending autosave flushed first. Check: browser, server-side change on another item survives an upload in the editor.
6. [ ] app.js page-level sketch watch — F2: a GPT job keeps being watched after the editor closes; the round lands in the page. Check: browser with a stub job.
7. [ ] server.mjs runSketch — F3: take the PNG only from the Codex session this run started (session id from Codex's output; fallback: exactly one new session folder, else error). Check: unit on newestPng/sessionPng with temp folders.
8. [ ] app.js propAccept — F4: refuse while the piece tab shows. applyMoves — F6: never write into a hidden layer (topmost visible layer instead). Check: browser.
9. [ ] Queued small fixes: idle_preview.gd.uid · tests.yml comments · .gitattributes binary types · .gitignore `godot/local_standins/` · drifting code comments (shop.js:213, rules.js PT-7, battle.js:993 WN-5) · asset-hub comments pointing at moved plan files.
10. [ ] e2e browser check on a hub test copy with pictures · setup → gate → merge (ripple line) → Relay.
