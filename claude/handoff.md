# Automon Arena handoff (English · updated 16 Dec 2026 set 364h · instructions V6.9)
Read by Claude every new chat. Keep ≤ 1 screen: Relay = newest 2 sets + open WIP sets (set 211 B1), trim at every close-out; move finished items to claude/archive/ (full pre-trim copy: archive/handoff-2026-10-30-full.md). User gets a Thai summary in chat at the end of each task set.

## Relay (two accounts take turns — rules in claude/workflow/relay.md · full pre-trim block: archive/relay/relay-2026-10-31.md)
- 🔒 set 369b · hallmark: owner decides 12 [CLASH] + picks [GAME]/[TOOL]/[PROCESS] → ui-patterns.md · files/areas: claude/ui-patterns.md, claude/review-2026-12-16-hallmark.md, claude/handoff.md (trim) (docs only)
- 🔒 set 361c · HL-1 form-3 idle re-gen (PixelLab) · files/areas: art/hub/hub.json (HL-1 idle3 brief), claude/preview-set258/ (untracked review)
- **Set 369 (16 Dec, PC · DONE · docs only → main · values same):** hallmark (Nutlope, MIT) studied: ui-patterns V2.11 (+15 §4 tells, §5 step 9); full 279-point list + audit of hub/Balance Room in claude/review-2026-12-16-hallmark.md. **Next (new chat):** owner K2 = decide 12 clashes one by one, then more picks.
- **Set 368 (16 Dec, PC · OPEN · docs only → main · values same):** CCGS (Donchitos, MIT, abc0de79) vs our workflow, 4 sonnet subagents (owner A1) → claude/review-2026-12-16-ccgs.md: 6-part table + owner picks (16 ideas). **Next 368b:** docs picks (list in the review) · 2d via rule-change · **368c:** hooks 5a/5d + settings deny list 5b on a branch.
- **Set 367/367b (16 Dec, PC · DONE · docs only → main · values same):** gdscript.md V1.7 §6 4.7.2 class reference + V1.8 §9 engine 4.5–4.7 changes (via Donchitos CCGS, ideas only). Set 364 (hub cut-out mode, af778581, GATE PASS) → archive; its code review + both-panels canvas still open → archive/relay/relay-2026-12-10-s343.md (bottom).
- **Set 361b (16 Dec, PC · OPEN · no branch · values same):** colour lock + HL-1 head freeze → owner not OK. **Next:** HL-1 NEW form-3 idle (no breathing · head+body rise/fall gently · tail wags) → Thai idle3 brief → owner ticks → `pixellab_idle.py run HL-1 --form 3` → GIF → OK → hub. Full line: archive/relay/relay-2026-12-10-s343.md (bottom).
- **Set 356b (15 Dec, PC · OPEN · WIP claude/hub-brief-left c99b63d8):** briefs under the icon box; hub suites hide/pxcheck/form3/cards/pick/set355 FAIL, cause unknown. **Next:** find-cause vs main → gate → merge → home copy → HL-1…8 form-1 idles. Full line: archive (bottom).
- **Set 353 (14 Dec, PC · OPEN · WIP claude/b3-ids c08649e2 · GATE: PASS):** B3 names not ids in 8 messages. **Next 353e:** cause of the full Godot run stalling after bot.jsonl → merge-code step 5. Full line: archive (bottom).
- **Set 350 (12 Dec, OPEN):** GPT plays a copy of s342h/g → battle-screen redesign. **Next:** guards → trial → security exception → run. Full line: archive (bottom).
- **Set 308c (11 Dec, OPEN · branch claude/hub-tablet f2107aa8):** Pixel Tablet Artifact 1796923755-9036. **Owner todo:** try it on the tablet → 308d feedback round.
- **Set 346 (10 Dec, OPEN · claude/plan-set346.md):** runes shown as food. **Owner todo:** rename 51 runes in the Balance Room → 💾. **Next:** plan step 1 (db → cfgdiff) + step 2.
- **Set 339 (4 Dec, OPEN · WIP claude/r38-port-325 f388ceff · worktree automon-scratch/r38port):** gui327 shop look → r38port, steps 1–7 done. **Next:** sample rounds in s342h/g → carry into r38port on owner order → step 8 look round → step 9 merge. Full rounds: archive/relay/relay-2026-12-07-s342.md.
- **บาลานซ์: เสร็จแล้ว** (HARD RULE 4 reads this line; set to "กำลังปรับ" while the user is tuning → no import, no measure)
- Parked: sets 347 r8l · 325 (→ 339) · 238+239 · 216/217 · hub tablet 305/308 → archive/relay/relay-2026-12-07-s342.md + relay-2026-12-10-s343.md (bottom).
- Open decisions (details: claude/reviews.md + archive/handoff-trim-2026-11-10.md): game-log parked items (feeling tap, build label) · rune names → set 346 step 1 (food names, owner in the Balance Room) · legend rune idea "merge to Lv3 → +1 copy" (set 137, needs design options).
- Older relay entries → claude/archive/relay/ (newest = relay-2026-12-10-s343.md); index line → archive/handoff-trim-2026-11-30.md.
- Publish (current): **game v132 (set 188 GATE PASS main ca5dd84, CI green run 896) · balance room v202 (set 285 renumber · GATE PASS f92e521, CI green run 958) · check v98 (set 175b main 414d4a4, CI run 863 green on attempt 2) · runlog viewer v2**; older publish history: archive/relay/. config/main.rev +1 per 💾; Claude writes must bump rev + savedAt or the page won't load them. Always `Artifact read` the Links URL first; publish directly if writer, else "publish pending" + paste-message (workflow/relay.md).
- User-side todo: ★ B1–B6 in the hub (set 349f) · game v132: play 1–2 runs → Log → copy last 60 runs → Balance Room ดูผล → ผู้เล่นจริง → นับ · set 185: first enemy team should vary.

