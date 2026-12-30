---
name: measure-lag
description: 'Why the GODOT game lags, measured, and the fix proven (เกมแลค / กระตุก / ไม่ลื่น / ค้างตอนกดสู้ / วัดความเร็วเกม / FPS ตก): pace with V-Sync on, which script the slow pictures come from, one fix at a time, old and new game in turns, same look px by px, same fights. Owner''s PC only. Not game values (measure-balance), not wrong results or crashes (find-cause).'
---
# measure-lag (set 416b, owner 30 Dec 2026: "จด")

> Rules: CLAUDE.md HARD RULE 5 (no fix before the cause is measured), "Ask before deciding" (owner's yes before the first edit) + claude/workflow/gdscript.md §7 (engine) win if anything differs.

Worked example with all numbers: claude/preview-set416/notes.md. Tools: `claude/preview-set416/p/` (they need `claude/preview-set415/k/p_live.gd`: delete neither folder). Paths inside the tools point at the sample `D:/GitHub/automon-scratch/s339zzf/g` and write to `D:/GitHub/automon-scratch/s416/`; a newer sample = change them there first.

## 0. Before
- Ask once: where it lags (shop / press on fight / fight / other), which speed, F5 or built game, may the look change (default: no). Tell the owner that game windows will open on the screen and must not be clicked.
- **Whole game, every spot (owner 30 Dec 2026, set 416d):** never call it fixed after measuring one spot. Play it all with p_all.gd (how, and the locked-screen trap: claude/preview-set416/notes-416d.md), look for the same cause on the other pages, and name what was not measured.
- Goal: 60 pictures a second = scripts + graphics card together under 16.7 ms. Report the middle, 95 % and worst picture, never only the average.

## 1. Traps (each one gave a wrong answer once)
| Trap | Do |
|---|---|
| A window with the NO_FOCUS flag (every `_boot` of p_live.gd / p_perf.gd) runs at 21 to 28 pictures a second with V-Sync on | pace only with p_ab.gd / p_pace*.gd |
| V-Sync off looks fine and hides steady slowness | pace = V-Sync on; V-Sync off only to see the work per picture |
| The same game gave 34 and 49 within ten minutes | old and new in turns, 5 runs each, compare the middle run; never against a number from earlier in the day |
| Every run draws other shop cards, and the ms of "next" / reroll hang on them (looked like a loss of 40 ms, was none) | a shop button that got slower → the same run seed on both sides (p_next.gd) before looking for a cause |
| Something else running at the same time | timing runs alone (no tests, no picture runs) |
| The function clock (p_prof.sh) costs time itself | use it to find the function, never as ms |
| `--fixed-fps` | pictures only, never timing |

## 2. Find the cause (nothing in the game changes)
Run from the repo root, one after the other:
1. Pace: `POS=120,60 LIM=60 bash claude/preview-set416/p/p_run.sh <tag> p_pace2.gd nnn`
2. Single stops (each button once): `POS=120,60 LIM=60 bash claude/preview-set416/p/p_run.sh <tag> p_rest.gd shop`
3. Which script the slow pictures come from: `LIM=60 bash claude/preview-set416/p/p_run.sh <tag> p_perf.gd late 8 free`
4. Function by function: `bash claude/preview-set416/p/p_prof.sh <tag> late 8 free`
5. Unsure which part it is → hold that part still in a test and measure the pace again; the gain is its share.
Write every cause with its number into the set's notes → show the owner the list (what · measured · fix · expected gain) → wait for the yes.

## 3. Fix
1. Copy the whole scripts folder of the sample to `bak-<set>-scripts` next to it, `diff -rq` = same.
2. Pictures of the old game: `bash claude/preview-set416/p/p_shot.sh b1 shop fight fight2 x4 skip boss fx` (3 to 4 parts per call: they run side by side).
3. One fix at a time, as a change list `fixN.py` (edit.py: every old text exactly once) = the port list later.
4. After EACH fix: the pictures again under a new tag → `python claude/preview-set416/p/p_cmp.py b1 <tag>`, then the timing. A picture that differs = not done: crop the spot, find out why. Old against old first: what differs there is the game's own dice, not the fix. Pages with moving cards (pick, back): p_fix.sh builds an old (`s416/gb`) and a new copy (`s416/gn`) with fixed phases (folder `s416/gb` gone → first copy the whole sample folder there; the old scripts it takes come from `s339zzf/bak-416-scripts`, change that line for a new backup), `GAME=<copy>` in front of p_shot.sh.
5. scripts/battle.gd or the way the fight is counted changed → `bash claude/preview-set416/p/p_hash.sh <00 to 05>` (old = new, every event, 0 differ) and skill `port-parity` at the port.

What worked: redraw only when something the picture depends on changed · hidden pages rest · count once, not twice · whole lists to the card in place of dot by dot / shape by shape · px work in WorkerThreadPool, one piece per picture · prepare while the game loads. What did not: a number baked into a small picture (single rows of px came out different) · the 3D picture at half size (no gain).

## 4. Prove and report
1. Old and new in turns, 5 rounds: `POS=120,60 GAME=D:/GitHub/automon-scratch/s416/gb LIM=50 bash claude/preview-set416/p/p_run.sh ab_gb1 p_ab.gd`, then the same with the new game's folder and `ab_g1` …
2. Sample tests, file by file: `bash claude/preview-set416/p/p_tests.sh g <names>`; a fail → the same file on the old game (`gb`): the same lines = not from the fix. bot and battle take about 9 minutes (`LIM=1500`, in the background).
3. Change lists on the backup, in order = the sample now (`diff -rq`).
4. Owner: before / after table, what is still slow and whether its cause is proven, then open the Godot editor on the sample (gdscript.md §7). Fixes that gave nothing are said too.

Backup and `s416/gb` stay until the owner says OK, then skill `scratch-cleanup`.
