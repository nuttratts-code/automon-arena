# ORDER 411zzq — plain hit redesign (owner 28 Dec; all questions answered, STILLS SHOWN 28 Dec, PICKED + BUILT into s339zzf/g 28 Dec, see "Round 77"; next = his F5)
**Owner's words:** "ออกแบบการตีธรรมดาใหม่หน่อย พอไปดูในฉากจริงแล้วแทบมองไม่เห็นเลย"

## Answers (buttons, 28 Dec)
- **A = show all 3 shapes:** A1 one big slash that reaches past the body + a burst (light spikes, squares) at the hit point (Claude's advice) · A2 the 3 scratches, thicker and longer than the body · A3 burst only, no slash.
- **B1** the damage number of a plain hit comes about 0.1 s after the hit, same place, same size. Plain hits only.
- **C = show both colours:** C1 white + a thicker SOFT dark shade behind it (advice) · C2 white core, red edge.
- **D1** 3 sizes by the number's own steps (< 5 % / 5-15 % / 15 % and more of the target's max HP).

## Cause (r71-hit-why.jpg; main sample s339zzf/g, real fights: mix team, round 12 at x1 and round 3 at x2, 12 hits, 1920x1061)
1. The sword + number stand on the same spot, in front: they cover 23-42 % of the scratches (10 hits; 2 with a fire mark on the ground left out). K3 was picked 27 Dec; Round 69 (28 Dec) made the numbers bigger and full strength from the first picture, so at 0.02 s the number is there and the scratches have only begun.
2. Thin white lines on cream ground: median brightness step 44-60 of 255.
3. Short: all lines are whole only at about 0.08 s, the tail goes from 0.085 s, nearly gone at 0.16 s (shader kind 6). LAST 0.26 s at x1, LEAST 0.16 real s at higher speed.
4. No hit point, no light; on 2 of the 4 creatures of the sheet the lines lie towards the tail (the target is shaking the other way at that moment: cause not checked).

## Round 72 (28 Dec): 6 looks as stills, shown (r75 whole scene · r72 all looks x 3 creatures, true size · r73 moment by moment · r74 three sizes)
**Answers this chat:** E1 stills first · F1 life about 0.35 s · G1 no light on the ground. **H (shape), I (colour), J (sizes 0.8 / 1 / 1.24): NOT picked.** Instead he asked: "ถามหน่อยเวลาคุณถ่ายฉากแบบนี้มันเอามาเล่นเป็นเฟรมได้ง่ายมั้ยอะ ผมจะได้ดูแบบเคลื่อนไหวง่ายๆ" = answered yes, not made (chat at 257k).
**NEXT = the 6 looks + today's MOVING, then ask H I J again.** Way: zzq_looks.gd stops the fight (Engine.time_scale 0) at a moment and draws every look on the same picture; take EVERY picture from 0 to 0.40 s (AT = n / 60) instead of 6, stitch the looks side by side, loop with a pause. Real speed + slow (1/4). Show it as a local page in the app's pane (play, slow, one picture forward / back) or as a video file: ask which.
**Moving references seen (itch.io packs, browser pane, picture by picture, nothing downloaded):** kiddolink slash + claw lines · ome6a1717 slash + impact · thingonitsown slash · codemanu impact rings.
| | references | today | the new looks |
|---|---|---|---|
| whole shape there | first or second picture (0-0.05 s) | 0.08 s | 0.045 s |
| stays whole | 0.05-0.10 s | about 0 | to 0.12 s |
| thickness : length | slash 1:5 to 1:7, claw line 1:8 | 1:15 | A1 1:7, A2 1:11 |
| how it dies | tail first, then loose pieces, gone at 0.30-0.45 s | tail, gone at 0.20 s | tail, pieces, gone at 0.35 s |
| tones | white + a second tone on the inner side | white | white + pale blue or red |
**Measured (red creature, 0.07 s, one hit alone):** pixels that stand out: today 5,206 (31 % under the number), A1 10,960, A2 15,353, A3 8,532 (C1; 0 % covered, the number is not there yet). C2 about 20 % fewer pixels. After 0.1 s the number covers the middle again, the ends stay free.
**Cause of "lines towards the tail" found:** the target was leaning forward for its own attack (52 px away from home), the lines were drawn at its home place. New looks use where it stands (`BUF.stands`). The NUMBER still uses home: not touched, not asked.
**Claude's advice:** A1 + C1 + J1. A2 = clearest but covers the creature most, crosses itself with several hits. C2 = red squares look like fire.
**Claude's own calls, not confirmed:** second tone pale blue · squares fly out 6 / 9 / 13 by size · burst of A1 has 6 spikes, A3 8, two or three long, the rest short.
**NOT checked:** motion, x2 x4, several attackers, boss, phone size, frame time, reflect.
**Where:** copy D:/GitHub/automon-scratch/s411zzq/g (made from the scripts BEFORE 339zzp; bak-start = untouched) · files/zzq_patch.py <s411zzq> writes afx_buf.gd (shader kinds 14 slash, 15 scratches, 16 burst) + afx_hit.gd (`LOOK`, `RED`, `STEP`, `_new()`). In the copy LOOK is 0 = today's look when it is started by hand.
**Run (one creature = 25-35 s, 3 at once is fine):** `P=D:/GitHub/automon-scratch/s411zzq/g GD=zzq_looks.gd LIMIT=55 bash files/zzq_look.sh D:/GitHub/automon-scratch/s411zzq/w c2 1 20 look 12 1 0,1,2,3 0,1,2 PL-7 0` · white PT-1 = `c1 1 20 look 7 1 0,1,2,3 1 PT-1 0` · dark PL-6 = `c3 1 20 look2 12 1 0,1,2,3 1 PL-6 1` · looks `scan` = list of who is hit when · then zzq_final.py <w> <out> (sheets), zzq_strip.py (check strip).
**Trap:** places and texts of nodes arrive one picture late: after changing the look wait two pictures (`still()`), else sizes are those of the look before.

