# Sample code review (set 403, read-only) · branch claude/sample-339zz 40d43706 · game not run, nothing exported

Compared with the shipped version 72797b07. CONFIRMED = traced through the code, not seen on screen. PLAUSIBLE = the missing proof is named.
Paths are relative to `godot/scripts/`. "P2" after the ID = new or changed in pass 2.

**Fixed in the sample (set 403b, 24 Dec):** B1 B3 B4 B5 B6 B7 B9 B12, each symptom seen in a run first → claude/preview-set339/s403b/notes.md. The rest is open.

## Bugs, most severe first

| ID | File:line | Defect | Trigger → effect | Evidence | Status | Smallest fix |
|---|---|---|---|---|---|---|
| B1 | ui/detail_panel.gd:233, :334, :660 | Pictures loaded from source PNG files that an export does not contain | Exported/web build: tap any creature → no metal frame, no rarity badge, no cooldown hourglass, script errors each time. Works in the editor | `Image.load_from_file(globalize_path("res://…png"))`; all these PNGs are `importer="texture"`; `include_filter` (export_presets.cfg:12) has no .png | CONFIRMED | `load()` the texture, as shop_card.gd does |
| B2 P2 | ui/prep.gd:1481-1489, :1663, :1692 | Cheat keys work in the shipped game | Any player presses F2 or F6 → free creatures + 50 gold, also during a fight; saved with the next action, missing from the run journal | `_input` runs on hidden nodes too; no debug-build check anywhere in ui/ | CONFIRMED | Delete, or guard with `OS.is_debug_build()` |
| B3 | runrunes.gd:294-300, :338-350 | A worn rune comes off when its unit stands on the overflow slot | Board full, merge on the bench with a rune wearer → result goes to the overflow slot; also any sell or merge while a wearer stands there → rune silently unequipped (stays in the bag) | `rn_unit_of` searches `board` and `bench`, never `st["xs"]`; null → `box.erase(id)`. Called from shop.gd:562, :692 | CONFIRMED | Also check `st["xs"]` in `rn_unit_of` |
| B4 | ui/app.gd:972-975 | Writes to a label that no longer exists | Tap the food/rune count button in a fight or replay → runtime error, nothing shown | `battle.tick.text`; battle.gd has only `tick_cur` (:27). Path battle.gd:127-128 → :593-595 | CONFIRMED | Show the text on a plate that exists in the fight |
| B5 | ui/app.gd:192-193 | "Turn the phone" notice is drawn under other screens but still eats taps | Phone upright on the name / continue / rune offer / popup screen → screen looks normal, nothing reacts, no hint | Those screens have z_index MAX-1, `rotate_box` has none but is later in the tree with mouse filter STOP | CONFIRMED (code + engine rule) | Give `rotate_box` the top z_index |
| B6 P2 | ui/sys_menu.gd:319-337 with slot_cell.gd:67-75, prep.gd:1250-1271, :1172-1179 | Keyboard shortcuts are not blocked while a card is held or during the rune offer | PC/web desktop: (a) hold a shop card, press R, drop → the new creature in that slot is bought, not the held one. (b) hold an own unit red over the shop, press Esc, let go → it is sold under the pause menu. (c) Space while holding → the fight starts with the card in the hand. (d) rune offer open → R spends gold on the hidden shop, F changes the lock | Guard checks popups, name screen, Credits, blocker only. Drag data = `{"ref": ref}` (slot index); `drop_on` buys `shop_id(from)` as it is now. `_drag_sell` sells in `drag_ended` without a drop target | CONFIRMED | Return early when `gui_is_dragging()` or `offer.visible`; in `drop_on` refuse if `_thing(from) != _held_id` |
| B7 | ui/battle_view.gd:44-45, :66-70, :198-200 | Tap zones stay at the shop camera layout from the 2nd fight on | 2nd fight or replay in a session, tap a unit → wrong unit picked or pick cancelled; rune mark misplaced | Old children only `queue_free`d, new node "Arena" added in the same frame → renamed → `has_node("Arena")` false → `place_cells()` returns | CONFIRMED by engine naming rule, not run | `remove_child` before `queue_free`, or keep a reference to the node |
| B8 P2 | ui/shop_card3d.gd:93-103, ui/prep.gd:1490 | Test keys react while the player types | Type a name with t, y, u, g or h (English layout) → 3D card look and hover motion switch for the whole session, window/tab title changes to a test text, lights play | `_input` runs before the text field; `CARD3D.one_step`, `all_lo`, `shake_pick` are static; `get_window().title = …` | CONFIRMED | Delete the test keys |
| B9 | ui/battle_team.gd:123, :226-231, :451-452 | False "max HP cut" on health bars | Next match with the same unit counts where a uid now has lower max HP → part of a full bar is black | `_mx0`, `_seen`, `_cw`, `_order` reset only when counts change; uids restart at 0 each match | CONFIRMED | Clear them when a new result is loaded |
| B10 P2 | ui/shop_card3d.gd:168-230, ui/card3d/card3d.gd:335-339, :569 | Hidden shop cards keep rendering during the fight and the run-end screen | Any duplicate or can-merge card in the shop/bench, then start a fight → 8 SubViewports per such card are drawn every frame though nothing is visible → slower fights and battery use, worst on phone/web | `_process` has no visibility check on the `_on` loop; `live = … or not c3.settled()`; `settled()` is false while `_sway_on` or `_glow_kind`; `UPDATE_ALWAYS` renders without a visible parent | CONFIRMED by code, cost not measured | When `row` is not visible in tree: `set_live(false)` on all and return |
| B11 P2 | ui/shop_card3d.gd:168-172 with prep.gd:2738-2744 | Freed 3D card is read when the shop loses slots | A run with the "more shop slots" food (6–8 slots) ends, start a new run (5 slots) → in the editor/debug build an error every frame, the 3D cards stop updating. A release build should pass (`is_instance_valid` follows) | `_sync_shop` frees the cell with its Card3D but leaves it in `_on`; `var c3: Control = _on[cell]` assigns a freed object to a typed variable before the check | PLAUSIBLE (engine rule from knowledge, not run) | Read into an untyped variable, or release the cell in `_sync_shop` |
| B12 P2 | ui/prep.gd:862-884, :989-1006, :1172-1198 | A picked card stays popped up without its panel | Tap a card or unit (panel opens), drag it, let go where it is not taken → the card stays raised / the board tile stays lit until the next action | `drag_started` clears `sel` and closes the panel but not `cell.picked` / meta `pick3d`; a refused drop calls no `render()` | CONFIRMED | Clear both on all cells in `drag_started` |
| B13 | ui/credits.gd:123-129, ui/run_end.gd:345-348 | Light-theme text on dark plates | OS in light mode: Credits → show licence text = dark on dark, unreadable; "copy code" message on run end = too dark | Labels built/coloured later, outside `TH.as_dark` | CONFIRMED | Wrap in `TH.as_dark` as resume.gd `say` does |
| B14 | ui/battle_team.gd:818-824, `_layout4` | Summoned unit cannot be opened from its card | A unit dies and its summon takes the same cell (PL-7 → PL-4) → both cards drawn on one spot, tap always opens the dead one | Rect depends on row/lane only; first match in `_rects` wins | CONFIRMED | Skip a dead unit whose cell is taken by a living one |
| B15 | ui/app.gd:316-318, ui/sys_menu.gd:185 | "Quit" is offered on the web | Press it on itch.io → expected: a dead canvas | `get_tree().quit()` without a web check | Path CONFIRMED, browser result PLAUSIBLE | Hide the row when `OS.has_feature("web")` |
| B16 P2 | shop.gd:168-170, :220-237; godot/data/game.json vs src/core/rules.js:88 | Godot rules differ from the JS core (owner samples, needed before the port) | Same actions give another board in JS: merge result on the board, overflow slot. **Bench = 6 in game.json, 5 in JS** → the next data export from JS would set the bench back to 5 | shop.js has no overflow slot; the only changed value in game.json is `RULES.shop.bench` 5 → 6 | CONFIRMED | Port both to src/core, or keep them on the port list |
| B17 P2 | ui/prep.gd:1203-1224, :1253 | Whole screen is copied from the GPU at every bench drop | Drop any card while it shows as a card (every drop on the bench) → possible hitch on phone/web; the picture is used only for merges | `_drag_fly_rect()` runs `root.get_texture().get_image()` at the top of `drop_on`, before it is known whether the drop merges | Path CONFIRMED, cost PLAUSIBLE | Take the snapshot only when the drop will merge |
| B18 P2 | ui/prep.gd:2656-2670, :154 | Lock button: state lost on resume, heavy press | (a) Lock the shop, close the game, continue → cards are locked but the button says "lock"; first press only changes the word, second unlocks (code comment: not in the save). (b) One press = up to 5 saves + 6 full redraws | `lock_run` is memory only; `do_lock` per slot → `_done` → `save_run` + `render` | (a) CONFIRMED · (b) cost PLAUSIBLE | (a) set it from the cards on resume · (b) one command, one render |
| B19 | godot/s339zk_shot.gd, s339zzg_drag.gd, s339zzi_drag.gd, s339zzj_shot.gd; ui/detail_panel.gd:320 | Sample scripts and a debug print would ship | Any export → files packed; print at screen scales without a baked badge | `exclude_filter` (export_presets.cfg:13) covers tests/ and tools/, not the project root | CONFIRMED | Move to tools/ or extend the filter; delete the print |
| B20 | ui/battle_team.gd:777-794 | Result card buttons may not react | Tall result card or 854×400 window → its lower buttons may lie over the team band, which takes the tap first | `_over_layer` ignores `battle.result_box` | PLAUSIBLE (overlap not measured) | Also return when `result_box.visible` |
| B21 | ui/plate_bake.gd:16, :20-54 | Baked plate pictures are never released | Drag the window edge or rotate the phone → one more 4.5× texture per width → stutter, growing memory | Static `_cache` without a limit | Code CONFIRMED, impact PLAUSIBLE | Keep only the last few sizes |
| B22 P2 | ui/prep.gd:879-884, :837-841, :1941-1943 | "Can merge" light where the merge is refused | (a) A copy stands on the overflow slot, drag another copy → its ring turns gold but it takes no drop. (b) Board full + overflow slot taken → bench cards glow "can merge", the drop is refused with a message | `merge_targets` includes the overflow unit and does not ask `merge_place_after`; `can_drop` is always false for `xslot` | CONFIRMED, low | Drop `xslot` from the lit targets; test for a free place |
| B23 P2 | ui/slot_cell.gd:63-65, ui/sys_menu.gd:325-329 | Enter/Space reaches a card behind an open menu | Tap a card, press Esc, press Enter → the detail panel opens behind the pause menu | Cells keep focus; the guard returns without marking the key as handled | CONFIRMED, low | Ignore the key when a layer is open |
| B24 | ui/pop_skin.gd:88-89 | Freed frame kept in a signal | Run-end screen drawn again, then resized → "lambda capture freed" in the log | `un_skin()`/`main_btn()` free the frame, the `resized` connection stays | CONFIRMED, log only | Disconnect in `un_skin()` |
| B25 | ui/unit_view.gd:35 | ★★★ units show form 1 | Run-end team row, match details, Log | `SC.unit_pic(id)` without the form; shop, bench, board use `form_of` | PLAUSIBLE that it is unintended | Pass `form_of(id, level)` |
| B26 P2 | ui/battle_team.gd:541-553, 910-918, 1141, 1494; ui/detail_panel.gd ~985-1015, ~1085-1112; ui/app.gd:621, 809, 1075; ui/battle_icon.gd; prep keys | Player text outside the TH/EN files, or without English | English mode: Thai text. In the reworked shop screen these keys have no English: `buy_occupied`, `round_boss`, `foe_boss`, `hi_on`, `not_worn_n` | grep of literals and of ui_en.json | CONFIRMED, low | Move to the text files, add the keys |
| B27 | bot.gd `arrange` / `try_merges`; ui/app.gd:322-339 | Small leftovers | Bot simulation can duplicate a unit on the overflow slot (players never reach it); a given-up run stays "running" in the Log | `st["xs"]` never cleared; no end entry in the journal (code comment marks it as a port question) | CONFIRMED, low | Clear `xs`; write an end entry |

