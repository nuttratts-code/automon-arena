# Automon Arena handoff (English · updated 9 Dec 2026 set 339u-detail r4r · instructions V6.7)
Read by Claude every new chat. Keep ≤ 1 screen: Relay = newest 2 sets + open WIP sets (set 211 B1), trim at every close-out; move finished items to claude/archive/ (full pre-trim copy: archive/handoff-2026-10-30-full.md). User gets a Thai summary in chat at the end of each task set.

## Relay (two accounts take turns — rules in claude/workflow/relay.md · full pre-trim block: archive/relay/relay-2026-10-31.md)
- 🔒 set 339u-detail r4r · E2 (prep.gd render() skips tribe row / odds / stage-unit rebuild when unchanged) · files/areas: SAMPLE automon-scratch/s342h/g scripts/ui/prep.gd + tools/card3d_test probes · claude/preview-set339/s339u-detail/r4/ (PC, 9 Dec)
- **339u-detail r4r (9 Dec, PC · OPEN · SAMPLE s342h/g only · no gate/publish · values same):** tap twitch: fill() skip + panel keeps its card (D1) + panel builds over frames (E1) → worst frame ≈ 205 → 73 ms, look same. Owner: still twitches → **next E2** (render() skips tribe row / odds / stage units when unchanged) + re-measure. Tribe A1/B1/C1 sheets wait. Notes r4/notes.md "r4r cont."
- **Set 339 OPEN (4 Dec, PC · WIP claude/r38-port-325 f388ceff · worktree automon-scratch/r38port · no gate/publish · values unchanged):** whole gui327 shop look → r38port, steps 1–7 done (339d–339k). **Next:** sample rounds in s342h/g (newest = 339p line) → ask owner to carry into r38port → step 8 look round → step 9 merge (round-box mocks dropped 339l r2). Full rounds: archive/relay/relay-2026-12-07-s342.md.
- Sets 326–338 (shop sample loop: card frames, chips, part scenes, plate recipe; 338 master frames → plan-set339) → archive/relay/relay-2026-12-03-shop.md · recipe claude/preview-set337/notes.md.
- **Set 325 WIP (30 Nov, PC · claude/r38-port-325 8f279dd0 · worktree automon-scratch/r38port · no gate/publish):** steps 1–7 done; next plan-set325.md step 8 (owner look round) → step 9 merge-code. Full line: archive/relay/relay-2026-12-07-s342.md (bottom).
- **Sets 238 + 239 (15–17 Nov · SAMPLE automon-scratch/g v47 · OPEN, parked):** r38 = the arena (set 318 A1); v47 prep zoom D1 OK → ทำจริง at the r38 port (owner order only). Full line: archive/relay/relay-2026-12-07-s342.md (bottom).
- **บาลานซ์: เสร็จแล้ว** (HARD RULE 4 reads this line; set to "กำลังปรับ" while the user is tuning → no import, no measure)
- Parked: set 216/217 samples + hub tablet sets 305/308 (branch claude/hub-tablet) → full line archive/relay/relay-2026-12-07-s342.md (bottom).
- Open decisions (details: claude/reviews.md + archive/handoff-trim-2026-11-10.md): game-log parked items (feeling tap, build label) · rune names left = later at the Godot rune port (set 251) · legend rune idea "merge to Lv3 → +1 copy" (set 137, needs design options).
- Older relay entries → claude/archive/relay/ (file names give the sets; newest = relay-2026-12-07-s342.md); the full index line → archive/handoff-trim-2026-11-30.md.
- Parked (ask first): user may re-edit stage runes (wait for AMCFG1 paste) · config/main cleared set 172 (rev 58).
- Publish (current): **game v132 (set 188 GATE PASS main ca5dd84, CI green run 896) · balance room v202 (set 285 renumber · GATE PASS f92e521, CI green run 958) · check v98 (set 175b main 414d4a4, CI run 863 green on attempt 2) · runlog viewer v2**; older publish history: archive/relay/. config/main.rev +1 per 💾; Claude writes must bump rev + savedAt or the page won't load them. Always `Artifact read` the Links URL first; publish directly if writer, else "publish pending" + paste-message (workflow/relay.md).
- User-side todo: game v132: play 1–2 runs, open Log → กด คัดลอกรหัส 60 รันล่าสุด → paste in Balance Room ดูผล → ผู้เล่นจริง → นับ (new runs show matches/wins; older runs only buys/sells) · still from set 185: first enemy team should vary · nothing to set back in the Balance Room.

