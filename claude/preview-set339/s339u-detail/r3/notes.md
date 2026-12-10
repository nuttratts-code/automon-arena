# s339u-detail round 3 (9 Dec, PC) — card detail panel in the battle-screen look (MOCK only · s342h/g game files untouched · r38port untouched · values same · no gate/publish)

Owner order: "ออกแบบต่างๆใหม่ ให้เป็นสไตล์เรา อ้างอิงจากค่าต่างๆ หน้าต่อสู้" — keep the K2 rect (r2: under the shop → above the bench, 212×253 at 1920, 213×253 at 1600) and the r2 slot order.
Owner picks: **A3** show both frames (A1 = whole P6 plate · A2 = shop gold frame outside, battle look inside) · **B1** battle stat block · **C1** skill font shrinks like battle r35z7 · **D1** Lv tabs / buy button as battle plates.

## Values taken from battle_team.gd (s299 console + _card299 + _pl299 P6)
- Plate P6: fill #16283a ×0.84 (picked #24425a ×0.90), lit top (+16 % → −18 %), dark outer line 1 px (0.05,0.05,0.06,0.85), cream edge #e6dcc0 ×0.45 (picked 0.83), cut corners top-left + bottom-right (k 5; tabs 3), own-side L mark top-left in OWN_COL (A1 only).
- Text = outlined (_w5num, outline 3, #0a0d12 ×0.8): name 11 bold #e8eef2 · rarity 8 bold rarity colour · tribe 10 bold · row 8 dim (#c9d3da ×0.62) · HP 14 bold #b5e08f + "HP" 8 dim + 2 px bar #7cc455 · "ตีทุก" 8 dim + value 9 bold + 1 px line #8fb8ff · grid ตี/ครั้ง/ไฟ/ฟ้า/เกราะ/ฮีล 8 dim + number 10 bold TAG_COL3 (×N for multi), missing = "–" 9 ×0.28 · hint 8 dim · คำศัพท์ 8 bold accent.
- Inner boxes: thin dark cut plate (0.03,0.05,0.08 ×0.42, cream edge ×0.14) — Claude's pick (battle console has no inner boxes).
- Tabs: P6 plate, picked = #24425a + bright edge + white bold 9, others dim 9 · buy = cut plate OWN_COL darkened 35 % · sell = FOE_COL darkened 40 % · cannot pay = #3a4450.
- Skill: white, r2 colours kept (trigger accent bold, numbers gold), other-Lv lines faded (r2), font 8 → 7 → 6 → 5 until the panel fits (battle r35z7 rule).

## Result (probe s342h/g/tools/card3d_test/s339u3_panel.gd, copy here as .gd.txt; full shots in the owner checkout claude/preview-set339/s339u-detail/r3/shots, untracked)
- 288 views (48 chars × shop/owned × Lv1–3), both A1 and A2, 1920 and 1600: **0 overflow** · skill font 8 = 270 views, 7 = 18 views, 6/5 = none. PT-6 (r2 tallest, +91) now fits at 7.
- Short cards (no skill) leave an empty skill box ~60 tall (panel height fixed by K2).
- A1: P6 is see-through like in battle (×0.84) — the 📖 0 counter behind shows faintly through the picture box.
Sheet: s339u3-sheet.png (1920 full A1 · 1:1 A1 and A2 PL-1 / WY-2 owned / PT-6 · 1600 full A1 · 1:1 1600 PT-6 A1 + A2, WN-8 Lv2).
**Owner pick (9 Dec): A1** (whole P6 plate; A2 dropped). **Next:** owner comments on A1 → round 4 or done (port only on owner order).
