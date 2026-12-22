# set 339zs (22 Dec 2026, PC) — shop spots 3–8 built into s342h/g
Continues ../s339zr/notes.md "Next (339zs)". Owner's answers (buttons, 22 Dec): **A1** Reroll / Next round · **B1** empty board: the message stays as long as the button says "ยืนยันสู้"; rest slot: 2.4 s, then it fades · **C1** the prep_layout tab is closed.
Sheets: s339zs-1-fight.png (before / after, TH + EN, 6 states) · s339zs-2-hover.png · s339zs-3-tribe.png. Undo = the *.bak-s339zs files beside each changed file (+ delete scripts/ui/tip_plate.gd and data/ui_shop/s339zs_*).

## Built (apply.py, test copy s339zp/g first, then s342h/g)
- 3 shield A in the tribe column: ../s339z/emb/*_A.png over tribe_emb_steel_0..3.
- 4 prep.gd `_fit_fight`: swords + 8.8 UI + text = one group in the middle of the button, by the real text width. **Moving the swords or the text in the editor no longer has an effect in the game** (moving the whole button does). The scene holds the same places for "เริ่มสู้". test_ui.gd: FightTitle left the "code never moves a scene part" list for this reason.
- 5 ui_en.json: fight, fight_boss, fight_confirm, fight_warn_xs, reroll, g_next_gold; ui_th.json: new key fight_warn_xs. The Reroll word + its tooltip now come from ui_text.
- 6 empty board = full colour, no standing label; first press → plate + "ยืนยันสู้"; two presses stay. The red bar m_empty is no longer shown (key left in ui_th.json, unused).
- 7 new scripts/ui/tip_plate.gd (icon + title + quieter lines on a baked plate) = the message over Fight; 10 px@1920 above the button, centred on it. Rest slot: btn_fight is no longer `disabled`, only looks off (left strip of the button: 0 pixel difference against the old disabled look, no hover, no sink), so mouse and Space reach `_on_fight`.
- 8 RoundBox/Tip = the same script; Style339_tip + TipText removed from the scene. 10 px above the icon, 10 px off the first bench card, ≥ 24 px from the screen edge.
- Plates: s339zs_bake.py, 4.5 texture px per UI, shadow baked in, height 1:1, only the plain middle follows the text width.

## Claude's own calls (tell the owner)
- Wins box: 339zc drew only the lives box. Wins = the one-line plate with the cup in the same gold as the water and today's words ("ชนะ 3/10" / "Wins 3/10"), no extra text invented.
- Font sizes are whole UI units: 12 / 13 / 10 (mock 12.2 / 12.7 / 10.4).

## Checks
- UI + project tests 39/39 on both folders; 7 SCRIPT ERROR lines in the test log, the same number as in 339zr. First run failed 1/39 (the FightTitle check above) → cause = the new centring rule; `_fit_fight` also measured with the wrong font outside the tree, fixed.
- Shots, 0 SCRIPT ERROR: 1920x1080 dark TH + EN (s342h/g) · 1600x900 light TH, 1366x768 light EN, 667x375 dark TH, 844x390 light EN (test copy). Zoom ×3 of the plates: line even, text sharp.
- Rest-slot message: up at 1.8 s, gone at 3.1 s, gone at once when the unit moves out.
- Real click events through the window (test copy, 1600x900): empty board and rest slot both show the message, no fight starts. A popup opened meanwhile draws over the message.
- ไม่ได้ตรวจ: hover with the real pointer (the box was opened by script), design-critique, tell count, full gate, the owner's running editor.

## Seen, not touched
- Still Thai in English, no English word picked: "รอบ" (round box) · "ม้านั่ง" · "ช่องพัก" · tribe names · the tooltip of "Next round".
- Pressing Fight with unworn runes or an open rune offer still uses the red bar.

## Next (339zt)
Owner, after the sheets: "ปุ่มสุ่มใหม่ กับรีโรว ควรแก้มั้ย" (chat was at 268k → answered, nothing changed). The owner has not said OK to spots 3–8 yet.
- Found: the button says "สุ่มใหม่" (ui_th.json reroll, offer_reroll_free, offer_reroll_cost; runrunes.gd 168 + 170) but the shop popup says "รีโรล" (ui_th.json shop_help; scripts/shop.gd 577), and "สุ่มร้าน" also occurs (shop.gd 491 + 575, runlog.gd 17, game.json 54 82 135 136).
- Claude's advice: keep the button "สุ่มใหม่", change "รีโรล" to "สุ่มใหม่"; read the "สุ่มร้าน" spots before deciding (log / rule names may be fine). Ask first. shop.gd texts may be compared with the JS side (port-parity) → check before editing.
- Unclear: the owner may mean the look of the button instead of the word → ask.
