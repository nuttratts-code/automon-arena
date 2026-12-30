# Order 415z (owner, 29 Dec 2026): what the fight still misses / has too much of. NOTHING BUILT YET

Comes from a separate read-only chat that ran beside 415x. The chat was at 230k when he answered, so nothing was started.

**Owner's words:** "ทำชุดเต็มก่อนอัด: ทำข้อ 1 ถึง 5 ลดบัฟซ้ำ ใส่ + ลดสั่น แล้วอัดวิดีโอ การพุ่งแยกเป็นตัวอย่าง"

**Start only when 415y is finished with s339zzf/g** (same files). The video of 415x was made before this order: this round needs a NEW video of the changed parts.

## To build in s339zzf/g (skill ui-preview / art-look §8; backup scripts first)
| # | What | Today (read in the code, not seen by eye) | How often (recorded fights) |
|---|---|---|---|
| 1 | Boss loses a bar · boss changes phase | nothing but the bar's colour. battle_view.gd: "phase" only moves cells; "bar" text `f_newbar` goes to `_float`, which is off (`FIELD_2D_OFF`) | 247 bars in 69 boss fights = 3.6 each |
| 2 | An attack that does nothing | no slash, no lean, no word: `_fx_beat` only sees "dmg" events. "ruleBlock" (boss vanished, cannot be hit, immune) and "avoid" (a lethal hit survived) are read by no file in scripts/ui | avoid 49 in 331 fights; ruleBlock 53 in 11 of 69 boss fights |
| 3 | Last fall | "end" has the same time as the last "down" (400 of 400), result card opens at once over the 0.5 s fall | every fight |
| 4 | Friend's follow-up hit (PT-6, some foods; event "carry") | number + shake, but no slash and nothing on the friend who strikes: it has no "set" of its own | about 2 hits per fight, all in 59 of 331 fights |
| 5 | WN-2 falls: attack + for good ("perm", key atk) | nothing | 274 in 330 fights |
| 6 | Repeated heal / shield / buff | the full 1 s picture each time | 54 to 76 gains per fight, about 91 % = same kind on the same creature again |
| 7 | Plus sign on buff numbers | "sword 5" in red looks like damage 5 (same sword as damage) | every attack buff |
| 8 | Smaller shake for burn / shock losses | every loss shakes the same | about 80 burn + shock losses per fight |

6 proposed: first time full, later ones = number + short flash. The first one keeps J1 + M1.

**Separate, samples only, he picks:** who hits whom at a plain hit (short dash, or something that flies to the target). Do not build it into the sample.

## What it changes in earlier picks (tell him, then write PICKS.md after his OK)
- 6 changes J1 + M1 for REPEATS only (415v, passed by him 29 Dec in 415x, B1). Small-hurts flare / bolt (415u C1, passed) stays.
- 7 replaces "no plus" (row "Damage numbers"). · 8 replaces "every damage shakes the same" (411w B2). · The samples touch "nobody runs, for now" (411zs A).
- NOT ordered: a sign for overtime (he passed over it again), sound (= plan-set413 D3).

## Ask him in ONE round before building (never guess)
1. Boss bar / phase: how big (his rule: small moments stay small; this is a big one), words or picture only, same for bar and phase?
2. Blocked / survived: a word or a symbol? Does the attacker lean as usual?
3. How long the pause before the result card is (proposed 0.7 s; at x8 x16 and after skip none).
4. What counts as a repeat (proposed: same kind on the same creature within the fight; a much bigger amount = full again?).
5. Plus: attack only, or every buff number; heal and shield too?
6. Smaller shake: how much (proposed: half), or none for burn / shock?
Stills first (list sheet), then build, then the video.

## Checks when built
Runs of w/w_live.gd + w/w_slive.gd again · fights with PT-6, WN-2, avoid, B5 vanish, all six bosses' bars and phases · x1 x4 x8, skip, replay · ui / team / stage tests · frame time (w/w_time.gd).

## Measuring (python -I, about 10 s each)
z_pace.py <golden battles-00.jsonl> 400 = pace + silent events · z_silent.py <file> = perm alone, last fall to end · z_repeat.py <file> = repeats, follow-up hits. Golden files: godot/tests/golden. Pace: 1.4 attacks per second, middle fight 77 s, 8 % of fights reach overtime (180 s).

## Sources
- TFT, Galaxies Learnings (teamfighttactics.leagueoflegends.com): spells slowed down, given travel time and made clearer, because fights were hard to follow.
- Hearthstone, The Art Behind THE SCIENCE (hearthstone.blizzard.com, 2018): effects tell the player what happens; big moments get their own picture.
- Batomon Showdown Steam reviews: a player finds the speed-up too slow. Ours goes to x16.
- Nothing found on fight pictures of Super Auto Pets, The Bazaar, Backpack Battles: what was said about them was general knowledge.
- Gemini (gemini-4-neon-high, one frame + these facts): agrees on repeats, no dash, plus sign, smaller shake; puts sound first.

