# ORDER 411zzq — plain hit redesign (owner 28 Dec; all questions answered, NOTHING drawn or built; chat closed at 191k tokens)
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

## Do next
1. Moving references first (art-look §8, 411zzb rule). Known from the demo files (notes.md Round 30): normal hit = glow, thin spikes, squares, white to blue · slash hit = blade that gets longer + thinner, a dark copy, squares.
2. Stills in a COPY of s339zzf/g (never in it: 339zzp is built there): 3 shapes x 2 colours beside today's, in a real fight at true game size + zoom, on a white, a red and a dark creature, WITH the number at its new time. The 3 sizes of D1: for one shape only.
3. Show, wait for the pick. Build into s339zzf/g after the pick and after 339zzp is in.
4. After the build: PICKS "Plain hit" line, hub clips hit1 + hit5 again, x1 x2 x4, several hits, both sides, boss, frame time.

## Told the owner / limits
- Stays: white for everybody unless he picks C2 (L1) · lean, no run (411zs) · several hits = one after another + climbing number · fire, lightning, values.
- Refused or passed over before: hard black edge (Round 30) · burst with 9 rays (Round 27 K2; A3 is near it, he knows).
- Reflect uses the same picture, so it changes too (told him).
- **Claude's own values, he has not confirmed them:** life about 0.35 s · centred on the body. Not asked: light on the ground, a stronger lean.
- "Small moments stay small": a plain hit must stay weaker than form 1 of fire / lightning.

## Where
afx_hit.gd `_slash()`, LAST / LEAST / GAP · afx_buf.gd shader kind 6 · battle_view.gd `_num_size()` (the steps for D1), "dmg", `_climb` (steps by HIT.GAP) · dmg_num.gd (start time of a number).

## Tools (read-only, run 28 Dec)
files/zzq_run.sh (see its head; `P=<copy>` for another project) → zzq_hitrec.gd saves crops at 6 moments, without numbers, without effects → zzq_sheet.py = sheet + covered % + brightness step. Same numbers again for the new looks.
**Trap:** `unproject_position` gives canvas units (868x480), the picture is 1920 wide: multiply by picture width / visible_rect width.
