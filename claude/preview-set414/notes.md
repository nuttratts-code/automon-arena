# Set 414b — old → new text table (docs + local page only, no game edit)

Order + guideline: claude/research-set414-wording.md §4, §5. Owner answers 28 Dec 2026: **A1** page in the app (OK or type a fix per row) · **B1** Thai first, English later · **C1** group by group, skills + food first · **D1** the game keeps building skill sentences from word tables; only the tables and the joining rule change (so a text still follows a value changed in the Balance Room).

## The page
- Live folder: `D:/GitHub/automon-scratch/set414/` (page, scripts, `rows.json`, **`answers.json` = the owner's answers**, written on every press). Copies of all but the answers are here.
- Open: `preview_start` name `text-table` (.claude/launch.json, http://localhost:5414, this PC only). It stops with the app; answers stay in the file.
- `answers.json`: key → `{st: ok|edit, text, shown, at}`. `edit` = use `text`. An OK given to another wording than the current one shows as unanswered again (page compares `shown`).
- Rebuild after changing wording: `node D:/GitHub/automon-scratch/set414/build_rows.mjs`, then reload the page.

## Group 1 (sent, waits for the owner): 128 rows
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
