# Plan set 339 — shop samples (gui327) → real shop code (branch claude/r38-port-325)

Owner picks 4 Dec (set 339c): C1 continue `claude/r38-port-325` (worktree `D:/GitHub/automon-scratch/r38port`) · D1 port the WHOLE shop look from gui327 (sets 326–339) · E1 tribes with 0 units hidden · F1 this chat = bake + plan, code in new chats.
Skills: ui-work (2b ui-patterns, 4e shots, 4f critique) → merge-code. Security: only own baked PNGs + existing fonts (no outside assets) · secret grep before each commit.
Source of truth for each piece = the gui327 part scenes `scenes/s333_parts/p1_shop · p2_hud · p3_board_popups · p4_tribes · p5_bench · p6_info_fight.tscn` + notes claude/preview-set338/notes.md, claude/preview-set337/notes.md, claude/preview-set326/notes.md. gui327 is NOT in git: copy only what the port needs.

## Steps (tick = done + pushed)
- [x] 0. Tribe column pieces baked (r13, owner OK): `claude/preview-set339/bake/` = tribe_emb_<tribe>_<0..3>.png (90 px = 20 u) · tribe_row_{on,off}.png (plate behind the emblem centre, BR cut, α105/75) · tribe_count_box.png · tribe_divider.png (Gut line) · spec.json (every size/colour/font). Base strip reuses data/ui_shop/plate_d1_odds_{fill,border}.png. Rebuild: `BAKE=bake python s339t_tribes2.py <gui327> <gui327>/out/s339/full_5.png .`
- [ ] 1. Inventory (start of next chat): diff gui327 vs r38port `godot/` — scenes/s333_parts/*, scripts/ui/*.gd (px_num.gd, price_coin.gd, pic_box.gd, nine_frame.gd …), data/ui_shop/* (m338_*, plate_d1_*, m339_*_icon_*, glyphol_*, chips/icons, fonts) → table "piece · gui327 file · r38port target · new/changed" in this plan. Check: table covers every node of the 6 part scenes.
- [ ] 2. Pattern check (ui-patterns 2b) + frontend-design skill once for the port.
- [ ] 3. Shop plate + odds tag + reroll/lock (p1): Fill + Border NineFrames, odds tag placement, A2c icon-only reroll/lock over 5 slots (70-unit frames m339_*_icon_*), cards scale 6/7/8 slots. Check: shots 5–8 slots vs gui327 out/s339/s339-slots-A2c.png.
- [ ] 4. Shop card + stat chips (p1/p3/p5: px_num digits, chip icons, card frames from s332/s333). Check: shot vs gui327 shop shot.
- [ ] 5. Bench tray + sockets + info panel (p5/p6, m338 master frames). Fight button stays OLD (owner 3 Dec).
- [ ] 6. Tribe column (p4) from step 0 pieces: closed = emblems only on the strip; tap toggles open rows; reached tribes first, divider, then the rest; 0-unit tribes hidden (E1); data from RULES.tribeSteps. Replaces tribe_row.tscn / tribe_divider.tscn look in prep.gd `_fill_tribe_row`.
- [ ] 7. Tests: tests/test_ui.gd (tribe toggle, hidden 0-unit tribes, icon-only reroll at > 5 slots) + tests/shots.gd states; ui_th.json captions ↔ src/game/run.
- [ ] 8. Shots PC 1366×768 · 844×390 · 667×375 (+dark) → AUDIT lines clean → design-critique + accessibility-review → owner look round.
- [ ] 9. Then plan-set325 step 8/9: merge-code (setup → gate once → merge, ripple line) — one merge for set 325 + 339.