Checked and found clean in pass 2: double sale or double buy from one drop · second drag during the fly-back (`_back_done` ends the first) · reroll during the fly-back · board unit left invisible after a refused drop (render layers are restored, freed nodes are skipped) · bench closing up if a merge flight fails (timer runs out by itself) · hover tips connected once although attached on every render · save/resume, fight start and selling with a unit on the overflow slot (only B3 remains).

## Test / cheat keys

All are reachable in an exported build: there is no debug-build check, and `_input` also runs while the shop is hidden. F2, F3/F4, F6, G and H need a run; before the first run they only log an error.

| Key | File:line | What it does |
|---|---|---|
| F2 | ui/prep.gd:1481, :1663 | CHEAT: 2× Lv2 + 2× Lv1 of the first shop creature on the bench (needs 4 free slots) + 50 gold |
| F6 | ui/prep.gd:1487, :1692 | CHEAT: 2× PL-7 (board + bench), first shop card becomes PL-7, + 50 gold; PL-7 shows made-up chips until restart |
| F3 / F4 | ui/prep.gd:1484, :2188 | Plays the level-up star effect again; changes the window title |
| G / H | ui/prep.gd:1490, :2412 | Plays the summon / merge light; changes the window title |
| T | ui/shop_card3d.gd:94 | Switches the 3D card's leave motion, prints |
| Y | ui/shop_card3d.gd:97 | Switches the sharp / soft card picture, prints |
| U | ui/shop_card3d.gd:100 | Next hover motion sample; changes the window title, prints |
| 1–8, keypad 1–8 | ui/card3d/fiend_rig.gd:161 | Smoke style of demon cards (only while such a card is on screen), prints |