## State (durable facts only — history in archive)
- Web-game-era details (import path, run journal, run-log viewer, t-skill-calc tests) → archive/handoff-trim-2026-11-19.md (set 250 O1).
- `healHitUp` used by PT-8 (+10 back-row spirits per hit) and PT-6 (+5 self / random ally), no per-match cap (review 2026-11-06-playtest B1) — user 6 Nov: keep, no cap (do not re-propose).
- Closed by user, **do not re-propose**: HL-7 uncapped atk-from-armor spike (set 93, keep as is) · SF-6 stealShock loop + overkill in "dealt" metric (kept as is, 27–28 Oct) · Jules (cancelled 28 Oct).
- Cross-account: the 2nd account cannot read Balance Room db (`ideas`, `results/latest` → not found) → values and ideas reach Claude only through the AMCFG1 paste.

## Pending bundle ("งานรอรวม")
- claude/workflow/gemini.md: model `gemini-3.8-flash-high` is gone from agy (6 Dec: only "Gemini 4 Hydrogen (Low/Medium/High/XHigh)"); set 342f used `--model "Gemini 4 Hydrogen (High)"` → update the default line (owner OK first).
- **Mid-December (set 250 T2; dates set 304 X1: 4 / 14 / 21 Dec):** if plan-godot-migration step 8 (3D scene) is not done → warn the owner: itch.io (step 9) is part of the 31 Dec MVP1.5 target; the build from set 203 can go up as a Draft.
- **Next code set (needs CI, set 318):** commit `godot/tools/idle_preview/idle_preview.gd.uid` (untracked by 543326aa; every other .gd has its .uid in git — set 340 D1) · tests.yml comments — "repo private" (it is public until release prep, set 253) + "build the 3 pages" → 4 · art/library binary types (*.jpeg *.mp4 *.gif *.webm *.mov) missing in .gitattributes · `godot/local_standins/` line in .gitignore + export excludes before that folder exists (security.md, plan-set236 step 5) · code comments that drift (shop.js:213 leftover gold · rules.js "(PT-7)" on reflectDebuffMaxPct · battle.js:993 "(WN-5)"). · tools/asset-hub code comments (app.js:2333, check.js:252/286, style.css:488, tests/e2e_steps.py, e2e_sketch.py) point at claude/plan-set313.md + plan-hub-derek-steps.md → now claude/archive/ (set 318 chat 3).

## Doc versions
combat-rules V7.7 · tribe-rules V2.3 · shop-merge-rules V12.9 · build-plan V1.62 · instructions V6.7 · ops-rules v1.4 · pending V1.5 · workflow V1.30 (publish V1.35 · measure V1.33 · botteams V1.30 · balance-import V1.39 · setup V1.33 · relay V1.10 · ui V1.10 · ui-patterns V2.8 · security V1.10 · gdscript V1.5 · art-look-ref V1.3 · asset-3d-ref V1.1 · char-idle-ref V1.0 · replies V1.0 · art-style V3.0 · data-format V1.23) · backlog V2.4 · reviews V2.1 · budget-notes V1.2 · measure-log V1.7 · characters.csv 28 Nov (set 285 IDs) (instructions history: archive/handoff-trim-2026-11-10.md)

## Links (update existing, never create new · game/balance room/check = main account · runlog viewer = 2nd account)
- game https://claude.ai/artifact/2HnrsoguqeWpBAj7BjxqDL · balance room https://claude.ai/artifact/6hWvgNcKtQmSmvWg4xrgdq (db: config/main ui/main ideas skillPicks results/latest simTeams) · check https://claude.ai/artifact/WTPqFrsDWwoifmdX3ZCJSC · runlog viewer (set 110, owned by the 2nd account — republish from that account; ARUN1 paste only, no db) https://claude.ai/artifact/4tUV1rUXepLJVCciniqUvq

## File index
- Rules (Thai, user reads): combat-rules (C) · tribe-rules (T) · shop-merge-rules (S) · build-plan · stats characters.csv (real source src/core/characters.js · read rows only)
- ops-rules.md · workflow.md index → workflow/{setup,publish,measure,botteams,balance-import,data-format}.md · pending.md · backlog.md · budget-notes.md · measure-log.md · archive/ (README = index) · instructions.md (Thai copy for user, never open)
- Code: `cd src && node tools/bootstrap.mjs setup` (build + tests). Balance Room = shell `src/lab/balance.template.html` + fragments `src/lab/balance/` (README = map); never read built HTML (~320 KB). Match tab = `js/50-match-analysis.js` + `js/51-match-units.js`.
- Tests: merge/publish gate `cd src && node tools/bootstrap.mjs gate` (~4 min, run in background; GitHub Actions runs the same gate on every push to main that changes code) · `final` only when a balance measure is needed.
