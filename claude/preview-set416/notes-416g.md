# Set 416g (30 Dec 2026): items 3 to 7 of the fix plan done in s339zzf/g = all 7 done. NOT tried by the owner
Sample now = bak-416g-scripts + p/fix9.py to fix13.py in order (rebuilt from the lists: the same). bak-416g-scripts = the game with items 1 + 2.
scripts/battle.gd and the counting of a fight: not touched since 416f.

## What was changed
| Item | List | Cause (measured) | Fix |
|---|---|---|---|
| 3 first shop | fix9 | five 3D cards built in one picture | built while the game loads |
| 4 reroll, next, lock | fix10 | shop_card.gd `tex` read the pictures from the disk again: 111 reads per reroll · lock = 5 saves + 6 draws | pictures stay in memory (about 16 MB), read at the start · one save, one draw (`app.do_locks`) |
| 5 big moment in the fight | fix11 | places of ALL numbers worked out after each new one (63 x) · the moment's events read again by every number and small shot (182 x) | once per picture · once per moment |
| 6 opening | fix12 | symbols read back and cut in the first picture | cut in WorkerThreadPool while the game loads, for the window size of that moment (another size = as before) |
| 7 windows, detail; R18 opening | fix13 | ink of the tribe icons read back from the graphics card · result card + run end laid out in the first, busiest picture of the opening | read at the start · four pictures later |
Not done: saving beside the game (a save is about 2 ms, js_json(P) 0.6 ms: too small for the risk).
Loading: about 0.3 to 0.4 s longer (4.1 → 4.5 s; one run each, after item 4 only).

## A bug of my own, fixed
First form of fix12: the game crashed when it was closed before any fight (4 of 4): a WorkerThreadPool task nobody took back. Now taken back when done and in `_exit_tree`: closed 8 of 8 without a crash. **Every add_task needs a wait_for_task_completion, also on leaving.**

## Time, longest picture in ms, V-Sync on, p_turn.sh gz, ONE run each side (old = before 416e)
| Moment | Old | New |
|---|---|---|
| Name → first shop (7 runs each) | 170 to 230 | 105 to 141 (late 0: 116, no old number listed) |
| Press on fight R1 / R7 / R13 / R18 / R19 | 220 / 369 / 170 / 227 / 147 | 69 / 104 / 82 / 102 / 89 |
| Opening R7 / R13 / R18 / R19 / last match | 79 / 70 / 58 / 124 / 116 | 43 / 61 / 48 / 64 / 70 |
| Next → run end · its details | 1,717 · 276 | 42 · 18 |
| Window legend, first time | 95 | 48 |
| Next R1 / R7 / R13 / R18 / R19 | 60 / 81 / 99 / 116 / 87 | 56 / 82 / 90 / 88 / 103 |
| Reroll R1 / R7 / R13 / R18 / R19 | 73 / 65 / 75 / 71 / 83 | 73 / 70 / 66 / 66 / 63 |
Same fight and same cards on both sides (p_tick.gd, V-Sync off, one run each):
| | Press | Opening | Heaviest moment |
|---|---|---|---|
| Boss R5 B6 | 137 → 58 | 67 → 33 | 26 → 22 |
| Boss R15 B1 | 137 → 58 | 73 → 32 | 25 → 24 |
| R19 fullscreen 1920x1080 | 183 → 93 | 107 → 52 | 133 → 91 |
| R19 with a debugger, as F5 | 181 → 73 | 100 → 48 | 141 → 78 |
Lock (p_ops.gd): 107 to 130 → 54 to 75 · reroll, same cards: 67 to 118 → 65 to 89.
**R18 opening (open point of 416f): 58 → 48, not slower.**

## Still slow, or not better
Reroll and next: still 4 to 5 pictures. The press itself is short now (reroll about 17 ms), the rest = 3D cards filled (about 12) + the picture drawn (about 25); less = fewer 3D pictures per card or cards one after the other, that changes what is seen → owner.
Went the other way, one run each, other cards / foes, cause not looked at: last blow of the last match 26 → 60 · R7 fight 36 → 49 · tap a creature R7 58 → 68, R13 fight 60 → 67 · skip to the end 48 → 60 · food take R13 33 → 62.
Pace in late fights hardly changed (about 50 pictures a second at R18 / R19).
Not measured: web build, a window size changed while playing, all six bosses (only B1, B6).

## Same look (old = s416/fo, new = s416/fn)
Fight fight2 x4 skip boss fx 372 of 372 · shop 105 of 105, windows 102 of 102 (p_look.sh, without the blinking caret and the rising gold number: old against old differs there too) · run end + give up 53 of 53 · back 31 of 38, the 7 = the same gold number.
pick 29 of 30: one digit in the detail panel (2 / 4). Cause: detail_panel.gd draws again every 150 ms of the REAL clock, so in a fixed-step run it hangs on how fast the run is; with that timer off in both copies 30 of 30.
Tests: ui 40/40, project 4/4 (the other files not run).

## Traps for the next picture / timing runs
Hover of a button can get lost when several test windows lie over each other (looked like a difference, gone in the repeat) · env name `W` belongs to p_run.sh.

## Tools new
p_look.sh / .gd (whole game as pictures) · p_ops.sh / .gd (shop buttons; SC=p_tick.gd = one fight, BOSS= FULL=1 DBG=1 SECS=) · p_quit.sh (closing) · p_cmp.py MASK= · p_profall.sh SC=.
The run "gops-ge-1" stopped with an error of the tool itself (no name screen picture); round 2 is used.
