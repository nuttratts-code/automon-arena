# Set 416: why the sample s339zzf/g lags (29 Dec 2026). Measured only, NOTHING in the game changed
Owner's answers: lag at the start of a fight + in a fight · x1 · F5 in the editor · the look must stay exactly the same.
PC: Ryzen 5 2600, RX 580, 60 Hz. Window 1600x900. Tools: p/ (p_run.sh, p_prof.sh; logs in automon-scratch/s416/logs).

## Traps of the measuring (cost four runs)
- A window with the NO_FOCUS flag (every p_live.gd `_boot`) runs at 21 to 28 pictures a second with V-Sync on. Not the game. For the pace use p_pace*.gd (flag not set). Not the cause: the graphics card clock, V-Sync off and on.
- With V-Sync off the fight looks fine (middle 9 to 10 ms), so earlier free runs hid the steady slowness.
- p_prof.sh = Godot's own function clock over the debugger connection: finds the function, its ms are too high.
- F5 (debugger attached) costs about 5 %, the open editor about a third of one core: not the cause.

## Found (V-Sync on, window in front, nothing touched)
| # | What | Measured | Cause |
|---|---|---|---|
| 1 | Whole normal fight | 39 to 41 pictures a second (x4 39, x8 54, bosses B1 B5 60, shop 60); the same in every replay | battle_team.gd works out and draws bars, marks, chips of all creatures again for every picture (`_process` :134, `_draw_marks` :355, `_effects`, `_feet_bars`). Held still in a test: 50. Also the hidden shop held still: 53, middle 16.7 ms |
| 2 | Press on fight | one picture of 0.28 to 0.45 s; a 120 s fight 0.67 s (V-Sync off) | app.gd `_on_fight` :722 counts the whole fight twice in that picture: plain (55 to 106 ms), then with details (222 to 414 ms, `show_result_of` :705; `_live_stat` battle.gd:197 copies all stats of all fighters each step). Rest: screen set-up, `_tribe_cols` ui/battle.gd:234 about 70 ms |
| 3 | Many strikes in the same moment | scripts 15 to 48 ms in one picture, about once a second | attack_fx.gd: shapes of every strike built in the picture it starts (afx_look8.gd `_build` :174, afx_swirl.gd `_make` :344); lightning sent again for every picture (`_put` :1019) |
| 4 | Many damage numbers in the same moment | 10 to 25 ms in one picture, together with 3 | px_num.gd `_draw` :89 draws each number dot by dot (about 9,000 checks for 11 numbers); dmg_digits.gd `_span` reads the symbol's picture the first time |
| 5 | Camera move into the arena | nearly all pictures over 20 ms | fight_log.gd `_image` :299 makes the log's pictures during the move (5 to 13 ms a picture) |
| 6 | Other pages, once each | skip to the end 0.56 s · back to the shop 0.21 s · reroll 0.13 to 0.14 s · buy 0.04 to 0.05 s · bench to board 0.07 s · take a food 0.06 s · pause menu 0.02 s | cause NOT looked for |

Graphics card: 3 ms with V-Sync off, 8 to 12 ms with it on (it probably slows its own clock when it has little to do: not proven). So scripts + card together pass 16.7 ms.
3D picture at half size: no clear gain (middle 21.9 ms, one stop of 558 ms when it changed), so the 3D look is not the cause.
Not measured: merging (the test move was refused), drag with the mouse, fullscreen, web build.

