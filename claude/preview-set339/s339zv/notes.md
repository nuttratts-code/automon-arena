# set 339zv (22 Dec 2026, PC) — shop cards check + rune / food offer page (samples, s342h/g NOT touched)
Continues ../s339zu/notes.md "Next (339zv)". Owner's paste-message: A1 "shop page OK" was the advice, the owner filled in the A2 blank: "ตรงจุดการดมีอะไรต้องแก้มั้ย" → cards checked first, then the next page. Sample first; ask whether the scene tab is closed before the build.
Everything below sits in the test copy D:/GitHub/automon-scratch/s339zp/g only (it is now AHEAD of s342h/g).

## 1 Shop cards (17 creatures, dark 1920 + light 1366; empty slot, locked, gold short)
Fine: stat chips centred, empty slot, padlock, light theme, frames. Found two small things → sample K1 (s339zv-1-card-price.png):
- Price sits 2 px lower than the name at 1920 (base line row 224 against 222). K1: Price + Coin 1 UI unit up → 222 = 222. The card viewport rounds Controls to whole UI units, so 0.9 does nothing, 1.0 works.
- "Cannot pay" red (255,106,90) is dark on the purple / brown footer: contrast 3.7. K1 = the Reroll price red GF_RED (255,128,112) → 4.2, one red on the page.
- Files of the sample: scenes/shop_card.tscn + data/ui_shop/shop_theme.tres. Every shop card shows it (shop, bench, detail panel). Picked: the colour only, see the answers below.

## 2 Rune / food offer page (look B1, picked in 339zo) — apply.py
Sheets: s339zv-2-offer-look.png (now / R1 / R2) · s339zv-3-fixes.png · s339zv-4-english.png.
- Brought over from r38port: pop_skin.gd + 4 pictures, as_dark (theme.gd), tribe_icon (shop_card.gd), pressed_gain + toggle_off (nine_frame.gd, default = old drawing; open_seams kept and on for these buttons), rune_offer.gd.
- **R1** = B1 as picked (rune cards = blue-grey code box, 4 cut corners) · **R2** (advice) = rune cards on the painted gold button plate: follows the later-found clash with the owner's frame rule 339ze (something to press inside = gold), the 2-cut main shape and "no code-drawn lines". R2 is only in the shot script so far (`_gold_cards`), port it into `_card` when picked.
- Fixed on the way (in both): pick buttons on one line whatever the text length · the third card's right line was cut (186.67 rounded up to 187) → floor · tribe buttons 44 → 54 high, their two rows touched the frame · icon frame stretched when a name takes two lines.
- Window height (339zt L1): this page did not show the fault at 1920 (247 UI in the first frame, before and after); the same guard is in, harmless.
- **Word:** the result screen already says "ต่อไป: เลือกอาหาร 1 จาก 3" / "เลือกอาหาร →", then this page says "เลือกรูนฟรี". Sample shows **W1** อาหาร (texts = const FOOD in the shot script, not in ui_th.json yet) · W2 = keep รูน until set 346. W1 goes ahead of plan-set346 C1 (words after the port) for this page only.
- English: 16 keys in ui_en.json, rarity Common / Rare / Legendary, tribe names = the 339zt list. Rune names + descriptions stay Thai: no English field yet (plan-set346 step 7). The keys rune_held / rune_growth / rune_flag_tribes are shared with the rune window, which gets those three words in English too.

## Checks
0 SCRIPT ERROR: dark 1920 TH + EN, light 1366 TH, dark 844x390 TH, 6–7 states each · x3 zoom of corners, card, buttons: lines whole, no dots · tells 2 (nested boxes, three equal cards = owner's B1).
ไม่ได้ตรวจ: UI + project tests, real pointer hover / press, 667x375, design-critique (skill not in this session), the owner's running editor.

## Rebuild
apply.py <game> D:/GitHub/automon-scratch/r38port/godot → headless import → apply_card.py <game>. Shots: run.sh (s339zv_offer.gd.txt), s339zv_cards.gd.txt.

## Owner's answers (22 Dec, buttons) — nothing built yet, the chat was at 252k
**K = "แก้แต่สี ไม่ต้องขยับ"** colour only, price + coin do not move (apply_card.py cut down to that; the move is undone in the test copy, so s339zv-1 shows more than was picked) · **R2** gold rune cards · **W1** อาหาร · **E1** the fixes + English words OK, tabs shop_card.tscn + prep_layout.tscn closed, "ใส่เลย".

## New order (same evening): the sell box — picture owner-sell-box.png
"แก้จุดขายด้วยเอาแบบเดิม ปรับแค่ตรงกล่องข้อความขาย" = keep the sell zone as it is (dark red panel, red line, red tinted creature), change ONLY the text box "ขาย (coin) +N".
What the picture shows: the dragged creature lies over the box and hides the coin and "+N"; the box is a small red-lined plate in the middle of the panel. The owner did not say what to change → ask first (Claude's guess: the text must stay readable while dragging: box beside the creature / at one side / drawn over it).
Code: s342h/g scripts/ui/prep.gd `_sell_plate`, `_sell_lbl`, `_sell_lbl2` (built ~902 ff.), scripts/ui/drag_card.gd (the dragged picture).

## Next (339zw)
1. Build the picks in the test copy s339zp/g (it already holds everything of apply.py + the brighter red): R2 = move `_gold_cards` of the shot script into rune_offer.gd `_card` (content pad 9, open_seams) · W1 = const FOOD of the shot script into data/ui_th.json + m_offer_first ("เลือกอาหารรางวัลก่อน (หรือกด \"ไม่รับอาหาร\")") → UI + project tests → the same into s342h/g (copy .import files + imported pictures from the test copy as in 339zu, no headless import beside the open editor) → shot check → owner looks in Godot.
2. Sell box: question + sample first, build after the owner's yes.
3. Then the next page = the windows (pop.gd; pop_skin.gd is there by then).
