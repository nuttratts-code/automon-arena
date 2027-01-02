# Plan set 346 — runes shown as FOOD (display only)

Owner order 10 Dec 2026 (PC chat): the rune system is shown to the player as food (อาหาร); every effect, value, odd, copy count, scope and save stays exactly as now. Code, data keys, save format and Claude's English docs keep the word `rune`.

## Owner picks (10 Dec 2026)
- **CHANGED 2 Jan 2027 (set 418q B1): the word is ไอเทม (English: item), not อาหาร**, because the 53 picked objects are not food. Read ไอเทม wherever this plan says อาหาร (steps 2, 5a, 5b); the cloche icon goes too (new one open: preview-set418/list-418k.md "418q").
- **A1** one word for all 51: **อาหาร** — economy / scout / enemy-debuff runes become foods too (e.g. "แป้งหมัก" = interest).
- **B1** scope "one" (worn by 1 unit, follows it on move/merge, returns when that unit is sold) = **อาหาร · "จัดให้ 1 ตัว"** · selling the unit = the food comes back. (Was ปิ่นโต; owner set 347 chat 3 E2a, 10 Dec: the word ปิ่นโต is dropped, icon = cloche.) Never "กิน/ใช้หมด".
- **C1** order: names → docs → icons first (no code); game code only after the r38port merge (set 339 step 9, owner orders it) — the r38port branch and sample s342h/g edit the same UI files.
- **D2** (changed 2 Jan 2027, set 420 A1) the owner types the new names in the hub tab "ไอเทม" (53 live runes, TH + EN); Claude shows an old / new table and, after his OK, puts them into the Balance Room, then imports them (HARD RULE 6).
- Gemini 4 Neon High second opinion (14,935 tokens) agreed with A1; its extra wording tips are kept below as proposals.

## Not affected (keep as is)
Effects + all values (Balance Room numbers) · bots + bosses · player saves + ARUN1 run code (store ids like T1/U3, not names) · numeric JS↔Godot parity · web game v132 (frozen set 189, stays "รูน") · arena "rune plaza" scenery (carved stones, slot rings — decoration, not the rune system; keep unless the owner says otherwise at step 0).

## Wording proposals (ค่าเสนอ — owner confirms at step 0 / step 2)
- "เสิร์ฟทุกการต่อสู้" style; held count "มีแล้ว 2/3" → "2/3 ที่".
- Enemy/boss runes → "เมนูศัตรู" / "โต๊ะบอส" (so players do not think they can take them).
- Names usable in TH + EN (no Thai-only puns) — EN names have no Balance Room field yet → step 7.
- Icon families by container + tint (Gemini idea): box = one-unit food (cloche icon, set 347 E2a) · gold-like = economy · green fumes = enemy debuff.

## Steps (tick each when done + pushed)
0. [x] (10 Dec, owner) **E1** Balance Room keeps the word "รูน" (step 6 skipped) · **F3** keep the current rune icons + rune.png + ◆ mark for now, real food art later (step 3 deferred) · **G1** arena rune plaza stays · **H1** web game mixed words OK (not republished) · **I1** gemini.md default = gemini-4-neon-high (done in this commit) · Balance Room has a name field for all 51 runes (+ custom), max 16 characters (22-stage-form.js) → step 1 as planned. Original question list: **Set-start questions, one AskUserQuestion round** (rule A1): ① Balance Room words stay "รูน" or change to "อาหาร" (change = gate + publish, step 6) ② icon source for 48 icons (CC0 placeholder picker / AI pictures / owner art later) ③ arena rune plaza keep (recommended) ④ web game: after step 5 its built page shows mixed words (core messages change in JS too, page not republished) — OK? ⑤ update claude/workflow/gemini.md default model (old `gemini-3.8-flash-high` is gone; `gemini-4-neon-high` now listed). Also check: does the Balance Room name field cover all 51 runes (incl. legend X/U ids)? If not → owner writes the missing names in a review file instead.
   Security: questions only.
