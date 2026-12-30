**Item 2 is done since 416f: notes-416f.md. Below, item 2 = the state before that.**

# Set 416e (30 Dec 2026): fix plan of notes-416d, item 1 done in s339zzf/g, items 2 and 3 only drafted
Owner's yes 30 Dec for all 7 items, in order, one at a time. Stopped after item 1: chat at 278k tokens.
Sample now = bak-416e-scripts + p/fix7.py (checked with diff). bak-416e-scripts = the game before 416e. **Drafts fix8 and fix9 are NOT in the sample.**

## Item 1: the stop at the run end. DONE, not tried by the owner
p/fix7.py (ui/app.gd `end_ahead`, plate_bake.gd, battle.gd, sys_menu.gd). While the last fight plays (or "give up?" is asked) the run end and its details are laid out unseen, the plates are painted in WorkerThreadPool. Only sizes after the layout has settled are painted (the old game also painted a sheet 1601 x 10431 px used for one moment).
Longest picture in ms, V-Sync on, ONE run each side:
| Moment | Old | New |
|---|---|---|
| Next → run end (whole game, p_all end) | 1,516 | 39 |
| Its details button | 265 | 18 |
| p_rend.gd: next / details / give up → run end | 1,693 / 261 / 1,139 | 42 / 21 / 48 |
| p_rend.gd "fast" (skip and next at once; measured before the 10431 px sheet was dropped) | 1,599 | 70 |
Cost: `run_end.render` 17 ms once, in the opening of the LAST fight of a run: 81 → 94 ms there (one run each).
Rest of the game (start 1, mid 0, late 0, pages, end): no code changed there. Most places within about 10 ms. Larger, one run each, cause not looked at: R1 next 61 → 93, R1 press on fight 133 → 166, R18 opening 94 → 119. In "late 0" the skip part went the other way (131 → 17, no fight started there in the new run: look at it). Take these again with more runs before saying "no loss".
Not run: "mid 1", "late 1", "start 2".
Same look: p_ends.gd slow, giveup, extra with fixed random phases: 81 of 81 pictures the same. "fast" without fixed phases: 13 of 16, the 3 others are the new shop (round box, moving cards = the game's own dice). The other picture parts (p_shot.sh shop fight fight2 x4 skip boss fx) NOT run for fix7.
Tests: ui 40/40, project 4/4. stage 1/3 fails, the same line on s416/gb (js_pow 1,602 of 17,514): not from this set.

## Item 2 draft: p/fix8-draft.py (nothing run yet)
Press on fight and "watch replay" count the fight in WorkerThreadPool (`_count` in app.gd), the same `_sim`. `_on_fight()` without argument stays in one go, so the tests work as before; the button passes true.
Checked by reading: battle.gd uses only rules.gd (read) and rng.gd (own object); jsmath.gd has shared scratch bytes, but battle.gd does not use it. While counting: `gui_disable_input`, and sys_menu.gd / prep.gd `_input` ask `app.counting`.
A replay was counted twice (plain, then with details), now once.
To do: apply → p_hash.sh 0 to 5 (its old side is s416/gb, new side the sample) = 3,000 battles → the hash of a fight counted in the thread against the same fight in one go → ui tests → try Esc, Space, F, R and a second press while it counts, and closing the game → pictures → p_turn.sh.

## Item 3 draft: p/fix9-draft.py (not complete, nothing run)
`prepare(count)` in shop_card3d.gd fills the spare pool with ready 3D cards. Still missing: the call `prep.shop3d.prepare(5)` in app.gd `boot()` beside `battle.make_cols()`. The first drawing of the shop itself (about 77 ms on the function clock) stays, see item 4.

## Item 4, read only
- Lock: prep.gd `_lock_press` calls `app.do_lock` per card, each = save + render. Wanted: all toggles + journal lines, then one save, one render.
- Saving beside the game: runlog.gd `_re` and other static caches are shared; give the thread a deep copy; every `load_text` / `remove_absolute` of the same file and leaving the game must wait for it first (list: grep load_text in app.gd).
- shop_card.gd `fill` already skips a card that did not change; 15 fills = 5 cards x 3 (still card + the two of the 3D card).

## Tools new in p/
p_rend.gd (run end alone, about 20 s) · p_ends.gd + p_ends.sh (pictures) · p_fix2.sh [old] (copies fo / fn with fixed phases) · p_turn.sh <tag> "<part>" ... (old s416/ge and new s416/nw in turns, about 9 min for five parts; run it in the background, `p_turn.sh read 45 <tag>`) · p_dwm.py (must say 16.7 ms: screen not locked).
Folders in automon-scratch/s416: ge = the whole game before 416e; nw, fn, fo, chk are made again by the tools.
