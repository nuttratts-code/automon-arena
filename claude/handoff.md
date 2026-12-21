# Automon Arena handoff (English · updated 21 Dec 2026 set 397 · instructions V7.0)
Read by Claude every new chat. ≤ 1 screen (< 9 KB): Relay = newest 2 sets + open WIP sets (set 211 B1), trimmed at every close-out; finished items → claude/archive/.

## Relay (two accounts take turns — rules in claude/workflow/relay.md · full pre-trim block: archive/relay/relay-2026-10-31.md)
- 🔒 set 399 · merge claude/hub-warn-399 → main · files/areas: tools/asset-hub, handoff.md
- **Set 400 (21 Dec, PC · COMPLETE · docs only → main · values same · ripple: CLAUDE.md Token saving only; Thai instructions.md follows at the next weekly review, set 220):** reading limits: > ~30k tokens of reading → propose a cheaper-model subagent first · each read command ≤ ~3k tokens. **Next weekly review:** did chats > 200k drop (was 23 %)?
- **Set 399 (21 Dec, PC · OPEN · WIP claude/hub-warn-399 8a8b0c0c · worktree automon-scratch/hub399 · values same · no publish):** hub warnings built (owner A1 B1 C1; README of the hub): cut work not baked → question on save · ★ frames older than the still → bar + badge + button. Hub tests 21/21 suites + check_unit 45/45 · setup 348/348 · review ✓ · UI: design skill ✓ · shots 1600/1100/390 ✓ · critique ✓. Gate: ไม่ได้ตรวจ (chat ≥ 200k). **Next (owner ordered the merge 21 Dec, no need to ask):** merge-code step 2 → setup → gate → merge → CI → home folder ff, owner reloads the hub page.
- **Set 398 (21 Dec, PC · OPEN · no branch · nothing fixed yet · values same):** cause of the 12/36 failing ui tests in s342h/g found, no game bug: 10 tests still check old screens the owner replaced (sets 339s–347) · 1 dev note `_note` in data/ui_en.json · 1 (bench count) runs outside a scene tree. Proof + patched tests: automon-scratch/s342h/s398 (`test_ui_p.gd`; run `init_p.gd` with -s → 11/12 ok, bench ok only in a live tree; the live runner breaks prep_layout_scene + stage3d, so keep run.gd). **Next (after the owner's yes):** patch tests/test_ui.gd, drop `_note`, tree guards in bench_hand.gd `_process`/`_menu_open`; owner picks: move the 12 Slots markers in arena_r38.tscn to slot_pos (0.5–1.4 off, hidden in game) or drop that check. The owner's editor is open on s342h/g. **At the port:** r38port stage3d.gd + its test still hold frame 1 three times (set 396).
- **Do not re-propose (owner 21 Dec):** form-1 icons (that look is no longer used) · idle FX rounds (set 396 B1) · new boss stills (all six have one in the hub, ★ B1 B5; the owner uses the hub ones, fixes later; none has an idle).
- **Set 397 (21 Dec, PC · COMPLETE WITH NOTES · docs + .claude config only → main · no gate/publish · ripple ✓ · values same):** weekly review 10–21 Dec, picks A1 B1 C3 D2 E1 F1 G1 → claude/archive/reviews/review-2026-12-21-weekly.md. Hub starts with Windows (login task `Automon Hub`; a real log-on: ไม่ได้ตรวจ) · 20 merged worktrees removed. Experiment: next review counts "เปิด hub / หลุด" (was 12 in 9 days, target ≤ 1). **Next:** pending bundle (hub warnings) or an open set below.
- **Set 368/368b/368c (16 Dec, PC · OPEN · docs + .claude only · values same):** CCGS review → claude/review-2026-12-16-ccgs.md (368b docs picks, 368c hooks: read guard · toast · deny/ask list, main a6d9deae · COMPLETE WITH NOTES: toast on screen + rm -rf ask not seen live). **2d PARKED** (owner: hub first) — vertical slice via rule-change. Full line: archive (bottom).
- **Set 353 (14 Dec, PC · OPEN · WIP claude/b3-ids c08649e2 · GATE: PASS):** B3 names not ids in 8 messages. **Next 353e:** cause of the full Godot run stalling after bot.jsonl → merge-code step 5. Full line: archive (bottom).
- **Set 350 (12 Dec, OPEN):** GPT plays a copy of s342h/g → battle-screen redesign. **Next:** guards → trial → security exception → run. Full line: archive (bottom).
- **Set 308c (11 Dec, OPEN · branch claude/hub-tablet f2107aa8):** Pixel Tablet Artifact 1796923755-9036. **Owner todo:** try it on the tablet → 308d feedback round.
- **Set 346 (10 Dec, OPEN · claude/plan-set346.md):** runes shown as food. **Owner todo:** rename 51 runes in the Balance Room → 💾. **Next:** plan step 1 (db → cfgdiff) + step 2.
- **Set 339 (4 Dec, OPEN · WIP claude/r38-port-325 f388ceff · worktree automon-scratch/r38port):** gui327 shop look → r38port, steps 1–7 done. **Next:** sample rounds in s342h/g → port on owner order → step 8 → 9 merge. Full line: archive (bottom).
- **บาลานซ์: เสร็จแล้ว** (HARD RULE 4 reads this line; set to "กำลังปรับ" while the user is tuning → no import, no measure)
- Parked: sets 347 r8l · 325 (→ 339) · 238+239 · 216/217 · hub tablet 305/308 → archive/relay/relay-2026-12-07-s342.md + relay-2026-12-10-s343.md (bottom).
- Open decisions (details: claude/reviews.md + archive/handoff-trim-2026-11-10.md): game-log parked items (feeling tap, build label) · rune names → set 346 step 1 (food names, owner in the Balance Room) · legend rune idea "merge to Lv3 → +1 copy" (set 137, needs design options).
- Older relay entries → claude/archive/relay/ (newest = relay-2026-12-10-s343.md); index line → archive/handoff-trim-2026-11-30.md.
- Publish (current): **game v132 (ca5dd84) · balance room v202 (f92e521) · check v98 (414d4a4) · runlog viewer v2** (gate/CI history: archive/relay/). config/main.rev +1 per 💾; Claude writes must bump rev + savedAt or the page won't load them. Always `Artifact read` the Links URL first; publish directly if writer, else "publish pending" + paste-message (workflow/relay.md).
- User-side todo: game v132: play 1–2 runs → Log → copy last 60 runs → Balance Room ดูผล → ผู้เล่นจริง → นับ · set 185: first enemy team should vary.

## State (durable facts only — history in archive)
- Web-game-era details (import path, run journal, run-log viewer, t-skill-calc tests) → archive/handoff-trim-2026-11-19.md (set 250 O1).
- Closed by the user, **do not re-propose** (web-game era): healHitUp no cap · HL-7 atk-from-armor spike · SF-6 stealShock loop · Jules → archive/relay/relay-2026-12-10-s343.md (bottom, set 369b trim).
- Cross-account (set 345b): the 2nd account is an invited Editor of game / Balance Room / check (publish + db read both sides; AMCFG1 paste only if a db read fails). Runlog viewer = 2nd account only. Mirror by hand: plugin frontend-design, connectors off (set 306).

## Pending bundle ("งานรอรวม")
- **Hub warnings (owner set 397 F1):** built in set 399, waits for the merge → delete this line then.
- **Hallmark follow-ups (set 369b):** Fight cyan glow edge (#6fe0ff) still in built samples (s342h/g, r38port) → drop at the next shop sample round (ui-patterns DO 39) · hub/Balance Room audit fixes when those files are open (list in the review file header) (close-out 31 Dec countdown fixed set 368c).
- **UX/UI U1–U15 (set 353 play-test, owner 14 Dec: noted):** claude/preview-set353/findings.md (home, untracked); after 353e owner picks → ui-preview.
- **Ids on Godot screens (set 353d C1):** unit_card.gd:54 header · live.gd:103 detail title · run_end.gd:231 end_unit · run_end.gd:289 history still show ids → fix with the screen rounds / after the r38port merge (r38port rewrote run_end.gd).
- **Set 362 StyleBox trial (owner 15 Dec, not started):** Fancy StyleBoxes (MIT) in an outside sample, one card frame vs painted plate. Full line: archive (bottom).
- **Mid-January 2027 (set 344 E2):** if plan-godot-migration step 8 (3D scene) is not done → warn the owner; itch.io Draft 21 Jan 2027 (set 345 A1), MVP1.5 target 31 Jan 2027.

## Doc versions
combat-rules V7.7 · tribe-rules V2.3 · shop-merge-rules V12.9 · build-plan V1.64 · instructions V7.0 · ops-rules v1.4 · pending V1.5 · workflow V1.30 (publish V1.35 · measure V1.33 · botteams V1.30 · balance-import V1.39 · setup V1.33 · relay V1.13 · ui V1.13 · ui-patterns V2.12 · security V1.11 · gdscript V1.9 · art-look-ref V1.3 · asset-3d-ref V1.1 · char-idle-ref V1.0 · replies V1.1 · art-style V4.0 · data-format V1.23) · backlog V2.4 · reviews V2.3 · budget-notes V1.2 · measure-log V1.7 · characters.csv 28 Nov (set 285 IDs)

## Links (update existing, never create new · game/balance room/check = main account, 2nd account = Editor · runlog viewer = 2nd account only)
- game https://claude.ai/artifact/2HnrsoguqeWpBAj7BjxqDL · balance room https://claude.ai/artifact/6hWvgNcKtQmSmvWg4xrgdq (db: config/main ui/main ideas skillPicks results/latest simTeams) · check https://claude.ai/artifact/WTPqFrsDWwoifmdX3ZCJSC · runlog viewer (set 110, the 2nd account's private page — only that account opens or republishes it; ARUN1 paste only, no db) https://claude.ai/artifact/4tUV1rUXepLJVCciniqUvq

## File index
- Rules (Thai, user reads): combat-rules (C) · tribe-rules (T) · shop-merge-rules (S) · build-plan · stats characters.csv (real source src/core/characters.js · read rows only)
- ops-rules.md · workflow.md index → workflow/{setup,publish,measure,botteams,balance-import,data-format}.md · pending.md · backlog.md · budget-notes.md · measure-log.md · archive/ (README = index) · instructions.md (Thai copy for user, never open)
- Code: `cd src && node tools/bootstrap.mjs setup` (build + tests). Balance Room = shell `src/lab/balance.template.html` + fragments `src/lab/balance/` (README = map); never read built HTML (~320 KB).
- Tests: merge/publish gate `cd src && node tools/bootstrap.mjs gate` (~4 min, run in background; GitHub Actions runs the same gate on every push to main that changes code) · `final` only when a balance measure is needed.
