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

## Order for the next chat (owner, 28 Dec)
"อ่านคำตอบในหน้าเว็บ แก้ตาม แล้วทำกลุ่มร้านค้าต่อ": the question above, re-read the live answers.json, apply any edit, then group 2 (shop) on the same page. Not started here: the chat was over 200k tokens.
- Group 2 build: a second `build_rows` with the shop / offer / food / tribe keys of `ui_th.json` + the Thai in `shop.gd`, `runrunes.gd`, `popups.gd`, `rune_offer.gd`, `prep.gd`, `shop_card.gd`. Keep the group 1 rows and keys in `rows.json` (answers hang on the keys); new keys e.g. `ui/<key>`, `gd/<file>/<n>`. Rows can now be "ตัด" too.
- Page already running on port 5414 from the old chat → just open http://localhost:5414.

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
2 = shop + offer + food / tribe windows · 3 = fight + result · 4 = start, menus, glossary, log, credits, save messages. Thai written in `scripts/**/*.gd`: 466 strings in 23 files (validate.gd 79, shop.gd 91, battle_team.gd 63, save.gd 53, runrunes.gd 34 …); sort out which ones a player can see first. `name_note` says data is sent to the maker, no network code exists: propose cut.
