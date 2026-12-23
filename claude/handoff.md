# Automon Arena handoff (English · updated 21 Dec 2026 set 353e · instructions V7.0)
Read by Claude every new chat. ≤ 1 screen (< 9 KB): Relay = newest 2 sets + open WIP sets (set 211 B1), trimmed at every close-out; finished items → claude/archive/.

## Relay (two accounts take turns — rules in claude/workflow/relay.md · full pre-trim block: archive/relay/relay-2026-10-31.md)
- 🔒 set 339zzd · bench 5 → 6 in the sample game (owner E1 · F2 old saves dropped) · files/areas: s339zp/g + s342h/g only (data/game.json shop.bench, tests)
- **Set 402 (22 Dec, PC · COMPLETE WITH NOTES · docs on main only · no gate/values/publish):** TFT techniques, claude/research-set402-tft.md section L. Picked: spots 1, 3, 4, 5 = A1 · spot 2 keep. Notes: claude/preview-set402/{s402d-1,s402e-3,s402e-2,s402f-4,s402g-5}. **Ported in 339zo (WIP branch, not on main).**
- **Set 401 (22 Dec, PC · COMPLETE WITH NOTES · claude/win-main-guard-401 → main 04d76d51 · GATE: PASS (tests 351/351 · ui_smoke 344/344 ×2) · CI ✓ green (gate · godot · godot-web) · ripple ✓ · regression test ✓ (seen failing) · review: diff read by hand, code-review skill ไม่ได้ตรวจ (chat ≥ 200k) · values same · no publish):** 7 CLI tools (cfgdiff, cfgcode, apply-stage, golden-save check, measure, formula, bossref) did nothing or crashed on Windows, now run; bossref not run live (25–30 min). Set 398b port notes (goldens, r38port stage3d frame 1): archive (bottom).
- **Do not re-propose (owner 21 Dec):** form-1 icons (that look is no longer used) · idle FX rounds (set 396 B1) · new boss stills (all six have one in the hub, ★ B1 B5; the owner uses the hub ones, fixes later; none has an idle).
- **Set 368/368b/368c (16 Dec, PC · OPEN · docs + .claude only · values same):** CCGS review → claude/review-2026-12-16-ccgs.md (368b docs picks, 368c hooks: read guard · toast · deny/ask list, main a6d9deae · COMPLETE WITH NOTES: toast on screen + rm -rf ask not seen live). **2d PARKED** (owner: hub first) — vertical slice via rule-change. Full line: archive (bottom).
- **Set 350 (12 Dec, OPEN):** GPT plays a copy of s342h/g → battle-screen redesign. **Next:** guards → trial → security exception → run. Full line: archive (bottom).
- **Set 308c (11 Dec, OPEN · branch claude/hub-tablet f2107aa8):** Pixel Tablet Artifact 1796923755-9036. **Owner todo:** try it on the tablet → 308d feedback round.
- **Set 346 (10 Dec, OPEN · claude/plan-set346.md):** runes shown as food. **Owner todo:** rename 51 runes in the Balance Room → 💾. **Next:** plan step 1 (db → cfgdiff) + step 2.
- **Set 339 (4 Dec, OPEN · WIP claude/r38-port-325 7776ba4e · worktree automon-scratch/r38port):** gui327 shop look → game. **Owner 22 Dec: ONE PAGE AT A TIME, other pages untouched until their turn; merge only after all pages are OK. Page work goes on in the newest sample s342h/g (test copy s339zp/g); r38port rests.** Shop page OK up to 339zza (owner 23 Dec). **339zzc (23 Dec, COMPLETE WITH NOTES · sample only · no gate/values/publish):** ★★★ card = form 3 in panel + bench + drag, dark shape until unlocked, new user://forms.json; tests 44/44 → claude/preview-set339/s339zzc/notes.md. **Owner todo:** look at it in Godot (s342h/g). **Owner: phone screens skipped ("ยังไม่ใช้") until the owner asks.** **Next (339zzd):** owner's look → 3 open questions of 339zza (12 windows split · รูน → อาหาร · English) → windows page (pop.gd + popups.gd, 12 windows, sample first: s339zw/notes.md "Next" 2 + 3) → port (also src/core/shop.js 308 + 309 texts + golden, 8 offer texts in src/game/run) → 8x-h → step 9 (gate). Older rounds: archive (bottom).
- **บาลานซ์: เสร็จแล้ว** (HARD RULE 4 reads this line; set to "กำลังปรับ" while the user is tuning → no import, no measure)
- Parked: sets 325 (→ 339) · 238+239 · 216/217 · hub tablet 305/308 → archive/relay/relay-2026-12-07-s342.md + relay-2026-12-10-s343.md (bottom).
- Open decisions (details: claude/reviews.md + archive/handoff-trim-2026-11-10.md): game-log parked items (feeling tap, build label) · rune names → set 346 step 1 (food names, owner in the Balance Room) · legend rune idea "merge to Lv3 → +1 copy" (set 137, needs design options).
- Older relay entries → claude/archive/relay/ (newest = relay-2026-12-10-s343.md); index line → archive/handoff-trim-2026-11-30.md.
- Publish (current): **game v132 (ca5dd84) · balance room v202 (f92e521) · check v98 (414d4a4) · runlog viewer v2** (gate/CI history: archive/relay/). config/main.rev +1 per 💾; Claude writes must bump rev + savedAt or the page won't load them. Always `Artifact read` the Links URL first; publish directly if writer, else "publish pending" + paste-message (workflow/relay.md).
- User-side todo: game v132: play 1–2 runs → Log → copy last 60 runs → Balance Room ดูผล → ผู้เล่นจริง → นับ · set 185: first enemy team should vary.

