---
name: food-picture
description: 'Pictures of the runes (รูปรูน / รูปอาหาร / เจนรูปรูน / วาดของรูน / คัดรูปรูน / แก้รูปรูน): small PIXEL objects, no dish, no cord; Gemini draws three per call, Claude cuts them to one pixel per dot, shown x5 on the gold card + 36 px. Use to draw, fix or sort rune pictures. Not the food button or page layout (ui-preview), creatures (char-idle), 3D props (asset-3d).'
---

# food-picture (pixel objects, owner pick set 418f, 31 Dec 2026 · rewritten set 419b)

> Rules: claude/preview-set339/PICKS-shop.md "Food pictures" (the pick), claude/workflow/gemini.md, claude/workflow/security.md part 2 — they win if anything differs.
> What is drawn, what is left, which batch is next: claude/preview-set418/notes.md, top block. Right look: claude/preview-set418/r6-cards.jpg, bottom row. The first look (3D dishes from one Blender camera, set 418c) was replaced: claude/workflow/food-picture-ref.md, only when the owner asks for dishes again. Owner's PC only (agy, Godot).

## The look, same for every rune
- One big simple object per rune, just the object: no dish, no cord, no loop, no stand unless the object needs one. Real pixel art: one flat colour per dot, dark one-dot outline, light from the top left, at most 12 colours.
- Box 28 wide x 34 tall: tall objects 31 to 34 dots, wide ones about 28 wide and 20 to 30 tall. All stand on one bottom line. Shown x5 on the gold card; at 36 px the native dots, never shrunk.
- The card is very dark: mid and light tones, no big black areas, no parts one dot thin.
- Never: face, eyes, skull, religious thing, writing, round metal medallion, the small icons already in use (heart, sword, hourglass, open book, six tribe signs), the outline of another rune's object.
- Refused, do not offer again: 3D look, cord or bead, solid lantern walls, a pure black outline.
- Gemini gets only our own three passed objects as a style sample. Never name a game, never send another game's picture.

## Before the first call
1. **Object list first:** rune id, effect, object, why it fits the effect (examples list-418g.md, list-418i.md). The effect decides, then the name. Live runes = 53 (46 + the owner's 7 own C runes); T2 S3 S9 F4 F5 are deleted.
2. Ask only what the order leaves open (owner rule set 299). Standing answer for sets 1 and 2: draw all without a stop, he sorts pass / fail himself.
3. Never rename a rune and never change the word อาหาร: both are the owner's (sets 346, 418e).
4. Quota: read the top block of the notes for the day it is back. The LONG answer ("reset after 109h") was right, the short one wrong. Do not try before that.

## Steps
Scripts: kept copy `claude/preview-set418/h2/` (`*.sh.txt` = `*.sh`) · work folder `D:/GitHub/automon-scratch/s418-food/h2/`, with `mock5.gd` + `mock6.sh` one level up. A new set = a new folder beside h2 with the same scripts. Run inside the set's folder.
1. **Words:** one line per rune in `objs.py`: (name, English object for Gemini, Thai object, why it fits). English = shape + 2 to 4 big parts with place and colour. Leave SCENE and LOOK in `gen5.py` alone.
2. **Batches:** `batches.txt`, one line = `<tag> <id> <id> <id>`. Three per call, never two that look alike in one call.
3. **`run.sh` holds two fixed paths:** the `cd` line = this set's folder; the start folder of the calls = THIS chat's scratchpad (the saved one belongs to an old chat).
4. **Draw** in the background: delete the file `QUOTA`, then `bash run.sh batches.txt` (4 calls at a time, about 23k Gemini tokens each, skips finished tags, writes `QUOTA` and stops when it is used up) → `raw-<tag>.png`.
5. **Cut:** `python cut5.py <tag> <id> <id> <id>` → `px-<ID>.png`. "N objects found" = an object fell apart or two touch: look at the raw picture first.
6. **Claude looks first:** `python look.py <out.png> <ids>`, then the four points of skill ui-preview 5d. Clear fail (outline not readable at 36 px, too short, black on dark, flame or face by chance) → new words, draw again under a new tag. The old picture stays as `v1-<ID>.png`.
7. **Small faults = dots, not a new call:** recolour or take out rows by script (`h/recolour.py`, `nocord.py`). Every other dot stays.
8. **On the card:** `bash ../mock6.sh h2 "ID,ID,ID" "ID,ID,ID"` (one game start, ~15 s) → `python sheet6.py <out.jpg> "<Thai title>" "ID,ID,ID" …`. Card box not found = read `mock.log`.
9. **Show** the sheets with the 5d line + the weak ones by name. He sorts; nothing counts as passed before he says so. **He sorts on the hub tab "ไอเทม" (set 420 B1):** read `art/hub/runes/latest.json` (star 1 / 2 = the set in use, `redo` = draw again, his `note`), format in tools/asset-hub/README.md "Rune objects tab"; a new drawing must land as `px-<ID>.png` + its `cards.json` entry in the set's folder (`claude/preview-set418/h2`), then it shows there by itself.

## After the owner's pick (only the passed ones)
Picture → `art/library/pictures/` with its INDEX.csv row (read art/library/README.md first) · a line in `art/PROVENANCE.csv` like the r6-px line of set 418 · count in PICKS-shop.md "Food pictures" · notes.md top block. Into the game = the port, on his order.