## Order for 416b (owner, 29 Dec): "แก้ข้อ 1–5 เลย · สำรองไฟล์ แก้ทีละข้อ วัดและเทียบภาพก่อน–หลัง ไม่รวมข้อ 6". NOTHING STARTED (the chat was at 234k tokens)
This is his yes for items 1 to 5 in s339zzf/g, no new yes needed inside it. Item 6 is NOT in it.
1. Backup: copy the scripts folder of the sample to D:/GitHub/automon-scratch/s339zzf/bak-416-scripts first (new folder, nothing overwritten).
2. Before-shots of the same moments (shop, camera move, opening, six strikes at once, many numbers, chips, result card), with a fixed step (--fixed-fps), so that before and after can be compared px by px.
3. One item at a time: 1 → 2 → 3 → 4 → 5. After EACH: the same measuring run + the same shots compared, numbers into this file. A look that changed = not done.
4. Measuring: `POS=120,60 LIM=50 bash claude/preview-set416/p/p_run.sh <tag> p_pace2.gd nnn` (pace of the fight, before = 40) · `... p_rest.gd shop` (press on fight, before = 396 + 244 ms) · `... p_perf.gd late 8 free` (which script the slow pictures come from) · `p_prof.sh <tag> late 8 free` (function by function).
5. Item 2 touches how the fight is counted: the result must stay exactly the same (Godot battle tests of the sample, skill port-parity). No values change. If scripts/battle.gd itself changes, it belongs in the port list too.
6. Ideas, NOT tried: 1 work out marks and chips again only when something about that creature changed, bars alone each picture; the shop's own nodes rest while it is hidden · 2 one count with details in place of two (show_result_of throws the plain one away when they agree), and `_snap_stats` only for a fighter that changed · 3 build the shapes ahead of the strike, spread over pictures · 4 each number baked once into a texture · 5 the log's pictures made before the move or spread after it.
- Claude's own calls so far: the order 1 to 5, the test teams (PL-7 SF-7 WN-7 HL-7 PT-4 WY-7 at level 3, round 12).
- Skill idea for the owner (ask in the next chat): the way of measuring lag has now been worked out in sets 415w, 415y and 416 and went wrong three times: write it as a skill?

# Set 416b (29 Dec 2026): items 1 to 5 DONE in s339zzf/g, not yet tried by the owner
Old scripts: D:/GitHub/automon-scratch/s339zzf/bak-416-scripts (whole folder). Item 6 not touched.

## Before and after (V-Sync on, window in front, nothing touched; old and new game in turns, 5 runs each, middle run; p/p_ab.gd)
| Moment | Old | New |
|---|---|---|
| Press on fight (work / whole picture) | 404 / 476 ms | 188 / 264 ms |
| Camera move | 47 pictures a second, 54 % over 20 ms, worst 63 ms | 52, 30 %, 41 ms |
| Opening | 43, 65 %, 61 ms | 53, 32 %, 50 ms |
| Fight, first 5 s | 40, 70 %, 68 ms | 51, 30 %, 52 ms |
| Fight, next 5 s | 51, 36 %, 50 ms | 56, 18 %, 39 ms |
Shop: 60 both. Runs differ a lot (old fight 34 to 49, new 45 to 55): only compare runs made in turns.
V-Sync off (work per picture, one run each): fight middle 9.7 → 6.9 ms, 95 % 13.4 → 10.2; over 16.7 ms: 15 of 773 → 4 of 1096. Result card middle 12.9 → 8.5.

| Item | Alone, right after it (earlier in the day, PC a little faster; before = 37 / 40 / 37) |
|---|---|
| 1 bars, marks, chips only when they changed; hidden shop rests | fight 39 / 44 / 45; battle_team.gd 1.29 → 0.51 ms a picture |
| 2 one count, copies only when a value changed | press 388 → 243 ms, 2nd fight 246 → 135 ms |
| 3 shapes of strikes sent as whole lists | fight 47 / 51 / 51; worst picture 64 to 68 → 50 ms |
| 4 the dots of every digit worked out once | fight 51 / 50 / 47 = no clear gain in the pace |
| 5 log pictures beside the game (WorkerThreadPool), one creature a picture | camera move: fight_log.gd 4.4 → 2.4 ms a picture; the slowest first strike picture 85 → 70 ms |

**Not 60 yet.** With V-Sync off a picture needs 7 ms, with it on many still take 20 ms or more. Likely the graphics card's own clock (8 to 12 ms with V-Sync on, 3 without; not proven). Next to look at, only on an order: that, and the sixth item.

