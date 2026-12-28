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

## Group 2 = shop (sent 28 Dec, 165 rows, NO answer yet)
- Built by `shop_rows.mjs` (imported by `build_rows.mjs`; keys `ui/<key>`, `gd/<file>/<id>`, `gd/perm/<stat>`, `dead/shop`, `gd/bug`, `word/…`). The old text is read from ui_th.json or must exist in the script, else the build stops. Each row keeps `tpl` = the new text with its places, for the port. Sections stand above group 1 on the page.
- Checked: every number of the old text is in the new one · no arrow, dot, colon, บอร์ด, สวม, เงิน, รูน, แมตช์, Lv left in a new text · group 1 texts unchanged by the rebuild.
- `dead/shop` = 26 keys no script or scene names (backup `.bak` files not counted): grep again, src/ too, before deleting.
- Messages come from shop.gd / runrunes.gd, which mirror src/core: the port changes JS + Godot + golden + gate. `prep.gd` show_msg finds the shop-level line by its Thai beginning ("ร้านขึ้นเป็นระดับ ") and hides the income line by "รายได้ ": change those together.
- `gd/prep/join`: several messages on separate lines instead of " · " makes the plate taller → sample shot before the port.
- Left for later groups on purpose: enemy window, replay list, Log, run code, legend, glossary, new-game buttons (all in popups.gd / prep.gd), load errors in runrunes.gd, creature panel (detail_panel.gd, 9 keys + boss lines) → group 3 or 4. F2 / F6 messages in prep.gd are the maker's test keys, not in the table.

## Order for the next chat (owner, 28 Dec: "ตรวจเสร็จแล้ว อ่านคำตอบในหน้าเว็บแล้วแก้ตาม")
- Read right after that message: **0 of the 165 group 2 rows have an answer**, no edit; last write of answers.json = 11:23:43, Claude's own group 1 save. The page server was still listening; the browser pane was closed, so the page's own save status could not be read. Whether he pressed nothing or a press was lost is NOT known. **Never read the 165 as OK.** Not worked on here: the chat was over 200k tokens.
- Second time "checked" came with rows not pressed (group 1: 13 of 128). His pick in the paste-message decides: A1 all 165 OK as proposed · A2 he presses on the page (open it for him, press one row with him and see answers.json change first) · A3 he writes the changes in the chat, the rest OK.
- Proposal, needs his yes: one button at the top of the page, "OK ทุกแถวที่เหลือ", and a line saying how many rows are still open.
- Then: apply edits to group 2 → group 3 (fight, result, creature panel, enemy window) on the same page. No game edit before his OK.
- Claude's own calls still to be OK'd = every group 2 wording, above all: messages on separate lines (`gd/prep/join`) · "ประจุ" cut · "ชุบ" for units that come back · one text for 9 bug-guard messages (`gd/bug`).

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

## Next groups
3 = fight + result + creature panel + enemy window · 4 = start, menus, glossary, log, credits, save messages. Thai written in `scripts/**/*.gd`: 466 strings in 23 files (validate.gd 79, shop.gd 91, battle_team.gd 63, save.gd 53, runrunes.gd 34 …); sort out which ones a player can see first. `name_note` says data is sent to the maker, no network code exists: propose cut.
