# Plan set 413 — newest sample → the real game (28 Dec 2026)

V1.0 · **approved by the owner 28 Dec (G1 H1 I1) · nothing moved, no code touched.** Comes from claude/review-2026-12-28-structure.md items 1 (b) + 2.
Replaces step 8x-h / 9 of plan-set339 (branch) and step 8/9 of plan-set325 once the owner says OK.

## Owner answers (28 Dec)
- **When:** only after EVERY page has his OK, no real deadline, keep fixing until he is satisfied ("รอทุกหน้าผ่าน กำหนดจริงๆ ไม่มีแก้จนกว่าจะพอใจ"). Set 339 rule stays.
- **Dates:** none in this plan (set 339n stays).
- **Before the itch.io Draft, besides the port:** safe saves · freeze at Fight + loading · sound · full English (all four).
- **Backup rule unchanged:** full copy to claude/sample-339zz when a whole page is finished (close-out 0c ②), not every chat.
- **Skipped, not decided:** 411zzo (damage numbers) + 339zzo (list of what is left) before or after the port. Both are page work, so "every page first" puts them before it; which one is first = ask.
- **28 Dec, second round:** G1 = both dates cancelled in the docs · H1 = Part B yes · I1 = 411zzo first, then 339zzo.

- **28 Dec, 414g:** English (339zzo) waits until all Thai is finished (owner) · backup 4f1943eb pushed between pages on his order; the Part B guard (merge main + tests) was NOT run on it, it comes with the finished fight page.

## Facts (measured 28 Dec: origin/main c90a1e7e, claude/sample-339zz da4fcb1e)
- The sample branch already contains claude/r38-port-325 (sets 325 + 339), common base with main = 72797b07 (8 Dec). So the port = ONE git merge, not a copy piece by piece.
- Dry merge (git merge-tree, nothing written): 9 conflicts = 3 old notes (s339l, s339m, s339o) · godot/data/unit_shadows.json · godot/export_presets.cfg · godot/scripts/shop.gd · tools/asset-hub/{README.md, export_pics.py, server.mjs}. They grow with every hub export and hub change on main.
- Core code that differs from main: 5 files, ~120 lines (shop, runlog, save, battle, runrunes) + one value (`shop.bench` 5 → 6 in game.json). The rest is screens, pictures, scenes.
- Size: godot/ 769 files 14 MB → 2,677 files 52 MB.
- CI on main runs the Godot tests against golden files made from the JS core (`--require-golden`) → a merge without step C1 makes CI red. The in-chat gate (bootstrap.mjs) does not run Godot tests: run them by hand in C4.
- src/core and src/game have no overflow slot (`xs`, 0 hits). The old web game page uses the same src/core and cannot draw that slot → C1 must handle it.
- Backup check: scripts/ of the live sample = the backup, 0 files differ.

## Part A — pages, in the sample (each: fix → owner OK → PICKS.md → backup)
One page at a time (owner 22 Dec). Order after the current one = the owner's pick.
| # | Page | State | Left |
|---|---|---|---|
| A1 | Shop | OK 24 Dec, small details rest | pick E trophy handles · English texts · ×3 zoom of clock, credits, message plates (339zzo) |
| A2 | Fight | **OK, CLOSED (owner 29 Dec, 415z-8 A2)** · backup + guard claude/sample-339zz 293be29b | nothing; English + phone like every page · before: **OK 28 Dec (F5, buttons): 411zzq plain hit · 407r ground · 407t/u panel opens on the states · 407w shield on the HP line.** Built 28 Dec (415g): fight log → 415i: falls only, arrow only, the striker rams = picked 28 Dec · hub clips hit1 + hit5 recorded again. Food icons alone (B2) built 28 Dec (415j). Two old look spots OK. Food button in the details, both sides + shop, OK 28 Dec (415k, F5); log checked at six bosses. Boss pictures, CC looks, boss bars, last fall: PICKS.md |
| A3 | Food offer | built (gold cards) | owner look · food pictures from real food = set 418 (preview-set418/brief.md), the card needs a new layout for a bigger picture: both built in the sample 2 Jan (418q), he looks |
| A4 | Windows, 12 of them (shop, runes, rune, tribes, tribe, diff, replays, mx, legend, gloss, log, runcode) | **PARKED by the owner, do not ask** | he reopens them himself; the port cannot start before that |
| A5 | Name + continue | not looked at | own round |
| A6 | Credits | not looked at | a card shows through · light theme text (B13) |
| A7 | Run end | **OK, closed (owner 30 Dec, set 417 D2)** | nothing; seen, not ordered: the left plate covers 3 of 6 creatures, one team icon (yellow fox) has no frame |
| A8 | Pause menu, match result card | **OK, closed (owner 28 Dec, 414g B1)** | nothing |
| A9 | NEW: loading screen + sound volume | nothing exists | comes from the F answers; look = ui-preview first, after "To ask" |
Phone sizes stay skipped (set 339). **Check:** every row has an OK line in PICKS.md.