## State (durable facts only — history in archive)
- Web-game-era details (import path, run journal, run-log viewer, t-skill-calc tests) → archive/handoff-trim-2026-11-19.md (set 250 O1).
- Closed by the user, **do not re-propose** (web-game era): healHitUp no cap · HL-7 atk-from-armor spike · SF-6 stealShock loop · Jules → archive/relay/relay-2026-12-10-s343.md (bottom, set 369b trim).
- Cross-account (set 345b): the 2nd account is an invited Editor of game / Balance Room / check (publish + db read both sides; AMCFG1 paste only if a db read fails). Runlog viewer = 2nd account only. Mirror by hand: plugin frontend-design, connectors off (set 306).

## Pending bundle ("งานรอรวม")
- **Character information page (owner 23 Dec, set 339zzb: noted for later, do not start):** one new page, each creature's forms + details; form 3 stays hidden until unlocked, same unlock record as the detail panel (app.gd `forms_file`, built 339zzc). New page = rule-change + ui-preview first.
- **Hallmark follow-ups (set 369b):** Fight cyan glow edge (#6fe0ff) still in built samples (s342h/g, r38port) → drop at the next shop sample round (ui-patterns DO 39) · hub/Balance Room audit fixes when those files are open (list in the review file header) (close-out 31 Dec countdown fixed set 368c).
- **UX/UI U1–U15 (set 353 play-test, owner 14 Dec: noted):** claude/preview-set353/findings.md (home, untracked); 353e done → owner picks → ui-preview.
- **Ids on Godot screens (set 353d C1):** unit_card.gd:54 header · live.gd:103 detail title · run_end.gd:231 end_unit · run_end.gd:289 history still show ids → fix with the screen rounds / after the r38port merge (r38port rewrote run_end.gd).
- **Set 362 StyleBox trial (owner 15 Dec, not started):** Fancy StyleBoxes (MIT) in an outside sample, one card frame vs painted plate. Full line: archive (bottom).
- **Mid-January 2027 (set 344 E2):** if plan-godot-migration step 8 (3D scene) is not done → warn the owner; itch.io Draft 21 Jan 2027 (set 345 A1), MVP1.5 target 31 Jan 2027.

## Doc versions
combat-rules V7.7 · tribe-rules V2.3 · shop-merge-rules V12.9 · build-plan V1.64 · instructions V7.0 · ops-rules v1.4 · pending V1.5 · workflow V1.30 (publish V1.35 · measure V1.33 · botteams V1.30 · balance-import V1.39 · setup V1.33 · relay V1.13 · ui V1.13 · ui-patterns V2.13 · security V1.11 · gdscript V1.12 · art-look-ref V1.3 · asset-3d-ref V1.1 · char-idle-ref V1.0 · replies V1.1 · art-style V4.3 · data-format V1.23) · backlog V2.4 · reviews V2.3 · budget-notes V1.2 · measure-log V1.7 · characters.csv 28 Nov (set 285 IDs)

## Links (update existing, never create new · game/balance room/check = main account, 2nd account = Editor · runlog viewer = 2nd account only)
- game https://claude.ai/artifact/2HnrsoguqeWpBAj7BjxqDL · balance room https://claude.ai/artifact/6hWvgNcKtQmSmvWg4xrgdq (db: config/main ui/main ideas skillPicks results/latest simTeams) · check https://claude.ai/artifact/WTPqFrsDWwoifmdX3ZCJSC · runlog viewer (set 110, the 2nd account's private page — only that account opens or republishes it; ARUN1 paste only, no db) https://claude.ai/artifact/4tUV1rUXepLJVCciniqUvq

## File index
- Rules (Thai, user reads): combat-rules (C) · tribe-rules (T) · shop-merge-rules (S) · build-plan · stats characters.csv (real source src/core/characters.js · read rows only)
- ops-rules.md · workflow.md index → workflow/{setup,publish,measure,botteams,balance-import,data-format}.md · pending.md · backlog.md · budget-notes.md · measure-log.md · archive/ (README = index) · instructions.md (Thai copy for user, never open)
- Code: `cd src && node tools/bootstrap.mjs setup` (build + tests). Balance Room = shell `src/lab/balance.template.html` + fragments `src/lab/balance/` (README = map); never read built HTML (~320 KB).
- Tests: merge/publish gate `cd src && node tools/bootstrap.mjs gate` (~4 min, run in background; GitHub Actions runs the same gate on every push to main that changes code) · `final` only when a balance measure is needed.