## Round 76 (28 Dec): the 6 looks + today MOVING, shown as 3 videos
**Answers:** "whatever is easy, fast, cheap, I only want to see it move" = video files, no page · all 3 creatures · close + whole scene.
**Videos (home folder claude/preview-set411/, NOT in git, 19-28 MB):** r76-hit-near.mp4 (7 looks side by side, red, white, dark creature, 23 s) · r76-hit-sizes.mp4 (3 sizes x 3 shapes, white look, red creature, 8 s) · r76-hit-scene.mp4 (whole scene, one look after the other, 37 s). Each: real speed 3 times, then 4 times slower.
**Real:** every 1/60 s picture from -0.09 to +0.41 s of one hit in a real fight at x1, every look drawn on the same picture. Number 0.1 s later (B1) in the new looks only.
**Make again:** zzq_look.sh with `GD=zzq_motion.gd LIMIT=280` (same arguments as Round 72, tags m1 m2 m3; last argument 1 = save the whole scene too; 3 at once 155 s) then `python zzq_video.py <w> <out> near|sizes|scene` (3 at once 108 s; scene encoded again with crf 24).
**Still not checked:** x2 x4, several attackers, boss, phone size, frame time, reflect.

## Round 77 (28 Dec): picked and BUILT
**Picks (buttons):** H1 big slash + burst · I1 white + soft dark shade · J3 sizes further apart -> K1 **0.7 / 1 / 1.4** (r77-hit-sizes.mp4 PC only, r77-hit-heavy.jpg; K2 0.6 / 1 / 1.6 passed over) · L1 build into the main sample now.
**Built:** files/zzq_build.py -> 5 files of s339zzf/g/scripts/ui: afx_buf.gd (shader kinds 14 + 16) · afx_hit.gd (`_slash`, LAST 0.35, SCALE, BITS) · attack_fx.gd (`plain(…, steps)`) · battle_view.gd (`_hit_steps`, LATER 0.10) · dmg_num.gd (`pop(…, wait)`). Untouched scripts: s339zzf/bak-411zzq-scripts. **Port list = the same 5 files.** Shader kind 6 (old scratches) is not used by anything now, left in.
**Claude's own calls, tell / ask him:** several hits of one attack = every slash has the size of the climbing number (the sum) · the number of a REFLECT is 0.1 s later too (same picture) · an attack that also puts burn / shock keeps its number at once.
**Checked (real fights, x1 x2 x4 + boss B5 at x2, 70 hits in the copy + 14 in s339zzf/g):** size of the slash = step of the number in every hit, 0 script errors · several hits, several attackers, both sides · slash = the picked one (before the number comes, the pictures are the same) · frame time old / new with 30 slashes at once: median 13.3-13.5 / 13.3-13.8 ms (RX 580).
**The videos r76 + r77 show the number for ONE picture at the moment of the hit in the new looks: a fault of the recording, not in the build.**
**Seen:** on a boss a 1.4 slash is wider than its body (several hits cross each other). Boss had the placeholder shape in the check.
**Not checked:** phone size, a real reflect in a fight, his F5. **Left:** hub clips hit1 + hit5 still show the old scratches (tools/ = branch + gate, after his OK).
**In the copy s411zzq/g** the same build stands now; the looks for stills are kept in s411zzq/stills-looks (put back before zzq_looks / zzq_motion / zzq_sizes; there `SCALE` must be `static var`).

## After the pick (done, see Round 77)
1. Build into s339zzf/g (339zzp is in since 28 Dec): patch only afx_buf.gd, afx_hit.gd, the size step + the later number (B1); never copy the whole scripts folder of the copy over it.
2. PICKS "Plain hit" line, hub clips hit1 + hit5 again, x1 x2 x4, several hits, both sides, boss, frame time.

## Told the owner / limits
- Stays: white for everybody unless he picks C2 (L1) · lean, no run (411zs) · several hits = one after another + climbing number · fire, lightning, values.
- Refused or passed over before: hard black edge (Round 30) · burst with 9 rays (Round 27 K2; A3 is near it, he knows).
- Reflect uses the same picture, so it changes too (told him).
- Life about 0.35 s and no light on the ground = his answers F1 G1. Not asked: a stronger lean.
- "Small moments stay small": a plain hit must stay weaker than form 1 of fire / lightning.

## Where
afx_hit.gd `_slash()`, LAST / LEAST / GAP · afx_buf.gd shader kind 6 · battle_view.gd `_num_size()` (the steps for D1), "dmg", `_climb` (steps by HIT.GAP) · dmg_num.gd (start time of a number).

## Tools (read-only, run 28 Dec)
files/zzq_run.sh (see its head; `P=<copy>` for another project) → zzq_hitrec.gd saves crops at 6 moments, without numbers, without effects → zzq_sheet.py = sheet + covered % + brightness step. Same numbers again for the new looks.
**Trap:** `unproject_position` gives canvas units (868x480), the picture is 1920 wide: multiply by picture width / visible_rect width.