1. [ ] **Names (owner, D2):** names come from art/hub/runes/latest.json (set 420 A1) → his OK on the table → into the Balance Room → Claude reads the db (HARD RULE 6) → `cd src && node tools/cfgdiff.mjs <file> --md ../claude/review-YYYY-MM-DD-cfgdiff-revNN.md` → owner picks per cell/group (name cells: Balance Room wins). Closes the open "rune names left" decision (set 251, claude/review-2026-11-08-runenames.md + reviews.md row). Check: cfgdiff shows only the name cells (anything else = ask). Security ③: names are outside text — validate (length, no markup), never innerHTML.
2. [ ] **Thai rule docs (skill rule-change, docs only → main):** claude/shop-merge-rules.md (~31 spots) + claude/combat-rules.md (~20 spots): player word อาหาร, scope one = อาหาร "จัดให้ 1 ตัว" (no ปิ่นโต, set 347 E2a), enemy = เมนูศัตรู; rewrite the "ไม่มีระบบอาหาร / ตัดระบบอาหาร (29 ต.ค.) · รูนมาแทน" lines (shop-merge-rules lines 11, 63, V1.13) so they do not contradict the new name (old food system stays removed; this is a name only). Add one glossary line in each: "รูน (ในโค้ด/เอกสาร Claude) = อาหาร (ที่ผู้เล่นเห็น)". Bump each version +0.1; also claude/backlog.md line "Food removed 29 Oct" + a glossary line in claude/ops-rules.md. Check: `grep -n "รูน"` in both Thai docs → only history lines and the glossary line. Security: docs only, secret grep.
3. [ ] **DEFERRED (owner F3, 10 Dec): current icons stay; do this later as real art.** Exception (set 347 r2, owner C1, 10 Dec): the shop status-row count icon (rune.png book) is redrawn in the set 347 GPT icon family (ปิ่นโต first → owner set 347 chat 3: cloche = the food icon everywhere, E2a; preview-set347/notes.md r2). **Icons (48 rune icons in godot/data/art.json `art.rune` + godot/data/ui_icons/rune.png Kenney book_open + the ◆ text mark):** source from step 0 ②. CC0 route = art/placeholder picker (build_picker.py RUNES table → 3 food options per rune → owner ARTPICK code → tiles + credits). Pictures/picks are prepared now; the art.json rebuild rides the step-5 code branch (godot/ change = gate). Check: 48 keys kept, every tile has source + licence + credit. Security ②: no outside asset without source + licence + credit + owner OK.
4. [ ] **Wait for the r38port merge** (set 339 step 9 — only on the owner's order, no reminders). Nothing to do.
5. [ ] **Code branch `claude/food-346` from main after step 4** (skills port-parity, ui-work, balance-import, merge-code):
   a. godot/data/ui_th.json (~30 lines: offer_*, rune_*, runes_*, b_runes, fm_rn, scout_*, diff_*, m_unworn, li_runes …).
   b. Core result/validation messages (~34 lines, they are in golden fixtures): godot/scripts/runrunes.gd, shop.gd, validate.gd, save.gd, runlog.gd + JS mirrors src/core/runrunes.js, shop.js, validate.js, save.js, runlog.js (JS = reference) → regenerate golden (src/lab/golden*.mjs) → Godot replay identical.
   c. Effect text templates (RUNE_SPEC / RUNE_EFF labels in src/core) — words only, numbers untouched → src/tools/exportdata.mjs → godot/data/game.json (+ hash).
   d. Apply the step-1 names (balance-import) (icons: none — F3).
   e. Tests: godot/tests (test_ui.gd, shots.gd) + src/tests/ui_smoke.py text checks (not yet checked whether ui_smoke asserts "รูน" text — check first).
   f. Ripple check (HARD RULE 8): grep รูน / สวม / rune in every player-facing string (Godot + core) → `ripple:` line in the merge commit.
   g. `cd src && node tools/bootstrap.mjs setup` until PASS → `gate` once → merge-code → CI green.
   Security: no new dependency · validated names · secret grep · shipped build carries only the game.
6. [x] SKIPPED (owner E1, 10 Dec: Balance Room keeps "รูน"). **Balance Room words** — only if step 0 ① says change: src/lab/balance/* labels → gate → skill publish-pages (Balance Room v203). Skip otherwise.
7. [ ] **EN names** — when the EN text file is made (no ui_en.json yet): EN name per rune, checked together with TH (memory: game ships TH + EN).
8. [ ] **Close:** Relay line, reviews.md runenames row → closed, backlog line, handoff; open samples (s342h/g) get the new ui_th.json only if the owner asks.

## Timing
Steps 0–2 now (Dec, ~1 chat + the owner's naming time; step 3 deferred, step 6 skipped). Step 5 ≈ 1 chat after the r38port merge; must land before the itch.io Draft (no date since set 413). Step 6 ≈ 0–1 chat.
