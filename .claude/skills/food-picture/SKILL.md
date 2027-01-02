---
name: food-picture
description: 'Pictures of the runes (รูปรูน / รูปอาหาร / เจนรูปรูน / วาดของรูน / คัดรูปรูน / แก้รูปรูน): small PIXEL objects, no dish, no cord; Google Flow draws three per call, Claude cuts them to one pixel per dot, shown x5 on the gold card + 36 px. Use to draw, fix or sort rune pictures. Not the food button or page layout (ui-preview), creatures (char-idle), 3D props (asset-3d).'
---

# food-picture (pixel objects, owner pick set 418f, 31 Dec 2026 · rewritten set 419b)

> Rules: claude/preview-set339/PICKS-shop.md "Food pictures" (the pick), claude/workflow/gemini.md, claude/workflow/security.md part 2 — they win if anything differs.
> What is drawn, what is left, which batch is next: claude/preview-set418/notes.md, top block. Right look: claude/preview-set418/r6-cards.jpg, bottom row. The first look (3D dishes from one Blender camera, set 418c) was replaced: claude/workflow/food-picture-ref.md, only when the owner asks for dishes again. Owner's PC only (agy, Godot).

## The look, same for every rune
- One big simple object per rune, just the object: no dish, no cord, no loop, no stand unless the object needs one. Real pixel art: one flat colour per dot, dark one-dot outline, light from the top left, at most 12 colours.
- Box 28 wide x 34 tall: tall objects 31 to 34 dots, wide ones about 28 wide and 20 to 30 tall. All stand on one bottom line. Shown x5 on the gold card; at 36 px the native dots, never shrunk.
- The card is very dark: mid and light tones, no big black areas, no parts one dot thin.
- Never: face, eyes, skull, religious thing, writing, round metal medallion, the small icons already in use (heart, sword, hourglass, open book, six tribe signs; owner set 418n: D2 and D3 may look like their tribe sign), the outline of another rune's object.
- Refused, do not offer again: 3D look, cord or bead, solid lantern walls, a pure black outline.
- Gemini gets only our own three passed objects as a style sample. Never name a game, never send another game's picture.

## Before the first call
1. **Object list first:** rune id, effect, object, why it fits the effect (examples list-418g.md, list-418i.md). The effect decides, then the name. Live runes = 53 (46 + the owner's 7 own C runes); T2 S3 S9 F4 F5 are deleted.
2. Ask only what the order leaves open (owner rule set 299). Standing answer for sets 1 and 2: draw all without a stop, he sorts pass / fail himself.
3. Never rename a rune and never change the word the player reads (ไอเทม since set 418q B1, before อาหาร): both are the owner's.
4. **Tool = Google Flow (owner set 418m, 2 Jan 2027, rune pictures only):** flow.google.com in the owner's Chrome (Claude in Chrome, a NEW tab, his sign-in), model Nano Banana 3, the same one agy used. Only while the settings box says "0 credits" (owner C1); a price shown = stop and tell him the total first. agy (`gen5.py`, `run.sh`, quota back 6 Jan ~11:50) = only when Flow fails and he says so. All other pictures stay with agy (claude/workflow/gemini.md).

## Steps
Scripts: kept copy `claude/preview-set418/h2/` (`*.sh.txt` = `*.sh`) · work folder `D:/GitHub/automon-scratch/s418-food/h2/`, with `mock5.gd` + `mock6.sh` one level up. A new set = a new folder beside h2 with the same scripts. Run inside the set's folder.
1. **Words + batches:** `h3/flow_words.py`: O = id: (English object, Thai object), B = tag: three ids, never two that look alike in one call. English = shape + 2 to 4 big parts with place and colour. Leave the scene and LOOK text alone.
2. **Style sample:** `stage.png` = our three passed objects at 16 px per dot on magenta (code in `gen5.py`), written into THIS chat's scratchpad: the upload takes files only from the session's own folders.
3. **Flow, once:** New project → settings box: Image, 3:2, Nano Banana 3, 1k, Medium, x2 → "+" → Upload media. That button opens a Windows file box Claude cannot use: first replace `HTMLInputElement.prototype.click` by script so the file input lands on the page, then `file_upload` on it.
4. **Draw, per batch (13 objects = 5 batches, about 4 minutes):** "+" → Uploads → stage.png → Add to prompt → click the text box → `document.execCommand('insertText', false, words)` → arrow button. The sample leaves the box after every send: add it again. Several batches may run at once. The old project "Jan 02 - 15:26" already holds stage.png: open it, no upload. Ask for three objects per call: one alone came back 40 dots tall. The button at the top right of a picture is Animate (video, costs credits): close the box, set Image and 3:2 again. Two versions come back: Claude puts one in the hub and shows the other beside it.
   **Download:** point at a picture → arrow icon → a JPG (1248 x 832, ~0.4 MB) in Downloads; the notice at the top right covers the fourth picture, close it first. Save as `raw-<tag>a.png` / `raw-<tag>b.png`, move the JPGs into the set's folder, close the tab. Uploads and downloads need the owner's yes per round.
5. **Cut:** `python cut5.py <tag>a <id> <id> <id>` (h3 copy: the last letter of the tag goes into the name) → `px-<ID>a.png`. "N objects found" = an object fell apart or two stand over each other: look at the raw picture, then move the parts apart by whole dots (13 px).
6. **Claude looks first:** `python look.py <out.png> <ids>`, then the four points of skill ui-preview 5d. Clear fail (outline not readable at 36 px, too short, black on dark, flame or face by chance) → new words, draw again under a new tag. The old picture stays as `v1-<ID>.png`.
7. **Small faults = dots, not a new call:** recolour or take out rows by script (`h/recolour.py`, `nocord.py`). Every other dot stays.
8. **On the card:** `bash ../mock6.sh h2 "ID,ID,ID" "ID,ID,ID"` (one game start, ~15 s) → `python sheet6.py <out.jpg> "<Thai title>" "ID,ID,ID" …`. Card box not found = read `mock.log`.
9. **Show** the sheets with the 5d line + the weak ones by name. He sorts; nothing counts as passed before he says so. **He sorts on the hub tab "ไอเทม" (set 420 B1):** read `art/hub/runes/latest.json` (star 1 / 2 = the set in use, `redo` = draw again, his `note`), format in tools/asset-hub/README.md "Rune objects tab"; a new drawing must land as `px-<ID>.png` + its `cards.json` entry in the set's folder (`claude/preview-set418/h2`), then it shows there by itself. T1 S2 passed before set 418 and have one slot only: a second drawing of them does not show until they leave `passed` in tools/asset-hub/runelist.json, as T3 did in set 418n.

## After the owner's pick (only the passed ones)
Picture → `art/library/pictures/` with its INDEX.csv row (read art/library/README.md first) · a line in `art/PROVENANCE.csv` like the r6-px line of set 418 · count in PICKS-shop.md "Food pictures" · notes.md top block. Into the game = the port, on his order.
