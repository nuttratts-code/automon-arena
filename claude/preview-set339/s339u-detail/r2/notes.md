# s339u-detail round 2 (8 Dec, PC) — right-docked tall card panel in the shop frame look (MOCK only · s342h/g game files untouched · r38port untouched · values same · no gate/publish)

Owner reference picture was NOT attached in this chat → built from the r1 notes description (stacked sections; nothing copied from that game).
Owner picks: A = under the shop, small gap, may cover Fight (then K2 below) · B = width so the field units are not covered · C1 Lv tabs under the picture,
buy/sell full-width button at the bottom, คำศัพท์ small link in the hint line · D2 gold shop-frame look · E1 sections ① name + rarity ② picture + tribe + row
③ cooldown box left + stat lines in the card-chip colours right ④ skill box, key words coloured ⑤ hint · F1 hint "แตะพื้นที่ว่างเพื่อปิด" ·
G1 right edge = shop frame right · H1 the 📖 💀 row may be covered while open · **K2 bottom stops above the bench** (owner, after Claude showed that a panel
down to the Fight bottom covers bench card 5 + the overflow slot).

## Mock (probe s342h/g/tools/card3d_test/s339u2_panel.gd, copy here as .gd.txt; hides the game card + MsgBar, builds a new panel at run time)
Rect (canvas units): left = front field cell right + 4 · right = ShopPlate drawn right · top = ShopPlate drawn bottom + 4 · bottom = bench top − 4
→ 1920×1061: x 595.6–807.1, y 120–372.8 (212 × 253) · 1600×900: x 587.4–800.1 (213 × 253). Gap 4 = Claude's pick for "นิดเดียวพอ".
Frame = duplicates of Top/ShopPlateFill + Top/ShopPlate (NineFrame, same grow) · inner boxes = m338_info fill + border (corner_scale 0.11) ·
stat icons data/ui_icons/px12s_* · value colours = shop_card.gd CHIP_COL · skill: trigger (text before →) accent bold, numbers gold (not Lv digits).
Sheet: s339u2-sheet.png (1920 full · 1:1 zoom PL-1 / WY-2 owned / PT-6 · 1600 full).

## Problem: height — 37 of 48 characters overflow
Content height (288 = 48 chars × shop/owned × Lv1–3): no skill 244 (fits) · 2-line skill 264 (+11) · max PT-6 344 (+91); panel 253.
Showing only the viewed Lv's skill lines (drop faded lines) → max 324, the count of overflowing characters stays 37. Small picture in the header saved only 3.
Over: 264 most · 284–287 HL-7 PL-2..5 PL-7 SF-4 SF-6 PT-4 WN-6 · 304 WY-7 PT-7 PT-8 WN-5 · 324 WN-8 · 344 PT-6.
**Next:** owner picks the overflow fix (skill box scrolls · panel grows over the bench only when needed · smaller text · other) → round 3 mock.
