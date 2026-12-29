# set 339zn (21 Dec 2026, PC) — shop-look port, steps 8x-b → 8x-d done (WIP claude/r38-port-325 4f8962ac)
Owner picks this chat: **A1** K2 NOT done — r38port's round_box.gd has no WinsNum/LivesNum (only s342h/g has them), so the bench gap stays 10.86 from the heart; K2 comes with the lives number later · **B1** Q1 band re-baked at the real divider height (round_box.gd icon_h 29.1 + div_extra 7 = 36.1 UI; 8x-a used 40 px@1920 = half).
## Done
- 8x-b ShopPlate = s339zm_panel WHOLE, grow L 26.42 T 22.76 R 20.43 B 22.56, ShopPlateFill hidden · OddsTag = s339zm_odds (same NINE numbers).
- 8x-c Q1Band = first child of Tray/RoundBox, NineFrame THREE end_frac .2434, s339zm_band 828×276; round_box.gd `_layout` places it: screen left edge → heart rect end + band_fade 14.93, divider height + band_pad 12.66 over/under. Bake script fixed (s339zm/s339zm_bake.py part 6: height 36.1 UI, FADE 14.93 UI).
- 8x-d Strip = s339zm_strip NINE margin 114 px, corner_scale .22222, grow 16; StripFill hidden.
- 8x-e BEFORE shot (HARD RULE 5): s339zn-0-before-pop-shop.png (1366×768 light, half size) — with the shop popup open, the 3D shop and bench cards stay bright above the popup's dim layer = cause proven in r38port. No 8x-e edit yet; build notes in the r38port plan line 8x-e.
## Claude's own calls (ask at the 8x-g look round, with the 3 from s339zm/notes.md)
- Q1 band fade end is FIXED where the first bench card sits when the hand is tight (heart end + 10.86 + art inset 4.07), not on the first card itself: the hand is centred, so with 1–4 cards the first card is far right and a band that followed it would cross half the screen.
## Next (339zo): r38port plan-set339.md 8x-e → 8x-g (stop for the owner's look).
