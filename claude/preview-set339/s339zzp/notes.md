# 339zzp: field tags in the shop = the total (28 Dec). ALL QUESTIONS ANSWERED, NOTHING CHANGED IN THE SAMPLE YET
Main sample: D:/GitHub/automon-scratch/s339zzf/g. The chat stopped before the edit because it was at 191k tokens (HARD RULE 1).

## Owner's answers (buttons, 28 Dec; picture = choices.jpg)
- **A1** field tag = the total (innate + permanent + rune), e.g. Bhameleon sword 9, not "4 (+5)".
- **B1** digits stay white as now; no green / red.
- **C1** the picture card inside the details panel keeps the innate values (detail_panel.gd `_card_i` / `_card_refill` stay on `card_vals`).
- **D1** bench cards the same way, and the card while dragging. Runes count only on the field, as in the details panel, so a bench card = innate + permanent.

## Cause, now also seen in a run (zzp_tags.gd, before the fix)
- Field: every creature with a permanent bonus or a rune differs from the panel, in every stat tried (hp, atk, multi, burn, shock, armor, cd). Examples: PL-7 atk 20 / 25, PT-2 multi - / 2 and armor - / 4, WY-1 cd 6 / 5.7. A rune can also lower a stat (PT-2 hp 100 / 80).
- Bench: HL-1 with permanent atk +6 shows 4, panel 10.
- **Fight page = no fault:** 1,123 looks at x4 speed, 0 differences between the tags and the fight's details; at the start all 6 own creatures = the shop's details. Nothing to change in battle_team.gd. (HP and cooldown have no tag there: his pick 407z.)

## What to change (read in the code, line numbers of 28 Dec)
1. **One shared sum.** detail_panel.gd `_stats()` (1004) works out the added part `d` from `T.unit_of` with / without `perm` plus `rb`. Move that part (without the fight's `now` line) into prep.gd, e.g. `vals_now(c, level, perm, rb)` = `card_vals` + d (cd: ms -> s); `_stats()` calls the same function. Do not copy the sum.
2. **Field:** `_unit_chip_row(it)` (2768) uses it. `it` comes from `_stage_units()` (2172) and `_star_test()` (2412) and has no perm: add the unit or its values there. Ref for the runes: `_ref_of(it)`; the overflow spot "x" is not "board", so permanent only.
3. **Trap: the tags are not built again.** `_stage_units()` keeps sprites + tags while its key `sig` is the same (spot, creature, level, uid), so a rune put on / off or a permanent bonus would not show. Do NOT add the values to `sig`: `st.set_units` would rebuild the sprites and stop running summon / merge lights. Keep a second key for the values and rebuild only the tag rows that changed; keep the hidden state (`hid`, `_star_hold`) and the stars' "up" height when a second tag row appears.
4. **Merge:** `_as_shown()` shows the old level until the light. The panel counts runes only at the unit's own level; look at what the tags show in that second.
5. **Bench:** `cn.fill(c, card_vals(c, lvl), …)` (2084), `perm` from `u`, no runes. Its 3D card copies `last_fill`. **Dragged card:** drag_card.gd 98.
6. Shop cards for sale (2749) stay innate.

## Check after the edit
- `zzp_tags.gd` in two parts at the same time (about 25 s): `run.sh <this folder>/zzp_tags.gd D:/GitHub/automon-scratch/s339zzf/g th 1600x900 <tag> <out> 6 shop` and `… 6 fight`. Shop part must say "same" on every line (perm, rune on, rune off, bench); fight part "0 kinds of difference".
- One shot of the field, tag rows with 5+ tags against their neighbours; then his F5 in the editor that is already open on the sample.
- The rune sum takes 6 ms the first time after a team change (it is kept until the team changes again); so far it ran only when the panel opened. Look for a hitch when buying.
- zzp_mock.gd + mock_sheet.py = only the picture for the questions, not the fix.

## Tell him
- Tribe bonuses are in neither the shop's tags nor its details; they come in when the fight starts, so a number can still go up there.
