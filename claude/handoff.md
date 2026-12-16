# Automon Arena handoff (English · updated 16 Dec 2026 set 369b · instructions V6.9)
Read by Claude every new chat. ≤ 1 screen (< 9 KB): Relay = newest 2 sets + open WIP sets (set 211 B1), trimmed at every close-out; finished items → claude/archive/.

## Relay (two accounts take turns — rules in claude/workflow/relay.md · full pre-trim block: archive/relay/relay-2026-10-31.md)
- 🔒 set 371b · hub pixel editor sample r2 (cut mode zoom/fill/move/pencil/RotSprite, frame strip, equal hold) · files/areas: tools/asset-hub/ · branch claude/hub-panels-371
- 🔒 set 368c · own hooks: 5a Read guard · 5d Windows toast · 5b deny/ask list + close-out 31 Dec fix · files/areas: .claude/settings.json, .claude/hooks/, .claude/skills/{close-out,chat-start,scratch-cleanup}, claude/workflow/security.md, claude/review-2026-12-16-ccgs.md · branch claude/hooks-368c
- **Set 371 (16 Dec, PC · OPEN · WIP claude/hub-panels-371 ef117795 · sample r1 · no gate/publish · values same):** CI main green (run 49723937107). hub e2e_form3 15/15 + e2e_pick 46/46 PASS (set 356b form3/pick fails gone). Sample r1 (owner A1 B1 C1 D1, real code in a scratch copy, port 5193 launch `hub-sample-371`, test root = this chat's scratchpad T — rebuild per README): both panels → sketch moves to top of the ทำตามขั้น column >1100; ≤1100 tabs สี·เลเยอร์|ทำตามขั้น; ResizeObserver refit → canvas 748×567 @1600 (was 513, picture overflowed) · 406×475 @1100 (was 142). Owner has not OK'd r1 yet. **Next 371b (owner order, answers given):** cut-out mode ① zoom + 'number does not change at all' (owner: every mode) — NOT reproduced in headless 1366/1600/1920 on 5188+5193 → ask owner for a shot first (look-at-the-flaw rule) · ② ปุ่มเทสีชิ้น (tool: click inside a closed outline → fills that part; no auto) · ③ move-part ↑/↓ buttons reversed → find-cause · ④ ดินสอ in cut mode edits the MAIN picture, every frame follows · ⑤ rotate → RotSprite · ⑥ frame strip under the picture, centred · ⑦ owner: every frame equal = drop set 298 C2 IDLE_HOLD (app.js:397-402, hub only, Godot not ported; ripple: claude/ref-idle-timing-size.md, pixel-art-tips.md) via rule-change. All on claude/hub-panels-371 as sample rounds; ทำจริง only on owner order.
- 🔒 set 361c · HL-1 form-3 idle re-gen (PixelLab) · files/areas: art/hub/hub.json (HL-1 idle3 brief), claude/preview-set258/ (untracked review)
- **Set 370 (16 Dec, PC · DONE · claude/cut-pointercancel → main eadbb4a0 · GATE: PASS · values same · no publish; its commits say "set 368"):** set 364 review nit fixed + hub suites fixed (tests assumed old live data). CI on main not yet checked. Full line: archive (bottom).
- **Set 369/369b (16 Dec, PC · DONE · docs only → main 61fbe8b0 · values same · no publish):** hallmark (MIT, ideas only): 12 clashes decided (Fight glow dropped) + picks → ui-patterns V2.12, tool-page rules → workflow/ui.md V1.12. Review: claude/review-2026-12-16-hallmark.md.
- **Set 368/368b (16 Dec, PC · OPEN · docs only · values same):** CCGS review claude/review-2026-12-16-ccgs.md; 368b DONE. **Next:** 368c hooks 5a/5d + deny list 5b (branch + test) · 2d vertical slice via rule-change. Full line: archive (bottom).
- **Set 361b (16 Dec, PC · OPEN · no branch · values same):** HL-1 head freeze not OK. **Next:** HL-1 NEW form-3 idle (gentle rise/fall, tail wags, no breathing) → Thai idle3 brief → owner ticks → run → GIF → hub. Full line: archive (bottom).
- **Set 356b (15 Dec, PC · OPEN · WIP claude/hub-brief-left c99b63d8):** briefs under the icon box; hub suite fails = old-live-data tests (set 370). **Next:** re-run form3/pick vs main → gate → merge → HL-1…8 form-1 idles. Full line: archive (bottom).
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
- User-side todo: ★ B1–B6 in the hub (set 349f) · game v132: play 1–2 runs → Log → copy last 60 runs → Balance Room ดูผล → ผู้เล่นจริง → นับ · set 185: first enemy team should vary.

## State (durable facts only — history in archive)
- Web-game-era details (import path, run journal, run-log viewer, t-skill-calc tests) → archive/handoff-trim-2026-11-19.md (set 250 O1).
- Closed by the user, **do not re-propose** (web-game era): healHitUp no cap · HL-7 atk-from-armor spike · SF-6 stealShock loop · Jules → archive/relay/relay-2026-12-10-s343.md (bottom, set 369b trim).
- Cross-account (set 345b): the 2nd account is an invited Editor of game / Balance Room / check (publish + db read both sides; AMCFG1 paste only if a db read fails). Runlog viewer = 2nd account only. Mirror by hand: plugin frontend-design, connectors off (set 306).

## Pending bundle ("งานรอรวม")
- **Hallmark follow-ups (set 369b):** Fight cyan glow edge (#6fe0ff) still in built samples (s342h/g, r38port) → drop at the next shop sample round (ui-patterns DO 39) · hub/Balance Room audit fixes when those files are open (list in the review file header) · close-out step 3 countdown still says 31 Dec (target 31 Jan 2027, set 368).
- **Hub colour spotlight + replace colour (owner 15 Dec A1 B1 C1 D1):** after set 356 merges (same app.js). Full spec: archive/relay/relay-2026-12-10-s343.md (bottom).
- **Uncommitted owner hub data (set 355b):** home hub.json rev 3494 (16 Dec) + stillpicks, library INDEX, new stills; automon-scratch/main had rev 2542; main = rev 2397. Docs pushes use the clean docs folder until the owner decides.
- **UX/UI U1–U15 (set 353 play-test, owner 14 Dec: noted):** claude/preview-set353/findings.md (home, untracked); after 353e owner picks → ui-preview.
- **Ids on Godot screens (set 353d C1):** unit_card.gd:54 header · live.gd:103 detail title · run_end.gd:231 end_unit · run_end.gd:289 history still show ids → fix with the screen rounds / after the r38port merge (r38port rewrote run_end.gd).
- **Weekly review (owner 15 Dec J2 K2):** propose our own "cut" skill (fixed cut order, Keep list, freeze ≈ 17 Jan). Full line: archive (bottom).
- **Set 362 StyleBox trial (owner 15 Dec, not started):** Fancy StyleBoxes (MIT) in an outside sample, one card frame vs painted plate. Full line: archive (bottom).
- **Mid-January 2027 (set 344 E2):** if plan-godot-migration step 8 (3D scene) is not done → warn the owner; itch.io Draft 21 Jan 2027 (set 345 A1), MVP1.5 target 31 Jan 2027.

## Doc versions
combat-rules V7.7 · tribe-rules V2.3 · shop-merge-rules V12.9 · build-plan V1.63 · instructions V6.8 · ops-rules v1.4 · pending V1.5 · workflow V1.30 (publish V1.35 · measure V1.33 · botteams V1.30 · balance-import V1.39 · setup V1.33 · relay V1.11 · ui V1.12 · ui-patterns V2.12 · security V1.10 · gdscript V1.9 · art-look-ref V1.3 · asset-3d-ref V1.1 · char-idle-ref V1.0 · replies V1.1 · art-style V3.0 · data-format V1.23) · backlog V2.4 · reviews V2.1 · budget-notes V1.2 · measure-log V1.7 · characters.csv 28 Nov (set 285 IDs)

## Links (update existing, never create new · game/balance room/check = main account, 2nd account = Editor · runlog viewer = 2nd account only)
- game https://claude.ai/artifact/2HnrsoguqeWpBAj7BjxqDL · balance room https://claude.ai/artifact/6hWvgNcKtQmSmvWg4xrgdq (db: config/main ui/main ideas skillPicks results/latest simTeams) · check https://claude.ai/artifact/WTPqFrsDWwoifmdX3ZCJSC · runlog viewer (set 110, the 2nd account's private page — only that account opens or republishes it; ARUN1 paste only, no db) https://claude.ai/artifact/4tUV1rUXepLJVCciniqUvq

## File index
- Rules (Thai, user reads): combat-rules (C) · tribe-rules (T) · shop-merge-rules (S) · build-plan · stats characters.csv (real source src/core/characters.js · read rows only)
- ops-rules.md · workflow.md index → workflow/{setup,publish,measure,botteams,balance-import,data-format}.md · pending.md · backlog.md · budget-notes.md · measure-log.md · archive/ (README = index) · instructions.md (Thai copy for user, never open)
- Code: `cd src && node tools/bootstrap.mjs setup` (build + tests). Balance Room = shell `src/lab/balance.template.html` + fragments `src/lab/balance/` (README = map); never read built HTML (~320 KB).
- Tests: merge/publish gate `cd src && node tools/bootstrap.mjs gate` (~4 min, run in background; GitHub Actions runs the same gate on every push to main that changes code) · `final` only when a balance measure is needed.
