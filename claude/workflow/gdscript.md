# workflow · GDScript notes for the Godot port

V1.10 · 18 Dec 2026 (set 387 A1: §10 code scope) · V1.9 · 16 Dec 2026 (set 368b: §6 hand edits of .tscn/.tres + static typing) · V1.8 · 16 Dec 2026 (set 367b B2: §9 engine 4.5–4.7 changes) · V1.7 · 16 Dec 2026 (set 367 A1: §6 class reference of the pinned engine) · V1.6 · 9 Dec 2026 (set 339u-detail r4r cont. 3 A2: §5 static non-whole-unit offsets need the holder too) · V1.5 · 8 Dec 2026 (set 339p B1: §5 moving UI = Node2D holder + Label alignment) · V1.4 · 7 Dec 2026 (set 342zh A2: §7 frame sheets of a timed effect) · V1.3 · 30 Nov 2026 (set 318 doc audit: r6 .blend gone) · V1.2 · 17 Nov 2026 (set 239: §8 shader traps) · V1.1 · 13 Nov 2026 (set 219 F1: §7 Running Godot = the one place for the engine binary; skills point here) · V1.0 · 12 Nov 2026 (set 209, user C2a: our own short file instead of an outside Godot skill — review-2026-11-12-skills.md). Only what this project learned in sets 192–208; each line names where it came from. Generic Godot patterns (gameplay autoloads, event bus, object pools, component nodes) are NOT our structure — do not introduce them without a rule-change round.

## 1. The port (plan-godot-migration §2–§3)
- The JS core is the reference. A src/core file with a "change both" comment has a twin in godot/scripts — edit both in one commit, then skill `port-parity`.
- Game values come only from godot/data/game.json, written by `cd src && node tools/exportdata.mjs`. Never hand-edit it or keep a second copy of a value in a script.
- Captions in godot/data/ui_th.json must exist in src/game/run (a node test checks it).

## 2. Numbers and order (each one broke parity once)
- 32-bit math: GDScript ints are 64-bit → mask with `& 0xFFFFFFFF`; `Math.imul` is emulated in 16-bit halves (scripts/rng.gd).
- Rounding: use `js_round` (JS rounds .5 up; `round()` rounds half away from zero).
- Division: `5 / 2 == 2` for ints — make one side a float when JS divides floats.
- `pow` / `log`: use `js_pow` / `js_log` (scripts/jsmath.gd, V8 port) where the core does.
- Sorting: `sort_custom` is not stable → always add an index tie-break.
- Loops over dictionaries: check the key order equals the JS insertion order.
- Floats read from JSON can be 1 ulp off → golden files carry `{"$f": bits}` and tests compare bits (tests/golden_util.gd).

## 3. Outside input (security.md part 3)
- Never `load()` / `ResourceLoader` / `Expression` on anything a player can supply. Saves and pasted codes = text → `JSON.parse_string` → validate every field (scripts/validate.gd, save.gd).

## 4. Tests (godot/tests)
- A test passes by returning `"ok"`; the run passes on the last line `GODOT TESTS: PASS n/n` — grep it, never trust the exit code (a broken test file once hung the runner).
- Under the headless runner a scene is not in a running tree, so `_ready` does not run → UI tests call `app.build()` (tests/test_ui.gd `_app()`).
- `TESTS_ONLY=ui,project` runs only those files while developing; CI runs everything with `--require-golden`.
- A new screen adds its states to tests/shots.gd (sizes and the AUDIT line: skill `ui-work` step 4e).

