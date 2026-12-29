# set 339zzn (24 Dec 2026, PC): round / trophy / heart box — bench shadow, no numbers, fizz · BUILT IN THE SAMPLE, waits for the owner's play
Owner: shadow "like before, equal to the dark shadow when a card is lifted to the bench" · numbers out · an effect on hover also when the heart is full · an effect with no hover too: soda water, bubbles rising slowly.
Sample: D:/GitHub/automon-scratch/s339zzf/g. Pictures: s339zzn-1-shadow.jpg (now / A1 / A2 / A3) · s339zzn-2-zoom.jpg (before / after) · s339zzn-3-en.jpg.
The paste-message left the 339zzm-2 result empty → 339zzm-2 is NOT counted as OK yet.

## Picks (owner, 24 Dec, buttons)
- **A1** the bench shadow's own look, only as high as the box (not A2 = as high as the bench shadow · not A3 = the old faint corner).
- **B1** the numbers right of the trophy + heart go; the round number stays. Replaces 339w D1 / 339x G2. The hover box still says "ชนะ 7/10" / "ชีวิต 5/5".
- **C1** bubbles in heart + trophy, only in the coloured part (no wins = no bubbles).
- **D1** pointed at = more bubbles, faster, and they + a light in the water lean with the mouse; a full heart still looks 100 % full.

## Cause of "nothing happens when full"
liquid_fill.gdshader multiplies tilt + wave by `calm` = 0 at level 0 and 1 (339p, so no grey corner shows at 10/10). Kept; the slosh shows through the light + bubbles instead.

## Built
Patch: `python p15.py D:/GitHub/automon-scratch/s339zzf/g` (from the *.bak-s339zzn copies, can run again). Undo = put the copies back.
- **round_box.gd:** `BoxShade` made at run time (like the bench's own, not saved into the scene, shows in the editor) with bench_shadow.gd's CODE + SIG + REACH + INK + DARK .58 → one source, always equal. Box = dividers' height + GROW, from past the left screen edge to heart + `shade_right` 17 (= "รอบ" ink to the screen edge). WinsNum / LivesNum + num_size, num_gap, band_pad, band_fade removed. New: fizz_rest .4 · fizz_fast 2.4 · fizz_in .18 s · fizz_out .7 s.
- **liquid_fill.gdshader:** 16 bubbles, new place + size on every trip, 4–7 s a trip at rest; they fade before the icon's edge and pop at the surface. Hover light = two flat bands.
- **bench_hand.gd:** the hand starts at the heart again (gap 10.86, as before 339zp).
- **prep_layout.tscn:** nodes Q1Band + E4Fade and their two pictures' ext_resource lines removed (the files e4_fade.png, s339zm_band.png stay on disk).
- Divider 2 + heart moved 12.5 units left (equal gaps rule 339p r7b). The bench cards did NOT move (the right side by Fight limits the hand); only the drop area starts 20 units further left.

## Checked
Real sample, TH + EN, 1920x1061: rest · hover heart 5/5 · hover trophy 7/10 · heart 2/5 · 3 / 5 / 6 bench cards · card held. No script / shader error. ×3 zoom viewed. click339zzm GAP 18/18, EDGE 6/6.
The hover shots use a copy of round_box.gd that reads the pointer from the test (the box reads the real mouse; the owner's mouse is never moved).
Tells: 0 new. References: soda glass / potion globe (idea only) · our own bench shadow.
### Not checked
A hand on a real mouse · other window sizes · frame cost on a phone (16-step loop per icon pixel) · design-critique skill (not installed here) · full click.gd (once before the port).
### Clash, owner's order wins
ui-patterns §10 M2 "idle screens do not loop motion" → the fizz is a new idle loop. Write it into M2 / DO 40 at ทำจริง; a "reduce motion" setting must stop it (D3).
### Port
Carry the 4 files. No rule, value or text changed.

## Run it again
`bash D:/GitHub/automon-scratch/s339zzf/zzn/shot.sh g <th|en> <out name> <fizz|wide>` (copies here: shot.sh, shot339zzn.gd).

## Next round = 339zzn-2 (owner, 24 Dec, after seeing the pictures): "เปลียนฟองให้เป็นเม็ดเพคเวล" = the bubbles become pixel grains · NOT STARTED
The chat was over 200k tokens, so nothing was asked and nothing was changed. Nothing else of 339zzn was commented on (shadow, numbers, hover light: no verdict yet).
### Ask first (list sheet with real-size copies, ui-preview 3b)
- Grain look: one plain square · a small pixel bubble (ring of pixels + 1 light pixel) · a mix of both sizes.
- Grain size: the creature sprites' pixel size on a bench card, or finer (the icon is only 82x70 px at 1920).
- Movement: steps from pixel to pixel, or smooth.
- The hover light (two flat bands) and the water line: pixel steps too, or as now. The order names the bubbles only.
### Where
data/ui_shop/s339p/liquid_fill.gdshader, the `for (int i = 0; i < BUBBLES; i++)` loop: place (x, y), radius r .030-.066 icon heights = 2-4.6 px at 1920, then disc / rim / glint. Pixel version = snap q and c0 to one grid (cells in SCREEN px, whole numbers, else grains differ in size at 1600 / 1366) and draw cells in place of circles. round_box.gd (clock, share alive, hover) can stay.
Base = the sample as it is now (p15.py applied); write p16.py from new *.bak-s339zzn2 copies.
Shots: `zzn/shot.sh g <th|en> <out> fizz` (rest + hover, ~45 s).
