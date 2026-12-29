# set 339zzm-2 (24 Dec 2026, PC): line behind the stars · old form stands until the light bursts · BUILT IN THE SAMPLE, waits for the owner's play
Owner: "เส้นมันทับดาว" + "ตอนรวมร่างเป็นร่าง 3 … ตัวร่าง 3 มันออกมาก่อน ละหายไปละออกมาใหม่". Nothing else of 339zzm was commented on.
Sample: D:/GitHub/automon-scratch/s339zzf/g. Pictures: s339zzm-2-1-forms.jpg + s339zzm-2-2-stars.png (before / after) · s339zzm-2-found.png (the flaws).

## Picks (owner, 24 Dec, buttons)
- **A1** the merge line runs BEHIND the stars, unbroken.
- **B1** merge onto a board unit: the old form keeps standing, with its old stars and stat numbers, until the light bursts; it turns into form 3 there. No empty moment.
- **C1** the same for a merge to 2 stars.

## Cause (evidence: the probe, real mouse events, 1920x1061)
1. card_tilt.gdshader mixed the line over the finished card and spared only `mask_tex` / `frame_tex`; the stars (Label Card/UpStar) are in neither.
2. prep.gd `_stage_units` built the sprite with the NEW level at once; `_level_up` then waited for the flying copies and summon_fx style 2 hid the sprite for 0.3 s → form 3 seen, gone, seen again.

## Built
Patch: `python p14.py D:/GitHub/automon-scratch/s339zzf/g` (from the *.bak-s339zzm2 copies, can run again). Undo = put the copies back. Files: card_tilt.gdshader · summon_fx.gd · board_star_fx.gd · prep.gd. stage3d.gd is NOT changed (simpler than the plan: the unit is swapped at the burst, there are never two sprites).
- Line: drawn under the card picture, so the stars and the word UPGRADE on a shop card's top edge cover it. The joint to the frame is as before (zoomed).
- `_old_lv` (uid → shown level, real level, cell, stage, time limit 4 s): set when a board unit's level goes up where it stands. `_stage_units` builds the real form first (= picture + shadow ready for the burst), then puts the old one there; chips and stars from the old level too. The `_e2_same` key keeps the real level.
- `SUMMON.play(…, at_burst)`: the light does not touch the old sprite; at 0.3 s it calls `_form_burst` → `_form_set` (new sprite, shadow, chips, tap box, flight picture) + the star effect, started at its own burst time (`STAR_FX.play(…, t0)`).
- An entry ends without a light when the unit was moved, sold, another run began, or 4 s passed → the next render shows the real form.
- Fixed with it, same code (seen in the "before" films): pressing Fight right after a merge left the shop's form 3 standing in the fight · a unit moved while its light was on kept its stars hidden.

## Checked
Films (probe339.gd), picture changes once and is never hidden: board (HP 240 → 480 at the burst) · bench-to-board · two-star · shop · rest-slot (dragged out of it) · with renders and full redraws in between. bench-to-bench as before. Moved / sold / fight / new run, each during the flight or the light: no leftover sprite, stars come back, nothing of the shop in the fight.
click339zzm 44/44 (GAP 18 · LINE 17 · EDGE + FOUR 9) + OLD 37/37 · click403 156/156 · ui suite 39/39 (6 script errors in its log, the same 6 count in the game before the patch). EN: two-star + bench-to-board films.
**Missed drops while testing:** with 3–4 test windows at the same time a release sometimes does nothing (3 of 80 drops; 0 of 30 in the game before the patch). Seen: the game's pointer stood at exactly 70 % of the way = the last 3 simulated moves never arrived; the board boxes had not moved. Taken as a test artefact, not proven to the end; OLD failed 6/37 once in the same crowd and passed alone. The probe films again when a drop is missed (2 times at most).
### Not checked
Full click.gd (once before the port) · a hand on a real mouse · a second merge of the same unit before its first light (code only).
### Port
Carry the 4 files. No rule, value or text changed; src/core not touched.

## Run it again
`bash D:/GitHub/automon-scratch/s339zzf/probe339.sh <th|en> <log name> --only board,two-star [--shots <dir>]` (copy here: probe339.sh). Split the parts over 2–3 runs at the same time.

## Found on the way (not asked for, not fixed)
- The plate "รวมร่าง … → เลเวล 3" covers the first big star of the unit at the front top place → 339zzn (message plates).
- bench → bench merge: a render during the flight (buying something else) can still show the new unit early (read in the code, not filmed).
