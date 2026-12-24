# Set 408 — 3D trial of one creature (24 Dec 2026, PC, sample only)

Owner picks: A1 = just a look, the game stays pixel art (art-style §1 unchanged) · B3 = HL-6 Guarilla form 1 (★ still from the hub) · D1 = stills, 4 angles + game camera next to the pixel sprite.

## Round 1 (done) — Claude sculpted straight from the sprite
- Folder (KEEP, not in git): `D:/GitHub/automon-scratch/hl6-3d/` — `build.py`, `sheet.py`, `HL-6_guarilla_3d.blend`, `HL-6_3d_4views.png`, `HL-6_3d_vs_pixel.png`, `HL-6_3d_game_size.png`.
- Method: signed-distance "clay" in numpy, meshed with `openvdb` inside Blender 5.2, colour per vertex, Cycles. Rebuild: `blender.exe -b --factory-startup --python build.py -- --vox 0.2 --out <dir> --views q34,face --spp 20 --res 640` (~30 s; final = vox 0.14, 900 px, ~3 min, run in the background).
- What worked: flat pointed fur locks (`lock()`), eyelids cut by a tilted plane, plates that step down the arm. What failed: round fur clumps (looked like a berry), a boss on the shoulder dome, cheek grooves (looked like wounds).
- Differs from the sprite: shoulder plates larger, pupils added, straps on both arms, small dark specks on the gauntlets. ~1.02 M tris, no rig, not in Godot.
- At about the in-game size the 3D detail disappears and the pixel sprite reads more clearly.

## Round 2 — owner idea, 24 Dec (pictures made in 408b, see below)
Owner: let `agy` use "Nano Banana 3" to turn the pixel picture into a 3D look from every angle first, then Claude sculpts from those pictures.
- Claude's view: yes, better — round 1 had to guess the front, back and far side.
- Check first: claude/workflow/gemini.md says agy could NOT open pictures in headless plan mode (set 293), and whether agy can make pictures or offers that model is not tested. Never use `--dangerously-skip-permissions` or `--add-dir` on the repo. If it cannot: the owner makes the picture in the Gemini app and drops it in the chat.
- Ask for ONE picture holding front / 3-4 / side / back of the same creature (separate pictures drift apart), same height, neutral pose, plain grey background, soft even light.
- Gate: show the owner the sheet and get an OK before sculpting. Record tool, prompt and date in art/PROVENANCE.csv if a picture is kept.

## Round 2 pictures (408b, 24 Dec) — shown, waits for the owner's pick
- Checked: agy 1.6.4 CAN see a picture (`@creature.png` in the prompt, file in the start folder) and CAN make one (built-in `image-generator` subagent; a 503 error named the model `gemini-nano-banana-3`). Both work with `--mode plan --sandbox`. claude/workflow/gemini.md corrected (owner A2).
- Recipe: say "Do NOT run any shell command, do NOT inspect the workspace, do NOT write a plan: the picture is already attached. Call invoke_subagent with image-generator now" - without it agy tries a shell command, is denied and stops. 503 = server full, run again. ~45-60 s and ~23k Gemini tokens per picture. Result lands in `~/.gemini/antigravity-cli/brain/<conversation>/`, copy it out.
- Owner's answer to the style question: "pixel as before, but 3D - possible?" (not smooth 3D). Questions on the arm armour (same on both arms or not) and on the number of pictures were skipped = still open.
- Files in `D:/GitHub/automon-scratch/hl6-3d/agy/`: `408b-V-voxel.jpg` (cubes; armour on one arm, straps on the other) · `408b-P-pixel.jpg` (3D that reads as pixel art, black outline; armour on both arms) · `input-creature.png` (hub still x16 on grey).
- Owner picked V (408c).

## Round 3 (408c, 24 Dec) — cubes built in Blender, shown, waits for the owner
- Owner: V, cubes, no outline · plate on BOTH forearms, strapped on, so the straps show as lines at the back of the arm · both shoulder balls (A1).
- Files in `D:/GitHub/automon-scratch/hl6-3d/` (keep): `build_vox.py` (model + render), `sheet_vox.py`, `HL-6_guarilla_cubes.blend`, `HL-6_vox_4views.png`, `HL-6_vox_vs_pixel.png`, `final_vox/`. Rebuild: `blender.exe -b --factory-startup --python build_vox.py -- --out <dir> --views q34,game --res 420 --spp 8` (~4 s a view; final 720 px / 16 = ~50 s for five; the processor renders, no usable graphics card).
- Size read off picture V (one cube = 8.65 px): 39 high x 32 wide x 35 long, left and right mirrored. 11,352 cubes, only the 5,804 visible faces are kept.
- Model = one row table per part (rows counted from the top, h = distance from the middle). Plate = front + outer side of the forearm, 1 cube above the fur; inner side and back open, 2 straps.
- Colour trap: view transform `Khronos PBR Neutral` turned the dark fur navy and the straps orange; `Standard` matches the picture.
- Differs from V: fur and steel a little lighter, back smoother (no muscle grooves), V's broken hand holes left out. No rig, not in Godot.
- PROVENANCE.csv line only if the picture or model is kept for use.

## Round 4 (408d, 24 Dec: done, see "Round 4 result") — owner, 24 Dec: "what would P look like? can it be 2D instead?"
- Answered: yes. Picture P (`agy/408b-P-pixel.jpg`) is already 2D pixel art, plate on both forearms with the straps on the inner side, black outline = what the owner described for the arms. Its pixels are not on a true grid, so it needs a clean-up to be a real sprite.
- Cubes (V): owner OK, keep the files (408d).
- Ask first: way A1 = clean P into real sprites on the hub still's 48 px grid and palette (front, 3/4, back; side = the hub still, untouched) · A2 = render the cube model small with a black outline (any angle, later also movement, but further from the hub still) · and what for: a look only, or for the game (today one picture per form, mirrored).
- Still a sample: hub, godot/ and the owner's ★ still are not touched.

## Round 4 result (408d, 24 Dec) — 2D pixels in 3 new views, shown, waits for the owner
- Owner picks: A1 (clean picture P) · B1 (front, side, back new; the hub still is the 3/4 view, untouched) · cubes V OK, kept. A look only: hub, godot/ and the star still not touched.
- Found: the hub still is NOT a side view. It is P's 3/4 view almost pixel for pixel (both 33 x 30), so P's third view is the real side.
- Files in `D:/GitHub/automon-scratch/hl6-3d/px2d/` (keep): `HL-6_px_front.png`, `_side.png`, `_back.png` (48x48, transparent, 30 px high, feet on the still's ground line, only the still's 9 colours), `HL-6_px_sheet.png` (all four views), `HL-6_px_vs_P.png` (check), `snap.py` (P to raw rows; P's pixel = ~9.5 px, the grid lines are found per row and column because P is uneven), `sprites.py` (the final rows as text, one letter per colour, with an outline and colour check; edit a row, run, done).
- Cleaned by hand against P: the gap in the outline behind the head (side), P's ring-shaped hands (back), two straps across the back of each forearm (back, P had none), the far forearm's front edge in steel (side), the shoulder shine as in the hub still (side). Front and back are mirrored left to right, as in P.
- If a picture is ever kept for use: hub round + PROVENANCE.csv line (Nano Banana 3 picture, cleaned by hand).
