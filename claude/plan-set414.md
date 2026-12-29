# Plan set 414 — the new Thai texts into the game (28 Dec 2026)

V1.0 · **approved by the owner 28 Dec ("OK เริ่มส่วนที่ 1 … ส่งภาพเมนูให้เลือกก่อนทำปุ่ม ยังไม่แตะเกมจริง", incl. 2.1 = messages in C1) · **Part 1: 1.1, 1.2, 1.5 done, 1.3 done except the cuts (414d, 28 Dec); next = 1.4**, one yes covers 1.1 to 1.9 except the menu pick in 1.6.** Input: claude/preview-set414/rows.json (592 rows, all OK by the owner; `tpl` = new text with its places, `src` = where the old one stands) + claude/preview-set414/notes.md (port notes of every group).

## Owner answers (28 Dec, buttons)
- **A3** split in two: Part 1 = every text a screen file holds, in the main sample now · Part 2 = messages of the shop and the food, when the game is ported.
- **B1** the symbols page and the glossary get a button in the pause menu.
- Earlier, still valid: Thai first, English later · skill sentences stay built from word tables, so a text follows a value changed in the Balance Room · the Balance Room keeps "รูน" (plan-set346 E1).

## Facts (measured 28 Dec in D:/GitHub/automon-scratch/s339zzf/g)
- 592 rows = 365 change in Part 1 + 58 change in Part 2 + 37 guide rows (words, unused, switched off: no edit of their own) + 132 stay as they are.
- Part 1: 176 texts + 4 cuts in ui_th.json · 48 skills · 53 foods + 11 spare food effects · 26 boss rules · 22 glossary rows (15 new, 7 cut) · 11 credits · 14 texts inside screen scripts (4 of them boss lines).
- Part 2: 24 shop messages + 1 cut · 18 stat names inside them · 14 food messages · 1 bug-guard text. In shop.gd / runrunes.gd, copies of src/core. The old wording is in 898 lines of the golden files (shop 301, runrunes 597; save 40 more), so a change there alone breaks the parity tests.
- All 176 changed ui_th.json texts have exactly the same places ({n}, {t} …) as today: no script has to pass other values. One exception by meaning: `t_sec` (see 1.3).
- `data/labels.json` is generated from src/game/labels.js and a unit test compares the two. It also feeds the Balance Room's words → never edit it by hand; the game gets its own text file (1.2).
- The English file has its own line for 112 of the changed texts: they stay as they are. Skills, foods and boss rules without English stay Thai with English on, as today.
- The owner's Godot editor is open on this sample now.

## Part 1 DONE (28 Dec): "OK ทั้งหมด" after his F5
Backup claude/sample-339zz 4f1943eb. Kept by his OK: gap text → pause = pause → play · glossary opened from a creature only closes. Still to ask, with the English texts: Claude's English words of `lv_full`, `fm_given`, `m_start_error`, `g_slot_unit`, "Food choices". Part 2 comes with the port (plan-set413 C1).

