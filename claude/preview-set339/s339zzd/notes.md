# set 339zzd (23 Dec 2026, PC) — bench 5 → 6 · BUILT in the sample game, waits for the owner's look
Continues ../s339zzc/notes.md. Picture: s339zzd-1-bench6.png (5 cards | 6 cards | 6 with stars | zoom ×2, s342h/g 1920x1061).

## Owner (23 Dec)
- The chat was opened with the old paste-message of 339zzb (build 339zzc). 339zzc was already built and pushed (db0b06df), so nothing was built twice.
- **A1** 339zzc (★★★ = form 3, dark shape) = OK.
- **C1** the word รูน → อาหาร in the windows + detail panel: change it when each window is done.
- Windows page (12 windows): "พักงานนี้ไว้ก่อน" = **PARKED**, do not start it or ask how to split it until the owner brings it up. English for the other 11 windows: question skipped, NOT decided.
- "ม้านั่งเคยทำเป็น 6 แล้ว ทำไมกลับมาเหลือ 5" → cause below → **E1** change to 6 now · **F2** a run saved with 5 slots is dropped, no converter.

## Cause (docs + code): it never went back, 6 was never in the game
5 Nov set 97 owner 6 → 5 · 27 Nov set 302 owner picks 6 again (A2, target picture), written as "ค่าเสนอ, needs balance-import" · 5 Dec 339m picture mocks say "ม้านั่ง 6/6" · 5 Dec 339q the hand goes into the game, owner B1 "bench stays 5", bench 6 parked · nobody took it up again. rules.js / game.json shop.bench = 5 all the time.

## Built (s339zp/g first, then s342h/g; same files) — apply.py <game> test, then fix
- data/game.json shop.bench 5 → 6 (one number). The bench cells, hand, count text, buy / move rules, bot and save check all read it.
- scripts/ui/bench_hand.gd: default max_slots 6 (prep.gd sets it anyway).
- tests/test_ui.gd: new `test_bench_six` + the cell count in test_prep_layout_scene follows the rule.
- Not touched: game.json "hash" (exportdata makes it) · the placeholder "ม้านั่ง 0/5" in prep_layout.tscn (overwritten at run time, scene may be open in the owner's editor).
Undo = *.bak-s339zzd.

## Checked
- HARD RULE 6: Balance Room db rev 58 (read 23 Dec) vs game: cfgdiff MATCH in every part. shop.bench is locked in the Balance Room, so the owner has no cell to set back.
- Test: FAIL on 5 ("bench = 5.0 slots…"), PASS on 6. Two deliberate breaks (only 5 cells made · save check without the length) each made it FAIL.
- ui + project + credits PASS 45/45 in both games, 7 SCRIPT ERROR lines as before.
- Running game, 0 SCRIPT ERROR: s339zp/g 1920x1061 TH dark + 1600x900 EN light, s342h/g 1920x1061 TH dark. 6/6 shown, 7th buy refused ("ม้านั่งเต็ม ขายก่อนซื้อ"), detail panel over 6 cards OK.
- Old save (other data hash): game starts, says "เกมอัปเดตค่าตัวละครหรือกฎแล้ว เซฟ run เดิมจึงถูกล้าง", new run. Old replays / run codes carry the old data hash too; opening one was ไม่ได้ตรวจ.
- Measured 1920: card 198 px wide. 5 cards: 30 px between them. 6 cards: step 181.7 → the next card covers 16 px of the right edge = the price digit and the end of a 4th number chip. The hovered card comes on top (339m r11b), same as in the mock the owner picked.
- ไม่ได้ตรวจ: balance effect (one more unit held, bots too) · golden suites (shop, bot, save, runrunes, team): the run went over the 240 s limit; bot.jsonl already had 86 fails BEFORE this change · dragging from a full bench by real mouse · 1366x768 · phone (owner: skip) · full gate (sample folder).

## Port note (bench 6 in the real code = one gated set)
src/core/rules.js:88 bench + :196 lock text "หน้าจอจัดไว้ 5 ช่อง" · src/lab/balance/js/40-sim-skill.js BENCH_N 5 · src/tests/ui_smoke.py:54 + :134 (5 cells, "%d/5"; web page = frozen v132, but the gate builds it) · godot/tests/test_shop.gd:84 (bench i 5.0 is in the list of bad refs, it becomes a good one) · exportdata + golden rebuild (port-parity) · then drop "(ค่าเสนอ)" in shop-merge-rules row "ม้านั่ง" and build-plan.

## Verdict: COMPLETE WITH NOTES
Owner (23 Dec, after the picture): **H1 "คงไว้แบบซ้อน"** = 6 cards keep covering each other by 16 px, no smaller cards. Do not propose shrinking them again.
Claude's own calls: none the player sees (script default 6, "hash" + editor placeholder left alone).
check.sh / run.sh give the test its own APPDATA folder, because the owner was playing on the same user:// folder at the time; the path in them is that chat's scratchpad → put the new chat's own there.

## Next (339zze)
The owner names the next work. Windows page stays parked until the owner brings it up. The port waits for the owner's order.
Skill idea to ask (close-out step 0; chat was over 200k, so not asked): the sample-game round done in 339zz, zza, zzc, zzd (test copy → apply.py test, see it fail → fix → tests → shots → same files to s342h/g → notes) is in no skill → add it to `ui-preview`?
