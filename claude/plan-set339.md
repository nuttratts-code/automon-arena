# Plan set 339 — shop samples (gui327) → real shop code (branch claude/r38-port-325)

Owner picks 4 Dec (set 339c): C1 continue `claude/r38-port-325` (worktree `D:/GitHub/automon-scratch/r38port`) · D1 port the WHOLE shop look from gui327 (sets 326–339) · E1 tribes with 0 units hidden · F1 this chat = bake + plan, code in new chats.
Skills: ui-work (2b ui-patterns, 4e shots, 4f critique) → merge-code. Security: only own baked PNGs + existing fonts (no outside assets) · secret grep before each commit.
Source of truth for each piece = the gui327 part scenes `scenes/s333_parts/p1_shop · p2_hud · p3_board_popups · p4_tribes · p5_bench · p6_info_fight.tscn` + notes claude/preview-set338/notes.md, claude/preview-set337/notes.md, claude/preview-set326/notes.md. gui327 is NOT in git: copy only what the port needs.

## Steps (tick = done + pushed)
- [x] 0. Tribe column pieces baked (r13, owner OK): `claude/preview-set339/bake/` = tribe_emb_<tribe>_<0..3>.png (90 px = 20 u) · tribe_row_{on,off}.png (plate behind the emblem centre, BR cut, α105/75) · tribe_count_box.png · tribe_divider.png (Gut line) · spec.json (every size/colour/font). Base strip reuses data/ui_shop/plate_d1_odds_{fill,border}.png. Rebuild: `BAKE=bake python s339t_tribes2.py <gui327> <gui327>/out/s339/full_5.png .`
- [x] 1. Inventory (339d, 4 Dec) — table below. Check: every node path of the 6 part scenes was compared with r38port `scenes/prep_layout.tscn` + its instanced scenes (part scenes = prep_layout with a `Layout/` prefix and the instances expanded inline, 526 paths vs 68).
- [x] 2. Pattern check (ui-patterns 2b) + frontend-design skill once for the port. (339d: look already owner-picked sets 326–339 → refs TFT §1e layout + FF Resonance light; decisions = 2-layer gold master frame · top-left single-diagonal light · icon-only buttons above 5 slots; no changes)
- [x] 3. Shop plate + odds tag + reroll/lock (p1): Fill + Border NineFrames, odds tag placement, A2c icon-only reroll/lock over 5 slots (70-unit frames m339_*_icon_*), cards scale 6/7/8 slots. Check: shots 5–8 slots vs gui327 out/s339/s339-slots-A2c.png. (339d: r38port 79fcfa62 · `shots.gd --slots` · test_shop_icon_only_above_5 · ui+project 36/36 · seen: AUDIT clip on card names at 7/8 slots + name font size differs 5 vs 6 slots → old card, redone in step 4 · fixed on the way: shop cells now follow the shop size (a 6th rune slot used to have no cell))
- [x] 4. Shop card + stat chips (p1/p3/p5: px_num digits, chip icons, card frames from s332/s333). Check: shot vs gui327 shop shot. (339e: r38port 559a412a · p1 card frames were embedded ImageTextures → matched to files: frame + shadow = gui327 s332 bakes, body = taller crop (5 exact from p1, fiend made by the same crop), mask = new card_mask.png · pills removed (hidden in sample) · chips code-built from px_plate/px_num/px12s, colours = s334h MAIN · AUDIT clip at 7/8 slots was a false alarm (audit compared unscaled text with the scaled box) → shots.gd fixed · test_shop_card_chips · ui+project 37/37 · shots out/s339e · seen: on 844×390 card names 6.5 px + chip digits tiny (gui327 look is drawn for 1920) → owner question, step 8)
- [x] 5. Bench tray + sockets + info panel (p5/p6, m338 master frames). Fight button stays OLD (owner 3 Dec).
- [x] 6. Tribe column (p4) from step 0 pieces: closed = emblems only on the strip; tap toggles open rows; reached tribes first, divider, then the rest; 0-unit tribes hidden (E1); data from RULES.tribeSteps. Replaces tribe_row.tscn / tribe_divider.tscn look in prep.gd `_fill_tribe_row`.
- [x] 7. Tests: tests/test_ui.gd (tribe toggle, hidden 0-unit tribes, icon-only reroll at > 5 slots) + tests/shots.gd states; ui_th.json captions ↔ src/game/run.
- [ ] 8. Shots PC 1366×768 · 844×390 · 667×375 (+dark) → AUDIT lines clean → design-critique + accessibility-review → owner look round.
- [ ] 9. Then plan-set325 step 8/9: merge-code (setup → gate once → merge, ripple line) — one merge for set 325 + 339.