R, F, Space and Esc are real shortcuts (ui/sys_menu.gd). Environment variables `FIEND_SMOKE` (fiend_rig.gd:107) and `AM_LANG` (theme.gd:94, detail_panel.gd) are read too; a web player cannot set them.

## Dead code (grep over godot/scripts, godot/scenes, godot/tests, godot/tools)

No caller:
- ui/prep.gd `_hit_rect` + `_used_px`, `_menu_btn`, `_on_menu_new` + `_new_confirm` + `menu` + `menu_new`, `_build_menu` (empty), `any_locked`, `STEP_ON`, `STEP_OFF`
- ui/slot_cell.gd "LockTap" branch (no such node anywhere) and with it ui/prep.gd `lock_tapped`; const `GLASS`, preload `UV`
- ui/shop_card3d.gd const `FADE`
- ui/bench_light.gd (whole file; bench_shadow.gd replaced it)
- ui/popups.gd `scout_text`
- ui/detail_panel.gd `_star_tex`, `_divider`, `OWN_COL`
- ui/battle_view.gd `_set_stat`
- ui/card3d/card3d.gd `set_original`
- ui/theme.gd `line_box`, `R23_OWN`
- ui/unit_view.gd `tribes_stars`
- ui/shop_card.gd `STAR_GREY`
- ui/arena.gd `thaw`
- save.gd `sv_own`