## 415z round 1 (29 Dec): his answers + stills. NOTHING in s339zzf/g changed (415y was still using it)
- **Answers (buttons):** A1 boss = picture only, phase bigger than bar · B1 blocked / survived = a symbol, the striker still leans, no slash · C2 = 1 s before the result card (none at x8, x16, after skip) + **his own wish: the camera zooms in a little so one knows it is the last moment** · E3 plus on everything gained, heal and shield too · F1 shake of burn / shock losses = half · G1 = stills now in a separate copy, build when 415y is finished.
- **D (smaller repeats) = NOT ordered any more for now:** he asked what it means, then "why change, can't the old one be used?". Answer given: yes, it can; it was only a count (54 to 76 full pictures per fight), nobody saw it by eye, and he passed J1 + M1 in 415x. So it stays as it is; look at it in the new video.
- **Copy for the stills:** automon-scratch/s415z/g (from s339zzf/g, 29 Dec 17:10; z_patch.py on top: lens override `z415`, `LEAN` as a variable, "+" before gains, a "+" glyph in px_num.gd). Run: `bash z_run.sh <part> z_shots.gd <part>`, sheets: `python -I z_sheet.py <s415z folder>`.
- **Facts found:** a phase always comes together with bar 2 and bar 4 (all six bosses): 2 big + 2 middle pictures per boss · hits that do nothing today: B5 last phase (vanish 2 s), B4 (shock immune), B6 (burn immune), B2 (heal of the boss) · B5 looks no different while it cannot be hit (told him, not ordered) · the lens zoom keeps bars, tags and numbers in place · the friend's hit = `afx.plain(group, friend, target, {target: 1}, true)` 0.33 s before the event · WN-2: the number must wait until the fall is over (0.8 s), else it lies in the slash · a short dash runs behind the friend standing in front · `runs = true` gives script errors today (no "kind" in the dust part), pictures still come.
- **Stills shown, picks open:** z-1-boss · z-2-block (S1 S2, L1 L2) · z-3-last (Z0 Z1 Z2) · z-4-carry · z-5-wn2 · z-6-plus · z-7-dash (P0 to P3, samples only). z-1, z-2 and P3 are drawn on top of game pictures, the others are the game itself. The half shake cannot be seen on a still: video.
- **Not tested:** motion, x4 / x8, EN, small screens; B5 blocking a real hit was not found in the fights tried.
- **Next:** his picks → wait until 415y is finished with s339zzf/g → build → checks in the table above → new video. The fight page stays open until he passes that video.

