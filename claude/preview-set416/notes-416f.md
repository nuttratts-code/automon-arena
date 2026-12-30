# Set 416f (30 Dec 2026): item 2 of the fix plan (press on fight) done in s339zzf/g. Items 3 to 7 not started in the sample
Sample now = bak-416f-scripts + p/fix8.py. bak-416f-scripts = the game with item 1, before item 2. fix8.py also changes one line of the SAMPLE's tests/test_ui.gd.
Stopped after item 2: chat over 200k tokens.

## Item 2: DONE, not tried by the owner
Press on fight and "watch replay" count the fight in WorkerThreadPool with the same `_sim`. Meanwhile the shop goes on being drawn, and no press or key does anything.
Against the draft: keys are stopped at the top of sys_menu.gd `_input` (before: only in `_shop_up`) · `app.count_beside = false` counts in one go. test_ui.gd sets it, because test_run_end presses "watch" and looks at the screen in the same line (it failed without that: "replay from the run end did not open").
| Check | Result |
|---|---|
| Fights in one go, old against new (p_hash.sh, p_hash2.sh new) | 3,000 of 3,000 the same |
| Fights counted by `app._count` in the thread while a real shop draws (p_hash2.sh thr) | 3,000 of 3,000 the same |
| p_press.gd: Esc, Space, F, R, F2, F6, clicks and a second press while it counts | one fight, shop unchanged in all 33 pictures, no menu |
| p_press.gd close: the game closed while it counts | ends by itself, exit 0 |
| p_press.gd replay: against the old way (counted twice) | the same fight |
| Tests | ui 40/40 · project 4/4 |
| Pictures, fixed phases (fo = before 416e, fn = now): fight fight2 x4 skip boss fx | 372 of 372 the same (this also covers what fix7 had not compared) |
| Pictures: shop | 1 of 4; the 3 others: the rising "+10" beside the gold is one px off, old against old differs in the same way |
Not compared: pages with moving cards (pick, back), and p_ends.sh again after fix8.

## Time
p_turn.sh, V-Sync on, old (before 416e) and new in turns, ONE run each. Longest picture in ms (the wait for the fight itself is as long as before, but the shop goes on):
| Moment | Old | New |
|---|---|---|
| Press on fight R1 | 189 | 73 |
| Press on fight R7 | 380 | 80 |
| Press on fight R18 | 225 | 100 |
What is left there is the set-up of the battle screen, not the counting.
"Next" looked slower in all three (58 → 107, 74 → 108, 92 → 126). p_next.gd (same run seed = the same five cards, 2 runs each, old / new): `_on_next` R5 42, 47 / 49, 50 · R9 51, 46 / 49, 51 · R13 86, 81 / 84, 88 ms: no real loss, the shops of the other runs were not the same. So the ms of "next" and reroll hang on WHICH cards come (R13 twice R5): the reason is not looked at, perhaps creature pictures read from the disk for the first time → item 4.
Still open: R18 opening 50 → 115 (94 → 119 in 416e; the last fight of a run lays out the run end there, item 1) · "skip: press on fight" 19 → 80 and camera move 21 → 75: the old side shows no press at all, look at the part "skip" of p_all.gd · R1 press / next, R18 opening with more runs · "mid 1", "late 1", "start 2", pages, end not run after fix8.

## Next: item 3, p/fix9-draft.py
The call in app.gd `boot()` is in the draft now. Read: `_release` leaves a sold card in the same state as `prepare` makes. Nothing run. The way: copy scripts to a new backup → apply → p_fix2.sh → pictures shop → p_turn.sh "start 1".

## Item 4, read only (function clock of 416d: pf_start1)
- Lock: 5 x `do_lock` = 5 saves + 6 draws, js_json 1,525 calls. Wanted: app.do_locks(slots): all toggles + journal lines, then one save and one draw; the `render()` at the end of `_lock_press` only when nothing changed.
- app.gd `J`: `SV.js_json(P)` before EVERY action, needed only when the action was refused → `P.duplicate(true)` first, text only then.
- Reroll / next: shop_card.gd `fill` x15 is most of it, and every card is really new. Spreading them over several pictures would change what is seen → measure `fill` itself (chips, `_refit`) first.
- Take real ms without the function clock before the saving goes into a thread: it may be too small to be worth it.

## Item 5, read only (pf_late1: one picture with 187 events)
- dmg_num.gd `_step(0.0)` runs over ALL numbers after every new one (`pop`, again in `climb`): 31 times in one picture. Once after the loop of battle_view.gd `advance` is enough; it must be done before `_foods` reads the places (`_process` of dmg_num.gd: also there if still open).
- battle_view.gd `_num_hit` (57 times) and `_small_put` (37 times) each read the whole beat again → one table per beat.
- attack_fx.gd `_draw`: afx_bolt.gd `_grain` 1,169 calls in one picture.

## Tools new
p_hasht.gd, p_hash2.sh (`new` or `thr`, file numbers 00 to 05, 10 processes, about 2 minutes for all) · p_press.gd · p_next.gd · p_all.gd waits while a fight is counted. File numbers of p_hash.sh are 00 to 05 too (0 to 5 hangs).
