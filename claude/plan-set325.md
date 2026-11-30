# Plan set 325 — r38 arena + new battle UI into the real Godot game

Branch `claude/r38-port-325` (worktree `D:\GitHub\automon-scratch\r38port`), from main 6fe018a7 + `claude/shop-fix-324` (88a2ada6, merged ec853301).
Sources: plan-set236 step 4 · plan-set238 step 7 · sample code `automon-scratch/g286` (not git; env-flag driven) · look target = `automon-scratch/out/s302_s321eq11_pc/*.png` made by `automon-scratch/shoot_s302r43.sh` (flag values there = the values to bake in) · prep camera = g v47 D1 (`s239t/live_v47.sh`, notes claude/preview-set230/s239_notes.md).
Deadline: arena in by 14 Dec (set 304 X1). Gate before every merge to main (HARD RULE 3).

## Owner picks (set 325, 30 Nov)
A2 arena + battle UI together, one merge · B1 flat ground, slot frame only while dragging in prep (no rune rings / foot stars / tribe marks) · C1 unit shadows as in the sample (hub feet + oval, long sun shadow, sun shading) · D1 battle screen + run-end screen as in s321 · E1 arena files as they are (~23 MB referenced) · F1 no publish / no itch zip, merge to main only. Earlier: set 324 A1 port now, B1 v47 prep zoom D1.

## Rules for the port
- **Never copy g286 core files** (scripts/battle.gd, characters.gd, save.gd, shop.gd differ from main by thousands of lines = old code + old creature IDs, set 285). Main's core + data win; port only scripts/ui + scenes + art.
- No env flags in the real game: every `OS.get_environment` sample switch becomes a constant with the shoot_s302r43.sh value (or the code path is dropped when the flag was off).
- Characters from the hub (owner rule set 268): unit_shadows.json for flip/scale/feet/shadow/frames.
- Security (HARD RULE 9): arena art = owner AI art (set 219 D conditions, security.md part 2) → PROVENANCE rows; no new outside code; editor/test-only scripts excluded from export; secret grep before each commit.

## Steps (tick = done + pushed)
1. [x] **Arena files** — copy only what `arena_r38.tscn` references (527 files, ~23 MB; skip s239a/b scn/tscn and unused 3d glb) + the painted backdrop set from `s239cut/one_v19` (one_nosky_v43, sky_tex_v29, tree_mask_v35, water.txt) → `godot/art/arena_r38/`; fix res:// paths; `--import` clean. Check: headless load of the scene, no missing resource. Security: PROVENANCE.csv rows (AI art, owner), no tools/tests copied.
2. [x] **stage3d** — load arena_r38 instead of runeplaza.glb; slot positions from `Slots/*` markers; battle camera = GameCam; prep camera = v47 D1; drop rune rings/foot marks (B1) and add the prep drag slot frame. Check: test_ui camera/slot tests updated, shot prep + battle.
3. [ ] **Arena live look** — port the s239_prep.gd effects (backdrop + water + sky + tree sway + petals + birds + rays + tone/fg tone) into `scripts/ui/arena_fx.gd` with baked values; HD-2D screen pass `s217_hd2d.gd` → `scripts/ui/arena_post.gd` + app.gd hook. Check: shot vs s302_s321eq11_pc/1_battle.png. Security: shaders are our own files.
4. [ ] **Units on the arena (C1)** — hub feet + oval shadow per frame, long sun shadow (USHADOW 0.5,1.4,0.15), sun shading; size from hub scale3. Check: shot with 12 units; every hub setting applied (list any the game cannot use yet → owner).
5. [ ] **Battle screen UI (D1)** — port s268_timeline, s268_icon, badge299, s286_team (team panels), the var299/r43 parts the s321eq11 flags turn on, battle.gd/battle_view.gd changes; theme.gd + data/tone.json additions. Check: shot vs 1_battle.png; tests/test_ui battle cases.
6. [ ] **Run-end screen (D1)** — run_end.gd changes (9_runend, 9b_runend_details). Check: shot + test.
7. [ ] **Tests + web** — setup (`cd src && node tools/bootstrap.mjs setup`) until pass; Godot tests; web export size + `web_check.py`. Check: GODOT TESTS PASS (Windows js_pow golden 60/61 known) + WEB CHECK PASS.
8. [ ] **Owner look round** — real-game stills (PC + phone) vs the s321eq11 samples → owner tweaks in later rounds on this branch.
9. [ ] **merge-code** — gate → merge (ripple line) → CI → Relay → close-out. No publish (F1).

## Progress
- Step 1 (5773d61f): 531 files the scene uses (deps walk) + backdrop/ = 30 MB (owner E1 said ~23 MB; extra = mesh .res the scene needs + 4.6 MB backdrop). Scene loads headless.
- Step 2: stage3d constants = GameCam/Slots (PITCH 8.5 · FOV 19.2 · SPR_H 2.0 · COL_X 1.8/4.2/6.6 + FAR_SHIFT 1.2 · LANE_Z −5.2/3.2); `_arena()` loads arena_r38, takes Env + Sun, moves GameCam's cards to the world at BATTLE_POS (FF way), hides Guides/Slots/MatteS2; fallback = old runeplaza/code floor. Camera: battle = BATTLE_POS fixed; prep = v47 D1 `prep_lens()` (dolly 0.5 of fit_pose on PREP_BAND 0.15/0.27/0.70/0.50 + frustum crop, centre clamped inside the view) — the app's field rects no longer move the camera. project/rect_of/slot_rect/on_screen take the lens. FLOOR_MARKS false (B1): no idle Tile rings, rarity rings, foot stars/tribe marks; drag Rim rings stay. test_ui: new test_stage_r38 (scene markers = code numbers, lens fill) + 2 tests follow FLOOR_MARKS → TESTS_ONLY=ui 31/31. Shots `automon-scratch/out/s325_step2/1920x1061-*.png` (shots.gd runs on Windows with `--rendering-driver opengl3`, no Xvfb).
- Found for step 3: backdrop still old matte238_s3 (needs `backdrop/one_nosky_v43.png` on MatteS3 + s239_mattesoft2 shader w/ tree mask, sky sheet s239_sky, water s239_water2 via `_add_water` (WFLAT/WPAD 50/WBLUE 0.7/NOREFL), fg wind/tone `_fg_setup`, RAYR mirror, LFX shafts, petals 12, birds bush 7 (needs tests/s239_bird0-3.png), BREATH, TONE via HD2D shader patch — all in g286 tests/s239_prep.gd lines 198–330 + 638–800 + 848–911). HD-2D post pass (`s217_hd2d.gd` + app "HD2D" ColorRect) not in main yet → `stage.arena_post` holds the scene meta "post" values for it. Shaders to copy from g286/tests/: s239_mattesoft2, s239_sky, s239_water2, s239_petal, s239_unitshadow (+ bird pngs).
- Found for step 4: prep units far too big (SPR_H 2.0 × lens ×1.17 + dolly). Sample sized units pixel-perfect at the board centre: pixel_size = wpp × hub k (wpp = 2·d0·tan(fov/2)/window height at GameCam), feet from hub fy/fx, mirror flag — port that into add_unit with unit_shadows.json (`scale3`?) values.
