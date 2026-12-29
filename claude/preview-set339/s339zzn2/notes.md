# set 339zzn-2 (24 Dec 2026, PC): soda bubbles → square pixel grains · BUILT IN THE SAMPLE, waits for the owner's play
Owner (24 Dec, after 339zzn): "เปลียนฟองให้เป็นเม็ดเพคเวล" + sample sheet first.
Sample: D:/GitHub/automon-scratch/s339zzf/g. Pictures: s339zzn2-1-look.jpg (now / A1–A3 × B1–B3) · -2-light.jpg (D1–D4) · -3-move.gif (C1 / C2) · -4-result.jpg (before / after, real game).
The paste-message left BOTH play results empty (339zzn and 339zzm-2) → neither is counted as OK yet.

## Picks (owner, 24 Dec, buttons)
- **A1** plain squares only (not A2 = pixel bubble with ring + light pixel · not A3 = a mix).
- **B2** one grain = 3 screen px at 1920 (not 2 · not 5). Measured: sprite pixels on the bench cards are not all alike: Windragon ~2.5 px, Steerhino + Pufferbomb ~5 px.
- **C1** the grains move cell by cell (not smooth).
- **D4** no light in the water when pointed at. Replaces the light half of 339zzn D1; more + faster grains that lean with the water stay. The water line itself did not change.

## Built
Patch: `python p16.py D:/GitHub/automon-scratch/s339zzf/g` (after p15.py; from *.bak-s339zzn2 copies, can run again). Undo = put the copies back.
- **liquid_fill.gdshader:** grains on one grid that belongs to the icon; flat 74 % white, no soft edge, no fade; a grain shows only when it + 1 px around it is icon and it is under the water line. Same clock, paths and count as 339zzn (about 6 at rest, 16 when pointed at). Size = `grain` .0467 icon heights, rounded to whole px (1920 → 3, 1600 → 3, 1366 → 2). `stir` + the two light bands removed.
- **round_box.gd:** sends `px_rect` (the icon's rect on the screen, px) every frame in place of `stir`.

## Trap found on the way (cause proven, fixed)
First version took the px size from fwidth() and read the icon with texture() inside the loop: both differ a little from pixel to pixel, so a grain was cut to 1–2 rows while it crossed a cell: 22 of 2,586 grains in 400 frames. Now one rect for all pixels + textureLod + 9 test points per grain (4 corners missed the hole in the trophy's handle).

## Checked
- 400 frames in a row at each size, every grain measured: 1920x1061 2,429 whole / 0 cut · 1600x900 2,308 / 0 · 1366x768 2,453 / 0.
- Zoom ×3 / ×4 viewed: rest · hover heart 5/5 · hover trophy 7/10 · heart 2/5 (EN with the final version; TH rest + hover with the final version, heart 2/5 TH only with the first version). No script / shader error.
- Tells: 0 new.
### Not checked
A hand on a real mouse (the tests feed the pointer) · phone · frame cost · design-critique skill (not installed) · full click.gd (once before the port).
### Seen, not changed
Two grains can sit in cells next to each other and read as one 6x3 block for a moment (now and then, more when pointed at). Fix if the owner minds: skip a grain whose neighbour cell is taken.
### Port
Together with 339zzn: the same 4 files, take liquid_fill.gdshader + round_box.gd from this round. ui-patterns §10 M2 note of 339zzn still stands. No rule, value or text changed.

## Run it again
`bash shot2.sh g <th|en> <out name> <fizz|grid> [WxH]` (copies here: shot2.sh, shot339zzn2.gd; shot2.sh now points at the copy here, not run from here yet) · `python grid.py <out folder> <grain px>` counts whole / cut grains · sheets: sim.py (needs a clean shot = the median of 8 rest frames).

## Claude's own calls (the owner never named them; ask)
Grain colour = flat 74 % white over the water colour · grains appear and vanish at once, no fade · 1366 px window = 2 px grains.

## Next round = 339zzn-3 (owner, 24 Dec, after seeing the result picture): "กันเม็ดไม่ให้ติดกัน แก้เฉพาะเกมตัวอย่างแล้ววัดซ้ำ บางจังหวะเม็ดจะน้อยลงเล็กน้อย" · NOT STARTED
The chat was at 210k tokens (HARD RULE 1), so nothing was changed for this order. Sample only, then measure again; a few grains fewer at times is OK'd.
- **Ask first (one point):** touching sides only (the 6x3 bar), or corners too (two grains in a diagonal). Recommended: corners too.
- **Where:** liquid_fill.gdshader, the grain loop, after `if (c0 != here) continue;`: hide grain i when an alive grain j < i has its cell within 1 cell. Check that a hidden grain does not blink on / off while two pass each other (compare frames in a row); if it does, hide it for its whole trip instead, or give the grains fixed columns.
- Write p17.py from new *.bak-s339zzn3 copies (base = the sample now, p16.py applied).
- **Measure:** shot2.sh … grid at 1920x1061, 1600x900, 1366x768 (run the three at the same time, ~40 s) → grid.py. It passes a 6x3 pair as "whole": change it to count every shape that is not exactly one grain, and join corners too if the owner picks that. Target 0 pairs, 0 cut; write down the mean number of grains per frame before / after.
