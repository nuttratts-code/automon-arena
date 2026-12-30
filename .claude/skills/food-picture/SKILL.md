---
name: food-picture
description: 'Food pictures for the runes (ทำรูปอาหาร / รูปอาหาร / เจนอาหาร / จานอาหาร / ไอคอนอาหาร): every dish from ONE fixed Blender camera, Gemini puts the food into our empty bowl or plate, angle measured, cut out, shown on the gold card + 36 px. Use when the owner asks for a new dish, a batch of dishes or a fix to a food picture. Not page layout (ui-preview), creatures (char-idle), 3D props (asset-3d).'
---

# food-picture (set 418c, owner OK on the look 30 Dec 2026)

> Look picked by the owner: claude/preview-set339/PICKS.md "Food pictures". Example of the right look: claude/preview-set418/r3-card.jpg. History + rejected looks: claude/preview-set418/notes.md. Owner's PC only (Blender, agy, Godot).

## Never change per dish
- Camera, lamps, canvas: `stage.py` PITCH 35, LENS 85, DIST 62, AIM z 4.9, both lamps, 1024 px. Card frame (80,170,944,860), small frame (80,120,944,984) in `sheet2.py`. Never crop to the dish: that breaks the same scale.
- Look: in-game 3D model food, few BIG smooth pieces, amber light, cream stoneware, cut out, no table, no steam. "Photograph / hero / crisp" words and small detail (heads, feelers, droplets) = the look the owner rejected.
- Never name a game to Gemini, never send it another game's picture. It gets only our own empty dish.

## Before the first call
Ask which dishes, bowl or plate for each, and what must be in the food (owner rule set 299). Dish names come from the owner (set 346), never invented. A new dish shape (cup, pot, long plate) = new profile in `stage.py`, show the empty dish first.

## Steps
Scripts: `claude/preview-set418/` (kept copy) = `D:/GitHub/automon-scratch/s418-food/` (work folder; results in its `c/`; folder gone → copy the scripts back, `mock2.gd.txt` → `mock2.gd`). Run from the work folder.
1. **Empty dish** (only a new shape, or `c/` is gone; ~35 s): `"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup --python stage.py -- D:/GitHub/automon-scratch/s418-food/c` → `python stage_post.py`.
2. **Food text:** one line per dish in `FOOD` of `gen2.py`: dish shape + 3 to 6 big pieces with count, place and colour + one green accent. Leave KEEP and LOOK alone.
3. **Generate** in the background: `python gen2.py <dish> <tag> <empty folder in the scratchpad>` (~1 min, ~22k Gemini tokens; two at once worked, more not tried). "quota exceeded" = wait ~5 min; it retries only when the server is full.
4. **Measure + cut:** `python fit.py c/raw-<dish>-<tag>.jpg <bowl|plate> c/<dish>-<tag>.png`. Pass = shift < 3 px, width and height within 1 %, camera within 1 degree of 35. It moves the dish back exactly; outside those limits generate again instead.
5. **Sheet:** `python sheet2.py <tag>` (its list holds the two dishes of set 418: change names there) → look for a violet rim or a blue tint, ×3 zoom on the edge.
6. **On the card:** `bash mock2.sh <name> <full path card-A.png> <full path card-B.png> lin 256` → `out/<name>.png` (~10 s; the two names on the cards are in `mock2.gd`).
7. **Show** the card shot + the sheet, with what does not read at 36 px. Wait for the owner's OK, one round at a time.

## After the owner's OK
Cut-out + raw into the set's `claude/preview-setN/`, a line in `art/PROVENANCE.csv` (gemini, script, date, licence as the set 418c line), PICKS.md only when the look itself changes. art/library/ once the dish belongs to a rune.
