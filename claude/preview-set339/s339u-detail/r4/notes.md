# s339u-detail round 4 (9 Dec, PC) — card ideas on the detail panel (NOT shown to the owner yet)

Owner order: "ลองเอาไอเดียจากการ์ดของเรา ไปออกแบบเพิ่มหน่อย". Owner picks: **D1** card picture box (tribe body + glyph) · **D2** card stat chips · **D3** card name band + coin · **D4** card metal frame round the panel (rarity colour; A1 P6 fill kept) · **E2** 2–3 variants side by side · **F1** fix both r3 leftovers (HUD buttons under the panel hidden while open · no-skill box shows "ไม่มีสกิล" centred).
Owner correction (mid-round): "ทำไมเอาเข้าเกมเลยอะ งานออกแบบไม่ทำข้างนอกก่อนหรอ เสียเวลารอเทสนานมาก" → design variants = PIL mocks on an existing shot FIRST; Godot probe + 288-view overflow pass only after the owner picks.

## What exists (Godot probe, built before the correction — use only as a parts source)
- s339u4_bake_frame.py → s342h/g/data/ui_shop/s339u4/frame_noband_<rarity>.png (card_frame with the name band taken out: bottom 100 rows = top 100 rows turned 180°) + band_<rarity>.png (the card's name band crop, rows 330–400).
- s339u4_panel.gd(.txt) extends s339u3_panel.gd: V1 = our real shop card (107×92 UI) top-left + info column (id · rarity · tribes · row · ตีทุก) · V2 = card ×1.25 centred + info line. Stat grid dropped (chips on the card). Frame NineFrame margin 60, corner_scale (card w − 9)/460.
- Measured: V1 heights 196–235 of 253 at skill font 8 (PL-1, WY-2, PT-6, WN-8). Shots (if the last run finished): automon-scratch/s342h/out_s339u4/r4_{1920,1600}_V{1,2}_*.png (untracked).
## Next (r4 again, outside): PIL mock sheet on the r3 1920 + 1600 shots (claude/preview-set339/s339u-detail/r3/shots): V1 / V2 (+ a V3 if useful) from real pieces (shop card crop from the bench/shop, frame_noband, chips) → owner picks → then one Godot probe run.