Used only by tests or tools:
- ui/prep.gd `next_step`, `_lock_all`, `show_menu`, `long_test`
- ui/shop_card3d.gd `force_sell`, `force_at`
- ui/drag_card.gd `setup`, `force_want`, `hold`
- ui/battle.gd `skip_now`
- save.gd `play_record`, `check_play_record`

Present but unreachable:
- ui/prep.gd lock pick mode (`lock_pick` stays false: `_lock_pick_set`, `_lock_sink`, branch in `tapped`)
- ui/prep.gd `_place_card` after its early return; `_on_card_act` (the old card is never filled); lower half of `drag_preview`
- ui/prep.gd `_fill_socket` + bench socket path (runs only if BenchHand is missing); `btn_replay` (always hidden)
- ui/prep.gd `_bench_merge_fx` light: a merge result never lands on the bench under the overflow rule, so only key H shows it
- ui/live.gd: created, `_show_live` always hides it (battle.gd:452)
- ui/battle_view.gd `_float`, 2D HP card (`FIELD_2D_OFF` true)
- ui/battle_team.gd `_on_grid`, `_panel` / `_panel_q`, `_tips` / `_pin_*` / `_draw_tip`
- ui/battle_team.gd behind the fixed E297="4" / IN299=true: `_tag4`, `_stone297`, `_sym299`, `_symnum299`, `_chips299`, `_k299`, `_area299`, `_wrap299`, `_wrapch299`, `_stline299`, `_star299`
- ui/battle_team.gd:125 `… and false` block
- ui/battle_icon.gd `ff299` block, second `elif kind == "pause"`
- ui/stage3d.gd `foot_marks` / `shape_mark` (`FLOOR_MARKS` false)
- ui/card3d/card3d.gd shake modes 1–4, `if false and …` swing
- ui/card3d/fiend_rig.gd smoke styles other than the default (keys / environment only)

## Coverage

Read fully:
- Pass 2: ui/prep.gd (long lines were cut at 240–260 characters, so some line ends, mostly comments, were not seen), drag_card, shop_card3d, slot_cell, bench_hand, merge_fly_fx, card_fly
- Core: shop.gd, src/core/shop.js
- ui/: app, battle, battle_team, battle_view, detail_panel, run_end, popups, pop, pop_skin, match_pop, live, resume, rune_offer, name_screen, credits, sys_menu, stage3d, shop_card, unit_view, hover_tip, tip_plate, plate_bake, round_box, theme, arena, arena_fx, arena_post, bench_light, bench_shadow, board_star_fx, merge_card_fx, sell_fx, summon_fx, switch_fx, nine_frame, pic_box, px_num, px_plate, price_coin, battle_icon, editor_preview
- ui/card3d/: card3d and the bolt, ore, wind, fire, spirit, fiend rigs
- Shaders: all 10 in ui/card3d, star_shine, unit_outline, liquid_fill (logic only, nothing to report)
- game.json: whole file compared with 72797b07 by script; one value changed (B16)

Diff only: battle.gd (core), runlog.gd, save.gd (plus parts of the file), ui/unit_card.gd, project.godot, export_presets.cfg.

In part: bot.gd, botteams.gd, runrunes.gd (~195-420); scenes/prep_layout.tscn (a few nodes).

Not read: the 16 shaders in art/arena_r38, arena_r38.tscn and the other scene diffs, addons/ui_ruler, tests/, tools/, the root sample scripts (beyond the head of one).

Not checked, needs a run: what happens to a held card when the window loses focus or the mouse button is released outside it; real frame cost of B10, B17, B21; an exported build.
