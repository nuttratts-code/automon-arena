# Set 414b — old → new text table (docs + local page only, no game edit)

Order + guideline: claude/research-set414-wording.md §4, §5. Owner answers 28 Dec 2026: **A1** page in the app (OK or type a fix per row) · **B1** Thai first, English later · **C1** group by group, skills + food first · **D1** the game keeps building skill sentences from word tables; only the tables and the joining rule change (so a text still follows a value changed in the Balance Room).

## The page
- Live folder: `D:/GitHub/automon-scratch/set414/` (page, scripts, `rows.json`, **`answers.json` = the owner's answers**, written on every press). Copies of all but the answers are here.
- Open: `preview_start` name `text-table` (.claude/launch.json, http://localhost:5414, this PC only). It stops with the app; answers stay in the file.
- `answers.json`: key → `{st: ok|edit, text, shown, at}`. `edit` = use `text`. An OK given to another wording than the current one shows as unanswered again (page compares `shown`).
- Rebuild after changing wording: `node D:/GitHub/automon-scratch/set414/build_rows.mjs`, then reload the page.

## Owner's answers, 28 Dec 11:10 (copy: answers-2026-12-28.json)
- The owner wrote "ตรวจเสร็จแล้ว" with **13 of 128 rows pressed, all OK, no edits**: the words เกม · รอบ · ทอง · ฟื้น HP · …ต่อฮิต · ช็อต · เลเวล · จัดให้ 1 ตัว · อาหาร · ศัตรู · เกราะตอนเริ่มสู้ · ตีแรงขึ้น 15% · คูลดาวน์ลดลง / ช้าลง. These 13 words are decided: use them in every group.
- **115 rows have no answer** (words วินาที, กด, the "keep" list · all 48 skills · all 53 foods · 11 spare effects). The page was running and had no save error, so they were not pressed. **Never read them as OK.** First question of the next chat: A1 the rest is OK as proposed · A2 the owner goes on checking on the page.
- Nothing to rewrite: no row was edited.

## Answers of 28 Dec, second chat (copy: answers-2026-12-28b.json)
- **A1** the 115 open rows of group 1 = OK as proposed (recorded in the live file; the owner can still change one on the page) · **B2** the place where units stand = **สนาม** everywhere, never บอร์ด (SF-4 reworded before its OK, row `word/field`) · **C1** the old shop texts nothing uses = one "cut" row.
- Group 1 = all OK: 128 rows + `word/field`.

## Answers of 28 Dec, third chat (copy: answers-2026-12-28c.json)
- **A1** all 165 shop rows = OK as proposed (asked with the 4 calls Claude made itself spelled out: separate lines, "ประจุ" cut, "ชุบ", one bug-guard text) · **B1** the "OK ทุกแถวที่เหลือ" button. Recorded in the live file: 294 of 294 = groups 1 + 2 all OK.
- Were presses lost? A copy of the page saved all 294 rows pressed one by one, so no fault found. The page server stops with the chat that opened it: open the page again with `preview_start` `text-table` in every new chat.

## Group 2 = shop (165 rows, ALL OK 28 Dec)
- Built by `shop_rows.mjs` (imported by `build_rows.mjs`; keys `ui/<key>`, `gd/<file>/<id>`, `gd/perm/<stat>`, `dead/shop`, `gd/bug`, `word/…`). The old text is read from ui_th.json or must exist in the script, else the build stops. Each row keeps `tpl` = the new text with its places, for the port. Sections stand above group 1 on the page.
- Checked: every number of the old text is in the new one · no arrow, dot, colon, บอร์ด, สวม, เงิน, รูน, แมตช์, Lv left in a new text · group 1 texts unchanged by the rebuild.
- `dead/shop` = 26 keys no script or scene names (backup `.bak` files not counted): grep again, src/ too, before deleting.
- Messages come from shop.gd / runrunes.gd, which mirror src/core: the port changes JS + Godot + golden + gate. `prep.gd` show_msg finds the shop-level line by its Thai beginning ("ร้านขึ้นเป็นระดับ ") and hides the income line by "รายได้ ": change those together.
- `gd/prep/join`: several messages on separate lines instead of " · " makes the plate taller → sample shot before the port.
- Left for later groups on purpose: enemy window, replay list, Log, run code, legend, glossary, new-game buttons (all in popups.gd / prep.gd), load errors in runrunes.gd, creature panel (detail_panel.gd, 9 keys + boss lines) → group 3 or 4. F2 / F6 messages in prep.gd are the maker's test keys, not in the table.

## Group 3 = fight (sent 28 Dec, 180 rows, NO answer yet)
- Built by `fight_rows.mjs` (keys `ui/…`, `gd/…`, `boss/<rule id>`, `word/…`, `dead/fight`, `off/fight`); sections stand on top of the page. Groups 1 + 2 unchanged by the rebuild.
- Checked: numbers of old and new text the same, except wording only (mendPulse, rage, regen: "1 แถบ / 1 สแตก" said in words · "เสียหัวใจ 1 ดวง") · no arrow, dot, colon, บอร์ด, แมตช์, run, ฮีล, เลือด left.
- Boss lines: old text = a JS copy of detail_panel.gd `_rule_txt` on the 6 real bosses + the heat list; new text checked against battle.gd (cdPulse delays only the next attack · armorCut = less armor gained · shockImmune / burnImmune are partial at 50 %). Only the 26 rules in use have a new text: the other 37 (BOSS_RULES + BOSS_PHASE_FX) need one before the port, and stage.js texts are also the Balance Room editor's labels → give the game its own table.
- `off/fight` = 50 keys of parts switched off in the sample (live.gd pane, FIELD_2D_OFF, CARDS407, unit_card.gd, battle title, scout_text): not reworded, skip in the port. `dead/fight` = 28 keys nothing names: grep src/ and tests/ again before deleting.
- Port notes: `t_sec` is used by the panel cooldown (number only in the new text) and by times (+ วินาที): two keys · `g_foe_odds` on a boss round shows card counts, not a chance: own key `gd/foe/boss_cards` · the 3 `r_next_*` lines above the result button = proposed cut · longer labels (`b_who_you`, `g_end_n_best`, `st_shockon`, boss lines) need a sample shot.
- Claude's own calls to be OK'd: "ทีมศัตรู" for คู่แข่ง · r_next_* cut · "ค่าตอนจบ" for the สเตตัส tab · names โทสะ / ม่านลม / สายฟ้าสะท้อน / ฟื้นเป็นจังหวะ dropped from boss lines · LINE example cut.

## Answers of 28 Dec, fourth chat (copy: answers-2026-12-28d.json)
- Group 3: the owner sent "กลุ่มหน้าสู้: ผ่านทั้ง 180 แถวตามที่เสนอ" = all 180 rows OK as proposed. Recorded: 474 rows = groups 1 + 2 + 3 all OK. Backup before: answers-before-ok180.json (live folder).

## Group 4 = start, menus, settings, save messages, legend, glossary, play history (Log), credits (118 rows, ALL OK 28 Dec)
- Built by `menu_rows.mjs` (keys `ui/…`, `gd/…`, `gloss/<n>`, `credits/…`, `word/…`, `dead/menu`, `off/menu`). Groups 1 to 3 unchanged by the rebuild. The build prints every ui_th.json key without a row: now none of 444.
- Checked: no arrow, dot, colon, dash, = or old word left in a new text · every number difference is wording only (glossary examples and rules, start error, legal line cut short on the page).
- **The legend and the glossary cannot be opened in the sample:** LegendBtn is `visible = false` in prep_layout.tscn, and the glossary button lives in unit_card.gd (switched off). Told the owner; where a button should stand is his call.
- `name_note` = proposed cut: it says data is sent to the maker, but no script has network code. `g_log_hint` says the opposite and is right.
- Glossary facts checked in the sample: permCaps is empty, so "ไม่เกิน +100" on start armor is wrong · no skill has its own cooldown · nothing in use freezes · the WY-2 line is about an older skill. 7 of 22 terms = cut.
- Port notes: glossary = term as a bold head, no ": " (popups.gd `_gloss`); labels.js GLOSSARY is also read by the web page and test_ui.gd counts its rows · `log_all` hints no longer name the Balance Room, the codes stay the same · credits texts stand in credits.json and as fallback in credits.gd · `rs_info_open` = `rs_info_closed` · `s347_set_calm` has no effect in the game yet · `rename` also stands on the run end page.
- Seen, not changed: the credits name PixelLab and ChatGPT only; Gemini pictures and Hunyuan3D models are missing (check at the release, security.md part 2).

## Answers of 28 Dec, group 4 (copy: answers-2026-12-28e.json)
- The owner, in the chat: "ผ่านทั้ง 118 แถว บันทึก OK ทุกแถวตามที่เสนอ แล้วเริ่มวางแผนแก้ในเกม ยังไม่แก้เกม". Recorded: 592 of 592 rows OK, no edits. Backup before: answers-before-ok118.json (live folder).

## Order for the next chat
- **DONE 28 Dec (414c):** answers A3 + B1, plan = claude/plan-set414.md (waits for the owner's OK). The lines below are the old order.
- The owner ordered: start the PLAN for changing the texts in the game, **no game edit yet**. The chat that got the order was over 200k tokens, so nothing of the plan is written.
- Write `claude/plan-set414.md` (steps: file · change · how to check), show it in Thai, wait for his OK. Input: `rows.json` (each row: `tpl` = new text with its places, `src` = where the old one stands) + the port notes of groups 2, 3, 4 + "Left before the game is edited" below.
- **Ask first, with buttons:** where the texts go in.
  - A1 the sample first (s339zzf/g: ui_th.json, labels, the .gd texts), he sees the real screens, then it goes along with the port of plan-set413 Part C.
  - A2 only in the port, together with plan-set413 D4 (the core returns message key + values, the screen translates), so shop / food messages are touched once.
  - Claude's lean, not asked yet: both parts split = ui_th.json, tribe / stat names, skill + food + boss texts, credits in the sample now (screen texts, no core file) · the messages of shop.gd / runrunes.gd in the port with D4 (they mirror src/core and the golden files).
- Conflicts to say in that round: plan-set413 keeps the sample as the place for looks until Part A is OK · 339zzo (English texts) should start from the NEW Thai texts, so it comes after this · other chats edit the same sample (411zzq, 415): check the 🔒 lines before any edit.
- Open for the owner: which button opens the legend and the glossary (both cannot be opened now) · longer labels need sample shots (list in the port notes).
- The page: `preview_start` `text-table`; port 5414 may be taken by an older chat, then the app gives another port (same answers file).

## Group 1 (sent 28 Dec): 128 rows
16 words used everywhere · 48 skill sentences · 53 foods · 11 food effects no food uses now.
- Built by `newtext.mjs` from the real skill and food data, not typed by hand. Checked: the current code gives the same old text as the sample (48 skill groups, 53 foods) · every number of the old text is in the new one, except: "1 ตัว" added on one-unit foods, `Lv1–2` / `Lv3` cut (the panel shows only the viewed level, detail_panel.gd `_skill_node`), C8 boss 50% written as 1.5 seconds.
- "ตัวที่ใส่" → "จัดให้ 1 ตัว": the owner's own pick (plan-set346 B1, never กิน / ใช้หมด).
- Seen on the way, not changed: WY-3 shows "+0" at level 1 (its level 1 value is 0) · T6 and C5 have the same effect and text.

## Left before the game is edited
- `newtext.mjs` has words only for triggers, targets and effects in use; any other throws. The port needs all of WHEN_TH, TO_TH, DO_TH.
- PT-8 is the longest sentence (124 characters, was 111): check the skill box at every level in the sample.
- `detail_panel.gd` `_skill_bb` finds the trigger by the arrow: export trigger and body apart. `labels.js` skillLine is also used by the Balance Room, which keeps its word "รูน" (plan-set346 E1).
- "เกราะสะสม" → "เกราะตอนเริ่มสู้" also touches PERM_TH / GIVE_TH tags and the glossary.