## 5. Screens (sets 196–208)
- Renderer = gl_compatibility (the only one that runs in browsers); base viewport 854×480.
- godot/scenes/prep_layout.tscn belongs to the owner: code binds parts by name, a deleted part just disappears. Shop parts (set 323) take fonts / sizes / colours from godot/data/ui_shop/shop_theme.tres; older parts still use metas (`_style_tree`). The scene is the ONLY layout source: `tools/make_prep_layout.gd` + the code fallback layout were deleted (set 323 A1) — revert with git, never regenerate the scene. Owner guide (Thai): claude/guide-shop-editor.md.
- **NineFrame trap (set 323):** NinePatchRect / StyleBoxTexture draw corners at texture size and Controls snap to whole UI units → painted frames use `scripts/ui/nine_frame.gd` (@tool: corner_scale, fractional grow_*). Hiding a container child to measure re-lays out the row — use `modulate.a = 0`. Ink-centring check: godot/tools/measure/ (flat_shot.gd + measure_ink.py).
- **Moving UI = Node2D holder (sets 339o, 342zm):** the viewport has `gui_snap_controls_to_pixels` on, so a Control's origin is rounded to whole UI units (1 unit = 1.87 px @1600, 2.25 px @1920) → a tweened / moving Label or box is drawn in unit jumps (looks choppy). Put the Control under a Node2D holder (Node2D origins are not snapped) and place the holder on whole screen px (`px_xform` / `px_snap` in shop_card.gd). A move that starts right after a buy / reroll: wait out the heavy frame first (until a frame < 40 ms) so the first step does not jump.
- **Static offsets need the holder too (set 339u-detail r4r cont. 2–3):** a block placed by a fixed amount that is not a whole UI unit (e.g. 18 px = 8.14 UI at 1920, exactly 8 UI at 1600) lands one unit off at one screen size when it is simply built at the new place. Build it at its OLD place and move a Node2D holder by whole screen px (detail_panel.gd StatShift / TribeNameHold / SkillShift). A mock made by moving a holder after the build ≠ code that builds at the new y → always compare mock | real at 1920 + 1600.
- **Label alignment (s342zi):** a Label draws its text from the box's LEFT edge and the box is wider than the glyphs → when a label is placed or animated by its box centre, set `horizontal_alignment = CENTER` (else it lands off-centre / jumps).
- A part the owner should drag must not sit inside a Container (containers lock position; there is a test). Only code-filled lists stay rows.
- Children of a PanelContainer ignore anchors — use alignment or spacers. Changing a node's type in the scene also needs the `_part(lay, name, type)` call changed.