## Same look, same fights
- Pictures (p/p_shot.sh + p/p_cmp.py, fixed step, px by px): shop, fight, fight2, x4, skip, boss 274 of 274 the same; fx (all strike forms) 102 of 102; pick 30 of 30; back 38: the differences are the bubbles in the trophy / heart box (they start at another moment since the box rests while hidden; without the rest they are the same) and the gold number that floats up (the old game differs from itself there).
- pick and back need fixed random phases: p/p_fix.sh builds an old and a new copy with them (s416/gb, s416/gn).
- Fights: old and new code, every event hashed (p/p_hash.sh): 3,000 battles, 0 differ. Plain count against the detailed one (p/p_same.sh): 3,000 battles, 0 differ. No value changed.
- About 380 battles of the sample's golden files are not as the web core, with the OLD code too: those files are older than the start order rule (415y). Not from this set.
- The sample's Godot tests, file by file (p/p_tests.sh): ui 40/40, project, credits, rng, rules, team, runrunes, golden_util pass. shop, stage, save (1 each) and bot (2) fail with word for word the same lines in the old game = the 5 known fails (415y). battle: 382 of 3,000 not as its old golden files, see the line above. bot and battle take about 9 minutes.

## Port list (for plan-set413, with the rest of the sample)
p/fix1.py to p/fix5.py = every old text → new text, file by file (each old text must be there exactly once). On the backup, in order: fix1, fix2, fix3, fix4, fix5 = the sample now. `scripts/battle.gd` (`_live_stat`, speed only) is among them: skill port-parity when it goes to godot/. Nothing to change in src/core (display only).

## Traps found in this set
- A number baked into a picture (1 px per dot) came out different in single rows of px on an edge: send the dots themselves, at the same corners.
- Timing runs must be alone; picture runs (--fixed-fps) may run side by side.
- p_perf.gd has the NO_FOCUS window: its "draw" is false with V-Sync on. For the pace only p_ab.gd / p_pace2.gd.
- Compare speed only old and new in turns: the same game gave 34 and 49 within ten minutes.

# Set 416c (30 Dec 2026): which match stutters most. Measured only, nothing in the game changed
Owner: item 1 (stop at the result card) = noted, he wants it done in the morning (30 Dec); item 2 = the quickest way.
p/p_find.gd (no window, 8 s for all): 229 fights counted: 160 bot team against the foe the game picks (rounds 8 to 19), 48 bosses / dummy, 21 full level-3 tribe teams. Real bot teams of rounds 14 to 19 are the heaviest (up to 143 things in 0.1 s; level-3 tribe teams 64, bosses 49), so only real ones were measured.
p/p_worst.gd <round> <team> [play] (V-Sync on, x1, started with the fight button, seed 4244). ONE run each (18/5 two), so differences of 2 to 3 pictures a second mean nothing. Fights over 75 s: only 12 s round the busiest part.
| Match (round / bot team) | Why picked | Length | Press on fight | Fight, pictures a second | Worst 5 s | Slowest picture in the fight | One picture just after the end |
|---|---|---|---|---|---|---|---|
| 18 / 5 | many things for 5 s | 43.9 s | 350, 342 ms | 57, 58 | 51, 51 | 86, 77 ms (first 0.2 s) | 587, 573 ms |
| 18 / 15 | many at once | 27.0 s | 184 ms | 57 | 53 | 93 ms (start), 83 ms | 437 ms |
| 19 / 14 | most at once (143 in 0.1 s) | 19.0 s | 224 ms | 57 | 54 | 71 ms | 501 ms |
| 14 / 15 | most things in all (14,959) | 187.8 s | 1,717 ms | 55 (12 s) | 53 | 38 ms | 574 ms |
| 20 / 7 | dummy boss | 60.0 s | 253 ms | 59 | 55 | 72 ms | 452 ms |
| 16 / 9 | longest | 208.1 s | 864 ms | 59 (12 s) | 59 | 32 ms | not reached |
18/5: the 2nd run's worst 5 s are the last ones (the stop at the end is in them), the 1st run's are the opening (window not in front when that run ended).
- For item 1: the stop of about 0.45 to 0.6 s comes in EVERY match measured to its end, about 1 s of fight clock after the last strike (dummy: at once). Cause NOT looked for yet.
- New: the press on fight grows with the length and the number of things (1.7 s in 14/15). Cause not measured; probably the counting of the fight.
- Worst during the fight = 18/5, opened for the owner in the shop with the team ready; he presses fight himself. His answer: open.