## 415z round 1: HIS PICKS (29 Dec, after the stills). = Order for the next chat. NOTHING BUILT (the chat was at 264k)
| # | Pick |
|---|---|
| 1 boss bar + phase | both as in z-1-boss.jpg (bar: breaks + short white flash · phase: dark scene, longer flash, ring on the ground, more pieces) |
| 2 blocked hit | **no symbol (replaces S1 S2 and B1's symbol):** the same as a normal hit, lean + slash, the number is 0, the body does NOT shake |
| 2 survived (food X4 "avoidDeath") | **OPEN.** He asked how it works; explained in chat (below). Ask again: L1 gold heart / L2 gold shield / also "0" without a shake, like a blocked hit |
| 3 last fall | 1 s wait = picked. Zoom **OPEN**: he wants to SEE both cameras (12 % and 25 %) → short clip of each first, then he picks |
| 4 follow-up hit · 5 WN-2 · 6 plus sign | as in the stills |
| 7 dash | **P0 = as today, nothing to build.** Do not offer dash again |
| 8 NEW: B5 while it cannot be hit | the body is faint (see-through) until the time is over |
| shake of burn / shock losses | half (F1) |
| smaller repeats | not built, look at it in the video |
- **How X4 works** (battle.gd 634): once per fight, only for a hit or shock (not burn): damage minus armour >= the life left → that damage becomes 0 and life stays as it was. Example: life 8, armour 0, hit 12 → would fall → takes 0, life stays 8.
- **Start:** zoom clips + the X4 question first (copy s415z/g, `z415` lens, part "last" of z_shots.gd) · check that 415y is finished with s339zzf/g (it changes the stun chip and fx_prepare there) → take a FRESH base from it, build there, not from the older copy s415z/g → checks → video.
- **After his OK on the video:** PICKS.md lines (plus sign, half shake, boss, blocked, last fall, follow-up, WN-2, B5 faint; "who runs" stays). They are NOT in PICKS.md yet.
- **Claude's own calls, not asked:** colours, number of pieces and times of z-1 · WN-2's number 0.8 s after the hit · where the zoom points (the one who falls).
- **Keep** automon-scratch/s415z (1 GB: copy + scripts + pictures) until the video passes.

## 415z-2 (29 Dec): zoom clips shown, X4 explained. NOTHING in s339zzf/g changed (415y-2 was still using it)
- **Round 1** (t415z-zoom.mp4, 12 % and 25 %): he wants neither. His words: "ซูมเยอะกว่านี้เข้าไปหาตัวนั้นเลย และสโลจังหวะตายด้วย" = much closer, straight to the one that falls, and the death in slow motion.
- **Round 2** (t415z-zoom2.mp4, x2 and x3, win + lose): z_zoom2.gd on the copy s415z/g. Camera and slow motion start 0.2 s (fight time) before the last fall, speed 0.3 until 0.55 s after it, camera 0.6 real s, then normal speed; card 1 s of fight time after the fall = 2.3 real s. x2 is clamped at the edge (faller a little off the middle), x3 has it in the middle. **His pick OPEN.**
- Claude's own calls, not asked: speed 0.3, start 0.2 s before the fall, camera stays close under the card. Not tried: a boss as the last fall (big body, x3 may cut it), x4.
- **X4:** he did not pick, he asked how it is calculated (again). Read in battle.gd 616-639 and 1285: comes after boss rules, overtime and the linked share; hit: damage minus armour >= life left, shock: whole damage (armour ignored) >= life left; then the damage is 0, life AND armour stay, and a cancelled hit brings no shock or on-hit effects. Not for burn, link share, reflect. Each hit of a multi-hit is counted alone. Once per fight. Look (A1 heart / A2 shield / A3 "0") = **still OPEN**.
- **Round 3: ZOOM PICKED = x2** (his words: "ซูม 2 แล้วกล้องสโลด้วยดิ"): the camera moves slowly too. Read by Claude as: slowed like the picture, 0.6 / 0.3 = 2.0 real s, arrives about 1.3 s after the fall, card at 2.3 s. Clip t415z-zoom3.mp4 (win, lose; `z_zoom2.gd win 2.0 2.0`) sent, **waits for his OK**. Sample folder still untouched.
- **X4 look:** he did not answer it in this message. Still open, needed before the build.
- **Order of work:** 415y-3 builds first (Relay), then 415z.
- **Next:** his two picks → wait for the Relay to say s339zzf/g is free → build the table of "HIS PICKS" there → checks → video.

## 415z-2: LAST TWO PICKS (29 Dec) = all picks of 415z are in
- **Last fall: clip t415z-zoom3.mp4 PASSED** (x2, picture 0.3, camera 2.0 real s, card 1 s of fight time after the fall; `z_zoom2.gd win 2.0 2.0`).
- **Survived by food X4:** his words "ให้เอาหารชนิดนั้นขึ้นมาแสดงแทน" = the picture of that food (X4) comes up on the creature, in place of heart / shield / "0" alone. Replaces A1 A2 A3.
- **Ask before building X4 (not said by him):** does the number 0 show too, and does the body stay still as at a blocked hit? · size and time of the food picture (look first at how the opening shows foods and use the same, if it fits).
- Still to try: a boss as the last fall, x4.

## 415z-3 (29 Dec): X4 answered, a DRAFT runs in a COPY, s339zzf/g NOT changed (415y-3 was still running). No video yet
- **His answers (buttons):** X4 = the number 0 shows too · the body does not shake · the picture in the game today is a placeholder (32x32, a man and a violet shadow on black), use it for now: a new food picture in the game's art replaces it by itself · meanwhile draft in a copy, move to s339zzf/g when 415y-3 is finished.
- **Draft:** `python -I claude/preview-set415/z3/z3_build.py <game root>` (string replacements + new scripts/ui/afx_bar.gd; safe to run twice; stops where a spot is not found once). Copy = automon-scratch/s415z3/g, base = s339zzf/g WITHOUT 415y-3. Not tried on top of the 415y draft.
- **Runs:** `bash z3/z3_run.sh <game root> <tag> <case> [speed] [boss]`, cases bar phase vanish block avoid carry perm last bosslast; sheet z3_sheet.py. No script errors in the cases run. Pictures: z3/look1.jpg (made before the WN-2 fix).
- **Seen on stills, works:** last fall at x1 and x4 (same: slow 148 pictures, card after 175 = 2.9 s from the start of the slow motion), boss B1 as the last fall at x4 (fits at x2 zoom), x8 = no zoom, no wait · B5 see-through · X4 food picture + 0 · follow-up hit has its slash · WN-2 "+10" on the fallen one.
- **NOT right yet:** (1) boss bar / phase: the pieces start at the height of the head, not at the bar (cause not looked for; afx_bar.gd draw) · (2) the ring of the phase was not seen in the picture (B1 got a shield with its own blue ring at that moment; cause not looked for) · (3) X4: a shield number of the same moment (+10) lies on the food picture, and the picture is already there 30 ms before the hit's slash in the still named 04970 (that still was taken late, check the time).
- **Not found / not run:** "block" (a hit on B5 while it cannot be hit): no ruleBlock event in the test fight, so the 0 of a blocked hit is NOT seen. battle.gd logs it only with `detail_on`: check first whether the real game turns it on; if not, the 0 never shows · half shake by eye · x2, pause, skip, replay during the last fall · all six bosses · B5 falling or skipped while see-through · ui / team / stage tests · frame time · EN.
- **Claude's own calls, tell him:** the last moment looks the same at x1 x2 x4 (the fight drops to x1 speed for it) · slow motion = Engine.time_scale, put back at pause, skip, x8, leaving · a blocked multi-hit shows one 0 · food picture 64 px at 1061, 0.8 s, above the head · pieces 22 / 52, 0.45 / 0.70 s.
- **Next (415z-4):** fix (1) (2) (3) + block in the copy → when the Relay says 415y-3 is finished: backup s339zzf/g scripts, run z3_build.py on it, repeat ALL cases there + the checks above → new video → his OK → PICKS.md. The fight page stays open until he passes the video.

## 415z-4 (29 Dec): the four spots looked at in the COPY s415z3/g (its scripts = s339zzf/g WITH 415y-3 + z3_build.py). s339zzf/g NOT changed, no video: the chat reached its size limit
- **His answer (button): A1** = every boss that cannot be hit is see-through: B5's vanish every 10 s, AND the first 2 s (B5) / 3 s (B3) of the last phase (`untargetable` in the phase event's `fx`). It starts AFTER the white flash of the phase change (this was in the option he picked).
- **(1) + (2) one cause:** `home` is the MIDDLE of the body, not the ground. Pieces now start at the bar (shadow node + 0.40 z), the ring lies on the ground. Sizes were far smaller than his picked still too: ring, speed, number, size of the pieces and the two halves of the old bar now follow z_sheet.py (1 unit = 92 px at 1080). look4-boss.jpg.
- **(3)** the food picture comes 0.10 s after the hit, with the number, and stands on top of the numbers, pushed up by later ones. look4-food.jpg. The "30 ms too early" was the still: shots are taken about 30 ms late (z3_shots.gd prints the real time now).
- **Blocked hit: seen.** The real game has `detail` on (app.gd), so the 0 shows. It is very rare: creatures do not aim at a boss that cannot be hit, only an attack that hits ALL foes (splitAll) still strikes it: 1 in the golden fights (battles-02 line 402 = z3/blockfight.json), 0 in 108 fights tried. In the log its `set` has no target, so lean and slash were missing: battle_view.gd `_blind()`. Now strike + 0 + see-through body.
- **Fixed on the way:** see-through marked its whole square, so the dark scene left a bright box round B3 (stencil off while see-through). look4-faint.jpg.
- **LEFT, first step of 415z-5:** the see-through starts at once at a phase change, so B3 is nearly invisible in the dark scene and its white flash is weaker (look4-faint.jpg row 1). Start it when the phase picture is over (afx_bar.gd LAST[1] = 0.70 s at x1, shorter at x2 x4), the END time stays. Then run phase B3 2, phase B5 2, block.
- **Trap:** z3_build.py changes only untouched scripts: before a new build copy the script(s) again from s339zzf/g into the copy (or from the backup in the main sample).
- **Runs:** `bash z3/z3_run.sh <root> <tag> <case> <speed> [boss] [phase number]`, sheet `python -I z3/z3_row.py <out> <x0,y0,x1,y1> <width> <folder> ...`.
- **Claude's own calls, tell him:** the way the food picture is pushed up · a see-through body gets dark with the scene · 0.10 s wait.
- **NOT run after these changes:** avoid (after the last build) carry perm last bosslast · x2 x4 x8, pause, skip, replay · the other bosses · ui / team / stage tests · frame time · EN.
- **Next (415z-5):** the step LEFT → s339zzf/g: is it still free (Relay)? backup scripts to s339zzf/bak-415z-scripts → z3_build.py on it → ALL cases of 415z-3 + the checks there → new video → his OK → PICKS.md. The fight page stays open until he passes the video.