## Step 1 inventory (gui327 → r38port `godot/`)
Facts: gui327 `scripts/ui/prep.gd` == r38port prep.gd (byte-same) → the samples changed only scenes, a few ui scripts and pictures; all live behaviour (A2c icon-only reroll/lock above 5 slots, card scale 6/7/8, tribe column open/close, 0-unit tribes hidden) exists only as runtime samples (`tests/s339_slots.gd`, PIL script for the tribe column) → must be written as real code in prep.gd. gui327 has no `scenes/` other than `s332_frames / s333_shop / s333_shop_all / s333_parts/*` new; prep_layout / shop_card / bench_socket / tribe_row / odds_item / shop_pill .tscn are untouched there.

| # | Piece | gui327 source | r38port target | Kind |
|---|---|---|---|---|
| 1 | NineFrame Fill + Border recipe (2 layers) | `scripts/ui/nine_frame.gd` (same) · p1–p6 `*Fill` siblings | every framed node in prep_layout / shop_card / bench_socket | scene change |
| 2 | Shop plate | p1 `Layout/Top/ShopPlateFill` + `ShopPlate` · `data/ui_shop/plate_d1_shop_{fill,border}.png` (+ `plate_d1_shop.png`) | prep_layout `Top/ShopPlate*` | new pictures + scene |
| 3 | Lv / odds tag | p1 `OddsClip/OddsTag(+Fill)`, `ShopOdds/OddsRow` (Lv \| gem divider = Gut gold α0.5, placement set 339 odds) · `plate_d1_odds_{fill,border}.png` | prep_layout `Top/ShopOdds` + `odds_item.tscn` | new pictures + scene |
| 4 | Shop gutter line | p1 `Layout/Top/Gut` | prep_layout `Top/Gut` | scene values |
| 5 | Gold chip | p1 `Layout/Top/ChipGold` · `m338_chip_{fill,border}.png` · `coin_s336t.png` | prep_layout `Top/ChipGold` | new pictures + scene |
| 6 | Reroll / Lock (normal ≤ 5 slots) | p1 `Top/Reroll`, `Top/Lock` (Frame + FrameFill + icon + text) · `m338_{reroll,lock}_{fill,border}.png` · `icon_{reroll,lock,lock_open,heart,trophy}_s336t.png` | prep_layout `Top/Reroll`, `Top/Lock` | new pictures + scene |
| 7 | Reroll / Lock icon-only (> 5 slots, A2c) | runtime only: `tests/s339_slots.gd` · `m339_{reroll,lock}_icon_{fill,border}.png` (70-unit bake) | prep.gd (slot-count layout) | NEW code + pictures |
| 8 | Card scale 6/7/8 slots (×1 / ×0.90 / ×0.79) | runtime only: `tests/s339_slots.gd` | prep.gd shop dock layout | NEW code |
| 9 | Shop card | p1 `Dock/Shop/s_N/ShopCard/Card/*`: ClipMask/Body/Pic, Frame, Badge(2)/Glyph (`glyphol_<tribe>.png`), Name, Coin, Price, Pills, **Chips/Row0/Chip_{hp,atk,armor}** (Plate + IconBox/Icon `ui_icons/px12s_*.png` + Num px_num), Owned, UpStar · `card_frame_*`, `card_body_*`, `pill_fr_*`, `gem_*` | `scenes/shop_card.tscn` + `scripts/ui/shop_card.gd` | scene + code (chips new) |
| 10 | 1.2K / 1M number short form | `scripts/ui/shop_card.gd` (+13 lines, set 336 S335h) | `scripts/ui/shop_card.gd` | code |
| 11 | Pixel digits / coin price / picture box / pixel plate / part bg | `scripts/ui/px_num.gd`, `price_coin.gd`, `px_plate.gd`, `part_bg.gd` (new) · `pic_box.gd` (same) | `scripts/ui/` | NEW scripts (part_bg = sample-only bg → skip) |
| 12 | Theme font | `data/ui_shop/shop_theme.tres` (Mitr → IBM Plex Sans Thai SemiBold + spacing variations) | same file | changed |
| 13 | HUD buttons + message bar | p2 `Top/HudButtons/*`, `Top/MsgBar` | prep_layout same paths | scene values |
| 14 | Board + unit card + menu popup | p3 `Field/Board` (ColBack/Mid/Front, b_x_y, UnitChips), `UnitCard`, `Menu` | prep_layout `Field/Board` · `unit_card.gd` · popups | scene values (+ UnitChips new) |
| 15 | Tribe column (r13) | p4 = OLD chip look (m338 chips) — superseded by `claude/preview-set339/bake/` (24 emblems, row on/off, count box, divider, spec.json) + base strip `plate_d1_odds_*` | prep.gd `_fill_tribe_row` · `tribe_row.tscn` · `tribe_divider.tscn` | NEW code + pictures |
| 16 | Bench tray + sockets | p5 `Tray/BenchTrayFill` + `BenchTray`, `Bench/n_N` (FrameFill, Frame, Plus, Pic, Level, StarText) · `m338_{tray,socket}_{fill,border}.png` | prep_layout `Tray/BenchTray`, `bench_socket.tscn` | new pictures + scene (+ StarText) |
| 17 | Info panel | p6 `Tray/Info` (FrameFill + Frame, Row: title, Div, wins, hearts) · `m338_info_{fill,border}.png` | prep_layout `Tray/Info` | new pictures + scene |
| 18 | Fight button | p6 `Tray/Fight` | — | **stays OLD** (owner 3 Dec) |
| 19 | Arena bg behind parts | p* `ArenaBg` · `s333/s333_bg.png` | — | sample only, skip |
| 20 | Not used by the parts | `data/ui_shop/{deep6,deep6s,flat6,flat9,g2*,g3c,s332,s333}/`, `*_noF1.png`, `plate_fill9{0,7}_s336z.png`, `coin_s333_small.png`, `icon_lock_s336t.png`, `data/fonts/pixel_try/` | — | skip unless a step finds a reference (fill90/97 are referenced by p1 → check in step 3) |

