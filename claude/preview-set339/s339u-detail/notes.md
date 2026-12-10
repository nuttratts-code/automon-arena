# s339u (detail) (8 Dec, PC) — shop unit card as a fixed battle-style panel on the empty right side (MOCK only · sample s342h/g untouched · values same · no gate/publish)

Owner order: "ออกแบบหน้านี้ใหม่ ให้ทำงานเหมือนหน้าต่อสู้ และให้ฟิคตำแหน่งไว้ตรงด้านขวาที่ว่าง ไม่ให้ทับร้านค้า" (the card detail, unit_card.gd, today floats next to the tapped card and covers the shop).
Picks: **A1** battle behaviour (fixed spot · tap a card = show / switch · tap empty ground = close) + battle plate (battle_team.gd _card299, P6: cut corners TL+BR, #16283a 0.84 top-lit, 1 px #e6dcc0 edge, dark outer line, own-blue L mark), content as now ·
**B1** right edge = shop frame (dock) right edge, under the HUD button row (📖 💀 = HudButtons: rune / diff / legend / menu) · **C2** tap on the panel (not a button) closes it, like battle · **D2** mock first, no game edit.

## Mock (probe g/tools/card3d_test/s339u_detail_mock.gd — moves the open card + swaps its plate at run time; game files unchanged)
Sheets: s339u-1920-mock.png (before / shop card / bench card / tallest PT-6) · s339u-1920-bench5.png · s339u-1600-zoom.png.
Measured (canvas units, 1920 = 868×480, 1600 = 854×480): dock right 804 (1600: 797) · HudButtons bottom 184 · Fight top 401.7 · resting bench with 5 cards top 376.8 (x 179–689).
Card height at width 400 (width 330/400/460 gives the same heights): 204 for 37 of 48 characters; 229–231: PL-3 PL-5 PT-7 PT-8 SF-4 SF-6 WN-5 WY-7 HL-7; 256 WN-8; 281 PT-6.
**Problem:** free band 184 → 377 (≈180 with gaps) is shorter than even the common 204 card: a full bench covers the panel bottom; tall cards reach the Fight button.
Options shown (E1 compact + battle page flip · E2 up under the shop frame over the HUD row · E3 wide 2-column band · E4 allow overlap) — **owner answered instead with a reference picture.**

## Owner direction (end of chat, NOT started — chat hit 173k): "ให้อยู่ในลักษณะนี้" + a picture of a similar game's shop screen
The reference (describe only — never copy its names, text, art or exact look): a TALL panel docked to the screen's right edge, from near the top down to just above the battle button, sections stacked:
① header strip: name left · rarity right ② picture box (creature) + tribe tag ③ a cooldown box on the left + coloured stat lines on the right (one colour per stat kind)
④ skill text box (key words coloured) ⑤ a footer hint line. The team/bench/shop sit left of it, so nothing is covered.
Next chat: ask the unsure points first (top / bottom edges vs the shop strip, HUD row and Fight button · width · does the shop strip / HUD move left to make room · which sections + which of our data goes in each · Lv1–3 tabs + buy / sell / คำศัพท์ placement · plate look battle P6 vs new) → mock (D2) on a fresh shot.
The probe above is the base (placement + plate drawing); its all-character height pass gives the overflow check.