## State (durable facts only — history in archive)
- Web-game-era details (import path, run journal, run-log viewer, t-skill-calc tests) → archive/handoff-trim-2026-11-19.md (set 250 O1).
- `healHitUp` used by PT-8 (+10 back-row spirits per hit) and PT-6 (+5 self / random ally), no per-match cap (review 2026-11-06-playtest B1) — user 6 Nov: keep, no cap (do not re-propose).
- Closed by user, **do not re-propose**: HL-7 uncapped atk-from-armor spike (set 93, keep as is) · SF-6 stealShock loop + overkill in "dealt" metric (kept as is, 27–28 Oct) · Jules (cancelled 28 Oct).
- Cross-account (set 345b, tested 10 Dec): the 2nd account is an invited Editor of game / Balance Room / check → both accounts publish them and read the Balance Room db (config, ideas); AMCFG1 paste only if a db read fails. Runlog viewer = the 2nd account's private page (main account cannot open it, owner B1: leave). Per-account settings the other account must mirror by hand: plugin frontend-design, connectors off (set 306).

## Pending bundle ("งานรอรวม")
- **Hallmark review (set 369, owner K2):** claude/review-2026-12-16-hallmark.md — next: 12 [CLASH] lines one by one, then picks from [GAME]/[TOOL]/[PROCESS]; audit fixes to do when those files are open: hub faint text + field edges (app.js/style.css) · Balance Room disabled = opacity only, two sticky tops, emoji buttons (💾 ripple).
- **Hub colour spotlight + replace colour (owner 15 Dec A1 B1 C1 D1):** after set 356 merges (same app.js). Full spec: archive/relay/relay-2026-12-10-s343.md (bottom).
- **Uncommitted owner hub data (set 355b):** home hub.json rev 3494 (16 Dec) + stillpicks, library INDEX, new stills; automon-scratch/main had rev 2542; main = rev 2397. Docs pushes use the clean docs folder until the owner decides.
- **UX/UI U1–U15 (set 353 play-test, owner 14 Dec: noted):** claude/preview-set353/findings.md (home, untracked); after 353e owner picks → ui-preview.
- **Ids on Godot screens (set 353d C1):** unit_card.gd:54 header · live.gd:103 detail title · run_end.gd:231 end_unit · run_end.gd:289 history still show ids → fix with the screen rounds / after the r38port merge (r38port rewrote run_end.gd).
- **Weekly review (owner 15 Dec J2 K2):** propose our own "cut" skill (fixed cut order, Keep list, freeze ≈ 17 Jan). Full line: archive (bottom).
- **Set 362 StyleBox trial (owner 15 Dec, not started):** Fancy StyleBoxes v1.3.5 (MIT) in an outside sample automon-scratch/s362-stylebox, one card frame vs painted plate, ×3 shot. Full line: archive (bottom).
- **Mid-January 2027 (set 344 E2):** if plan-godot-migration step 8 (3D scene) is not done → warn the owner; itch.io Draft 21 Jan 2027 (set 345 A1), MVP1.5 target 31 Jan 2027.

## Doc versions
combat-rules V7.7 · tribe-rules V2.3 · shop-merge-rules V12.9 · build-plan V1.63 · instructions V6.8 · ops-rules v1.4 · pending V1.5 · workflow V1.30 (publish V1.35 · measure V1.33 · botteams V1.30 · balance-import V1.39 · setup V1.33 · relay V1.11 · ui V1.10 · ui-patterns V2.8 · security V1.10 · gdscript V1.5 · art-look-ref V1.3 · asset-3d-ref V1.1 · char-idle-ref V1.0 · replies V1.0 · art-style V3.0 · data-format V1.23) · backlog V2.4 · reviews V2.1 · budget-notes V1.2 · measure-log V1.7 · characters.csv 28 Nov (set 285 IDs) (instructions history: archive/handoff-trim-2026-11-10.md)

## Links (update existing, never create new · game/balance room/check = main account, 2nd account = Editor · runlog viewer = 2nd account only)
- game https://claude.ai/artifact/2HnrsoguqeWpBAj7BjxqDL · balance room https://claude.ai/artifact/6hWvgNcKtQmSmvWg4xrgdq (db: config/main ui/main ideas skillPicks results/latest simTeams) · check https://claude.ai/artifact/WTPqFrsDWwoifmdX3ZCJSC · runlog viewer (set 110, the 2nd account's private page — only that account opens or republishes it; ARUN1 paste only, no db) https://claude.ai/artifact/4tUV1rUXepLJVCciniqUvq

## File index
- Rules (Thai, user reads): combat-rules (C) · tribe-rules (T) · shop-merge-rules (S) · build-plan · stats characters.csv (real source src/core/characters.js · read rows only)
- ops-rules.md · workflow.md index → workflow/{setup,publish,measure,botteams,balance-import,data-format}.md · pending.md · backlog.md · budget-notes.md · measure-log.md · archive/ (README = index) · instructions.md (Thai copy for user, never open)
- Code: `cd src && node tools/bootstrap.mjs setup` (build + tests). Balance Room = shell `src/lab/balance.template.html` + fragments `src/lab/balance/` (README = map); never read built HTML (~320 KB). Match tab = `js/50-match-analysis.js` + `js/51-match-units.js`.
- Tests: merge/publish gate `cd src && node tools/bootstrap.mjs gate` (~4 min, run in background; GitHub Actions runs the same gate on every push to main that changes code) · `final` only when a balance measure is needed.