Notes for later steps: m338 textures are baked at ONE drawn size (set 338 note) → any frame whose size changes at runtime (reroll/lock 202 ↔ 70 units, odds tag width, tribe strip height) uses its own bake or a NINE margin that never squeezes the middle below the source; `.import` files copied from `plate_d1_shop.png.import` (mipmaps). Security: all pictures are our own bakes; fonts already in the repo (IBM Plex = OFL, credits.json check in step 7).

## 339f (4 Dec, PC) — r38port c49254e4 · 3ea0d4a0 · 8fed7dc3
- Owner A1 (card name/price stay as gui327) · B1 (run 5–7, stop at step 8) · C1 (open tribe column: tap a row = that tribe's popup, tap elsewhere = close; closed tap = open).
- Step 5: m338 tray/socket/info border + Fill, trophy/heart → s336t; shot = gui327 (claude/preview-set339/s339f-bench-vs-gui327.png). Step 6: r13 bakes in godot/data/ui_shop/tribe_*, strip plate_d1_odds, emblem + steps rows measured against r13 (same y within 1 px). Step 7: test_tribe_column_toggle, Godot 66/66. PROVENANCE rows added for all set 336–339 shop pieces.
- Step 8 shots r38port/out/s339f/s8 (1366×768 · 844×390 · 667×375, light + dark), sheet claude/preview-set339/s339f-step8-sheet.png. AUDIT: clip/off clean; small = Lock 23 px on phone (from step 3); tiny = phone text (card names 6.5 px, open tribe rows 6.1 px, odds 7.3 px). **Waiting for the owner look round** (text size on small screens) → then step 9.