## Where 414g stopped (28 Dec, done)
ORDER 414g is built: battle.gd, two lines after `PB.text_look(clock, R8_INK)` (outline color + size 4), nothing else touched. Shots TH + EN (8.5 / 48.8 / 148.8) look like the T2 picture; ui 40/40, the same 6 old script-error lines (detail_panel.gd:609). Sheet: automon-scratch/s339zzf/s414g_sheet.png · backup: automon-scratch/backup-2026-12-28-s414g/.
**Next:** his F5 on all new Thai texts → fixes → OK → PICKS.md, notes, backup to claude/sample-339zz (1.9). Ask with it: the "Claude's own calls" line below.
**After his OK (owner's words, 28 Dec):** English texts (339zzo) wait until all Thai is finished, done in one go then; next = a page of plan-set413 Part A (ask which).

## Where 414f stopped (28 Dec, done in 414g)
All 4 answers are built in s339zzf/g; tests ui 40/40, project 4/4, credits 4/4 (the same 6 old script-error lines in ui). Backup before the edits: automon-scratch/backup-2026-12-28-s414f/.
1. **P2:** sys_menu.gd row `lg_t` (node "Symbols") → app.gd `_on_menu("legend")` sets `popups.from_menu`; popups.gd: buttons ToGloss / ToLegend, closing (button, dim, Esc) with `from_menu` → `sysm.open_pause()`. Opened from elsewhere it only closes.
2. **Clock:** battle.gd `ClockBox` (no plate), size 16, right edge fixed, `CLOCK_GAP` 19 = text → pause as far as pause → play (124 / 122 px in the x3 crop). In front of the bright sky the top edges of the letters are weak: T1 (now) / T2 (the pause icon's dark edge, picture only) = s414f_clock.jpg, **he picked T2.**
3. **L1:** new keys `lv_full`, `fm_given` in build_text.mjs (English "Lv{n}", "{f} given to {u}" = Claude's words, ask with 339zzo). match_pop.gd `_unit_name` now reads the row / lane words of the ui file, so English no longer shows Thai rows there. The gold "◆ ล่าบอส" inside a creature's cell stays (not in his answer).
4. **B1:** matchcalc.gd:74 `e.has("sub")`; new test `test_details_extra_hits` failed before the fix with "Invalid operands 'int' and 'bool'", passes now. **Port: same line in godot/scripts/matchcalc.gd + this test (plan-set413 C).**
- Seen, not changed: the glossary's scroll bar runs over the corner of the "ปิด" button (the windows are parked, plan-set413 A4).
- Pictures: automon-scratch/s339zzf/s414f_new.jpg (the 4 changes), s414f_clock.jpg, s414f_all.jpg (24 pages; "สถานะตอนสู้" and "ผลแมตช์" are 414e shots with the old clock plate); script s414f_shot.gd.
**Owner pick (28 Dec): T2 = ORDER 414g, BUILT** (the chat was over 200k): "ใส่ขอบเข้มแบบปุ่มหยุดให้ตัวเลขเวลาในตัวอย่าง จุดอื่นไม่แตะ".
- Only scripts/ui/battle.gd of s339zzf/g, after `PB.text_look(clock, R8_INK)`: `font_outline_color` = `Color("#16202a", 0.85)` (battle_icon.gd OUT) and constant `outline_size` = 4, the same values as the picture (s414f_shot.gd `_p_clock`, shot "edge"). Size 16, place and gap stay.
- Check: `s414f_shot.gd` part `clock`, TH + EN at the same time, ×3 crop next to T2 of s414f_clock.jpg · suite ui 40/40 (scratch/s339zzf/check.sh). Then the crop to the owner; Godot is open on the sample (check first).
- Claude's own calls, `ask` with his F5: text → pause gap = pause → play gap · opened from a creature's panel, the glossary only closes (no menu) · English words of `fm_given`.
**Then:** his F5 → fixes → OK → PICKS.md, notes, backup to claude/sample-339zz (1.9).

## Where 414e stopped (28 Dec, done in 414f)
Done in s339zzf/g: 1.3, 1.4 and 1.7 (tests ui, project, credits 47/47, the same 6 old script-error lines). Every screen reads the new texts; `build_text.mjs --write` compares each with its row and can run again.
- Repaired on the way: the 15 glossary terms were lost in text_th.json (text written twice), now term + text · 6 keys without a row that an OK'd row fixes (`sec`, 4 `ls_*_hit`, `rs_info_closed`) = `EXTRA` in build_text.mjs · new keys `m_start_error`, `g_slot_unit` (their English = Claude's own words, ask with 339zzo, like "Food choices").
- `tip_plate.gd even()` = several messages on even rows (also the food names in the fight, battle.gd RunePlate).
- Shots: `claude/preview-set414/s414e_shot.gd`, parts panel · panel2 · shop · fight · fight2 (no extra-hit skill) · menu · mock1 · mock2 · clock; run through automon-scratch/s339zzf/run.sh, parts at the same time; pictures in automon-scratch/s339zzf/s414e/ and s414e_*.jpg.
- Looked at: all 43 skill panels stay at font 8 · boss panels keep the same font as with the old words (B2 B4 = 7, the others = 5, no scroll) · message plate 1 and 3 lines, sell plate, food windows, offer, enemy window (normal + boss), creature status, match result, 4 detail tabs, settings, symbols, glossary, Log, credits, name, resume, run end: all fit. Only the fight clock does not (below). Not shot yet: the food page inside the fight panel, the match log.

**Owner answers (28 Dec, buttons) = the order for 414f, nothing built yet:**
1. **P2** one row "สัญลักษณ์ในเกม" after "ตั้งค่า"; that page has a button "คำศัพท์", the glossary has "สัญลักษณ์ในเกม" back (mock: s414e_menu_pick.jpg, s414e_menu_p2.jpg). Closing returns to the pause menu. The menu opens only in the shop (sys_menu.gd `open_pause`), so step 1.6 "from the fight" does not apply (told in the question).
2. **Fight clock: "เอาป้ายออก"** (his own words, not K1 / K2) = take the plate behind the time away, the time stays as text at the same size (battle.gd `ClockPlate` / `Plate`, :115-128). Send a picture of it on the bright sky.
3. **L1** four old texts without a row: enemy window "Lv2" → "เลเวล 2" (popups.gd foe_mini) · "◆ ล่าบอส → Craler" → "ล่าบอส จัดให้ Craler" · match log picker "หน้า1 · Craler Lv2" → "หน้าบน Craler เลเวล 2" (match_pop.gd `_unit_name`) · food names in the fight joined with ", " (battle.gd RunePlate.names).
4. **B1** old bug: match details stay empty when a fight has an extra-hit skill: matchcalc.gd:74 `e.get("sub") == true`, but battle.gd:684 writes `1` (int == bool stops the function). Fix the line in the sample + a test with such a fight; the real godot/scripts/matchcalc.gd has the same line → fix it with the port (plan-set413 C).
Then 1.8 (only what these four change), 1.9: contact sheet of all changed pages + Godot editor on the sample, he presses F5.

## Part 1 — in the main sample (approved)
- [x] **1.1 Guard.** No 🔒 line on the sample (411zzq changes hit effects, 415 is pictures only: no file in common). Copy every file touched below to `D:/GitHub/automon-scratch/backup-2026-12-28-s414/` (not `.bak` files). Check: the copies are identical.
- [x] **1.2 New file `data/text_th.json`** (skills, foods, boss rules, glossary), written by a small script `build_text.mjs` in the set414 folder from newtext.mjs / fight_rows.mjs / menu_rows.mjs + the game's own data. Skill rows keep trigger and sentence apart, so the panel no longer looks for "→". Check: every text equals its OK'd row · 48 skills at all 3 levels, 53 foods, 26 rules, 15 glossary rows · an unknown trigger / effect / rule stops the script.
- [x] **1.3 `data/ui_th.json`:** write the 176 texts + take out `name_note` and the 3 `r_next_*` lines (and the spots that show them). New keys: `t_cd` = number only for the cooldown in the creature panel (detail_panel.gd:434; every other `t_sec` = time, "วินาที") · `gd/foe/boss_cards` "อาหารให้เลือก" for the boss round in the enemy window. Same two keys in ui_en.json. Unused texts (`dead/…`, 71 keys) and switched-off panels (`off/…`) are NOT touched here. Check: same places as before in every text, script compares.
- [x] **1.4 Screen scripts:** detail_panel.gd (`_skill_node`, `_skill_bb`, food list :312, `_rule_txt`, boss headings, weak / resist, cooldown) · popups.gd (food text :285, glossary :654, boss cards) · rune_offer.gd :161 · match_pop.gd (2) · round_box.gd (3) · app.gd :767 · prep.gd `show_msg` (one message per line instead of " · "). `TH.food()` and the two Thai beginnings show_msg looks for ("ร้านขึ้นเป็นระดับ ", "รายได้ ") stay until Part 2. Check: grep the changed files for "→", " · ", "วิ\"", บอร์ด, แมตช์, รูน in player texts = only the lines kept for Part 2.
- [x] **1.5 `data/credits.json`:** the 11 rows; licence texts stay word for word. Check: test_credits. Known gap, not fixed here: Gemini pictures and Hunyuan3D models are not named → release check (security.md part 2).
- [x] **1.6 Pause menu buttons (B1).** The menu was "good, leave" (plan-set413 A8), so a picture comes FIRST: P1 two buttons "สัญลักษณ์ในเกม" + "คำศัพท์" · P2 one button that opens the symbols page, with a way on to the glossary. Fresh shot of the newest sample as the base (skill ui-preview). His pick → sys_menu.gd `_build_pause` + app.gd `_on_menu`; closing the page returns to the pause menu. Only texts change on the two pages, not their look (the windows are parked, plan-set413 A4). Check: both open and close from shop and fight, by mouse and Esc.
- [x] **1.7 Tests:** test_ui.gd lines that name an old text or count the glossary (:785) follow the new file. Run `TESTS_ONLY=ui,project,credits` once at the end through godot-run.sh. Check: no new failure against a run made before 1.2 (4 other tests already fail, set 412).
- [x] **1.8 One shot set, changed cases only:** PT-8 at Lv 1 / 2 / 3 (longest skill) · boss panel with the most rules · food window + offer with the longest food · creature status with burn, shock, "โดนดาเมจเพิ่ม … ไม่สนเกราะ" · match result: tabs, best unit, heals · enemy window on a normal and a boss round · message plate with 1 and 3 lines · sell plate · settings with the language note · Log · run end · symbols, glossary, credits. A text that does not fit = report with the crop and 2 ways out; never shorten an OK'd text alone.
- [x] **1.9 Hand over:** contact sheet + Godot editor open on the sample → the owner presses F5 → fixes → his OK → PICKS.md + notes. Backup to claude/sample-339zz with the next finished page (plan-set413 rule).
- After Part 1: 339zzo (English texts) starts from the new Thai.

**What the owner will still see in old words until Part 2:** messages of the shop and the food ("เงินไม่พอ …", "ม้านั่งเต็ม …"): on the message plate in the shop and in the match result box (battle.gd:620).

## Part 2 — with the port (inside plan-set413, no own branch)
- [ ] **2.1 Messages as key + values, moved from D4 to C1 (owner OK 28 Dec):** C1 already changes the same core files and rebuilds the golden files. Doing it there = the messages and the golden files are redone once, not twice. shop.js / runrunes.js + shop.gd / runrunes.gd return key + values; the Godot screen turns them into the 58 new texts; the old web page gets a small table with its present wording (frozen page, looks the same). D4 then = writing English only. Check: JS unit tests, golden suites, ui_smoke.
- [ ] **2.2 The word swap goes:** show_msg stops looking for Thai beginnings (it reads the key), `TH.food()` is removed. Check: a save and a Log from before still open (not measured yet whether an old save keeps message texts).
- [ ] **2.3 text_th.json from the repo:** newtext.mjs + the boss / glossary tables become one file src/game/gametext.js (+ `CORE` in build.mjs, HARD RULE 2); exportdata.mjs writes data/text_th.json; a unit test compares, like labels.json. labels.js and stage.js keep their texts for the Balance Room.
- [ ] **2.4 Words for what is not in use yet:** every trigger, target and effect of WHEN_TH / TO_TH / DO_TH and the other 37 boss rules + phase effects. New wording = a short table for the owner's OK first.
- [ ] **2.5 Unused texts out:** the 71 `dead/…` keys, after a new grep in godot/, src/ and tests/. The `off/…` ones go with the dead-code list of C3.
- [ ] **2.6** Gate, Godot tests, ripple line: as plan-set413 C4 to C6.

## Security
Texts only, all from the project itself · no new asset, addon or network code · Part 1 commits nothing but docs; secret grep before each push · Part 2 follows plan-set413 C (no tools or tests in the export).

## Not in this plan
The look of the parked windows · a How to play page · English texts · the maker's test-key texts (F2 / F6, they leave with plan-set413 C3).
