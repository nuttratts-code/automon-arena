# set 339zzm-2 (24 Dec 2026, PC): two fixes after the owner played 339zzm · CAUSE FOUND, PICKS MADE, NOT BUILT
Owner: "เส้นมันทับดาว" + "ตอนรวมร่างเป็นร่าง 3 … ตัวร่าง 3 มันออกมาก่อน ละหายไปละออกมาใหม่". Nothing else of 339zzm was commented on.
Sample: D:/GitHub/automon-scratch/s339zzf/g (no game file changed in this chat). Picture: s339zzm-2-found.png. Probe: probe339.gd.

## Picks (owner, 24 Dec, buttons) = the yes to edit the sample
- **A1** the merge line runs BEHIND the stars, unbroken.
- **B1** merge onto a board unit: the old form keeps standing, with its old stars and stat numbers, until the light bursts; it turns into form 3 there. No empty moment.
- **C1** the same for a merge to 2 stars.

## Cause (evidence: the probe, real mouse events, 1920x1061)
1. scripts/ui/card3d/card_tilt.gdshader, last step of `fragment()`: the line is mixed over the finished card and spares only `mask_tex` / `frame_tex`. The stars (Label Card/UpStar) stand out above the frame and are in neither → the line crosses them. Bench card and held card alike.
2. prep.gd `_stage_units`: `st.set_units("prep", list)` builds the sprite with the NEW level at once (3 stars = form 3 picture); `_level_up` waits for the flying copies (`_later`), then summon_fx style 2 hides the sprite for 0.3 s and bursts it in.
   - board → board: form 3 seen at 0 ms, hidden at 524 ms, seen at 847 ms · bench → board copy: 0 / 493 / 794 ms · 2 stars: the same, same picture (0 / 483 / 821 ms).
   - bench → bench with the result on the board: right already (hidden from 0 ms, seen at 898 ms; s342zg C1) → leave it.

## Plan (Claude's design from reading the code, not tried yet)
1. card_tilt.gdshader: put the line under the card picture, before the `use_bg` block adds the layer behind the card (line × (1 − c.a)); keep the `1 - max(m, f)` cut. The word UPGRADE on a shop card's top edge gets the same.
2. prep.gd: remember uid → old level for a unit that levelled up in place and is in `_merge_wait`; build its sprite, chips and stars from the old level meanwhile. The `_e2_same` key keeps the real level, so a render in between does not rebuild.
3. `_level_up`: take the old sprite + shadow + ring out of the stage without freeing them, `add_unit` with the new level (its shadow + ring hidden), then `_star_fx` and `_summon(…, 2)` as today. At the burst (0.3 s): free the old one, show the new shadow + ring, rebuild this unit's chips.
   - summon_fx.gd needs a callback at the burst; it must also run from `_end()` and when the sprite was freed, or the old form stays for good.
   - stage3d.gd needs that "take out" function; `_process` (idle frames) and `show_group` only know the shown group → the old sprite must keep moving and must hide with the prep screen.
4. Cases to cover: unit sold or moved during the 0.5 s flight · a new run or a fight starting meanwhile (old-level entry must expire) · `_star_hold` freed when the unit is gone · old stars visible while `_star_hold` is on.

## Check when built
Probe again: the picture name must change once, with no hidden time, for "board", "bench-to-board" and "two-star"; "bench-to-bench" as before. Shot of the stars on the bench card and the held card. Then tests/click339zzm.gd + the ui suite. Run the parts at the same time, each with its own log name (tzzm.sh gives each its own user:// folder), to keep it short.
Probe: `<godot> --path <game> -s <path>/probe339.gd -- --shots <dir>` (about 86 s for all parts in one run → split `_pages` by an --only argument).
The owner had the Godot editor open on this sample with the game running → after the build, tell them to stop and start the game.

## Found on the way (not asked for, not fixed)
The plate "รวมร่าง … → เลเวล 3" covers the first star of the unit at the front top place → told to the owner, goes with the message plates in 339zzn.
