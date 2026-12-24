# Set 408 — 3D trial of one creature (24 Dec 2026, PC, sample only)

Owner picks: A1 = just a look, the game stays pixel art (art-style §1 unchanged) · B3 = HL-6 Guarilla form 1 (★ still from the hub) · D1 = stills, 4 angles + game camera next to the pixel sprite.

## Round 1 (done) — Claude sculpted straight from the sprite
- Folder (KEEP, not in git): `D:/GitHub/automon-scratch/hl6-3d/` — `build.py`, `sheet.py`, `HL-6_guarilla_3d.blend`, `HL-6_3d_4views.png`, `HL-6_3d_vs_pixel.png`, `HL-6_3d_game_size.png`.
- Method: signed-distance "clay" in numpy, meshed with `openvdb` inside Blender 5.2, colour per vertex, Cycles. Rebuild: `blender.exe -b --factory-startup --python build.py -- --vox 0.2 --out <dir> --views q34,face --spp 20 --res 640` (~30 s; final = vox 0.14, 900 px, ~3 min, run in the background).
- What worked: flat pointed fur locks (`lock()`), eyelids cut by a tilted plane, plates that step down the arm. What failed: round fur clumps (looked like a berry), a boss on the shoulder dome, cheek grooves (looked like wounds).
- Differs from the sprite: shoulder plates larger, pupils added, straps on both arms, small dark specks on the gauntlets. ~1.02 M tris, no rig, not in Godot.
- At about the in-game size the 3D detail disappears and the pixel sprite reads more clearly.

## Round 2 (NEXT, not started) — owner idea, 24 Dec
Owner: let `agy` use "Nano Banana 3" to turn the pixel picture into a 3D look from every angle first, then Claude sculpts from those pictures.
- Claude's view: yes, better — round 1 had to guess the front, back and far side.
- Check first: claude/workflow/gemini.md says agy could NOT open pictures in headless plan mode (set 293), and whether agy can make pictures or offers that model is not tested. Never use `--dangerously-skip-permissions` or `--add-dir` on the repo. If it cannot: the owner makes the picture in the Gemini app and drops it in the chat.
- Ask for ONE picture holding front / 3-4 / side / back of the same creature (separate pictures drift apart), same height, neutral pose, plain grey background, soft even light.
- Gate: show the owner the sheet and get an OK before sculpting. Record tool, prompt and date in art/PROVENANCE.csv if a picture is kept.
