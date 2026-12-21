# set 339zm (21 Dec 2026, PC) — shop-look port into r38port, step 8x-a (WIP claude/r38-port-325 69a59243)
Owner's paste-message: F1 shop only · G1 stop at the shots. Picks this chat: **A1** only pieces r38port already has (give-up window / sys menu s347, lives popup, Fight message = later sets) · **B1** popup frame = one baked plate per width, 9-slice · **C1** main → WIP merge conflicts (8 files: tools/asset-hub/{README.md,export_pics.py,server.mjs}, godot/data/unit_shadows.json, godot/export_presets.cfg, s339l/m/o notes) are solved at step 9, not now (catch-up merge was tried and aborted, WIP untouched) · **D1** Q1 band + K2 bench gap come along.
Found: shop-area nodes of prep_layout.tscn (ShopPlate, ShopPlateFill, OddsTag, Strip, StripFill…) are IDENTICAL in r38port and s342h/g; the layout differs only in the top HUD (sys menu gear + side buttons). s342h/g is far ahead in other sample work (3D card fx, detail panel, sell/summon/switch fx…) — not part of F1.
## Done: 8x-a
`s339zm_bake.py <preview-set339> <r38port godot> <out>` → 7 textures at D = 4.5 px/UI (+ .import, mipmaps on) now in r38port godot/data/ui_shop/s339zm_*. Numbers for the next steps are in r38port claude/plan-set339.md step 8x-a. ×3 corner sheet s339zm-1-check.png: lines even, cuts clean.
## Popups: why NineFrame, not StyleBoxTexture
StyleBoxTexture draws its 9-slice margins at 1 texture px = 1 UI unit, so a 2× texture would show at double size. Plan: pop._panel stylebox → empty with the same content margins + a NineFrame child at index 0 (PanelContainer fits it to the panel; grow = shadow pad). Buttons: same, NineFrame child + flat button (NineFrame already has hover_gain / disabled_tint; pressed ×0.9 needs adding).
## Claude's own calls (owner never stated — show at the 8x-g look round)
- Reference sizes for the 9-slice plates: strip 19.4 × 120 UI · popups 400 UI tall with cut 24 always (the sample cut small popups < 136 UI at 17) · buttons 120 × 40 UI cut 15 (rune rows were 17).
- Q1 band = one 3:1 texture, right 45 % = the fade (THREE mode); the sample faded exactly from LivesNum to the first card's painted edge, per language.
- Odds line colour read at 4.5 px/UI = 41,41,35 (sample 36,36,31 at 1920).
## Next (339zn): plan-set339.md step 8x-b → 8x-g (stop for the owner's look).
