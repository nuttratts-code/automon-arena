# Research set 414 — how real games word their screens, and why our texts read as AI-made

V1.0 · 28 Dec 2026 · set 414. Owner: "เหมือน AI อะ บอกทุกอย่าง อธิบายเหมือน AI" → research, then he picked **"ทำตารางให้ดู"**: an old → new table of every game text along the guideline in §4, no game edit yet.
Legal line (CLAUDE.md scope): patterns and counts only. Never copy another game's sentences into this file or into the game.

## 1. Sources (official Thai text files, read in the browser, nothing saved)
- TFT, Thai + English string tables: https://raw.communitydragon.org/latest/game/th_th/data/menu/en_us/tft.stringtable.json (English = same path with `en_us`; the Thai file really sits in a folder named `en_us`). Tags to strip: `<…>`, `%i:…%`, `@…@`.
- Hearthstone Thai cards: https://api.hearthstonejson.com/v1/latest/thTH/cards.json (Battlegrounds = `techLevel` set; strip `[b]`, `[x]`).
- Legends of Runeterra keywords: https://dd.b.pvp.net/latest/core/th_th/data/globals-th_th.json
- Limits: text files only, the games were not played for this; where a text appears on screen is read from its key name. Web searches for developer talks on tooltips found nothing usable from Riot, Slay the Spire or Balatro.

## 2. What they say and leave out
- Buttons: verb + number. No text on what a click does.
- How to drag / buy / sell: most lines found sit in tutorial keys, one sentence at the moment it is needed.
- Skills: a full Thai sentence. Condition first (เมื่อ / ทุกครั้งที่ / หลังจาก), then the result, joined by words and spaces. A colon only after a fixed trigger name.
- Keywords (burn, slow, wound): name, colon, one sentence.
- Numbers with a hidden sum (gold per round): short rows, label + amount.
- Stat: name, one short line on what it does, the current value.
- Missing gold on a button: says how much is needed, nothing more.
- Official Thai is stiff and long in places (unit words after every number, the long word for damage). Take the sentence shape, not the stiffness.

## 3. Counts, 28 Dec 2026
| Texts | n | with "·" | with "→" |
|---|---|---|---|
| TFT screen texts (Thai) | 2,285 | 0 | 0 |
| TFT item + augment texts (Thai) | 1,007 | 0 | 0 |
| Hearthstone Battlegrounds cards (Thai) | 3,055 | 0 | 0 |
| Runeterra keywords (Thai) | 69 | 0 | 0 |
| Ours: skill sentences (labels.json `skills`, unique) | 92 | 11 | **92** |
| Ours: food effects (game.json RUNE_SPECIAL) | 28 | 4 | 17 (20 have either) |
| Ours: ui_th.json keys named in the code | 337 | 41 | 6 (49 have "·", " = " or "→") |

Five causes, strongest first:
1. Symbols in place of joining words ("เมื่อล้ม → ตัวเอง ได้…", "A · B · C").
2. Texts that repeat the screen: `r_next_prep` above the button `n_prep`; "เลือกอันนี้" on every card.
3. The glossary page (labels.json GLOSSARY, 22 entries, average 93 characters) reads like a system manual and names a field of our own tool (the "เมื่อ" slot).
4. Maker's texts shown to players: `name_note` `code_done` `code_sub` `end_code_hint` `log_all_hint` `log_done` `log_none`.
5. Several names for one thing: run / รัน / เกม · เงิน / ทอง · ฮีล / ฮิล / ฟื้น · ช็อต / สายฟ้า · อาหาร / รูน (2 food texts still say รูน) · แมตช์ / รอบ · เลเวล / Lv · สวม / ใส่ · คู่แข่ง / ศัตรู.

Clash found: `name_note` says play data is sent to the maker, `g_log_hint` says nothing leaves the machine. No network code in the sample (grep HTTPRequest, HTTPClient, WebSocket, JavaScriptBridge = 0), so `name_note` looks wrong. Not fixed.

## 4. Guideline for the table (Claude's proposal, the owner ordered the table on it; every word below is ค่าเสนอ until he OKs the table)
- Sentences: no "→" and no "·" inside a sentence. Colour already separates the trigger and the numbers (`detail_panel.gd` `_skill_bb` splits at "→", so it needs a new way to find the trigger).
- One word per thing: เกม (run) · รอบ · ทอง · ฟื้น HP · ช็อต (สายฟ้า = only the tribe name) · อาหาร. Keep ดาเมจ and HP.
- Cut a text that repeats the screen (ui-patterns §4 "Hover text on everything").
- Glossary: only words a player needs (ไฟ, ช็อต, เกราะ, มัลติฮิต …), one sentence each.
- Maker's texts hidden from players, but the owner can still copy the Log (he needs it for the Balance Room).
- Meaning never changes: every number, limit and condition of the old text stays in the new one, or the row says what was dropped.

Examples shown to the owner: "เมื่อล้ม → ตัวเอง ได้พลังโจมตี +5 ถาวร" = "เมื่อล้ม ได้พลังโจมตี +5 ถาวร" · "เมื่อโดนตี → ผู้ตี ติดไฟ 2" = "เมื่อโดนตี ทำให้ผู้ตีติดไฟ 2" · "หลังแต่ละแมตช์ → ได้เงิน +2" = "ได้ 2 ทองหลังจบแต่ละรอบ" · "ชนะติดกัน → ทั้งทีม ดาเมจตีที่ทำ +3% ต่อแมตช์ (สูงสุด 30%)" = "ทั้งทีมตีแรงขึ้น 3% ทุกครั้งที่ชนะติดกัน สูงสุด 30%" · "เริ่ม run ใหม่ / ยอมแพ้ run นี้" = "เริ่มเกมใหม่ / ยอมแพ้" · "ต่อไป: จัดทีมรอบถัดไป" = cut.

## 5. ORDER 414b — the table (group 1 sent 28 Dec → claude/preview-set414/notes.md)
Rows = every player text, grouped by screen. Columns: screen · key · now · new · why (changed / cut / kept). Sources in D:/GitHub/automon-scratch/s339zzf/g :
1. `data/ui_th.json` (444 keys; 337 are named in the code, others are built in code such as `tl_*` on the tribe page, or unused: check before cutting).
2. `data/labels.json` `skills` (92 sentences) + the word tables they are built from (WHEN_SHORT, TO_SHORT, DO_SHORT, PERM_TH …) + GLOSSARY (22).
3. `data/game.json` modules.stage RUNE_SPECIAL (28 food effects).
4. Thai text written straight into `scripts/**/*.gd` (shop.gd messages, battle_team.gd tags such as "ฮีล→ตี", validate / save messages): **not listed or counted yet**. Search with python, `grep -P` with a Thai range finds nothing in Git Bash here.
- English: 197 of the 337 keys have a line in `ui_en.json`; who drafts English is still open (339zzo).
- Later, real game: 2 and 3 come from src/core/stage.js + src/game/labels.js, so they need JS + Godot + golden + gate. Food names stay the owner's (set 346).
- Screens used here: automon-scratch/s339zzf/a_th, 23 Dec; some may have changed.
- Security: texts only, no new asset or dependency; no sentence taken from another game.
