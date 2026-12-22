# set 339zt (22 Dec 2026, PC) — shop page words, Thai + English (s342h/g)
Continues ../s339zs/notes.md "Next (339zt)". Owner's paste-message: **A1** "สุ่มใหม่" everywhere · **B1** spots 3–8 OK · **C1** Claude proposes English words.
Owner's answers (buttons, 22 Dec): **D1** change the 3 shop-page spots only · **E1** also the other Thai words found · **F1** prep_layout tab closed, go · **G1** Round · **H1** Bench · **I1** Extra · **J1** Steel Blaze Thunder Wind Spirit Demon.
Sheets: s339zt-1-left-thai.png (what was left) · s339zt-2-english.png · s339zt-3-thai.png (before / after) · s339zt-4-popup-height.png (first find) · s339zt-6-window-height.png (fixed) · s339zt-5-button-line.png (sample). Undo = the *.bak-s339zt files.

## Built (apply.py: test copy s339zp/g first, then s342h/g)
- Thai: shop window "สุ่มใหม่ 1 เงิน" (ui_th shop_help) · bar "สุ่มใหม่ฟรี (เหลือ 1)" · bar "เงินไม่พอ (สุ่มใหม่ใช้ 1)" (shop.gd reroll; the last one is not reachable, the button is off first).
- **Kept "สุ่มร้าน" on purpose:** rune T4 text (game.json, labels.json) + "สุ่มร้านฟรี +N" when it is taken (the rune offer has its own "สุ่มใหม่" = new rune cards) · run log rr (next to "สุ่มการ์ดรูน") · Balance Room field name.
- English: ui_en.json +18 keys (Bench, Extra, Free, tooltips, whole shop window) · rarity names RAR_EN in popups.gd · tribe names = detail_panel.gd TRIBE_EN, one list for both places (no longer a placeholder) · round_box "Round".
- Tooltips of odds / food / boss / replay / tribe / lock now come from ui_text; the scene's own words are overwritten at start. Lock tooltip = the button's word, so a locked shop says "ปลดล็อก" (was always "ล็อก").
- prep_layout.tscn not edited. The "Close" button is English in the shop window only (key shop_close); the shared key "close" waits for the other windows.

## For the port (JS is the reference)
- src/core/shop.js 308 + 309 have the old two texts → change both sides, rebuild the golden files, gate. The sample's golden files were NOT edited.

## Checks
- UI + project tests 39/39 in s342h/g, 7 SCRIPT ERROR lines in the log = same as before the change.
- Golden shop + save tests were already red in the sample before this round (sample-only rules: xs slot, 398b goldens). With the two texts swapped in a temporary golden: the same 301 / 227 differing lines before and after → only the words changed. Golden restored.
- Every visible text + tooltip listed by script in 8 states: Thai left in English = the message bar only (texts live in shop.gd, wait for the port). In Thai only the chosen words changed.
- Shots, 0 SCRIPT ERROR: 1920x1080 dark TH + EN (s342h/g) · 1600x900 dark TH + EN, 1366x768 light EN, 844x390 light EN + dark TH (test copy).
- ไม่ได้ตรวจ: hover with the real pointer, Spirit / Demon rows on screen, full gate, design-critique, the owner's running editor. The Godot window title still read prep_layout.tscn after F1.

## Found, not touched
- The message bar draws over the tribe column's left edge.
- Windows behind the food / boss / replay / tribe buttons are still Thai in English.

## Round 2 (same evening) — owner's answers after the sheets
**L1** fix the window height, all windows (done) · K answered with a question: "ขอบปุ่มมันขนาดเท่ากันกับ กรอบร้านมั้ยนนะ" (so no OK on the shop page yet) · next page: not answered, not started.
- **L1 built** (apply2.py: s339zp/g, then s342h/g; pop.gd): width first, and `_body.minimum_size_changed` → `_fit`. Corrected finding: only the FIRST window opened after the game starts was too tall, whichever it is (shop 410 or runes 379 instead of 235 / 204 UI), because the labels had not wrapped yet. After: 9 windows x 2 orders TH + EN = height equals the text from the first frame. UI + project 39/39, 7 SCRIPT ERROR lines as before. rune_offer.gd has the same `_fit` code → check it on that page's turn.
- **Border answer (measured on the 1920 shot):** shop panel line ~2.3 px · Reroll / Lock ~3.2 px on top, ~3.8 px at the bottom, two tones (old m338 picture) · Fight ~7 px. Not equal.
- **Sample N1** (s339zt_line.py, runtime swap on the test copy, s342h/g not touched): Reroll + Lock get the panel's line (2.2 px, L1 colours = the recipe the owner took for the popup buttons in 339zk), same size, cuts and fill. Fight stays thick (the main button).

## Round 3 — owner's question (chat at 289k → measured only, nothing changed)
"ดูเส้นแสงของทั้ง 2 ปุ่มหน่อย มันดูไม่ขนานกันอะ มันตรงกันมั้ย". Sheet: s339zt-7-sheen.png.
- **Not parallel, not in line.** Measured on m338_reroll_fill.png / m338_lock_fill.png (4.5 texture px per UI, drawn 1:1): Reroll 57.5° from horizontal (dx/dy 0.637), Lock 50.0° (0.838). Both streaks start at x ~603 and end at x ~506 in the texture whatever the height, so the lower button gets the flatter one. The Reroll line carried on reaches the Lock's top at x 486, the Lock's own starts at 602 = 57 px too far right at 1920.
- N1 (button line) was not answered.

## Verdict: COMPLETE WITH NOTES
Claude's own calls, tell / ask the owner: the exact English sentences of the shop window help + the gold tooltip · Lock tooltip says "ปลดล็อก" when locked · "Close" in English only in the shop window.

## Next (339zu) — shop page, two buttons
1. Sample first (runtime swap on s339zp/g as s339zt_line.py / probe "now" + "new"): **S1** (advice) Lock's streak at Reroll's angle and on the same straight line through both buttons · **S2** same angle, each starts at its own x · S3 keep; together with **N1** (panel's line on both buttons). Redraw the streak in the two fill pictures: find the baker first (scripts/ui/plate_bake.gd names m338_*; else ../s338*), keep colours + grain. Show both together, then build after the owner's yes.
2. Building: pictures only (same names, *.bak) → the scene file stays untouched; ask whether the prep_layout tab is closed anyway.
3. Owner's OK on the shop page → next page, Claude's advice: the rune offer (look picked in 339zo B1, built in r38port → bring into s342h/g + English words). After it: the windows (pop.gd). Battle screen waits for set 350.