## Part B — guard while we wait (owner H1: yes; written in close-out 0c ②; first run = the next finished page)
At each whole-page backup also: (1) merge origin/main into claude/sample-339zz, so the 9 conflicts are solved once and do not pile up; (2) run the Godot tests there and write pass / fail in the round's notes. Never into main.
Why: with "every page first" + "backup per page" the newest game stays outside tests and CI for as long as Part A lasts, and up to one page of work exists on one PC only.
**Check:** a dry merge shows 0 conflicts after each backup. Security: secret grep before the push (as today).

- **First run (29 Dec, 415z-8, fight page):** 293be29b = main bb84391e merged in, 9 conflicts solved, dry merge now 0. Godot tests + causes: preview-set415/z/order-415z.md "415z-8 CLOSED".

## Part C — the port (starts when Part A is all OK; the sample is frozen from here)
**Ask at the start of Part C (owner set 419 C1, 1 Jan 2027):** may a Sonnet helper edit code with a clear spec? Until then helpers only read and search (set 343 A1).
- [ ] **C0** Last backup. New branch `claude/port-413` from main. Check: dry merge count + live = backup.
- [ ] **C1 Same rules in both cores** (review item 2, B16): src/core shop.js + rules.js + runlog.js + runrunes.js + save.js get bench 6, overflow slot `xs`, merge result goes to the board, drop on the bench = insert (`in`), the new messages. Messages as key + values with the new Thai texts: plan-set414 Part 2.
  - `shop.bench` is a game value → HARD RULE 6 first (fresh AMCFG1 → cfgdiff → owner picks) → Balance Room published → cells to set back.
  - Old web page: the overflow slot must not swallow a creature there. Proposed: a rule switch that is off for the web page (it is frozen). Check: ui_smoke.
  - Thai rule doc S: "in the sample" → "in the game", version up. Golden files rebuilt with Node 22.
  - Check: JS unit tests + all Godot golden suites pass on the same files.
- [ ] **C2 The 4 failing Godot tests** (set 412): test_shop + test_bot = expected to pass after C1 · test_save + test_stage golden = cause NOT known (stage: maybe golden made with Node 24, set 398b) → skill find-cause before any edit.
- [ ] **C3 Clean the sample:** bug B1 of set 414 (matchcalc.gd:74 `e.has("sub")` + test_details_extra_hits, plan-set414 "Where 414f stopped") · test keys F2 F3 F4 F6 G H T Y U 1–8 (B2 B8, table in the 23 Dec review) · sample scripts and debug prints (B19, fx411_demo.gd, *_shot.gd) · bugs B10 B11 B14 B15 B17 B18 B20–B25 B27 · dead code list (NOT `_sym299` / `_area299` = picked look). Check: grep for the keys = 0, 23 Dec list ticked one by one.
- [ ] **C4 Merge + gate:** merge claude/sample-339zz into the port branch. Conflicts: shop.gd = both sides (main has character names in messages, set 353d) · unit_shadows.json = new export from the hub, never by hand · export_presets.cfg = both exclude lists · hub tools = main's newer code + the sample's form-3 export · notes = keep both. Then setup → Godot tests in parts (port-parity, ~4 min) → gate once. Check: GATE: PASS + GODOT TESTS: PASS.
- [ ] **C5 Owner look:** same shots from sample and port side by side + F5 on the port branch. Any difference = fix before main.
- [ ] **C6** main (ripple line) → CI green, both Godot jobs. PICKS state sample → game. New samples start as a copy of main. Old worktrees + 309 `.bak` files → scratch-cleanup, owner sees the list first.
Security for C: outside assets need a source + licence row in PROVENANCE / credits (②) · no tests, tools, keys or debug in the export (④, web_check.py) · secret grep before each commit (①).

## Part D — before the itch.io Draft (after C, on main with gate + CI)
- [ ] **D1 Safe saves:** write to a temp file → rename · keep one backup · move a refused save aside instead of deleting it. Check: a test that breaks save.json on purpose.
- [ ] **D2 Freeze + loading:** one simulation with detail instead of two, spread over frames during the camera move (a thread does not help, the web build is single-threaded) · loading screen (A9). Check: measure again the same way as set 412 (Fight press PC 202–757 ms, web 385 ms; web start ~9 s blocked).
- [ ] **D3 Sound:** music, battle, buttons, volume; about 15 sounds first. NEW scope, no audio code exists. Every file: source + licence + owner OK (HARD RULE 9 ②). Web playback has no AudioEffects.
- [ ] **D4 Full English:** 219 of 444 texts missing + Thai text inside shop.gd, runrunes.gd, save.gd, validate.gd. Core returns message key + values, the screen translates → both cores + golden files. **The key + values part moves to C1 (owner 28 Dec, plan-set414 2.1); D4 = the English only.** B26 is part of it.
- [ ] **D5 Web-only bugs:** "turn the phone" notice shows boxes (cause not proven) · quit button on the web (B15, if not done in C3).
- [ ] **D6** skill godot-release → zip → the owner uploads.
Not in the owner's list, can ride along: lighter shop screen (review item 5).

## To ask
1. D3 + D4 details before their own sets: who picks the sounds and where they come from · who writes the English texts · old runs after a value update = continue or restart (D1).