## 6. Files and tools
- Commit the `.gd.uid` file with every new script.
- GDScript uses tabs. Heredocs holding GDScript break in Git Bash → write a patch file with the Write tool.
- A new dev-only folder or addon → add it to `exclude_filter` in godot/export_presets.cfg in the same commit (security.md part 4).
- Engine: pinned 4.7.2 via godot/tools/get_godot.sh (cloud) or the console exe on the owner's PC; run from the repo root with `--path godot`.
- **Class reference of the pinned engine (set 367 A1):** Godot 4.7.2 can be newer than Claude's memory → before using a class, method, property, signal or enum Claude is not sure of in 4.7.2, grep the XML dump: `D:/GitHub/automon-scratch/godot-docs-4.7.2/doc/classes/<Class>.xml` (GDScript built-ins: `modules/gdscript/doc_classes/@GDScript.xml`). It holds names, parameters, types and defaults only — description text is empty in a release exe. Missing (cloud, new engine) → remake it, ~5 s: `bash .claude/scripts/godot-run.sh <console exe> --headless --doctool <dir>` (empty `<dir>` outside the repo; never commit it).
- **Compatibility light trap (set 214):** a DirectionalLight3D with `shadow_enabled` is added in sRGB space in gl_compatibility → 3–5× too bright (white floor). Keep shadows off on the stage sun (blob shadows instead); exp fog counts from the camera — use `FOG_MODE_DEPTH`; `ambient_light_energy` does nothing with `AMBIENT_SOURCE_SKY`. Evidence: claude/preview-set214/notes.md.
- **Import trap (set 215, CI #915 red):** a fresh checkout has no `.godot/imported`, so `load()` of any png/glb fails under `-s res://tests/run.gd` until `--headless --path godot --import` has run (the godot CI job now imports first). Code that loads art must fall back when it is missing (stage3d `_scene()` → `_code_floor()`).
- **Arena scene (set 215; source .blend DELETED 16 Nov, owner B2 — r6 plaza frozen, arena is r38):** `godot/art/arena/runeplaza.glb` + `plaza.png` are made by `blender -b art/scene/runeplaza-v5.blend --python art/blender/export_godot.py -- <dir>` then `python -I art/blender/plaza_clean.py <dir> godot/art/arena/plaza.png` (~1 min, ~1.5 GB RAM; close other heavy apps). The .blend is gone, so the r6 plaza cannot be rebuilt (commands kept as history); the live arena is r38.
- .tscn order (set 216): a node block must come after its parent's block; reparenting a node by editing `parent=` alone, with the parent defined later in the file, drops the node without an error.
- **Hand edits of .tscn / .tres (set 368b 4a — idea from Donchitos CCGS rule scene-files, MIT):** prefer the editor (or the MCP scene tools); when editing the text: never change the `format=` value in the `[gd_scene]` / `[gd_resource]` header · every `[ext_resource]` / `[sub_resource]` id stays unique in its file · a copied node block loses its `unique_id=` (4.6+) · never invent a `uid://` — leave `uid=` off a new reference and let import assign it · never hand-edit TileMapLayer / GridMap cell data (encoded) · never edit or delete a `.uid` file; a script or shader moved or renamed outside the editor takes its `.uid` along · the owner's editor open on the same folder keeps its own copy and its next save overwrites the hand edit → ask the owner to save and close that scene first, or reload it after. After the edit: `--headless --path godot --import`, then load or run the scene once — no errors in the output, else it counts as `ไม่ได้ตรวจ`, not done.
- **Static typing (set 368b 4c, owner D1 — idea from Donchitos CCGS godot-gdscript-specialist, MIT):** already our practice (16 Dec count in godot/scripts: 2458 typed `var` lines, 0 untyped `var x = …`, every `func` has a return type) → keep it: every variable typed (`: T`, or `:=` only when the type is plain from the right side), every parameter and return typed (`-> void` too), typed arrays `Array[T]`, typed signal parameters (typed `Dictionary[K, V]` exists since 4.4 but our code does not use it — no churn for it). Parity trap: `:=` takes int or float from the literal → write `0.0` where JS math is float (§2).

## 7. Running Godot (cloud / owner PC) — the one place (set 219 F1; skills ui-work 4e, ui-preview 2, asset-3d, godot-play point here)
- **Cloud:** `bash godot/tools/get_godot.sh <scratch>/godot` (pinned 4.7.2, ~5 s); shots need `xvfb-run -a -s "-screen 0 1400x900x24" <godot> …`.
- **Owner's Windows PC (set 205):** no xvfb, no get_godot.sh. First reuse an existing `Godot_v4.7.2-stable_win64_console.exe` under `%TEMP%/claude/*/*/scratchpad/godot/` and run it from where it is (set 216: `cp` of the exe left an empty folder, exit 127); else unzip `%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe.zip` into `<scratch>/godot` once. Set 323: a copy lives at `D:\GitHub\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe` (a folder) — try it first. **Windows-only test fail (set 323):** `test_stage.gd::test_golden_stage_exact` (js_pow, 1,602 of 17,514 differ) fails on the PC on main too; CI Linux is green → not a branch fault, judge by CI.
- Always run from the **repo root** with `--path godot` (else "Invalid project path"); flags `--rendering-driver opengl3 --audio-driver Dummy`; a window opens briefly on the PC.
- **Editor** (owner arranging a scene): the non-console exe beside it, `<Godot_v4.7.2-stable_win64.exe> --path godot -e res://scenes/<scene>.tscn`, in the background.
- **Fresh copy / checkout:** `<godot> --headless --import --path <dir>` before the first shot or test (set 215 import trap, set 216 MCP addon parse errors).
- **Tests:** `TESTS_ONLY=ui,project <godot> --headless --path godot -s res://tests/run.gd` while developing; CI runs all.
- **Hang guard (owner A1 B1 C1, 6 Dec):** every headless Godot run Claude starts (tests, shots, samples, import) goes through `bash .claude/scripts/godot-run.sh <godot> <args…>` — limit 60 s (`TESTS_ONLY` tests) · `LIMIT=240` (shots / sample runs) · `LIMIT=900` (the full ~11-min run); on a hang it kills the whole Godot process tree (never by image name — the owner's editor stays open), retries once, then prints `HUNG TWICE` + the log tail → tell the owner where it hung. Output goes to a log file (`LOG=…`), so never pipe the run into `grep | head`.
- The owner's PC is in dark mode → plain shots are dark; add `--light` for the light theme (set 212).
- **Frame sheets of a timed effect (set 342zh, owner A2):** take each frame on the effect's own clock (its `t` / elapsed var), never the wall clock, with `Engine.time_scale = 0.2` while capturing; keep `root.get_texture().get_image()` in memory and `save_png` only after the effect ends — `save_png` stalls ~0.3 s per frame, so the first s342zh try shot every wall-clock mark before the effect started. Example: `tools/card3d_test/s342zh_probe.gd` (`_timeline`) in automon-scratch/s342h/g.

## 8. Shader traps (gl_compatibility, set 239)
- `pow(x, 2.0)` with x < 0 is undefined in GLSL → NaN. In a vertex shader the mesh vanishes (set 239 v36: grass gone until each gust peak). Square by hand: `x * x`.
- `render_mode blend_mul` drew nothing on a transparent quad in Compatibility (set 239 v44 unit shadows). Use `blend_mix` with a dark colour + ALPHA.
- The Environment Filmic tonemap (tonemap_mode 2) is global and also hits unshaded picture cards: a 150 m backdrop card at ~150/255 rendered ~220 (washed out). Pre-darken the card in its own shader (set 239 v41 `card_gamma` / `card_sat`), never by changing the tonemap for one object.
- A picture card that stops above the screen bottom shows the sky wherever the 3D ground ends at the frame edge (set 239 v43): make the card solid to its bottom edge.

## 9. Engine 4.5–4.7 changes that touch us (set 367b, owner B2)
Facts from the official 4.5–4.7 migration notes as collected in Donchitos/Claude-Code-Game-Studios `docs/engine-reference/godot` (MIT, commit abc0de79, ideas only, nothing copied); every API below was checked in the 4.7.2 doctool dump (§6). Older tutorials and Claude's memory may describe the old behaviour.
- **Overrides (4.7):** overriding a method with a typed return inherits that type → the override needs an explicit `return` (parse error otherwise).
- **Packed arrays (4.7):** `arr[i] = v` on a Packed*Array property no longer runs its setter → assign the whole array when the setter must run.
- **Lambdas (all 4.x):** a lambda copies outer locals when it is made and cannot reassign them (`hit = true` inside leaves the caller's `hit` false) → share state through a Dictionary / Array.
- **Lines (4.7):** antialiased `draw_line` / `draw_arc` get no extra feather → thinner than in 4.6 tutorials (ours: ui/fight_swords.gd, ui/shape.gd — their look was approved on 4.7.2, leave them).
- **Glow (4.6):** glow runs before the tonemap → glow numbers from older guides look different; tune in our engine (standard glow recipe memory still applies).
- **Focus (4.5/4.6):** mouse/touch focus is separate from keyboard/gamepad focus; `Control.mouse_behavior_recursive` / `focus_behavior_recursive` turn off input for a whole branch in one property (use it for a panel under a scrim instead of looping children).
- **Input (4.7):** mouse and keyboard events carry `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD`, not 0 → tell inputs apart by event type, never `device == 0`.
- **New in 4.7, useful later:** `Tween.tween_await(signal)` · RichTextLabel `[img height=1em]` sizes an icon to the font (icons inside Thai text) · `Resource.duplicate_deep()` for nested resources (`Dictionary.duplicate(true)` unchanged) · editor live translation preview (4.5) for TH/EN checks.
- **Untested idea — `Control.offset_transform_*` (4.7):** a visual offset/rotation/scale that containers do not reset. It might replace the Node2D holder for moving UI (§5), but whether `gui_snap_controls_to_pixels` rounds it is unknown → measure in a sample first; the holder rule stays until then.
- **Fonts (4.7):** the dynamic-font importer's default `hinting` changed (1 → 3) → a font imported now can render differently from one imported earlier; check `hinting` in both `.import` files match before comparing text crispness.
- **Not ours:** Jolt / physics, IK, XR, C#, audio areas, stretch defaults for new projects (godot/project.godot already sets canvas_items + expand).
- **Parse check:** `--check-only` fails on autoload names (no autoloads registered); a script no test loads is checked with the MCP `script_check` or by loading it after startup — the test run (§4) covers every script it loads.

## 10. Code scope (set 387 A1 — idea from multica-ai/andrej-karpathy-skills "simplicity first" + "surgical changes", MIT; applies to src/ and tools/ code too; merge-code step 1g checks it)
- **Smallest code that does the order:** no feature, option, setting, abstraction layer, helper class or error handling the order did not ask for (outside input is still validated, §3). If the same job fits in clearly fewer lines, write that version. A wider design → a rule-change round first.
- **Touch only what the order needs:** no reformatting, renaming, re-ordering or tidy-up of nearby code. Dead or odd code seen on the way → one line in handoff "งานรอรวม" (or tell the owner), never deleted in passing. Remove only what this change itself left unused (a var, preload, func).
- Every changed line traces back to the order; a line that does not → drop it, or name it with its reason in the Relay line.
