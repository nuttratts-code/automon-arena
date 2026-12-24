# Automon Arena handoff (English · updated 24 Dec 2026 set 407g · instructions V7.0)
Read by Claude every new chat. ≤ 1 screen (< 9 KB): Relay = newest 2 sets + open WIP sets (set 211 B1), trimmed at every close-out; finished items → claude/archive/.

## Relay (two accounts take turns — rules in claude/workflow/relay.md · full pre-trim block: archive/relay/relay-2026-10-31.md)
- 🔒 set 407k (24 Dec, PC) · fight screen built in the sample + bug test · files/areas: D:/GitHub/automon-scratch/s339zzf/g (detail_panel.gd, battle.gd, battle_team.gd), claude/preview-set339/s407/
- 🔒 set 408d · HL-6 Guarilla as 2D pixel pictures (A1 from picture P, B1 front/side/back), sample only · files/areas: claude/preview-set408/, automon-scratch/hl6-3d
- **Set 408 (24 Dec, PC · OPEN · sample only, game stays pixel art):** HL-6 Guarilla test. 408c: built from cubes in Blender after picture V, shown, no OK yet. **Next (408d):** owner asks for P as 2D pixel pictures from several angles → ask way A1 / A2 first, claude/preview-set408/notes.md "Round 4". Files: automon-scratch/hl6-3d (keep).
- **Set 406 (24 Dec, PC · COMPLETE WITH NOTES · sample only):** creature shadows never on a creature, start at the feet, follow attack step / idle / summon; HL-1 HP bar back under it → **claude/preview-set339/s406/notes.md** (p18.py after p17; port = 5 files). Values, hub same. **Owner todo:** play it. ไม่ได้ตรวจ: web export (stencil), phone, frame cost.
- **Set 403b left (full line: archive, bottom):** B2 B8 before any export · B10 B11 B13–B27 → claude/review-2026-12-23-sample-code.md. Its dead-code list names `_sym299` / `_area299` = the owner's picked look, do NOT delete (s407 notes).
- **Do not re-propose (owner 21 Dec):** form-1 icons (that look is no longer used) · idle FX rounds (set 396 B1) · new boss stills (all six have one in the hub, ★ B1 B5; the owner uses the hub ones, fixes later; none has an idle).
- **Set 368/368b/368c (16 Dec, PC · OPEN · docs + .claude only · values same):** CCGS review → claude/review-2026-12-16-ccgs.md. **2d PARKED** (owner: hub first) — vertical slice via rule-change. Full line: archive (bottom).
- **Set 407 (24 Dec, PC · OPEN, 15 rounds · mocks only, no game code · values same):** battle screen, no team cards / bands (do NOT propose again). Field, fight panel (two pages), food button, upper part 18 px up = **all OK by the owner**. **Next (407k):** build it in the sample s339zzf/g (p19 after p18) + thorough bug test with the highest values → **claude/preview-set339/s407/notes.md** ("Round 16"; asks W / X / Y first).
- **Set 308c (11 Dec, OPEN · branch claude/hub-tablet f2107aa8):** Pixel Tablet Artifact 1796923755-9036. **Owner todo:** try it on the tablet → 308d feedback round.
- **Set 346 (10 Dec, OPEN · claude/plan-set346.md):** runes shown as food. **Owner todo:** rename 51 runes in the Balance Room → 💾. **Next:** plan step 1 (db → cfgdiff) + step 2.
- **Set 339 (4 Dec, OPEN · WIP claude/r38-port-325 7776ba4e · worktree automon-scratch/r38port, rests):** gui327 look → game. **Shop page = OK (owner 24 Dec), small details rest.** Sample = D:/GitHub/automon-scratch/s339zzf/g (newest; s342h/g stays untouched); rounds + port lists = notes.md in claude/preview-set339/ (last 339zzn-3; patches p15 → p16 → p17 → p18 of 406). Short check per round, `click.sh` (s339zzh) once before the port. **Left on the shop:** pick E (trophy handles, s339zzn3-3-handle.jpg) · **339zzo** English texts (who drafts = ask), then x3 zoom of clock, credits, message plates (one covers a star). Bench rule = 339zzm + 6 slots 339zzd. Phone skipped · merge only after all pages are OK · port only on the owner's order. Older rounds: archive (bottom).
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
combat-rules V7.7 · tribe-rules V2.3 · shop-merge-rules V12.12 · build-plan V1.65 · instructions V7.0 · ops-rules v1.4 · pending V1.5 · workflow V1.30 (publish V1.35 · measure V1.33 · botteams V1.30 · balance-import V1.39 · setup V1.33 · relay V1.13 · ui V1.13 · ui-patterns V2.15 · security V1.11 · gdscript V1.12 · art-look-ref V1.3 · asset-3d-ref V1.1 · char-idle-ref V1.0 · replies V1.1 · art-style V4.3 · data-format V1.23) · backlog V2.4 · reviews V2.3 · budget-notes V1.2 · measure-log V1.7 · characters.csv 28 Nov (set 285 IDs)

## Links (update existing, never create new · game/balance room/check = main account, 2nd account = Editor · runlog viewer = 2nd account only)
- game https://claude.ai/artifact/2HnrsoguqeWpBAj7BjxqDL · balance room https://claude.ai/artifact/6hWvgNcKtQmSmvWg4xrgdq (db: config/main ui/main ideas skillPicks results/latest simTeams) · check https://claude.ai/artifact/WTPqFrsDWwoifmdX3ZCJSC · runlog viewer (set 110, the 2nd account's private page — only that account opens or republishes it; ARUN1 paste only, no db) https://claude.ai/artifact/4tUV1rUXepLJVCciniqUvq

## File index
- Rules (Thai, user reads): combat-rules (C) · tribe-rules (T) · shop-merge-rules (S) · build-plan · stats characters.csv (real source src/core/characters.js · read rows only)
- ops-rules.md · workflow.md index → workflow/{setup,publish,measure,botteams,balance-import,data-format}.md · pending.md · backlog.md · budget-notes.md · measure-log.md · archive/ (README = index) · instructions.md (Thai copy for user, never open)
- Code: `cd src && node tools/bootstrap.mjs setup` (build + tests). Balance Room = shell `src/lab/balance.template.html` + fragments `src/lab/balance/` (README = map); never read built HTML (~320 KB).
- Tests: merge/publish gate `cd src && node tools/bootstrap.mjs gate` (~4 min, run in background; GitHub Actions runs the same gate on every push to main that changes code) · `final` only when a balance measure is needed.