## 415z-5 (29 Dec): BUILT in s339zzf/g, checked, video sent. WAITS for the owner's OK on the video. Fight page NOT closed, PICKS.md NOT written
- **See-through waits for the phase picture:** battle_view.gd `_soon_step` + afx_bar.gd `busy()`. Measured: B3 and B5 0.72 s at x1, 0.8 s at x2 (B5), 1.6 s at x4 (B3); the end stays 3.0 s (B3), 2.0 s (B5). x8 has no phase picture = see-through at once.
- **Built:** z3_build.py on s339zzf/g = same scripts as the copy s415z3/g. Backup of all scripts: s339zzf/bak-415z-scripts (afx_bar.gd is new: delete it to go back).
- **Checked in s339zzf/g:** 32 cases (`z3_shots.gd`: bars, phases of all six bosses, vanish, block, avoid, carry, perm, last fall x1 x2 x4 x8, all six bosses as the last fall), no script errors · z3_ctl.gd pause, x4, x8, skip, replay, leaving, in the phase picture / see-through / last moment: 1 FAIL, expected: x1 to x8 in the middle of B5's flash, the flash takes the whole rest of the 2 s, never see-through · the fights of 415w again, 47 runs: misses = the two known ones (B6 burnAura, execute) · ui 40/40, team 3/3, stage 2 of 3 (js_pow, as before).
- **Frame time (w_time.gd new, alone):** middle 8.8 ms x1, 8.6 ms x4; one stop of 415 ms and one of 476 ms. 415y saw 413 + 389 ms the same way (test without fx_prepare, empty cache), so probably that; NOT proven for the new pictures: run y3/y3_first.gd.
- **Video:** D:/GitHub/automon-scratch/s339zzf/t415z5-fight.mp4 (76 s, 13 parts) + -small. Made with `SC=z3_clip.gd B=D:/GitHub/automon-scratch/s415z5 bash z3/z3_run5.sh <root> <part> <part>` + z3_video.py. Only stills of it were looked at by Claude.
- **NOT TESTED:** the body when the fight ends while the boss is see-through · EN · phone · real mouse · test_battle.
- **Next (415z-6):** his answer to the video → fixes, or OK: PICKS.md lines (list in "HIS PICKS" + 415z-2, 415z-4 A1) → y3_first.gd → close the fight page (plan-set413 A2, backup claude/sample-339zz) → ask to delete the old folders s415q s s t u w x and s415z, s415z3, s415z5.

