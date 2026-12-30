# Set 416d (30 Dec 2026): every stutter of s339zzf/g, a whole game played with mouse events. Measured only, NOTHING in the game changed
Owner's answer to fix 6: he played once and met stutters again; he wants every spot looked at. (416c had measured the result card only.)
Tools: p/p_all.gd (parts start, mid, late, pages, end; every picture noted), p_all.py (V=1 for runs with V-Sync on), p_profall.sh + p_profall.py (which function), p_ctl.gd. CSV and logs: automon-scratch/s416.

## Trap (cost an hour): the screen was locked
All of it at 27 pictures a second, the shop too; an EMPTY Godot project 33. Windows' own picture clock (DwmFlush) stood at 252 ms: the PC was locked (LogonUI running, after a Chrome Remote Desktop session). Unlocked: DwmFlush 16.7 ms, empty project 60, shop 60 to 61. Before every pace run: DwmFlush must be 16.7 ms. Locked = only FREE=1 (V-Sync off, work per picture) is right.
A part needs about 50 to 75 s ("start 2": 135 s): LIM well above that, else it looks like a hang (happened once, my limit of 120 s).

## Smooth (V-Sync on)
Shop standing and hovering 60 · carrying a card 60 (merge 51) · result card 60 (the stop before it is gone: last blow worst 24 to 37 ms) · fight round 1 60 · x8 57 · x16 58.

## The stops, largest first (V-Sync on = what is seen, ms of the longest picture; runs beside each other)
| # | Moment | Longest picture | Cause (function clock) |
|---|---|---|---|
| 1 | Next → run end | **1,563** (1 run; clock run 1,528) · its details button 261 | plate_bake.gd `_paint`: 3 plates 1,483 ms, details 1 plate 248. Same cause as fix 6, which covers the result card only |
| 2 | Press on fight | R1 189 · R7 **512** · R19 135, 165 (416c: 1,717 in a 188 s fight) | app.gd `_on_fight` → `_sim`: the whole fight counted in one picture (R7: about 9 tenths of the press), then the set-up of the battle screen (about 30 to 50) |
| 3 | Name → first shop | 151 to 239 (every run) | five 3D cards built in one picture: shop_card3d.gd `_attach` x5, card3d.gd `_unhint` x350 |
| 4 | Next → shop | 74 to 104 | app.gd `begin_round` → `render`: whole shop drawn again, shop_card.gd `fill` x15, save |
| 4 | Reroll | 64 to 84 | the same `render` + `_attach` |
| 4 | Lock the shop | 57 | prep.gd `_lock_press`: `do_lock` x5 = saved 5 times (js_json) and drawn 6 times |
| 4 | Food: take / reroll · new run | 74 / 46, 54 · 74 | render of the shop / offer |
| 5 | In the fight, late rounds | R19: 63 to 83, two or three times a match, same places in a replay (clock 9.0, 12.0, 18.0 s); end part 68 | battle_view.gd `apply`: 129 to 187 events in one picture (`_num_hit`, `_climb`), + attack_fx.gd `_draw` |
| 6 | Opening | 56 to 112 | first time only: battle_team.gd `_mkchip`, `_ic407` (icons cut to size), first pictures of all marks in one picture |
| 7 | Tap a creature | shop 49 to 55, fight 51 | detail_panel.gd `_build` → `_card_i` |
| 7 | Windows, first time | legend 86, foods (runes) 56, tribe list closed 54 | popups.gd `_refresh`, tribe icons; buttons skinned |
| 7 | Skip to the end | 47, 56 | not split |
| 7 | Pick up / drop a card | 28 to 44 | not split |
Steady pace in the fight: R7 55 (161 pictures over 25 ms in about 40 s), R19 51 and about 50, replay 55.
With V-Sync off (work alone, screen locked) the same places in the same order; R19 one picture of 147 and one of 116 ms with 340 events (the other run 67).
Seen once, not again, screen locked: 1,376 ms before a tap on a creature, 263 ms after a window closed. Cause not known, perhaps the PC.
Not measured: bosses, fullscreen, F5 with the debugger, web build. V-Sync runs: R1, R7, windows, run end one each, R19 two.

## Fix plan: owner's YES for all 7, in this order (30 Dec, "ได้ทำเลย"). NOTHING STARTED (chat at 255k tokens). Look, fights, values the same
1 plates of the run end painted beside the game while the last fight runs (as fix 6) · 2 count the fight in a thread (same function, same seed; p_hash.sh 3,000 battles old = new): the start comes as late as now, but nothing stands still · 3 build the five 3D cards while the game loads · 4 lock = one save, one draw; only cards that changed are filled again; saving beside the game · 5 numbers and shapes of a big tick made ready in the pictures before it · 6 icons cut while the game loads · 7 the same for detail panel and windows, last.
Each one alone, old and new in turns, pictures compared px by px (skill measure-lag part 3). bak-416-scripts, bak-416c-scripts, s416 stay (the owner's delete yes of 30 Dec was for "passed" only).
After every fix the whole game again (p_all.gd, all parts), not only the spot of the fix. Item 1: the plate sizes of the run end and of its details are needed at the press on the last fight.
