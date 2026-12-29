# set 415 (28 Dec 2026, PC): who hits whom — a picture log for the fight · round 1 = still pictures · OPEN, A1 picked · round 2 (415b) shown, see the end

**Owner's words:** the fight is too busy to see who hits whom, worse when it runs faster; wants a log that is easy to read: picture of the one who acts, number in the middle, picture of the one who is hit.
**Answers (buttons):** A = show A1 A2 A3 as pictures first · B2 = burn and shock are in the log every time (Claude had advised B1, only when they make a creature fall).

## Pictures (nothing in the game or the sample is changed)
| File | What |
|---|---|
| A1.jpg | live log, top left: 4 newest attacks + one standing burn row per side (Claude's advice) |
| A1-speed.jpg | A1 at x1 (every attack) · x2 to x4 (one attack of 40 or more in all, falls) · x8 and up (falls) |
| A2.jpg | one row, top centre, big moments only (burn and shock do not appear each time there, against B2) |
| A3.jpg | no log while it runs: stopped + one creature tapped = red dots from who hit it in the last 4 s + its own rows |

## Rules of a row
- Left = who strikes, right = who is hit, both hub pictures of the form in use, x2 whole pixels, facing each other, cut at the bottom by the row.
- Left end blue = our side strikes, red = the foe. The fallen one is dark (same as on the field). Silver plate = nothing to press.
- One attack = one row: several hits are added up; the shock it sets off stands under it; several targets = the one hit most + ×n, numbers = the sum.
- Burn has no single owner: the flame stands on the left, the number = the whole side's burn of that second, picture = who burns most, ×n = how many burn. The row stays in place, only its number changes.

## Measured
- 447 old golden battles: 1.2 attack rows per second (median), up to 6 in one second.
- The pictured fight (round 12, 40 s): 230 damage events = 5.75 per second, 145 of them burn. One row each = unreadable even at x1. With the rules above: 1.35 rows per second + the burn rows.

## Found on the way
- A3: the details panel opens on the side opposite the tapped creature and covers most of the other team, so the dots end under it.
- 40 as the line for "big" is a guess for the picture (late fight). A real build needs a rule that also fits early rounds.
- Not drawn: heal, shield, buffs. Not checked: phone size, English (the rows hold no words), motion.
- A text ticker was taken off the sample's fight screen in set 325; no reason found in the docs that were searched.

**Gemini (gemini-4-neon-high, one call):** A2 + A3; the faster the speed, the fewer rows. Extra idea: live bars of damage done / taken.
**Rebuild:** logshot.gd (x1: `1 26 1.5`, x4: `4 40 3`) + pickshot.gd (`14.7 1`) through s339zzf/run.sh → `python -I mocklog.py <shots> <s339zzf/g> <out>`.
**Verdict:** COMPLETE WITH NOTES for round 1 (pictures shown, A1 picked); the set stays OPEN.

## Order for round 2, DONE in 415b (owner, 28 Dec, after the pictures)
**His words:** "เอา A1 แต่ไว้กลางจอแล้ว ล็อคสี 2 ฝั่ง เรา แดงศัตรูฟ้า"
**Understood:** A1 stays (rows, fewer at higher speed, burn rows) · it leaves the top left corner for the middle of the screen · each side has one fixed colour: ours RED, foe BLUE (the mock had it the other way round). Not started: the chat had passed 200k tokens.
**Ask first (one button round), then make the picture:**
- **Q1 place:** middle of the upper edge (sky, x centre, creatures stay free) = advice · or the true middle of the screen, in the gap between the two teams (at 1920 about 250 px free between the upper creatures, 510 px between the lower ones; a row is 337 px and attack effects cross there).
- **Q2 colour of a row:** both ends coloured, each by the side of the creature standing there (red end = ours, blue end = foe) = advice, that is how "lock 2 sides" reads · or the whole row in the colour of the side that strikes. Left stays the one who strikes in both (his first message: the one who acts, number, the one who is hit).
- **Q3 clash, tell him before anything:** the fight screen already uses the opposite: battle_team.gd OWN_COL blue, FOE_COL red, and in the shots the second bar under a creature is blue for ours, red for the foe. Red = ours only in the log would say two things on one screen. Choices: the log follows the screen (ours blue) · or the bars change to his colours too (sample, own round).
**Then:** mocklog.py: `feed(... x, y)` = place · `BLUE` / `RED` + `tint` in `row()` = colours. The shots of round 1 can be used again when the sample's fight screen has not changed since (411zzq put the new plain hit in on the same day: take fresh shots with logshot.gd). Show A1 at x1 + the speed strip.
**Claude's own calls, not confirmed by him:** big = 40 or more · 4 rows + 2 burn rows · heads cut at the row's bottom · sums with ×n · fallen = dark · x2 / x8 as the steps.
**After that:** build into s339zzf/g only when he says so.

## Round 2 = 415b (28 Dec): A1b.jpg (x1) + A1b-speed.jpg, fresh shots of s339zzf/g · pictures only
**Answers (buttons):** Q1 = A1 middle of the upper edge · Q2 = **B3 (new, offered by Claude): ours ALWAYS left, foe ALWAYS right, as they stand on the field; an arrow points to the one who is hit** · Q3 = C1 the screen's own colours (ours BLUE, foe RED). So his "ours red, foe blue" is dropped by his own pick; the bars under the creatures stay.
**Replaces the round 1 rule "left = who strikes".** Left end blue, right end red in every row. Arrow colour = the side that strikes, it stands next to the one who is hit. Burn: the flame stands on the side that set it. ×n stands on the hit side. Number on the row's centre line, one size for a single number (row 361 wide instead of 337, else 45 came out smaller than 9).
**Place:** x 780 to 1141, y 22 to about 432 of 1920x1061.
**Found:** at x4 the big hit number flies up (88 at y about 390 to 450) and its sword passes under the lowest burn row at the right. Asked: 3 attack rows instead of 4 (the log ends about 67 px higher).
**Checked in this fight:** all 85 hit + shock events go from one side to the other, none inside a side; a hit on the own side would need its own drawing.
**Not checked:** motion, phone size, other fights, bosses, early rounds (the 40 line).
**Rebuild:** shots as in round 1 → `python -I mocklog2.py <shots> <s339zzf/g> <out>` (needs mocklog.py beside it; shot times are T1 / T4 in the file; shots of this round: automon-scratch/s415r2).
**Next:** round 3 below (he called this one stiff).

## Round 3 = 415c (28 Dec): E1-E2.jpg (side by side), E1.jpg, E2.jpg · still pictures only
**His words:** "มันยังดูแข็งๆ ไปหน่อย", look at other games for how they make this part smooth.
**Research (one pass):** Overwatch 1.7 before / after picture (pcgamesn.com, kill feed update): no box round the row, two small tiles with a side-coloured rim + an arrow · TFT lists = dark translucent bands that fade out (ui-patterns.md, 4K crops) · Godot forum checklist: ease-out in, ease-in out, small TRANS_BACK · Roblox kill feed threads: old rows slide when a new one comes. No auto-battler with such a log was found.
**Why round 2 is stiff:** six near-opaque steel boxes, every row equally strong, pictures cut hard by the frame. Gemini (gemini-4-neon-high, 27,542 tokens): the same three + picks E1.
**Answers (buttons):** E4 = show E1 and E2 side by side · F1 = burn leaves the stack: small tags (flame + sum) on one line, ours left, foe right, no picture of who burns · G2 = still pictures first, motion after the look is picked.
**Rows:** 3 attack rows (Claude's call, told him; he did not answer the 3 or 4 question). Newest on top, older ones 88 % and 72 %. Ends at y 260: the flying number of x4 is free now.
**E1** = band fades out at both ends, picture melts at the bottom, no frame. Weak spot: the blue end hardly shows on the blue sky. **E2** = tiles with side-coloured rims, no band; the sides read best, still small boxes.
**Clash told to him:** E1 / E2 have no silver frame = an exception to 339ze "nothing to press = silver".
**Motion proposal, not approved, not shown (Gemini's numbers):** in 150 ms ease-out (fade + 12 px from the striker's side, number 1.08 to 1) · push 170 ms ease-out · out 200 ms ease-in · several at once 55 ms apart.
**Not checked:** x2 to x8, dark backgrounds, motion, phone, 3-digit numbers, x8 in this look.
**Rebuild:** `python -I mocklog3.py <automon-scratch/s415r2> <s339zzf/g> <out>` (needs mocklog.py + mocklog2.py beside it).
**Next:** he picks E1 / E2 / a mix → fix the still, then a short motion clip (G2). Build into s339zzf/g only when he says so.

## Order for 415d, DONE below (owner, 28 Dec, after round 3)
**His words:** "เอาแบบผสม ทำภาพนิ่งแถบจางที่แสงสีฝั่งเข้มขึ้น พร้อมเทียบความเร็ว ยังไม่ทำคลิป"
**Clear, nothing to ask:** E5 = E1 (band fades out at both ends, no frame, burn tags, 3 rows, older rows fainter) + a stronger side colour behind each creature. Still pictures + the speed strip. NO clip. Not started: the chat was at 192k tokens.
**How:** mocklog3.py `band()`: the side colour is `t = .50` and sits where the band already fades, so blue is lost on the blue sky → raise t and keep the band dense behind the picture (later fade: smaller `end`), check blue on the sky at real size. Do the burn tags the same way. Speed strip x1 / x2 to x4 / x8 up, as in mocklog2.py: shots x1/s14673.png and x4/s15504.png in automon-scratch/s415r2, `rows(15504, big)` / `rows(15504, kill)`; `big` and `kill` stand after `def feed2(` in mocklog2.py, so mocklog3.py must define them itself.
**Look at while drawing:** the flying 88 at x4 stays free · fallen creature readable · a 3-digit number fits.
**After that:** his OK → motion clip (numbers above) only when he orders it. Build into s339zzf/g only when he says so.

## Round 4 = 415d (28 Dec): E5.jpg (x1, whole screen) + E5-speed.jpg (x1 / x2 to x4 / x8 up) · still pictures only
**Start:** the owner pasted the old message of 415b (Q1 Q2 Q3); told him it was answered already, he picked "A1 go on with 415d". The answers of 415b stand (ours left + blue, foe right + red, arrow).
**Shots:** automon-scratch/s415r2 used again: no file of s339zzf/g was newer than the shots (checked 28 Dec before drawing). Set 414d changes the texts there now → take fresh shots for the next round.
**E5:** band full at the picture's outer edge (56 px fade), a deep side colour (blue 16,62,190 · red 176,22,40) with the screen's own colour glowing behind the picture, dark middle for the number. Blue now shows on the blue sky. Burn tags get the same colours. 3 rows, 100 / 88 / 72 %, ends at y 260.
**Fixed on the way:** two 3-digit numbers in one row ran into the arrow → they move to the middle of the free space.
**Checked:** 188 alone, 134 + 126 with ×5, a fallen one on each side, x4: the flying 88 (y about 440) is free. Tells: 1 (all centred, his pick).
**Seen, told him:** a row with two numbers (hit + shock) uses the small size, so 88 looks weaker than 45 at x4.
**Not checked:** dark backgrounds, motion, phone, other fights, early rounds (the 40 line).
**Rebuild:** `python -I mocklog4.py <automon-scratch/s415r2> <s339zzf/g> <out>` (needs mocklog.py, mocklog2.py, mocklog3.py and E1.jpg beside it).
**Next:** he looks at E5: OK or fixes. Motion clip only when he orders it, build into s339zzf/g only when he says so.

## Round 5 = 415e (28 Dec): K-compare.jpg, K1.jpg, K2.jpg, K-speed.jpg, K-numbers.jpg (log), N-creatures.jpg (field) · pictures + a test copy only
**His words:** keep the small numbers · take the burn tags out, the creature shows it already · try cut corners instead of the faded ends · test every form of number, on the creatures too, min and max.
**Answers (buttons):** A1 = two versions beside E5 · B1 = burn makes a row only when it makes one fall (flame in the striker's place, plain number) · C1 = flying numbers AND the tags on the creature AND the log · D1 = in full up to 9999, from 10,000 on 15K / 1.2M / 90M, log and flying numbers alike.
**K1** = clean ends, cut top left + bottom right (14 px). **K2** = same cut, colour 38 % at the ends. Rows are 428 px wide (E5 494), 3 rows end at y 208. Claude's advice: K1 (K2 loses the blue on the sky again). Number zone 208 instead of 198: two 4-digit numbers fit with 9 px left.
**Numbers in the log:** 18 forms from 1 to 90M, one / two numbers, ×6, fallen, burn fall: all fit.
**Numbers on the creatures** (numtest.gd, copy automon-scratch/s415r5/g, 12 creatures, 1920x1061): 4 hurts + 11 gains with 1, 12, 88, 134, 999, 9999, 10K to 90M: nothing leaves the window, no missing sign, no two creatures' numbers touch. Tags with 1, 88, 999, 9.9K, 999K, 90M: all readable, they wrap to more rows by themselves (looked at 1, 999, 9.9K, 90M).
**Forced worst case:** 8 numbers of 9999 on all 12 creatures at once = they cover each other. Does not happen like that in a fight; not changed.
**Found, told him, nothing changed:** (1) execute, link, skill, storm, counter, armorBreak, downSkill hurt without any flying number (battle_view.gd apply(): only hit, shock, burn, reflect) (2) the tags shorten from 1,000 on (9.9K), the flying numbers from 10,000 on (3) at x8 the game shows no flying numbers at all, by an earlier decision.
**Old golden battles (3000):** biggest single damage of a battle: median 35 (run), 178 (boss), 50 (random); biggest 15,261 (boss), 90,368,550 (one run battle). Half of the falls in the pictured fight (5 of 10) come from burn.
**nfmt is only in the test copy** (nfmt-patch.py): goes into s339zzf/g together with the log, when he orders the build.
**Not checked:** phone, dark backgrounds, motion, English.
**Rebuild:** `python -I mocklog5.py <automon-scratch/s415r2> <s339zzf/g> <out> 28718` · field: s339zzf/run.sh res://numtest.gd <copy> th 1920x1061 <tag> <out>.
**Next:** he picks K1 / K2 / E5 and says whether the seven damage sorts get a number.

## Order for 415f, DONE below (owner, 28 Dec, after round 5)
**His words:** "มุมจัดแต่ปลายจางแบบเดิม" (จัด = ตัด) = the cut corners of K1, but the ends fade out the way E5 does. Not started: the chat was at 216k tokens.
**Clear, nothing to ask:** one look, K3. Everything else of 415e stays: 3 rows, no burn tags, a burn row only when one falls, two numbers small, nfmt, colours, arrow, place.
**The catch:** a fade that reaches nothing at the end hides a 14 px corner (K2 shows the half-way case). So let the fade follow the cut: its line runs slanted at the top left and bottom right (parallel to the cut, bigger than 14 px, try 24 to 30), straight at the other two corners, and it still ends at nothing like E5 (PAD 56 px, full at the picture). Look at it at real size on the sky before showing: the slant must be seen, the blue must stay (K2 lost it), no hard edge.
**How:** mocklog5.py `bar()` style 3: a = sm(distance from the slanted line / 56), `pad` = PAD as style 0, number zone MID 208.
**Show:** K3 beside E5 and K1 (sheet()), K3 full screen at x1, speed strip with 28718. No clip, no build.
**Claude's own calls:** number zone 208 px, cut 14 px, flame + plain number for a burn fall = shown, he said nothing against them (ask only if he brings it up).
**Not answered by him:** a flying number for the seven damage sorts without one (execute, link, skill, storm, counter, armorBreak, downSkill). Do not ask again on its own; it stays as it is until he brings it up.
**Test copy** automon-scratch/s415r5/g (417 MB, sample as of 28 Dec + nfmt + numtest.gd) is not needed for 415f; may be deleted with his OK (scratch-cleanup).
**Verdict of 415e:** COMPLETE WITH NOTES (not checked: phone, dark backgrounds, motion, English); the set stays OPEN.

## Round 6 = 415f (28 Dec): K3-compare.jpg (E5 / K1 / K3), K3.jpg (x1, whole screen), K3-speed.jpg · still pictures only
**K3:** the fade of E5 (56 px, nothing at the end, full at the picture), but its line is slanted by 30 px at the top left and bottom right, straight at the other two corners. Top and bottom edges clean like K1. Everything else as 415e.
**Tried first (check sheet, not shown):** slant 24 / 32 / 44 px, soft (E5) or clean (K1) long edges. 24 is hard to see, 44 makes the whole end slanted, soft long edges hide the cut.
**Claude's own calls:** slant 30 px (K1 is 14, too small to see in a fade), clean top and bottom edges. Told him.
**Checked:** real size + x3 zoom on the sky: slant seen, blue stays, no hard edge at the ends; rows end at y 208.
**Shots:** automon-scratch/s415r2 again (same moment as E5 and K1, so they compare 1 to 1); they are older than the texts of set 414e. Fresh shots before the next full-screen picture.
**Not checked:** dark backgrounds, motion, phone, English.
**Rebuild:** `python -I mocklog6.py <automon-scratch/s415r2> <s339zzf/g> <out> 28718` (needs mocklog.py to mocklog5.py beside it; one more argument = a file name for the check sheet).
**PICKED (owner, 28 Dec): "ใช้ K3"** = the look of the fight log. His words: no clip yet, not in the game yet.
**Next:** nothing until he orders it: the clip, or the build into s339zzf/g (look = mocklog6.py style 3, together with nfmt-patch.py).

## Round 7 = 415g (28 Dec): K3 BUILT into s339zzf/g, waits for his F5 (g/K3-built.jpg = the game, same moment as K3.jpg)
**Picks (buttons):** next work = A2 log + A3 hub clips (A1 foe food from the details NOT picked) · x2 to x4 = an attack that takes 15 % and more of the target's full life, and falls · life of a row = "both": new rows push old ones out, and 3 s without a new row = all fade out.
**Built:** `python -I g/k3_build.py <game root>` = new scripts/ui/fight_log.gd + hooks in battle.gd, battle_view.gd + nfmt (flying numbers in full up to 9999, then 15K / 90M). Backup s339zzf/bak-415g-scripts. **Port list = these 3 files.** One row = one baked picture in whole screen px; motion: in 0.15 s + 12 px from the striker's side, push 0.17 s, out 0.2 s, several 0.055 s apart, no scaling.
**Claude's own calls (tell / ask):** more than 3 attacks at the same moment (everybody strikes on whole seconds: 7 of 42 at x1) = 3 rows, falls first, then the biggest share of life · a pause stops the 3 s · the log stays (dimmed) behind the result card until its 3 s are over · a boss without a hub picture in the game = its block from the field · a fall by the overtime storm (no striker) makes no row · a hit inside the own side makes no row.
**Checked (g/logtest.gd + g/check_rows.py, own count of the events):** x1, x2 (round 3), x4, x8, boss B5, 1366x768: every row asked for was made, none too many · details panel opens beside it, same before / after · pause · result card · UI tests 40/40, credits + project 8/8 · about 2 ms a row, 30 to 38 ms once per window size.
**Not checked:** battle suite (over the 200 s limit, no engine file changed) · bigger than 1924x1061 · phone · motion by eye · English · dark grounds.
**Food plates of the fight, OPEN:** his words "เหลือแค่ไอคอนกับตัวเลขเหมือนฝั่งเรา", then "เอาออกให้หมดเหลือแค่ไอคอนอาหารอะ". g/food-icon.jpg: B1 icon in the gold plate (advice: it is a button, rule 339ze gold) · B2 icon alone. Nothing built. A press shows the team's list as today.

## Hub clips hit1 + hit5 (415g): recorded from the main sample, in the hub, old ones = automon-scratch/vfxhub/old-415g (g/hub-hit.jpg)
rec.gd (branch claude/hub-clips-415g): slash size from the number, number 0.10 s later, the old fire switch is out. hit1 = 12 of HL-3's life = middle size, hit5 = 60 = big.

## Round 8 = 415h (28 Dec): falls only, no numbers · built in s339zzf/g · 5 entrances shown, waits for his pick
**Owner's words:** at speed the log still cannot be followed → a row only when somebody falls, who did it and who fell, no damage number, more punch when a row comes in.
**Answers (buttons):** A2 only the arrow (no cause picture) · B = wants to see several entrances · C1 same height, shorter (504 to 368 px) · D1 a fall by the storm gets a row with only the one who falls.
**Built:** scripts/ui/fight_log.gd rewritten (copy: h/fight_log.gd); battle.gd + battle_view.gd not touched. Backup s339zzf/bak-415h-scripts. A row is no longer one baked picture but parts (band, two pictures, arrow, white shape) moved in whole screen px, no scaling. Port list = still the 3 files of 415g.
**Entrances (`how`):** 1 the striker rams · 2 both halves clash · 3 drops from the edge · 4 the fallen first, then who did it · 5 a white line that opens · 0 the old fade. All: white blow, the one who falls shakes and turns grey, 0.35 to 0.45 s. Clip: automon-scratch/s339zzf/k4-entrances.mp4 (h/clip.py from the frames of h/k4clip.gd).
**SAMPLE ONLY, goes with the pick:** keys 1 to 5 in the fight = that entrance (`_unhandled_key_input`), then only the picked branch of `_draw_row` stays.
**Claude's own calls (told):** several falls at once = one row after another, 0.25 s apart, none dropped (before: 0.055 s, at most 3) · a burn fall keeps the flame.
**Checked (h/k4test.gd, own count of the events):** x2, x4, x8, x16 (1366x768), rounds 6 9 12 14: 39 falls, 39 rows, same striker, fallen and order · the log itself at most 12 ms in one frame, 21 to 25 ms once per window size · keys 1 to 5.
**Not checked:** x1 to the end of a fight · boss · a real storm fall in a fight (its row was made by hand) · UI tests · bigger screens · phone.
**Seen, not looked into:** one frame of about 140 ms in a fight at x4 / x8 that is not the log.

## Round 9 = 415i (28 Dec): entrance 1 "the striker rams" PICKED by the owner, the rest is out of the sample
**Done:** fight_log.gd has one entrance; the other four, the old fade and the keys 1 to 5 are gone (h/fight_log.gd = the sample now; all five kept only in h/entrances/). Port list = the 3 files of 415g.
**Checked:** x1 to the end (round 14), x4 (round 9, 1366x768), x8 (round 12): 32 falls, 32 rows, same striker, fallen and order · frames of the entrance, burn, storm row (made by hand) looked at.
**Not checked:** boss · a real storm fall in a fight · UI tests · bigger screens · phone · the 140 ms frame in a fight that is not the log (seen in every run, cause unknown).
**Claude's own calls, told him, he did not object:** 0.25 s between several falls · burn fall = the flame. **Next on the fight page:** food plates = icon only, B1 / B2 (Round 7).

## Round 10 = 415j (28 Dec): B2 BUILT in s339zzf/g · C1 = pictures OK, NOT built · D2 = two old spots OK
**Picks (buttons, 28 Dec):** B2 food icon alone · C1 food button in the foe's details (replaces 407t D1 "foes have no button") · D2 show the two open spots before the page is closed.
**B2 built:** `python -I j/b2_build.py <game root>` (battle.gd only: `_rune_btn` = the cloche alone, `_rune_btn_text` out; backup s339zzf/bak-415j-scripts). Same distance to both window edges, press = the team's list as before (j/b2-built.jpg). ui_th / ui_en `b_runes` is no longer read: goes with the port. Port list = the 3 files of 415g (battle.gd is one of them).
**C1 pictures (j/c1-foe-food.jpg, j/foefood.gd):** the panel's own button + list, fed by the test script; app.gd / battle.gd NOT changed. List = foods worn by the creature + foods whose scope holds it (runes.gd `_in_scope`: row, lane, tribe, team), for both sides. For the build: battle.gd `_panel` gives foods to side 0 only (`if own else []`); app.gd `_rn_battle` `ids` holds worn foods only; tribe foods need the unit's extra tribes.
**Answers (buttons, 28 Dec):** E1 build it · F1 the shop panel the same · G1 foods that weaken the other side (scope `enemy`: X10, X11) only in the list of the corner icon · H1 both old spots OK.
**D2 pictures, from the main sample:** j/d2-caster.jpg (411zzd A2: nothing on the caster, fire form 2 + lightning form 3) · j/d2-cooldown-ring.jpg (411zu A1 A2).
**Checked:** 1920x1061 Thai, stills, press opens the list, no script error from the game. **Not checked:** a real mouse click on the icon · other sizes · tests/click403.gd (reads rn_l / rn_r) · foods over the list's room in C1 · fight log at a boss and at a real storm fall (before the page is closed).

## Order for 415k (owner, 28 Dec, all answered, nothing started): do it without asking again
1. **Food button (E1 F1 G1)** in s339zzf/g, look = j/c1-foe-food.jpg. Fight: both sides; shop panel: own creatures. List = worn foods (and pair foods) + foods whose scope holds the creature (row, lane, tribe with its extra tribes, team); never run-only foods, never scope `enemy`. Code: battle.gd ~line 291 (`slot_foods.get(at, []) if own else []`) · app.gd `_rn_battle` (`ids`) and `foods_on` · detail_panel.gd `_foods_of`. One shared function for shop and fight, so the numbers match. `runes.gd _in_scope` answers the scope. Check too: replay, boss foe, a foe without foods (no button), more foods than the box holds (scroll), 10 and more, shop -> fight same number, TH + EN.
2. **Real mouse click** on both corner icons (B2); tests/click403.gd uses rn_l / rn_r (three team runes): run its B4 part.
3. **Fight log:** a boss and a real storm fall (Round 9 "Not checked").
4. Shots of the changed cases -> owner's F5 -> **close the fight page:** PICKS.md, plan-set413 A2 = OK, backup to claude/sample-339zz (skill close-out 0c). After it his pick of the next page: A3, A5, A6, A7 (A4 parked, do not ask).
Tools: j/foefood.gd (run with `PROJ=D:/GitHub/automon-scratch/s339zzf/g bash D:/GitHub/automon-scratch/s411fx/run_p.sh <script> 1920x1061 <tag> <out>`, ~22 s, 3 or 4 at once).

## Round 11 = 415k (28 Dec): food button BUILT in s339zzf/g, both sides + shop · waits for the owner's F5
**Built:** `python -I k/k_build.py <game root>` (backup s339zzf/bak-415k-scripts). app.gd: `foods_at(list, team)` = the one list; `_rn_battle(list, units)` and `foods_on` (shop, creature on the board) both use it. battle.gd: both sides, by the place at the start (`_first` = uid -> slot), a summoned one has none. detail_panel.gd not changed. Port list = the 3 files of 415g + app.gd.
**Rules of the list:** worn + pair + row / lane / tribe (tribes given by foods count) / team. Never foods against the other side (G1), never foods that do nothing in a fight: a worn food of that kind (U7, U8, X2, X3) is no longer in the shop list either (told the owner). Bench + extra slot = only what it wears.
**Checked:** k_rules.gd: `foods_at` against `equip_runes`, 3384 checks, differences only enemy scope (C8 X10 X11), T8 (counts for the tribe, no creature changes) and pair foods X6 X7 (both listed, one changes) · k_ui.gd, mouse events (Input.parse_input_event, not the hand of a person): shop = fight = replay for six creatures, foes, no foods = no button, 11 foods scroll to the end, TH 1920x1061, EN + TH 1366x768 · k_boss.gd: boss round from the Fight button · click403 B4 (both corner icons) 35/35.
**Fight log:** k_log.gd at x16: B1 to B6 (33 falls) + two fights past 180 s (4 falls): same striker, fallen and order.
**A storm fall cannot happen:** the sandstorm was replaced by overtime in set 98 (combat-rules, line "ช่วงต่อเวลา"): more damage, less healing, no damage of its own; battle.gd has no `_hurt` with "storm". A row with only the one who falls (415h D1) stays for a creature that kills itself.
**Found, NOT changed (owner decides):** B5 and B6 are plain colour blocks on the field and so in the log (stage3d.gd `shape_tex`: no picture for the id); B1 to B4 show older pictures. The hub has a starred still for all six (B1 also an idle) · the violet ◆ number beside a creature in the shop counts worn foods only (`runes_on`), so it can differ from the button.
**Pictures:** k/k-food.jpg, k/k-log-boss.jpg, k/k-corner-click.jpg. **Owner 28 Dec: F5 OK** (food button, log at bosses) and "put the boss pictures in first".

## Order for 415l (owner, 28 Dec, nothing started: the chat was over 200k): do it without asking again
1. **Boss pictures from the hub, all six,** into s339zzf/g, then shots for him to check. ★ now: B1 still 2cac7231 + idle frames df36666b · B2 3ed086ae · B3 99abe027 · B4 e9ac88c7 · B5 8a18b190 · B6 2af0e2e2 (art/hub/files/<ID>/; read hub.json again, he may have changed a ★). Generate nothing.
   - **Cause (read in the code, not run):** tools/asset-hub/export_pics.py `ID_RE` = `^[A-Z]{2}-\d{1,2}$` skips B1 to B6, so data/units, data/units_stage and units_stage.json have no boss; stage3d.gd `set_units` then falls back to `TH.art("unit", id)` (B1 to B4, older pictures) or `shape_tex` (B5 B6, a block).
   - In the sample first: run the export with the boss ids into the sample's data folder from a COPY of the script; tools/ on main = branch + gate, later with the port.
   - Every hub setting counts (facing, size, feet + shadow, name, frame order). Shadow export: only B1 and B6 have an entry, B2 to B5 have none (default used): tell him, do not guess. Hub names: B1 = "Stolem", the others still the old Thai names. The two flat keys in data/unit_shadows.json of the sample may be older than the hub.
   - Look at: size of a boss on the field (`big`, several cells), fallen look, boss card in the shop + detail panel, corner / tribe column, fight log (`_pic_image` takes the shop picture first, the field picture after), B1 idle, last-round dummy boss (no picture of its own).
   - Check: k/k_log.gd (B1:1,B2:2 · B3:3,B4:2 · B5:3,B6:4, x16, three at once, ~28 s) and k/k_boss.gd; run with k/run_l.sh.
2. His OK on the boss pictures → **close the fight page:** PICKS.md, plan-set413 A2 = OK, backup to claude/sample-339zz (skill close-out 0c).
3. Then ask which page is next: A1 food offer · A2 name + continue · A3 credits · A4 run end. English (339zzo) waits until all Thai is finished.
Open, told him, no answer: the violet ◆ number in the shop counts worn foods only.

## 415l (28 Dec): boss pictures from the hub, BUILT in s339zzf/g, waits for the owner's OK
- k/l_bosses.py = the hub export's own functions for B1..B6 only → data/units, data/units_stage, units_stage.json, names, B1 feet. PNGs were imported by the owner's open editor. Old files: automon-scratch/bak-415l.
- stage3d.gd: no hub size = the still is as tall as before; the empty room of a sheet ("pad" in units_stage.json) does not count, so B1's dots = the other big bosses' dots (4.89 screen px, B2 3.26: it takes one cell, so it is not "big").
- Names: runboss.gd shown_name / hub_names, filled by app.gd; app, popups, prep use it (B1 = Stolem in shop + fight). game.json names stay for the logic and the save hash.
- Hub: B1 idle 8 frames runs, feet moved to the sheet by the known padding (= hub carryFeet). Not set: size of all six, feet + shadow of B2..B5 (defaults). B6 feet (0.79) were set on the 12 Dec picture; on the new ★ the point is at the knee, so it stands 11 dots too low (the hub shadow tab shows the same).
- Checks: k/l_shots.gd (shop, field, details, fallen) 0 fails; k_log at six bosses: rows = events; tests stage, team, ui: the same single FAIL before and after (golden stage, js_pow rounding).
- Found, NOT changed, asked: (1) the white floor ring of a tapped boss lies on its first cell, the boss stands in the middle of its cells (B1 B3 B5 B6; B4 a little; there before 415l) (2) B5 in the fight log: the row shows the top of the picture = wings, the head is cut away.
- The last-round dummy still has no picture (a block).
- For the port: tools/asset-hub/export_pics.py ID_RE + "pad" (branch + gate).

## Order for 415m (owner 28 Dec: "แก้ทั้งสองจุด", nothing started: the chat was over 200k): do it without asking again
1. **White floor ring under the boss's feet** when he taps it. Cause (read in the code): battle_view.gd `_cell_style` tints the rim of the unit's own cell (`stage.tint(side, row, lane)` = its FIRST cell), while `_stage_add` puts a boss on several cells in the middle of them (`at` = mean slot_pos). The same function also lights the ring for a skill (SKILL_RING): the boss needs both under its feet. Ring back to its cell for everybody else, off when untapped or fallen as now. Check all six (B2 = one cell, must not change) and B1's 2 x 2.
2. **B5 in the fight log: show the head.** Cause: fight_log.gd `_pic_image` puts the picture's top at the row's top; B5's top half is wings. Move the picture for B5 only (the others stay as they are), whole dots, head + part of a wing in view, the soft lower edge kept; also grey when it falls and x1 / x16.
3. Shots: tapped boss x6, B5 rows (strikes + falls) with k/l_shots.gd and k/k_log.gd (`B5:3`; for a B5 fall use an early round, `B5:1`), sheets as sheet-detail / sheet-log → show him, sample stays open in Godot.
4. His OK on the boss pictures (he has not said "ผ่าน" yet) → close the fight page + backup (PICKS, plan-set413 A2, skill close-out 0c) → ask the next page: A1 food offer · A2 name + continue · A3 credits · A4 run end.
Told him, no answer yet: B6's feet in the hub belong to the old picture (he moves them in the hub shadow tab, then run k/l_bosses.py again) · no size set for any boss · B2 to B5 no feet / shadow (defaults).

## 415m (28 Dec): ring under the boss + B5's head, BUILT in s339zzf/g, waits for the owner's OK
- `python -I k/m_build.py <game root>` (backup s339zzf/bak-415m-scripts). stage3d.gd: `tint(..., at)` moves the ring, every later call puts it back on its slot; each unit keeps its `feet` point. battle_view.gd `_boss_feet`: a unit with `cells` (boss) = the point where its picture stands, for the tapped ring and the skill ring. fight_log.gd `LOOK` = B5 only: 7 dots towards the face, 11 down; its back wing melts away at the outer edge (was a hard cut).
- Checks: k/m_ring.gd 72/72 (six bosses: tapped, let go, skill, after the skill, own creatures' rings on their slots) · k_log.gd at six bosses x16 + B5 x1 at 1366x768: rows = events. Not run: tests/, a real mouse, EN.
- B1: the ring is in the right place but his body is wider than the ring, only a thin edge shows. Told him, size NOT changed.
- B6's feet: hub.json last saved 26 Dec 22:22, point still [0.5349, 0.7901] of the 12 Dec picture = he has not moved it; nothing changed. The ring crosses its shins until he does (then k/l_bosses.py again).
- Pictures: k/m-ring.jpg, k/m-log.jpg.
- **Next:** his OK → close the fight page (PICKS, plan-set413 A2) + backup (skill close-out 0c) → ask the next page: A1 food offer · A2 name + continue · A3 credits · A4 run end.

## 415m part 2 (28 Dec): "what feedback does the fight still miss?" — research only, NOTHING built, his picks open (= order for 415n)
**His words:** "ตอนแปะเผา กับ ช็อต ยังดูไม่ออก ตัวเลขมันยังไม่เห็นว่าติดไป". He has NOT said "ผ่าน" to the 415m pictures yet.
**Cause (k/n-puts-now.jpg, k/n_feed.gd, real fight round 12, x1 + x2):** the total at the marks jumps 30 -> 20 px in 0.12 s (x2 and up 0.06 s) in the same picture as the strike's flash; when the light is gone (~0.4 s) the jump is long over. 48 of the 67 puts of that fight come with a hit on the same creature within 0.15 s. The white number with a flame / bolt on the body = damage, bigger than the total, same symbol. This is his own pick of Round 70 (411zzp A1 D2, OK 28 Dec): what he picks now replaces it (PICKS line "Damage numbers").
**A, putting burn / shock on:** A1 (Claude + Gemini) the same jump, but after the strike's light is gone (~0.35 s), bigger, held ~0.4 s, several puts in the wait = one jump · A2 the added amount in colour pops at the body and flies into the total (against his "no number on the body"; more on screen) · A3 = A1 + a very small lasting ember / spark while it is on (he called burn / shock looks overdone on 27 Dec: start very weak) . Times and sizes = (ค่าเสนอ).
**B, other gaps, read in the code:** B1 HP bar drops at once, no slower part that shows what was just lost · B2 a creature that falls only turns dark on the field (set_down), the fight log tells it at the top · B3 overtime starts silently (battle.gd logs "overtime", no file in scripts/ui reads it) · B4 no sound (= plan-set413 D3, its own set). Already there: low HP bar turns amber below 30 %, cooldown bar, hurt shake, skill ring.
**Gemini (gemini-4-neon-high, 29,544 tokens):** A1 + a weak A3, not A2; risk = late jumps after the creature is gone, so join the puts; misses who hits whom, the HP trail, a next-action cue (the last exists = cooldown bar; who hits whom: he chose "nobody runs", do not re-open unasked).
**Sources:** github.com/RoxtonRD/dungeon-rpg issue 45 + PR 49 (statuses were added silently; popup 1.2 s hold + 0.4 s fade) · nhancestudio.com/articles/stylized-health-bars-and-damage-numbers (delayed bar, few numbers). Nothing found on how TFT / The Bazaar / Slay the Spire do it.
**Next (415n):** his picks → ui-preview sample in s339zzf/g (battle_view `_mark_jump`, battle_team `_run_jumps` / `_marks_of`; x1, x2, x4, x8; creature fallen during the wait = no jump) → shots → OK → then close the fight page as above.

## 415n (28 Dec): burn / shock jump, HP trail, fall moment, BUILT in s339zzf/g, waits for the owner's OK
- **Owner, 28 Dec (buttons):** boss pictures + ring + B5 head = "ผ่านทั้งหมด" (415l + 415m closed; B6's feet stay for him in the hub) · A1 + B1 + B2 of "415m part 2" · the old total stands during the wait (B1) · lost HP = cream (C1) · fall = white flash, shake, dark, like the fight log (D1). Not picked: A2 A3 B3.
- `python -I k/n_build.py <game root>` (on top of 415m; backup s339zzf/bak-415n-scripts). New files: afx_fall.gd, fall_white.gdshader. Times and sizes = (ค่าเสนอ).
- **Jump:** battle_view `_mark_jump` starts a 0.35 s wait, battle_team `_run_jumps` jumps (40 px, digits 18 = twice the normal mark) for 0.40 s, then 30 / 25 / 20 px. x2 and up = half; x8 x16 = no wait (no strike there). Puts during the wait = one jump; fallen or 0 = no jump. Two marks together: each grows away from the other. The detail panel shows the real total at once.
- **HP trail:** `_run_trail`: cream part held 0.35 s after a loss (0.90 s at most with new losses), runs out in 0.30 s; time goes with the speed up to x4. Shield losses = none. A fallen one keeps its bar until the cream is gone.
- **Fall:** body dark at once, its white shape over it (plain white 0.07 s, gone at 0.32 s), shake to 0.50 s; from x2 on 0.28 s real, at x8 x16 too. modulate cannot make it white (stops at the picture's own colours). A creature replaced in the same picture (summon on death) has no fall moment.
- **Checks:** k/n_run.sh + n_film.gd (real fight round 12, 67 puts, 10 falls; x1 in parts, x2 part, x4 and x16 whole): 0 fails.
- **Tests:** team 3/3, ui 40/40, stage = the known single FAIL (golden stage, js_pow rounding). test_battle did NOT finish (stopped twice at 110 s by my own limit); it loads only scripts/battle.gd, no file of this round. Not run: a real mouse, EN, bosses, 1366x768.
- Pictures: k/n-1-puts.jpg, k/n-2-hp.jpg, k/n-3-falls.jpg (k/n_sheet.py).
- **Claude's own calls, he has not said yes:** jump twice the size, all times · two marks grow apart · the bar stays until the cream is gone · falls at x8 x16 too · fire and shock numbers already on the body stay as they are.
- **Next:** his OK (or fixes = 415o) -> close the fight page: PICKS, plan-set413 A2, backup (skill close-out 0c) -> ask the next page: A1 food offer · A2 name + continue · A3 credits · A4 run end. English (339zzo) waits.

## 415o (28 Dec): the burn / shock jump grows outwards, BUILT in s339zzf/g, waits for the owner's OK
- **Owner, 28 Dec:** cream HP trail = OK, fall moment = OK (415n C1 D1 closed). Burn / shock jump: "the damage number covers part of it on the foe's side" → picked A1 (grow outwards, BOTH sides). Not picked: foe side only, jump in front of the damage number. Next page = "ขอดูก่อน" (he looks first; ask only after his OK on the picture).
- **Cause (measured, k/o_over.gd, real fight round 12):** the jump's digits (twice the size) grew towards the body, where the damage number floats, and that number is drawn in front. x1, three parts of the fight: covered in 61 of 388 jump pictures on our side, 47 of 297 on the foe's = 16 % both.
- `python -I k/o_build.py <game root>` (on top of 415n; backup s339zzf/bak-415o-scripts). battle_team.gd `_marks_of`: the inner end of the jumping digits stays where the normal mark ends; still kept inside the window. Sizes, times, colours, layers = 415n.
- **After, same moments:** ours 10 of 388, foe 0 of 297. What is left on our side = one moment (28.0 s): a new strike lands during the jump and its small burn number floats left, over the last digit. (Covered = more than 5 % of the digits' box.)
- **Checks:** n_film.gd x1 (13.5 to 18.5 s), x4, x16: 0 fails. Tests: ui 40/40, team 3/3, stage = the known single FAIL (golden stage, js_pow rounding). battle 3,000 of 3,000 exact. (test_battle in one process needs ~22 min, so every limit stopped it, in 415n too: not a hang. Run k/o_battle_part.gd with -- 0 to 5 side by side, one golden file each, ~4.5 min.) Not run: a real mouse, EN, bosses, 1366x768, the widest totals at the window's edge.
- Picture: k/o-1-outwards.jpg (top = before, bottom = after). `bash k/o_run.sh <tag> <speed> 0 0 <from ms> <to ms>` measures again; tags reused = faster start.
- **Next:** his OK (or fixes = 415p) -> close the fight page as written under 415n "Next" -> he picks the page.

## 415p (28 Dec): skill effects that never show on the field: CAUSE FOUND, NOTHING BUILT, his picks open
- **Owner, 28 Dec:** 415o = "ผ่าน" (closed, with 415n). Then: (1) "when hit" skills give nothing back to the attacker, like being hit and getting shock on it; (2) skills on creatures that are not in front, like Swaerow: no VFX on the back row at all; "did you test this?" Answer given: NO. The 415n / 415o checks looked at numbers, bars and falls only, never at whether every skill has a picture. Do not say "tested" for more than what was looked at.
- **Cause (code):** battle_view.gd `_fx_ahead` starts pictures only from an attack's "set" event, and draws them only on its target and on those with a "dmg" event why = "hit" (`also`). `for o in also: if puts.has(o)` = burn / shock put on a creature that was NOT hit is dropped. A put without an attack of its own (when hit, when it falls) has no "set" = never looked at. Line 470: a number only for why hit / shock / burn / reflect, so why "skill" (Swaerow's extra damage) has no number either; the HP bar just drops.
- **Counted (`python -I k/p_gap.py <golden battles-04.jsonl> 150`, 150 recorded fights):** burn / shock puts: 1,394 with a picture, 184 on one that was not hit, 300 without an attack = 484 of 1,878 (26 %) have none. Damage why "skill" = 166, no picture, no number.
- **Who:** not hit = WY-4 Swaerow (extra damage, back row same lane), PL-4 Metehawk (burn, back row same lane), PL-6 Crowash (burn, whole lane) · when hit = SF-2 Fhock (shock on the attacker), HL-5 Hedguard (burn on the attacker) · when it falls = SF-6 Pufferbomb (shock on every foe). Bosses, food, storm, counter, armorBreak, downSkill, execute = not looked at yet.
- **What the field shows today for these:** only the total at the marks jumps (415n), nothing says who did it.
- **Picks to ask (one round, buttons), Claude's advice first:** **A, one not hit by the attack (back row / lane):** A1 the same strike as the others an attack hits (fire / lightning form 1; Swaerow's extra damage = the plain white slash + sword and white number) · A2 a small one only. **B, when hit → back to the attacker:** B1 a small flame / bolt that goes from the one hit to the attacker, weaker than a real strike (his rule "small moments stay small") · B2 a small light on the attacker only, no path. **C, Pufferbomb's fall:** C1 a small bolt on every foe at once · C2 as B2. Speeds: as the strikes, none at x8 x16. Conflicts to say first: PICKS "Shock / burn flash = NONE" (that is the HURT of burn / shock, not putting it on) and "When big fire / lightning plays = only when that attack puts it on".
- **Done = checkable:** a run that plays EVERY character's skill at form 1 to 3 and lists, per skill, each event with a picture or a number and each without; 0 without, except what he chose to leave out. Shots of the six above on both sides, x1 + x2. Then his F5. Read skills find-cause (done above) + ui-preview / art-look §8 first.
- **Then:** close the fight page (415n "Next") -> he looks at the pages himself and picks the next ("ขอดูก่อน").

## 415p part 2 (28 Dec): A1 B1 C1 D1 PICKED and BUILT in s339zzf/g, waits for the owner's F5 + his picks on what is still missing. Fight page NOT closed, sample NOT backed up to its branch
- **Owner, 28 Dec (buttons):** A1 full strike of form 1 on those the attack did not hit · B1 small ball back to the attacker · C1 small bolt on every foe · D1 every other damage = white slash + sword + white number; a fall nobody caused = the fall moment only.
- `python -I k/p_build.py <game root>` (on top of 415o; backup s339zzf/bak-415p-scripts). battle_view.gd (`_other_dmg`, `_put_when`, `_small_put`), attack_fx.gd (`small`, SMALL 0.5), afx_bolt.gd (`drop`, `_spark`), afx_swirl.gd (k), dmg_num.gd (SYMS).
- **Claude's own calls, he has not said yes:** small = half size · the ball leaves AT the hit, lands 0.26 s later, the total at the marks jumps 0.26 s later than usual (C1: 0.10 s) · several of one moment = one ball · small lightning head = bright squares (the ball of form 1 is dark in the middle, at half size it looked like a hole) · C1 bolt starts just above the head, thin · the tribe effect at the start of a fight (burn / shock on every foe, from nobody) uses C1's small bolt / a small flare · shared damage of a food (link) = the slash too.
- **Checked in real fights, x4** (`p_run.sh <tag> p_live.gd 4 chars|boss|food <part> <of>`, then p_table.py; it looks for the picture and number really alive on the field): 36 creature fights (every fight skill at form 1 to 3 fired at least once), 24 boss fights (all six), 18 food fights (every food of the game, 3 per fight). Every burn / shock put on, every skill, reflect and shared damage: a picture AND a number, 0 missing. These fights ran BEFORE the last look change (spark head, thinner bolt = drawing only); after it: 4 fights again, all shots, n_film.gd x1 part / x4 / x16 = 0 fails.
- Damage numbers not seen: burn 10 of 3,318, shock 16 of 1,408 (15 of them on a boss), 10 of 7,790 hits. Likely the old limit of 4 numbers on one creature (dmg_num MOST); not proven.
- **STILL WITHOUT PICTURE OR NUMBER (his picks):** creatures: Spidlood WN-7 cuts max HP · Onithunda SF-8 steals shock (only its own buff shows, nothing on the victim) · Ducool WY-7 slows itself. Bosses: B1 plates · B2 silence, moving · B3 rage stacks · B4 stun (only the mark in the buffs), shield eaten by its shock · B5 cooldown freeze, vanish · B6 fire shell, cleanse · all: next bar, next phase. Foods: X11 cuts max HP · C8 stun (mark only) · X4 saves from death · T5 F1 F2 F3 (+% hit, shield, burn, shock). Everything has the ring under the caster when a creature's skill fires.
- **Storm (overtime):** does no damage of its own in this version, it only makes damage stronger. Nothing to draw; no event for it on the field (125 seen).
- **Not in a fight at all:** HL-4 PL-3 SF-4 WY-3 WN-1 (shop / after a win), so no fight effect.
- **NOT TESTED:** counter, armour break, skill damage when it falls, boss bar burst, instant fall by a foe: built, but no creature or boss of today does it, so it was never seen · mouse, the owner's F5 · 1366x768, phone, frame time · EN · B1 / C1 on a boss in a picture (counted only) · x2 shots taken (s411fx/pt0, pt1) but not looked at.
- **Tests:** ui 40/40, team 3/3, stage = the known single FAIL (js_pow rounding). test_battle not run (no file of it changed).
- **Found, not touched:** battle_view.gd `_lunge` makes a tween before an early return = harmless "no Tweeners" lines in the log, there since before 415 · src/core/index.js exports `unlockedRarities`, shop.js no longer has it, so importing index.js fails (p_scan.mjs loads the files one by one).
- Pictures: k/p-1-new.jpg (what is new, both sides), k/p-2-missing.jpg (the three creatures).
- **Next:** his F5 on the new effects + his pick for the missing list (415q). Then, when it passes: close the fight page (PICKS, plan-set413 A2, backup, skill close-out 0c) and he looks and picks the page himself. English (339zzo) waits until all Thai is finished.

## 415q (29 Dec): debuff pictures, PICKED from stills, NOT built in s339zzf/g. Fight page NOT closed, sample NOT backed up
- **Owner's words (instead of an F5 result):** a debuff that does the opposite uses the picture we have; max HP cut = like the heal but turning backwards, in the opposite colour; stealing shock = like the normal shock buff. He did NOT say if the 415p effects pass, and gave no answer to A (how much of the missing list): Claude assumed A1 = 3 creatures + stun, cooldown stop, no skills.
- **Picks (buttons):** B2 max HP cut dark red · C "slower = grey, OK" (C2) · D2 the max HP cut waits until the opening shields are over · E1 no skills = the same picture as stun. **OPEN:** stun + cooldown stop: he asked where they come from, so no pick yet.
- **Where they come from (src/core/stage-user.js, read 29 Dec):** stun = food C8 (legend, every foe 3 s at the start, bosses half) + boss B4 `stunPulse` (every 6 s one creature, 2 s) · cooldown stop = boss B5 `cdPulse` only (every 10 s all of ours, 1 s) · no skills = boss B2 `randomSilence` (every 6 s one creature, 4 s). No creature does any of the three.
- **Why not the exact opposite colours:** pink-violet (B1) is close to the cooldown pink; green bands (C1) = the max HP buff, same shape and colour.
- **Try-out:** copy of the sample in automon-scratch/s415q/g (417 MB, delete after the build). q/q_build.py (refuses any other folder; `ALT` 0 = exact opposite, 1 = picked), q_heart.py (red heart px12s_hpcut.png, needs `--import`), q_run.sh <folder> <alt> [noshield], q_sheet.py → q-1-hp.jpg, q-2-slow.jpg, q-3-real.jpg.
- **How:** afx_buf.gd: kind `hpcut` = heal drawn with h = LAST - h (ring head → feet, squares flow out), kind `slow` = bands with `way` turned round, squares sink (RISE_END - h). battle_view.gd `_good`: `maxhp` with amount > 0, buffs cdSlowPct / freeze / stun / silence (no number).
- **To build (415r):** port q_build.py to s339zzf/g WITHOUT `ALT` (backup bak-415q-scripts first) · grey darker than in the still: it reads almost white · D2 is not written yet: picture AND number wait for the shield (at x1 a shield lasts 1.0 s, at higher speed see `speed()`); the still only hides the shields.
- **Claude's own calls, he has not said yes:** a red heart + white number for the lost max HP · Onithunda needs nothing new (its own yellow shock buff shows already; nothing on the victim) · what waits when there is no shield (proposed: no wait).
- **NOT TESTED:** stun, cooldown stop and no skills in a real boss fight (only wired) · foe side · x2 x4 · frame time · food X10 slower, X11 max HP cut (they may use the same events, not looked at) · ui / team / stage tests.
- **Next:** pick for stun / cooldown stop → build → real fights (WN-7, WY-7, B2, B4, B5, C8, both sides, x1 x4) → his F5 on 415p + 415q together → passes: close the fight page (PICKS, plan-set413 A2, backup, close-out 0c), then he picks the next page. English (339zzo) waits until all Thai is finished.

## 415r (29 Dec): ALL PICKS ANSWERED, a new opening order asked by the owner, NOTHING BUILT (the chat was at 179k). Fight page NOT closed, sample NOT backed up
- **Owner (buttons):** 415p after F5 = PASSED · C3 stun and cooldown stop = the grey backwards picture of "slower" (so silence too, E1) · lost max HP = white number + red heart OK.
- **Owner's own words, instead of "wait for the shield":** "เริ่มเกมมา บัฟเผ่าทำงานก่อน ต่อไปเป็นอาหาร และต่อไปเป็นสกิลตอนเริ่มต่างๆ แล้วค่อยเริ่มสู้" = opening in beats: 1 tribe → 2 food → 3 skills at the start → the fight. **E2 = the real rule changes too, not only the picture** · **F1 = each beat waits until its picture is over** (about 1.0 s at x1, all three about 3 s; an empty beat is skipped).
- **What Claude told him before the pick (he did not object, not a separate yes):** both sides at the same time in each beat · fight clock stands at 0.0 until the beats are over · x4 shorter, x8 x16 no beats (no pictures there) · one creature with a food shield AND a food debuff in beat 2: the debuff waits for the shield (D2) · this round = the picture first, the rule = the set after it.
- **Facts (read and run 29 Dec):** opening shields = tribe bonus of steel (2 / 4 / 6 = 10 / 20 / 30 % of max HP, whole team) + foods T6, C5, U4. Everything of the opening has t = 0. `node claude/preview-set415/q/t0.mjs` lists it for every food, creature, tribe, boss. Today: tribe first already; then food and skills MIXED, creature by creature (example WN-7 + C8 X10 X11 T6: tribe armor > food armor > WN-7 max HP cut > food stun, slower, max HP cut > WN-7 of the other side).
- **Who did it is in the event** (fights run with `detail`, app.gd:719; other callers = check): `d.src` "rune" = food · `why` or `d.src` "tribe" = tribe · other `d` = skill · boss rules carry `r`. Creature skills at the start: only WN-7 (max HP cut) and SF-6 (falls, shock on every foe; a revive by its tribe can follow = stays in beat 3). X10 = buff cdSlowPct, X11 = maxhp: the same events as WY-7 / WN-7, so they get the pictures without extra work.
- **Build plan, part 1 (picture, s339zzf/g):**
  1. backup scripts → s339zzf/bak-415r-scripts; port q/q_build.py + q_heart.py without `ALT` and with the path guard changed (they refuse any folder but s415q); `--import` for px12s_hpcut.png; grey darker than in the still (it reads almost white).
  2. battle_view.gd `advance`: while clock = 0, apply the t = 0 events in three groups, one per beat, beat length = the picture's (`AFX.BUF.LAST / AFX.BUF.speed(speed)`); the clock does not move meanwhile. Pause, skip, speed change in the middle, replay must work.
  3. Traps: `maxhp` carries absolute maxHp / hp, `burn` / `shock` an absolute total: shown in another order the bars can be wrong in between → after the last beat set the true values (or do part 2 first: then the list already comes in this order) · `_fx_ahead` starts strikes LEAD s early: nothing of t > 0 may start during the beats · at most 2 pictures on one creature (MOST) when several foods hit it.
  4. Real fights: WN-7, WY-7, foods C8 X10 X11 T6, six steel, six fire, six lightning, SF-6, bosses B2 B4 B5, both sides, x1 x4 x8; ui / team / stage tests; frame time.
- **Part 2 (rule, E2):** skill rule-change → combat-rules (order at the start, one line + version) → src/core/battle.js AND godot battle.gd: food skills of BOTH sides are fired and drained before the creatures' own → port-parity goldens → merge gate. Results of some fights change (a food shield is a share of max HP: today it can be counted after WN-7's cut). Still to ask there: do boss phase 1 rules stay before everything, as today? Not for the frozen web game page.
- **Claude's own calls, still `ask`:** both sides together · clock stands still · picture first, rule after it.
- **Next:** part 1 → he presses F5 → passes: close the fight page (PICKS, plan-set413 A2, backup, close-out 0c) → part 2 → he looks and picks the next page. English (339zzo) waits until all Thai is finished. automon-scratch/s415q (417 MB) can go after the build, on his yes.

## 415s (29 Dec): part 1 of 415r BUILT in s339zzf/g, waits for the owner's F5. Part 2 (rule) NOT started: the chat was at 268k. Fight page NOT closed, sample NOT backed up
- `python -I s/s_build.py <game root>` then `--import` once (new px12s_hpcut.png). On top of 415p; backup s339zzf/bak-415s-scripts. Changed: battle_view.gd, afx_buf.gd, dmg_num.gd. Sheet: s/s-1-opening.jpg.
- **Pictures:** max HP cut = heal backwards, dark red, white number + red heart · slower, stun, cooldown stop, no skills = cooldown bands backwards in grey (darker than the still: `top` 0.74 = brightest tone instead of white).
- **Opening (battle_view.gd `_opening`, `_open_step`):** load_result makes a COPY of the event list with the t = 0 events in order: at once (start, boss phase) · tribe · food · food debuffs of creatures that also get a food shield (D2) · skills. Each group waits for its pictures (at least one buff picture: x1 1.0 s, x4 0.55 s, at most 3 s); no picture = no wait. Clock stands at 0.0. x8 x16 = no beats. Four beats at most, then 4.0 s at x1. When part 2 is done the list comes in this order by itself; `_opening` then moves nothing except the D2 debuffs.
- **Checked:** `s/s_run.sh <tag> s/s_open.gd all 4 <part> <of>` = 266 openings (every food x 4 foes, every creature, six bosses): life, max HP, shield, marks, values = the fight's own, 0 fails (it found one real mistake first: hpUp after a max HP cut) · `ctl` = pause, x1 to x4 / x16, skip, replay inside a beat, 0 fails (run before the last hpUp fix, which touches values only) · `run` at x1 and x4.
- **Real fights** (s/s_live.gd): foods C8 X10 X11 T6 alone and together on both sides x4, two of them at x1; all six bosses; B5 cooldown stop 12 of 12, B4 stun 3 of 3, B2 no skills 3 of 3 (both rules come only with the boss's last bar: find_rule.mjs finds a team that gets there). Every debuff had its picture, every max HP cut its number, 0 missing. "dmg execute (nobody)" without a slash = as decided in 415p.
- **Old effects:** 36 creature fights again (k/p_live.gd): the same few gaps as in 415p, nothing new. ui 40/40, team 3/3, stage = the known single FAIL (js_pow).
- **NOT TESTED:** test_battle did not finish: stopped twice at 200 s while 4 fights ran beside it (battle.gd is not changed; run it alone before part 2) · frame time · phone, 1366x768 · EN.
- **Claude's own calls, still `ask`:** the wait for the shield makes a 4th beat (4 s at x1) · fire / lightning tribe beats last as long as a buff (1.0 s) · grey darker · a food without a picture (T5 F1 F2 F3) makes no beat · the 415r ones (both sides together, clock stands).
- **Trap:** godot-run.sh APPENDS to LOG: old FAIL lines looked like new ones (s_run.sh deletes the log first now).
- **Next:** his F5 → OK: close the fight page (PICKS, plan-set413 A2, backup, close-out 0c) → part 2 of 415r (ask first: do boss phase 1 rules stay before everything?) → he looks and picks the next page. automon-scratch/s415q (417 MB) and s415s (0.7 GB shots) can go on his yes.

## Order for 415t (owner, 29 Dec, after 415s; nothing started: the chat was at 296k)
- **Owner's words:** "ขอดูเป็นวีดีโอพออัดมาแบบที่เคยทำ และแก้เพิ่มหน่อย จังหวะที่ตัวละครสั่นเพราดาเมทให้สั่นแค่ตัวละคร ตัวเลขหรืออื่นๆ ให้อยุ่ที่เดิมทั้งหมด"
- **1 Video** of 415s instead of him looking for it by F5: as made before (h/k4clip.gd + h/clip.py = s339zzf/k4-entrances.mp4). To show: the opening in beats and every debuff, B2 B4 B5 too; fights that show them = s/s_open.gd `run` + s/s_live.gd `rule`. He gave no F5 result: the video is what he judges.
- **2 Shake:** when damage shakes a creature only the creature's picture moves; damage numbers and everything else stay where they are. Cause NOT looked at yet (find-cause first). Start: attack_fx.gd `jerk` / `_jerk_draw`, afx_fall.gd (shake of a fall), dmg_num.gd, battle_team.gd (bar, tags, marks): what reads the picture's offset? Film the fix in the same video.
- **Ask him first (not said):** the shadow under the feet: "อื่นๆ ทั้งหมด" = it stays too, but PICKS "Shadows" says it follows every moment (406) · the shake of a fall (415n): the same rule? The look of the shake itself (411w, 411x) stays.
- **Then** as in 415s "Next".

## 415t (29 Dec): shake fixed + video made, BUILT in s339zzf/g, waits for the owner's OK on the video. Fight page NOT closed, sample NOT backed up
- **Owner's answers (in his start message):** A1 = the shadow under the feet stays · B1 = the shake of a fall follows the same rule.
- **Cause (measured, t/t_shake.gd):** the marks at the creature (burn, shock, buff chips) are placed from the box of its picture, and battle_team.gd `_body407` read `s.offset`, which the shake moves. 10 of 18 moments had them moving along. Damage numbers, HP bar, stat tags, shadow, ground pictures did NOT move before either (0 px).
- **Fix:** `_body407` reads the resting place (meta `off411`) instead: one spot, `python -I t/t_build.py <game root>`, backup s339zzf/bak-415t-scripts. Look of the shake unchanged.
- **Checked:** the fight stands still in mid-shake, the shaking creature is taken out of the picture, with / without the shake compared: 0 px differ in 35 moments (x1: 14 hurts + 4 falls, x4: 14 + 3). Before / after: t/t-1-shake.jpg (left = before).
- **Video:** D:/GitHub/automon-scratch/s339zzf/t415-fight.mp4 (49 s): opening with foods, three tribe openings, B2 B4 B5 (opening + their own rule), hurt before / after at x1 and 5 x slower, full screen with a fall. Made with t/t_clip.gd (`bash t/t_run.sh <tag> t/t_clip.gd <mix|tribe|B2|B4|B5|shake|shakeold>`) + t/t_video.py. Stun, cooldown stop, no skills and slower share one picture (415s).
- **NOT TESTED:** test_battle (order: alone, before part 2) · phone, 1366x768 · EN.
- **Next:** his OK → close the fight page (PICKS, plan-set413 A2, backup, close-out 0c) → test_battle alone → ask: do boss phase 1 rules stay before everything? → part 2 of 415r (order tribe, food, start skills, JS + Godot, gate) → ask to delete automon-scratch/s415q (417 MB), s415s (0.7 GB), s415t (2.6 GB, frames of this video) → he picks the next page. English (339zzo) waits.

## Order for 415u (owner, 29 Dec, after the video of 415t; nothing started: the chat was at 195k)
- **Owner's words:** "เอาใหม่ๆ เปิดสุ้ใช้สกิลตามร่างเหมือนปกติเลย ไม่ต้องเปลี่ยน แล้วไปที่ทำไปแล้ว เอาใช้ตอนโดนเผา โดนช็อตแทน" + the button answers below.
- **1 Opening (A1):** burn / shock put on at the start = the full skill picture of the form, as in the fight; not the small flare / small bolt of 415p (battle_view.gd `_small_put`, `_put_when`). Beats stay.
- **B still OPEN:** the tribe effect comes from nobody: which form's picture? He asked back "เปิดสู้มาจากอะไรได้บ้าง"; answered in chat: tribe (steel shield, fire burn, lightning shock on every foe) · foods (shield T6 C5 U4, stun C8, slower X10, max HP cut X11 …) · creatures (only SF-6 shock on every foe when it falls, WN-7 max HP cut: they have a form). Offered: B1 highest form of that tribe in the team (recommended) · B2 always form 1. ASK HIM FIRST.
- **2 Burn / shock hurts (C1):** the small flare / small bolt comes at EVERY loss of life from burn or shock. Replaces "NONE" of 27 Dec (411zzf). Clearly weaker than a real hit; check a full field burning at x1 and x4.
- **3 Shadow:** when a creature shakes its shadow goes WITH it ("ตอนสั่นให้เงาตามไปด้วย"): replaces his A1 of the start message; a fall the same (B1). The rest stays still (marks, numbers, bar, tags). Trap: the HP bar hangs on the oval `shadow` node, move only what is seen (cast + oval picture), not the node; t_shake.gd then has to let the shadow differ.
- **4 Buff / debuff put on:** "เน้นตอนติดบัฟดีบัฟหน่อย มันมาแปะเฉยๆ ไม่ค่อยเห็นเลย": the moment it is put on must be seen more. NOT CLEAR which part: the small chip beside the creature (415n made burn / shock marks jump, chips do not) or the light round the creature (afx_buf.gd). Ask, then samples to choose from.
- **5 B2 "no skills": he saw nothing.** The video was misleading: the opening of B2 shows only his team's foods; the rule came at 78 s of the fight (last bar), on ONE creature, the grey bands only. Needs a clearer picture (belongs to 4).
- **Not said:** whether the rest (max HP cut, B4, B5) is OK. Ask once with the next video.
- **Next:** ask B + 4 → build → t_shake.gd + p_live.gd → new video (t_clip.gd, t_video.py: add burn / shock hurts; bosses: caption says what to look at, zoom on the one it hits) → his OK → then 415t "Next" (close page, test_battle alone, part 2 …).
- **415u answers (owner, 29 Dec, buttons):** the picture's form = the TRIBE STEP (2 / 4 / 6 = form 1 / 2 / 3), his own idea, replaces B1 · F1 every foe gets it in full (the limit of 2 big ones does not count there) · G2 it comes up at the foe, nobody casts · H2 the small pictures of 415p in the middle of a fight (Fhock, Hedguard back to the attacker, Pufferbomb's fall) = the full picture of the form too; the small one means "loses life" only · E3 both the chip and the light round the creature must be seen more. Fact told him: only step 6 has a value today (startBurn 0/0/10, startShock 0/0/15), so only form 3 is seen now.

## 415u (29 Dec): opening strikes, small hurts, shadow BUILT in s339zzf/g; samples for buffs / debuffs + B2 shown, HIS PICKS OPEN. Fight page NOT closed, sample NOT backed up
- `python -I u/u_build.py <game root>` on top of 415t; backup s339zzf/bak-415u-scripts. Changed: battle_view.gd (`_small_put`, `_tribe_form`, `_small_hurt`), attack_fx.gd (`put_on`, `small`, `all` = no limit of 2 big ones), afx_fall.gd (`_shade`), stage3d.gd (`_follow` adds the shake). Picture: u/u-0-opening.jpg.
- **Shadow:** t_shake with the shadows taken out too (u/u_shake.gd): 0 px of anything else moves in 31 moments (x1 18, x4 13). A fallen creature had NO shadow (stage3d.set_down hides it at once; bar and marks hang on the same node), so a copy shakes with the body and fades out by the end of the shake.
- **Checked in real fights x4** (u/u_live.gd, 12 creature fights + 4 boss fights): every burn / shock put on has its picture (401 of 401), every loss of life from burn / shock its small one (554 of 554), none when the shield took all (72). NOT a full round: 12 of 36 creature fights, 4 of 24 boss fights, no food fights.
- **NOT TESTED:** frame time (worst frame was only seen with several games running at once, no use) · ui / team / stage tests after this change · opening checks s_open.gd `all` + `ctl` · x2, x8 · test_battle · phone, EN.
- **Claude's own calls, still `ask`:** Pufferbomb's fall gives all six foes the big picture (no limit) · Fhock / Hedguard keep the limit of 2 big ones at once · the total at the marks jumps after the full picture has landed (form 3 lightning 0.9 s) · several losses of one moment on one creature = one small picture · fallen shadow fades out · boss auras that put burn / shock on = the full picture too.
- **SAMPLES (u/v_alt.py writes changed copies to automon-scratch/s415u/alt, u/v_shots.gd runs them by env ALT; the sample itself has none of it):** u/u-1-buff.jpg, u/u-2-debuff.jpg, u/u-3-noskill.jpg.
  - **J chip:** J1 twice its size at its place for 0.4 s, then back, like the burn / shock marks he passed (advice) · J2 big on the head, then goes to its place.
  - **M light:** M1 the whole body takes the colour, a debuff makes it dull (advice) · M2 = M1 + light and squares bigger (covers the neighbours).
  - **N no skills (B2):** N1 forbidden sign on the body as long as it lasts · N2 the body stays dull as long as it lasts (looks a little like a fallen one) · N3 both (advice). All three: a red chip with its time.
- **Found:** why he saw nothing from B2: "no skills" lasts 4 s but had NO chip at all, only 1 s of light. Slower and cooldown stop have no chip either (NOT in the samples, ask him). F2 F3 give a chip and no light.
- The numbers in the buff / debuff stills are put in by hand (attack +5 and +20 %, damage taken +20 %, slower), the B2 ones are a real boss fight.
- **Next (415v):** his picks J M N → build from v_alt.py without ALT → checks above that are left → new video (t_clip.gd, t_video.py: opening fire / lightning, burn / shock hurts, a fall, buffs, B2 B4 B5 with zoom on the one it hits + caption) → ask if the rest passes (max HP cut, B4, B5 too) → then 415t "Next".

## 415v (29 Dec): ALL PICKS ANSWERED, NOTHING BUILT (the chat was at 172k after the questions). = Order for 415w: do it without asking again
- **Owner's picks:** J1 chip grows at its place · M1 the whole body takes the colour, a debuff makes it dull · N3 forbidden sign on the body AND dull body until the time is over · P1 add chips for "slower" and "cooldown stop" · **Q2 their icons** (v/v-0-chips.jpg, v/chips.py): slower = hourglass `n_cd` + `n_plus`, cooldown stop = two bars (`pause.png`, drawn smaller to match n_stun) · **C1 texts in the detail panel:** "ใช้สกิลไม่ได้อีก {t} วินาที" · "คูลดาวน์ช้าลง {n}%" · "หยุดคูลดาวน์อีก {t} วินาที" · **A1:** he has not looked at 415u by F5, he judges everything from the new video · **D1 (for the rule, step 5):** boss phase 1 rules stay before everything, as today; no need to ask again.
- **Order (his message):** 1 build the picks into s339zzf/g → 2 the checks that are left: frame time with full pictures on every creature, ui / team / stage tests, opening checks (s_open.gd `all` + `ctl`), x2 and x8, the fights not run yet incl. food fights (415u ran 12 of 36 creature and 4 of 24 boss fights) → 3 new video: opening fire + lightning, burn / shock hurts, a fall, buffs + debuffs, B2 B4 B5, zoom on the one that is hit + caption → ask if the rest passes (max HP cut, B4, B5 too).
- **Only if he passes it:** 4 close the fight page (PICKS, plan-set413 A2, backup, close-out 0c) → 5 test_battle alone until it ends, then part 2 of 415r (tribe → food → start skills, JS + Godot, gate before the merge) with D1 → 6 ask to delete automon-scratch/s415q (417 MB), s415s (0.7 GB), s415t (2.6 GB), s415u (1.7 GB). Then he picks the next page. English (339zzo) waits.
- **How to build (read in the code 29 Dec, not run):** new v/v_build.py from u/v_alt.py without `ALT`, J2 / M2 parts dropped, backup s339zzf/bak-415w-scripts, v_alt.py edits battle_view.gd, attack_fx.gd, battle_team.gd (its afx_buf.gd part is M2 only). `n_nosk.png` is loaded from s415u/alt there: copy it to data/ui_icons/r35d and `--import` once BEFORE s415u is deleted.
  - battle_team.gd `_effects` feeds the chips on the field AND the detail panel (detail_panel.gd `_effs`): new entries there show in both; the tip = the panel's sentence (ui_th.json + ui_en.json keys next to `st_stun`; the EN line can be a plain one, English texts wait for 339zzo).
  - **Slower** (`buff` what=cdSlowPct, amount = %) lasts until the end of the fight and multiplies: chip without time, number = product of all of them - 1. WY-7 gives it to its own friends too. A new boss bar takes the boss's own ones away (battle.gd `_boss_bar_cleanse`).
  - **Cooldown stop** (what=freeze, amount in ms, B5 = 1 s): the engine adds it to `cdLeft` and `frozen`, several add up; `cleanse` (not cleansePct) takes it away. Chip with the dim veil like stun. **No skills** (what=silence, B2 = 4 s) is NOT taken away by cleanse.
  - At most 4 chips on a creature, then "+N" (MK_CHIPS).
  - Replay, skip and a creature that falls or comes back must clear the new values (silL, silT and the new ones).