## Order for 415z-6 (owner, 29 Dec, his message after the 415z-5 video; NOTHING BUILT, NOT ASKED YET: the chat was at 205k)
- **His words:** "หลอดเลือดบอสให้มีหลายๆ สีไป จะได้รุ้ว่ามีหลายหลอด และมี X ตัวเลขด้านหน้าด้วยเพื่อบอกจำนวนหลอด"
- **Read by Claude as:** a boss with several life bars shows each bar in its own colour, and "x" + a number in front of (left of) the bar says how many bars. Look only, no value or rule changes.
- **The video t415z5-fight.mp4 PASSED (29 Dec, said in the 415y-5 chat).** PICKS.md written, sample backed up (claude/sample-339zz 876c5ddf). The fight page stays OPEN: he wants to try the sample himself first, and this order is not built.
- **Now:** battle_team.gd draws the bar under every unit (header line 3: blocks of 100 HP, no number). Data is there: battle_view.gd 159 takes `bars` of the unit; battle.gd has BOSS.bars, barHp, bars_gone and logs `bar` {gone, left}. No line about boss bars found in PICKS.md with a short search. How the boss bar is drawn now was NOT read.
- **Ask in ONE round, with sample pictures first (skill ui-preview; small parts = list sheet):** 1 the number = bars LEFT, the present one included (x3, x2, x1; Claude's advice), or all bars? 2 at the last bar: x1 stays or goes away? 3 which colours in which order, and is the last bar the red of today? (must not look like shield, burn, shock chips: check CHIP_COL) 4 does the empty part of the present bar show the colour of the next bar behind it? 5 place and size of the number (chips stand above the bar; bar places are pushed apart by `_tight407z`) 6 do the flying pieces take the colour of the bar that broke (afx_bar.gd COLS is fixed now)?
- **Check when built:** all six bosses, several bars lost at one moment, x1 x4 x8, skip, replay, x2 zoom at the last fall, see-through B3 B5; then a new video of the boss parts.

## 415z-6: HIS PICKS for the boss life bars (29 Dec, buttons). NOTHING BUILT (the chat was at 185k)
- **Video t415z5-fight.mp4 PASSED** (all parts but the boss bar). PICKS.md lines + backup 876c5ddf = written by 415y-6.
- **Today:** one long bar of the whole life, green, amber at 30 % or less (NOT red, the order above was wrong). All six bosses have 5 bars. `barHp` never crosses upward: a broken bar does not come back.
| Spot | Pick (sheets in ../z6/) |
|---|---|
| Bar | shows only the PRESENT bar, full width 46; next bar = new colour. Centre line, size and cooldown strip stay |
| Colours | **S1**, x5 to x1: #5e9a45 green, #8a5fc0 violet, #2f9fae cyan, #c65a95 pink, #bf8530 amber. The 30 % amber rule is off for bosses. More than 5 bars: count colours from the last bar, repeat |
| Empty part | **H1**: full colour of the next bar; last bar = dark. What was just lost stays cream |
| Number | **N1** (white sheet: size of the digits on the shield, dark edge, left of the frame, 4 px gap, middle of the two strips) but in the COLOUR OF THE BAR. z6-5-number-colour.jpg: **C1** = the exact colour (his words) / **C2** = 35 % lighter (easier to read, Claude's advice). His choice comes in his paste message; none there = ask |
| Count | **A1**: bars left, the present one included; x1 stays at the last bar |
| Pieces | **P2**: only the green ones take the colour of the bar that broke; white, gold, orange stay |
| Detail panel | **D1**: same colours + x number there; the life digits stay |
- **Where:** scripts/ui/battle_team.gd `_feet_bars` (767: hw, tw, cut, hc) + number next to `_shield407` (511; same font, edge, layer) · detail_panel.gd 412-428 · afx_bar.gd COLS[0] and `add` (called battle_view.gd 545, needs the number of the bar) · units already hold `bars`, `barHp` (battle_view.gd 159). battle_view.gd 324 has an older bar with a colour per bar: read it first, maybe its colours / sums can be used.
- **Claude's own calls, tell him:** a max HP cut (black part) shows only in the present bar · several bars lost at one moment: the number and colour go straight to the last value.
- **Sheet:** `python -I z6/z6_sheet.py <shot before> <shot after> <g/data/fonts> <out>`; fresh shots = `bash z3/z3_run.sh <root> z6b1 bar 1 B1` (21 s), 04970.png + 05100.png in automon-scratch/s415z3/z6b1.
- **Next (415z-7):** (the owner is also trying s339zzf/g himself, notes.md "415y-6": ask for what he found, and that the sample is closed, before editing) backup scripts to s339zzf/bak-415z7-scripts → build → checks (list "Check when built" above) → new video of the boss parts → his OK → PICKS.md line "Boss life bars" to built → y3_first.gd → close the fight page (plan-set413 A2, backup claude/sample-339zz) → ask to delete the old folders s415q s s t u w x and s415z, s415z3, s415z5.

## 415z-7 (29 Dec): boss life bars BUILT and checked in the COPY automon-scratch/s415z7/g. Video PASSED (owner, 29 Dec); PICKS.md written
- **His answers (buttons):** number colour C2 (35 % lighter) · "into the game" = the SAMPLE s339zzf/g, not the real game · he has not tried the sample yet · **detail panel: NO x number, only the bar colours** (replaces that part of D1) · the white shield part of the panel's bar STAYS. The fight page stays open until he says so.
- **Install in s339zzf/g:** NOT DONE at this commit: his sample game was running (save written 20:17), so nothing was changed under it. Backup of the scripts = s339zzf/bak-415z7-scripts (equal to g/scripts, checked). Install when the game is closed: `python -I claude/preview-set415/z7/z7_build.py D:/GitHub/automon-scratch/s339zzf/g`, then `diff -rq` with s415z7/g/scripts must be empty.
- **Built (z7_build.py):** afx_bar.gd LIFE colours, `life()` (sums of the present bar), `broke()` (colour of the pieces) · battle_team.gd `_feet_bars`, `_xnum415`, `_cutbar415` · detail_panel.gd `_draw_vitals` · battle_view.gd `_boss_break`.
- **Checked in the copy:** z7_life.gd, all six bosses, x1 x4 x8: the number compared with the fight's `bar` events at every picture, 0 wrong; skip has no script error · z7_odd.gd (set by hand, z7-odd.jpg): shield, max HP cut, two bars lost at once, 7 bars, almost empty, dead · z3_ctl.gd B3 + bosslast (pause, x4, x8, skip, replay) bad 0 · tests ui team stage: 1 FAIL of 46 = the known js_pow one; 6 "root of null" messages (detail_panel.gd `open`), the untouched scripts give the same 6.
- **Claude's own calls, told to him:** a max HP cut shows only in the present bar · several bars lost at once: number and colour go straight to the last value. **New, tell him:** right after a break the rest of the old bar runs out in cream on the new full bar.
- **Video:** D:/GitHub/automon-scratch/s339zzf/t415z7-boss-bars.mp4 (34 s, 5 parts), made from the copy. Claude looked at stills of it only.
- **NOT TESTED:** EN · phone · real mouse · frame time.
- **His words after the video:** "ผ่าน จดว่าผ่าน แล้วลงเกมตัวอย่างเมื่อเกมปิด หน้าต่อสู้ยังเปิดไว้". 20:37: the game was still running, NOT installed.
- **Before the install:** `diff -rq` s339zzf/g/scripts with s415z7/g/scripts: empty = it is in already, do NOT run z7_build.py a second time (it would patch twice).
- **Next:** install if not done → what he found in the sample → y3_first.gd → only on his word close the fight page (plan-set413 A2, backup claude/sample-339zz + guard) → ask to delete the old folders s415q s s t u w x, s415z, s415z3, s415z5, s415z7.

## 415z-8 (29 Dec): his two new points on the fight page. CAUSES FOUND, ANSWERS IN, NOTHING BUILT (chat reached 200k tokens). s339zzf/g unchanged
- **His words:** "ตอนตายทำไมเงาหายไป และ ตอนโยกไปตีให้ไปแต่ตัวละครกับเงา ที่เหลืออยุ่ที่เดิม". Picture of both: z8/why.jpg.
- **Video sent in the chat (mp4 for his phone):** D:/GitHub/automon-scratch/s415z8/last-fight-round2.mp4 (68 s, 1600x884, 60 per second, 13.7 MB, no sound) = his last fight (round 2 of his run, from his replays.json) played again in s339zzf/g, before any change. Made with z8/last_fight.gd + z8/run.sh, three parts at once (0-1350, 1350-2700, 2700-5000), then ffmpeg (crop 1920x1060, scale 1600). The game picture is 1920x1061: the odd height has to be cropped.
- **Cause 1, shadow of a fallen one:** stage3d.gd `set_down()` last line `v["shadow"].visible = not down and shown == group`; the cast shadow is a child of that node, so it goes too. afx_fall.gd `_shade()` only adds a copy that shakes and fades out (415u, Claude's own call, was still `ask`). Seen in the fight: all 7 fallen, shadow_vis false from the first picture on.
- **Cause 2, what goes along in the lean:** attack_fx.gd `_place()` moves only the picture + its cast shadow, but other things read the picture's position: battle_team.gd `_body407()` (`s.global_transform`: burn / shock numbers, chips, signs) · afx_buf.gd `stands()` (heal, shield, buffs, debuffs, their light on the ground) · afx_rev.gd line 71 · afx_hit.gd line 49 (slash on an attacker that leans) · dmg_num.gd line 180 (plus numbers, reflect). Measured: PT-1 leans 0.45 = its marks go 18 to 19 UI px (about 41 px at 1920), the HP bar and stat tags 0. 415t took out the shake only.
- **His answers (buttons):** A1 = the shadow of a fallen one stays exactly as before the fall, to the end of the fight (replaces the fade of 415u) · B1 = in the lean ONLY the creature + its shadow move, everything else stays at its place, the light round the body and the slash too (he was told: the body leans about 40 px out of the light for a moment) · C1 = Claude closes his sample GAME window (not the editor), then installs, the boss life bars at the same time.
- **Build (next chat):** 1 close the game only: the Godot process whose command line has `--scene res://scenes/main.tscn` and `--editor-pid` (it was 23264); the editor (`-e`, 17868) stays open. 2 backup scripts to s339zzf/bak-415z8-scripts. 3 boss life bars, see "Before the install" above. 4 `set_down`: the shadow node stays visible when down; look at what reads its visibility: battle_team.gd `_bar_rect` + `_feet_bars` (both ask for down / HP first), `_shade` copy = a double shadow, take it out but keep the shake of the shadow (`_follow`), fire falls (blast + burnt ground), revive (afx_rev.gd), group change (`show_group`). 5 the places of cause 2 read `v["home"]` in place of the picture's position; keep the summon rise and the shake (off411) as they are.
- **Check:** the same fight again with z8 (its move_*.txt lists body_x, bar_x, shadow_vis for each picture: body_x must not change in a lean, shadow_vis true when down) · u/u_shake.gd · fire fall, revive, boss, x1 + x4 · ui / team / stage tests (known: 1 js_pow fail) · new mp4 into the chat · then his OK.
- **NOT TESTED:** whether anything else moves in a boss fight or at x4.

## 415z-8 BUILT (29 Dec) in s339zzf/g: shadow A1 + lean B1, boss life bars are in too. Video sent, WAITS for his OK. Fight page NOT closed
- **Boss life bars:** installed 21:04:57 by the chat 415z-7 (z7_build.py, once), checked equal. Do not run z7_build.py or z8_build.py again.
- **Sample game window closed by Claude (his C1)**, the editor stayed open. His save before that: automon-scratch/s415z8/save-before-close.
- **Backups:** s339zzf/bak-415z8b-scripts = WITH the bars, before the shadow / lean fix (use this one to go back). bak-415z8-scripts = without the bars.
- **Built (z8/z8_build.py):** stage3d.gd `set_down` keeps the shadow, new `stand_at()` = where a creature belongs (a lean does not count, the way up out of the ground does) · afx_buf.gd `stands()` + battle_team.gd `_body407()` read it (so heal, shield, buffs, revive, slash, plus numbers, chips too) · afx_fall.gd: the fading copy is out, its own shadow shakes with the body and stays.
- **Checked in s339zzf/g (z8_check.gd + z8_same.py):** the same fight with and without a lean, creatures + shadows and the random dust taken out of the pictures, compared picture by picture: his fight x4, revive x1 x4, fire x4, all six bosses x4 = 0 of 3,577 pictures differ (1,103 of them with someone leaning). Marks at x8: 0 px. Shadow of every fallen one there at full strength to the end: his fight x1 x4 x8, fire, all bosses, 7 that lay down and got up again (upfight.json). Old against new: z8/shadow-built.jpg. ui 40/40, team 3/3, stage 2 of 3 (js_pow, as before).
- **Trap:** the comparison does not switch off the short step of strikes without a slash (stage3d.gd `lunge`, few frames, WN-2 WN-6 WN-7): only the marks were measured there (0 px).
- **Claude's own call, told to him:** the start of a thrown fire stays at the leaning body's front (attack_fx.gd `_source`), as before.
- **Video:** D:/GitHub/automon-scratch/s415z8/fight-415z8.mp4 (81 s, 21.6 MB: his fight x1, then B2 at x4).
- **NOT TESTED:** EN · phone · real mouse · frame time · boss fights at x1 with the final build beyond B5 (B5 x1: marks 0 px, shadow OK).
- **Next:** his answer to the video + to "delete the raw pictures s415z8/fr (2.7 GB)?" → y3_first.gd → only on his word close the fight page (plan-set413 A2, backup claude/sample-339zz + guard) → ask to delete the old folders s415q s s t u w x, s415z, s415z3, s415z5, s415z7 and the new raw pictures in s415z8 (fr2, bossvid, ...).
- **His answer (button, 29 Dec): A3** = delete the raw pictures: D:/GitHub/automon-scratch/s415z8/fr, /fr2 and /bossvid (5.8 GB, cannot be brought back). NOT DONE YET (chat at 216k tokens): first step of the next chat, no new question needed. Keep the mp4 files, save-before-close, replays.json and the scripts.

## 415z-8 CLOSED (29 Dec): video PASSED, the FIGHT PAGE IS CLOSED (owner, button: A2)
- **Raw pictures deleted** (his A3): s415z8/fr, fr2, bossvid. Kept: mp4 files, save-before-close, replays.json, scripts.
- **First start, empty shader cache (y3_first.gd, two runs, fire first and lightning first):** no picture took over 40 ms to draw (most 26 ms); loading (fx_prepare) 8.3 s with the empty cache. Time in scripts was not measured again.
- **Backup:** claude/sample-339zz fa5389b3 (equal to s339zzf/g, secret grep clean).
- **Guard:** origin/main merged in = 293be29b. The 9 conflicts: 3 notes = both kept · unit_shadows.json = the sample's (hub rev 5354, main has 5197; a new hub export still comes in C4) · export_presets.cfg = both exclude lists · shop.gd = the sample's lines, it already has main's character names (the merged file is equal to the sample's) · export_pics.py = main's · server.mjs + README = the sample's line, form 3 added to the README. Dry merge now: 0 conflicts.
- **Godot tests on 293be29b (golden built new, Node 22):** battles 3,000 of 3,000 exact · ui 40/40 · credits, golden_util, project, rng, rules, runrunes, stage, team pass (stage passes now: the js_pow fails came from old golden files) · **FAIL 5, all from shop rules / texts that only the sample has = plan-set413 C1:** test_shop golden 302 lines (first: bench) · test_b3_messages_use_names "sell failed" (new test from main; it sells from the bench, the sample puts the merged creature on the board; read in the code, not proven by a run) · test_bot golden 86 lines (first: `xs`) · test_bot 200 of 200 runs differ · test_save golden 1,441 lines (first: "สุ่มใหม่ฟรี" against "สุ่มร้านฟรี"). Only the FIRST difference of each was looked at.
- **Trap:** TEST_PART counts from 0 (0/4 to 3/4). D:/GitHub/automon-scratch/s415z8/part.sh <tag> <tests> <part>; ten parts at once = 5.6 min, two eighths of battle + two of bot at once = 2.5 min.
- **NOT TESTED:** EN · phone · real mouse · frame time of a whole fight.
- **Next:** he picks the next page (plan-set413 Part A: A3 food offer · A5 name + continue · A6 credits · A7 run end) · his answer about the old folders (s415q s s t u w x, s415z, z3, z5, z7).
- **His answers (buttons, 29 Dec):** old folders = A1: the ten folders s415q s s t u w x, s415z, z3, z5, z7 deleted (about 20 GB), their 423 small scripts and the three t415z-zoom videos are in automon-scratch/s415z8/old-scripts. Next page = none of the four: PERFORMANCE first, see below.

## Order for 416 (owner, 29 Dec): the sample must run as smoothly as possible. NOTHING STARTED (the chat was at 191k tokens)
- **His words:** "ไปแก้เรื่อง เพอฟอรแมซหน่อยรู้สึกตอนเล่นมีจังหว้ะแลคๆ หลายจุดอยุ่นะ ผมอยากให้มันลื่ินที่สุดนะ"
- **Ask first, one round:** where he feels it (shop, start of a fight, in a fight, page changes, windows) · at which speed · started how (F5 in the editor or a build) · if the look must stay exactly as it is, or a small loss is all right.
- **Then measure, change nothing (skill find-cause):** s339zzf/g the way he plays, every picture's time split into scripts / drawing / rest, for each page, page change, window, buy, merge, drag, reroll, fight x1 x4 x8, bosses, result card. Tools: preview-set415/y/y_time.gd (splits the time), y3/y3_first.gd (what is drawn for the first time), w/w_time.gd, y/y_run_free.sh (no --fixed-fps, run alone, 26 s a run). A list of the worst stops with causes → his yes → fixes.
- **Known (415y-3, 415z-5, 415z-8):** first fight with an empty cache: drawing under 40 ms · loading 8.3 s with an empty cache · fight, middle 8.8 ms x1, 8.6 ms x4 · about 60 ms in scripts when six strikes start = left as it was, one likely place · shop and page changes = never measured.
- The free runs write into automon-scratch/s415y (keep it). Look stays as picked (PICKS.md); no values.
