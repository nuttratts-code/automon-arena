# set 339zzn-3 (24 Dec 2026, PC): rare grains that never touch · the two-colour line sways · round number on the icons' bottom line · BUILT IN THE SAMPLE, waits for the owner's play
Owner (24 Dec, after 339zzn-2): "แก้เม็ดฟองให้นานๆ ลอยขึ้นที อันนี้มันถี่เกินไป" + "ตอนที่หัวใจเต็มและเอาเมาสชี้ ให้ขอบเส้นตัดสองสีขยับด้วย" + (with a screenshot) "ขยับเลขรอบด้วย ให้ขอบล่างเท่ากันกับถ้วยและหัวใจ".
Sample: D:/GitHub/automon-scratch/s339zzf/g. Pictures: s339zzn3-1-result.jpg · -2-move.gif (pointed at, full heart + full trophy) · -3-handle.jpg (open question E).

## Picks (owner, 24 Dec, buttons)
- **A1** the line between light pink and dark red (painted in the icon) sways with the mouse, same motion as the water; the heart still looks 100 % full. The trophy follows the same rule while its line shows (8 wins and more). Not A3 = water drops and grey shows.
- **B3** at rest one grain per icon about every 12 s (was one per 0.8 s).
- **C1** pointed at: about 1 grain a second, a little faster (was 8 a second, 2.4x speed).
- **D1** two grains never sit in touching cells, sides and corners.
- Round number: only the NUMBER moved (4-5 px up at 1920); the word "รอบ / Round" stayed. Replaces the 339p r7b C1 centring for the number.

## Built
Patch: `python p17.py D:/GitHub/automon-scratch/s339zzf/g` (after p16.py; from *.bak-s339zzn3 copies, can run again). Undo = put the copies back.
- **round_box.gd:** the grains moved from the shader to the script (`_fizz`, `_new_grain`, `_column`, `_alone`): each icon starts a grain every `fizz_every` 12 s / `fizz_every_point` 1 s, x 0.7-1.3 by chance; heart and trophy never within 3 s of each other at rest; a grain starts where the coloured part of that column begins, so none is spent unseen; it waits when the next cell is taken, so it never blinks. Own dice (RandomNumberGenerator), not the game's.
- **liquid_fill.gdshader:** paints the cells it is given (`grains`, `cell`); `two_y / two_side / two_diff / slosh` move the painted light / dark line. At rest the picture is untouched. Values measured in the PNGs: `TWO` in round_box.gd.
- **Number:** baseline = the icons' bottom line, `num_nudge_y` .35.

## Bugs found on the way (both older than this round, cause proven)
1. **The grain grid sat 1 px off** (cells of 3 px): the graphics card makes 3.0 / 3.0 a hair less than 1, so floor() gave the cell before. Read from the shader painting its own cell numbers. Fixed with + 0.5.
2. **px_rect was 1-2 px off the painted icon at 1920:** "snap controls to pixels" rounds every parent's place when painting, get_global_transform() does not tell. Measured by painting the UV. Fixed: `_drawn()`.
3. **The icon is cut twice** (last line of the shader multiplies by COLOR.a, which already holds the unpadded picture): the trophy's handles lose ~2 px and their dark line at the holes. This cut 2 of 442 grain places in Thai at 1920. The grain test now reads both cuts. **The trophy itself is NOT changed → question E below.**

## Checked
- The rule alone, 30 min at rest + 5 min pointed at (simulated time): at rest one per 12.2 s (trophy) / 12.6 s (heart), at most 1 at once, never together · pointed at one per 1.0 s, at most 5 at once · touching: 0.
- EVERY grid cell of both full icons: 1920 TH 434 whole / 0 cut · 1920 EN 432 / 0 · 1600 TH 296 / 0 · 1366 TH 499 / 0.
- 400 frames in a row while pointed at, corners joined: 1920 TH 557 single grains / 0 other · 1600 EN 554 / 0 · 1366 TH 514 / 0.
- Bottom rows (number / trophy / heart): 1920 1013 / 1014 / 1013 · 1600 860 / 860 / 859 · 1366 733 / 733 / 733, round 1 and 12.
- Zoom x3 viewed: rest, full heart, full trophy, 8 wins + 4 lives; TH + EN. No script / shader error. Tells: 0 new.
### Not checked
A hand on a real mouse (the tests feed the pointer) · phone · frame cost · design-critique skill (not installed) · full click.gd (once before the port).

## Open question for the owner
- **E** the trophy's handles: E1 leave · E2 draw the whole icon (dark line back inside the holes, handles ~2 px thicker) → s339zzn3-3-handle.jpg. One line in the shader: a varying from vertex() in place of COLOR.a.

## Port
Together with 339zzn + 339zzn-2: the same 4 files, take liquid_fill.gdshader + round_box.gd from this round. No rule, value or text changed.

## Run it again
`bash shot3.sh g <th|en> <out name> <rule|pics|grid|cells|uv|dbg|handle> [WxH]`, parts can run at the same time · `python grid.py <out folder> <grain px>` (3 at 1920 and 1600, 2 at 1366) · `python sheet3.py <zzn folder> <old shot> <out>`.

## Claude's own calls (the owner never named them)
Heart and trophy keep 3 s apart at rest · the first grain comes ~2 s (heart) / ~8 s (trophy) after the screen opens · pointing at an icon gives a grain at once · leaving it starts a new 12 s wait.
