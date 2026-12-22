# set 339zt (22 Dec 2026, PC) — shop page words, Thai + English (s342h/g)
Continues ../s339zs/notes.md "Next (339zt)". Owner's paste-message: **A1** "สุ่มใหม่" everywhere · **B1** spots 3–8 OK · **C1** Claude proposes English words.
Owner's answers (buttons, 22 Dec): **D1** change the 3 shop-page spots only · **E1** also the other Thai words found · **F1** prep_layout tab closed, go · **G1** Round · **H1** Bench · **I1** Extra · **J1** Steel Blaze Thunder Wind Spirit Demon.
Sheets: s339zt-1-left-thai.png (what was left) · s339zt-2-english.png · s339zt-3-thai.png (before / after) · s339zt-4-popup-height.png (found, not fixed). Undo = the *.bak-s339zt files.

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
- Shop window (and every text window from pop.gd) opens far too tall: 456 instead of 235 UI in English, 410 in Thai (before this round too; English made it taller). Cause: `_fit()` measures the height before the text has wrapped at the new width; calling `_fit()` once more later gives 235 (measured). Fix = set the widths first, measure one frame later. Shared by all windows → ask.
- The message bar draws over the tribe column's left edge.
- Windows behind the food / boss / replay / tribe buttons are still Thai in English.

## Next
1. Owner's OK on the shop page + yes / no on the window height fix.
2. Next page, Claude's advice: the rune offer (after a won fight). Look already picked (339zo B1) and built in r38port → bring it into s342h/g, then its English words. After it: the windows (pop.gd, same frame). Battle screen waits for set 350.