## Item 1: cause of the stop at the result card (30 Dec, measured, NOT fixed yet: waits for the owner's yes)
Round 18 team 5, V-Sync on, window in front, x8 up to 5 s before the end, then x1. p/p_end.gd (two matches in one game), p_end2.gd (proof + other cards), p_end3.gd (steps). One run each.
**Cause:** scripts/ui/plate_bake.gd `tex()` paints the plates of the card (its panel, chips, buttons) in px at 4.5 times the size, in the picture in which the card is first drawn. Kept per size, so only a new size costs.
| What | ms |
|---|---|
| The slow picture, first match (2 runs) | 525, 479 (scripts 500, 453; the graphics card has no part in it) |
| of it: the panel 2736 x 1080 px | 304, 261 |
| of it: 9 small plates (chips drawn at 2 widths each, 2 buttons, next) | 172, 171 |
| Filling the card (on_battle_finished: texts, recap) | 3 |
| **Proof: the same match, the 10 plates made before the end, nothing else changed** | **37** |
| 2nd match in the same game, same card size (one new chip) | 41 |
| Card with 3 messages / 6 messages for the first time (panel gets higher) | 331 / 427 |
| Card with other numbers in the chips | 49 |
So: about 0.5 s in the first match after the game starts; later matches again 0.3 to 0.4 s whenever the number of messages gives a new height.
Steps of the panel: read the source 4, px work 252 (6 messages: 336), to the card 6 (9). Small plate: read 4, px work 11 to 15. The px work done in WorkerThreadPool gives exactly the same px (5 of 5 plates).
**Fix proposed:** the outcome is known at the press on fight: fill and lay out the card unseen then, make its plates beside the game while the fight runs, same function = same px. Expected about 37 ms in place of about 500. Files: ui/plate_bake.gd, ui/battle.gd, ui/app.gd. Skip in the first half second: waits for the rest. Not touched: values, the count of the fight, the slow motion of the last strike (415z, wanted).

## Fix 6 DONE in s339zzf/g (30 Dec, owner's yes), not yet tried by the owner
Change list p/fix6.py (ui/plate_bake.gd, ui/battle.gd, ui/app.gd; after fix5). Scripts before it: automon-scratch/s339zzf/bak-416c-scripts, whole game before it: automon-scratch/s416/gc. As the fight opens the card is filled and laid out unseen (alpha 0, takes no clicks, 2 pictures), its plates are painted in WorkerThreadPool, one finished plate a picture goes to the card.
Old and new in turns, 3 rounds, 18/5, V-Sync on (p_end.gd 18 5 x; the window was not in front in most runs, old and new alike):
| | Old | New |
|---|---|---|
| Card picture, first match, no message | 504, 539, 478 ms | 32, under 33, 26 ms |
| Card picture, 2nd match, 6 messages (new height) | 422, 454, 550 ms | 33, 28, 31 ms |
| Opening of match 1, pictures a second (worst) | 40, 35, 44 (81, 102, 67 ms) | 38, 42, 41 (102, 89, 92 ms) |
| Opening of match 2 | 44, 43, 45 (64, 65, 63) | 40, 42, 44 (66, 66, 66) |
Opening: no clear loss, but a small one (1 to 2 pictures a second) cannot be ruled out with 3 rounds. One new run had two pictures of 87 and 80 ms about 2 s before the end, with the time outside scripts and drawing (72, 61 ms); not seen in the other five, cause not known.
Same look, px by px: card 42 of 42 (0 messages at x16, 3 messages + skip, 6 messages + skip while the card is being laid out, each with replay again + back to the shop; p_card.sh), fight 57, x4 67, skip 25: all the same. Sample tests: ui 40/40; the other files not run again (only the three ui files changed). Values and the count of the fight not touched.
