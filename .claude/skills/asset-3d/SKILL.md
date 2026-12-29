---
name: asset-3d
description: '3D props (โมเดล 3D / .glb / Hunyuan3D / Tripo / เจนรูป Gemini ไปทำ 3D / ลดโพลี / bake / จัดฉากเอง): owner''s picture → AI 3D site → Blender prep → viewer compare → placed in the Godot arena. Use when the owner drops a .glb or asks to make, reduce, compare or place a model. Not sprites, screens or light (art-look).'
---
# 3D props: Gemini picture → AI 3D → Blender prep → Godot arena (set 217 R4, 13 Nov 2026)

> Rules: claude/workflow/security.md part 2, claude/art-style.md §8, art/PROVENANCE.csv — they win if anything differs (description trimmed set 219 A1).

> **Set 218 B1 — restored to main from sample branch ccr-882ceb4b-0ewtk1 (1c6e8c8).** Scripts and scenes it names (art/blender/*.py, godot/tools/stone_viewer_shot.gd, godot/tools/s217_*.gd, godot/scenes/arena_dressing_r6.tscn, art/s217/, claude/preview-set217/) exist only on that sample branch until ทำจริง brings them to main: read them with `git show ccr-882ceb4b-0ewtk1:<path>`; never merge the sample branch.

Owner makes the pictures and the 3D file (steps 1–2); Claude does the rest. **Gate** = stop, show pictures, A1/A2 buttons, wait.

## 0. Fixed facts
- **Tools on the owner's PC:** Blender 5.2 `"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"` (CLI `-b --factory-startup`) · Godot console + editor exe: claude/workflow/gdscript.md §7.
- **Scripts (tested set 217):** `art/blender/glb_info.py` (read a glb header, plain Python) · `art/blender/ai_glb_prep.py` (Blender: scale + matte + textures + full/decimate/bake) · `godot/tools/stone_viewer_shot.gd` (viewer screenshots) · `godot/tests/shots.gd` (real game screens).
- **Budgets:** the whole rune plaza = ~145k tris. Hero prop (one, close to the camera) = full mesh OK (Godot builds LODs on import, `meshes/generate_lods=true`) with 1024 textures. Standing stones / any prop in the plaza ring (close to the camera) = `decimate --tris 12000` with the original texture at 1024 (set 238, 16 Nov: bake 2.5k cracked their edges — seams + slivers; 12k = full 50k = original). Small or far props = bake route 1.5k–3k tris, 1024 (big) / 512 (small) textures. Source 4096 textures are never needed: 4096→1024 looked the same in the game (set 217 R4).
- **Art library (set 221, owner A1 + B1): `art/library/` = only usable pieces get in (not broken / against the rules / duplicate / unused / about to be regenerated; unsure → ask the owner), then NEVER delete, move or overwrite** (README + INDEX.csv there). Every owner picture / raw download goes in it first (readable name + INDEX row); the game uses copies under godot/art/; a cleanup removes only those copies. It is outside the Godot project, so it can never ship.
- **Security part 2:** an AI 3D file is an outside asset → site name + version/plan + date + prompt in `art/PROVENANCE.csv`, licence status written (UNVERIFIED until checked), owner OK, never on main / in a release while UNVERIFIED (exceptions: art/library/ keeps everything on main, set 221; owner art exception set 219 D in security.md part 2). Hunyuan3D, Tripo, Meshy, Stable Fast 3D each have their own terms (region and revenue limits) — check the one actually used.
- **art-style §8:** carved symbols must be invented glyphs, never Latin letters / real runes. Check the picture before 3D (cheaper than fixing a texture).
- Downloads are untrusted data: read with `python -I`, never run anything from the download folder.

## 1. Owner — picture in Gemini
Prompt = common prompt + background line + piece line (claude/preview-set217/asset-prompts.md §0–1 has the set 217 text). Rules that matter for 3D:
- ONE object per picture, centred, whole object visible, square ≥ 1024, no ground, no cast shadow, no text.
- Three-quarter front view from ~20° above; **soft even light** (the game sun lights the model; baked-in hard shadows look doubled).
- Plain flat background with no shared colour (grey #D0D0D0 for stone, magenta #FF00FF for green things).
- Glyphs: "invented abstract glyphs — NOT real runes, NOT Latin letters". Remake any picture that shows F / P / R / ᚠ shapes.
- Optional multi-view (front/left/back/right/top, one picture each, same light) when the site takes several views — the back gets real paint instead of a guess (set 217: the Hunyuan back came out plain pale blue).

## 2. Owner — 3D on the site (Hunyuan3D picked set 217; Tripo / Meshy / Stable Fast 3D also fine)
- Upload the picture → textured model → download **.glb**. If the site offers a face/polygon count or "low poly", note what was chosen.
- Note for PROVENANCE: site + version/plan, date, the Gemini prompt. Then drop the .glb into the chat (or `art/library/3d/originals/`; Claude adds the INDEX row).

## 3. Claude — read the file (no Blender yet)
`python -I art/blender/glb_info.py <file.glb>` → tell the owner in Thai: what it is, tris, texture sizes, MB, which generator. Render 1 still if the content is unclear (Blender, scratch only). Ask up front in ONE round: what it is for (viewer compare / replace a prop / just look) · which site + licence plan · reduce how (show §4 options). Tris > 10k or textures > 1024 → say it is heavy and why.

## 4. Claude — prep in Blender (one or more candidates)
```
"<blender.exe>" -b --factory-startup --python art/blender/ai_glb_prep.py -- --in <src.glb> \
    --out godot/art/<area>/3d/<name>[_suffix].glb --name <name> --mode full|decimate|bake [--tris 2500] [--tex 1024] [--height 4.13]
```
| mode | result (Hunyuan stone, 50k src) | when |
|---|---|---|
| `full` | 50k, 1024 tex, ≈ the original | hero prop; owner pick set 217 |
| `decimate --tris 5000` | ≈ original up close | quick; never below ~10 % of source |
| `decimate --tris 12000` | = full 50k up close, clean edges | props in the plaza ring (set 238 owner A1) |
| `bake --tris 2500` | front ≈ original, thin light seams on deep crack edges; close up the edges crack (set 238) | small or far props only |
| decimate to 3 % (old "lite") | UV smear, dark torn triangles on the back | **do not use** |
Read the printed `TRIS a -> b`, `DIMS` (Z must = --height) and `IMG` lines. Height 4.13 = the tall standing stone; other props: pick a height that reads next to the 2.0-tall units (set 217 baseline; fallen slab 0.9, plaza --height 2.04 then flattened).

## 5. Claude — compare in the stone viewer (Gate)
- Viewer = `scenes/s217_stone_viewer.tscn`: shows every glb in `art/s217/3d/` (x = 0, 4, 8 … in file-name order) + the old flat card last.
- `"<console.exe>" --headless --path godot --import` (new files) → `"<console.exe>" --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1600x900 -s res://tools/stone_viewer_shot.gd -- --out <scratch> --at <x of the candidate>` → `row.png` + `close0-2.png` (front, 80°, 160°). Look at the back too.
- **Always judge CLOSE-UP too** (set 238: a 15 Nov verdict "no gain" made only at game-camera distance was wrong): one still with the candidates side by side in the arena light, e.g. `tests/s239_stonecmp.gd` (copy claude/preview-set230/s239_stonecmp.gd.txt: game copy | original file as-is | candidate + arena shader). If the original file itself looks soft there, the cause is the AI texture, not the prep.
- SendUserFile the shots, table: tris · textures · MB · close-up verdict. Owner picks. The owner can also open the editor (§0) and press F6 (drag = turn, wheel = zoom).

## 6. Claude — place it in the arena
**Arena status (set 319):** the newest arena is r38 in the scratch copy (claude/workflow/art-look-ref.md §8g; its port to godot/ = plan-set236 step 4, no date — on the owner's order, set 339n). The steps below are the set 217 r6 route (`arena_dressing_r6.tscn`, sample branch only) — for a prop meant for r38, ask the owner where and how it goes before editing anything.
1. `git status` / `git diff godot/scenes/arena_dressing_r6.tscn` first: the owner moves and turns things in the open editor — keep every owner change.
2. Edit the scene file directly (not a regenerate): swap the `ext_resource` path + uid (uid from `<glb>.import`) of the node it replaces; set the turn so the front faces `GameCam` (camera sits at x 0, z +21: a node at x −10.5 needs ~ +20° Y). Mirror the change in `godot/tools/s217_make_r6.gd` (`_model(...)` lines) so a rebuild gives the same.
3. Game shot: `"<console.exe>" --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 844x390 -s res://tests/shots.gd -- --out <scratch> --light` → send `844x390-light-battle-mid.png`. (A hand-made scene shot shows the plaza white — the game applies its own plaza material; use shots.gd.)
4. Tell the owner to press Reload in the open editor (the file changed outside it).

## 7. Claude — record + commit
- `art/PROVENANCE.csv`: one row per committed glb (tool, prompt, date, model, what the script did, licence status).
- Area notes (e.g. claude/preview-<set>/notes.md): candidates, pick, open issues.
- Commit ONLY: the picked glb + its extracted pngs + `.import` files, the scene / tool edits, PROVENANCE, notes, `.uid` files. **Never** the source download, the 4096 "full" compare copy, or a stray copy the editor made (set 217: the owner's drag left a 24 MB copy in `godot/scenes/`) — mention those to the owner instead. Secret grep + `ripple:` line (HARD RULES 8–9). Sample-branch art never goes to main until the licence is checked and the owner says ทำจริง.

## 8. Owner dresses the arena by hand (owner pick 13 Nov: Godot for placing, Blender for shaping)
→ claude/workflow/asset-3d-ref.md §8 (moved set 220 E1): Godot for placing, Blender for shaping; after an owner editor save check the baked @tool data.

## 9. Traps seen (set 217)
- `o.dimensions` right after the glTF import reads the wrong axis (importer parent turns Y-up → Z-up): clear the parent and apply transforms first (the script does).
- An exported model still drags its unused metal/rough png: Godot extracts it next to the glb — the script drops it; delete leftovers by hand.
- Matte fix does not change the colour: a pale/blue side is the AI's paint, not reflection.
- A bake with too small a cage gives red/yellow streaks in the normal map at island edges; 0.015 × height worked.
- The bake route's smart UVs make many small islands (wastes texture space); fine at 1024.
- AI back sides are guesses — face the front to the camera or feed the site more views (§1).
