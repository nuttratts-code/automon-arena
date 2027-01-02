# Set 418 notes (food pictures)
## 418v (2 Jan 2027): เพลิงเผา whole + three designs of the item list and item window (list-418k.md "418v DONE" wins)
Sample only (theme.gd in automon-scratch/s339zzf/g, kept as *.bak-s418v), pictures only for the pages, no repo game file changed, no gate, values same. Verdict: **OPEN: picked 2 for both pages; English picture + building not started = list-418k.md "418w".** Claude's own calls, told to him, nothing said against them: pictures of a row x2, lines of a row closer together. References: TFT (rarity inside the light of the picture), the card of 418u. Three decisions: the colour sits in the picture field and not on the row frame · the field runs under the gold line with its cut corner, no extra box (1) · whole dots x2 / x5 / x7. critique ✓ (3: right side empty for team items; 2: the name sits near the light) · tells 1 in design 3 (box in box). Contrast: name 9 or more, small words 4.8 or more on every colour; all 53 pictures looked at on their own colour. Not looked at: English, small windows, phone.
- Placement: picture = centre of its field · words of a row = one left edge, 17 px after the field · window 1 = every line on the height it has in the game now, moved right of the field · head of 2 = ends where the card ground ends, buttons keep their gap to the edge.
- Rebuild: v-pages.gd.txt as automon-scratch/s418-food/v/v-pages.gd -> sample game with `--shots automon-scratch/s418-food/v/out` -> `python v-mock.py`. Probe for words that break: v-wj.gd.txt (headless, 2 s).

## 418u (2 Jan 2027): the item card built in the sample (list-418k.md "418u DONE" wins)
Sample only (automon-scratch/s339zzf/g, changed files kept as *.bak-s418u), no repo game file changed, no gate, values same. Verdict: **COMPLETE WITH NOTES: built and shown, he went on to the next page (next = list-418k.md "418v"); not looked at: small windows, phone, keyboard.** Claude's own calls, told to him, nothing said against them: the 0.3 s guard also on the tribe list · hand cursor. critique ✓ (a card shows only by hover that it can be pressed) · tells 1 (computed soft light behind the picture, he picked it in 418s / 418t). Placement: word plate = centre of the top edge, 19 px over it · name = ink in the middle of the band, 7 px free above and below · cards keep the 6 unit gap of the row.
- Rebuild: `python u-patch.py <game folder>` after q-patch.py + s-patch.py (bakes the pieces, copies u-item_face.gd.txt) -> `--headless --import` -> `bash u-shot.sh th` + `en` -> `python u-sheet.py`.
- Trap: a texture that only `_draw()` loads is freed after the call and draws white; keep it in a member. A deferred signal into a lambda of a freed card prints errors; use the button's own `draw` signal.

## 418t (2 Jan 2027): where the rarity word goes, boss offer with the gold cards (list-418k.md "418t DONE" wins)
Sample only, pictures only, no game file changed, no gate, values same. Verdict: **OPEN: pictures done, picked A1 (plate on the top edge) + B1 (boss cards centred) + the pick button goes; building not started = list-418k.md "418u".** Claude's own calls, ask: name centred on the band (shown in A1, kept), width and height of the plate (shown, kept). critique ✓ · tells 1 (computed soft light behind the picture, as in 418s). Placement: plate A = centre line of the frame line, same 3 px line and cut corners as the frame, one width for the three levels · plate B = 14 px from both edges · word C = same left edge as name and text.
- Rebuild: copy t-cards.gd.txt to automon-scratch/s418-food/t/t-cards.gd -> sample game with "win:X10,D6,X9 boss:X9,T10 sc:T10,X7,F1" into automon-scratch/s418-food/t/out (tag t) -> `python t-mock.py` (`hit` = items covered by the plate).

## 418s (2 Jan 2027): chest + verb in the sample, seven item card designs (list-418k.md "418s DONE" wins)
Sample only, no repo game file changed, no gate, values same. Verdict: **OPEN: chest and verb are in; card = designs 1 + 2 together, the rarity word goes to another spot (next = list-418k.md "418t").** Claude's own calls, ask: size of the chest as the file is, the word ถ้า was shown to him and is OK (D1). critique ✓ · tells 1 (computed soft light behind the picture: a painted ground replaces it when a design is built).
- Rebuild: `python s-patch.py <game folder>` after q-patch.py -> `--headless --import` -> q-cards.gd with "X10,D6,F2" into automon-scratch/s418-food/s/out (tag s) -> `python s-mock.py` (`hard <folder>` = gold, white and dark items on the designs).

## 418r (2 Jan 2027): backpack + chest icon sheet (list-418k.md "418r DONE" wins)
Sample only, no game file changed, no gate, values same. Verdict: **OPEN: icon = chest (A2), verb จัดให้ goes (his "เมื่อใส่ให้"), cards NOT passed: several designs wanted, levels clearer. Next = list-418k.md "418s", nothing started.** Claude's own call, ask: version b of the chest was shown, a is the spare. Rebuild: `python r-key.py b` -> `bash r-shot.sh` -> `python r-sheet.py`.

## 418q (2 Jan 2027): pictures + names in the sample game, word ไอเทม (list-418k.md "418q" wins)
Sample only (automon-scratch/s339zzf/g, every changed file kept as *.bak-s418q), no repo game file changed, no gate, values same. Verdict: **OPEN: waits for his look at q-s1 to q-s3.jpg + q-pages-th.jpg · open: the icon in place of the cloche, the verb จัดให้.**
- Rebuild: `python claude/preview-set418/q-patch.py <game folder>` from the HOME folder (it reads art/hub/runes/latest.json, not in git) -> `--headless --import` -> `bash q-shot.sh th` / `en` (copy q-cards.gd.txt + q-pages.gd.txt to automon-scratch/s418-food/q/*.gd first) -> `python q-sheet.py`. Rebuilt from the .bak files = the same files, byte for byte.

## 418p (2 Jan 2027): the 53 picked pictures are in the library (list-418k.md "418p" wins)
Docs only, values same. Verdict: **COMPLETE: 53 pictures in art/library/pictures/s418 (40 Gemini, 13 Flow), 3 boss files in bosses/B1 + B6 · left: names into the Balance Room only on his order.**

## 418o (2 Jan 2027): all 53 passed (list-418k.md "418o" wins)
Sample only for the pictures, values same. Verdict: **COMPLETE WITH NOTES: 53 of 53 picked in the hub, T3 change live · left: the library copies (approved), names into the Balance Room only on his order.**

## 418n (2 Jan 2027): U8 D3 D2 X4 drawn again (list-418k.md "418n" wins)
Sample only for the pictures, values same. Verdict: **OPEN: 49 passed (39 + T4 U6 X6 T7 S4 X11 D5 F1 T12 T3; T3 cannot be pressed until the hub branch is merged) · U8 D3 D2 X4 wait for his look.**

## 418m (2 Jan 2027): the last 13 drawn in Google Flow (list-418k.md "418m" wins)
Sample only, no game file changed, no gate, values same. Verdict: **OPEN: 39 picked · five of the new ones NOT passed (U8 D3 D2 T12 X4, reason not given, ask) · the other eight + the F1 anvil not pressed yet · T3 drawn, needs a small hub change to show · names N1 done (U7 ดัมเบล, S6 ครกยา).** Claude's own calls, not confirmed: which of the two versions went into the hub (ask), one dot of D3 repainted. Tool for rune pictures = Google Flow, 0 credits, no quota day to wait for.

## 418k (2 Jan 2027): he sorted all 53 in the hub - list-418k.md wins over everything below
Sample only, no game file changed, no gate, values same. Verdict: **OPEN: 39 pictures picked · 13 to draw again from 6 Jan ~11:50 · F1 = the anvil of U7, in the hub as its second picture since 418l (2 Jan), he has not pressed it yet · all 53 Thai names OK and in the hub (44 new), not in the Balance Room yet · English names later.** The "19 left" and batches i12 to i18 below are out of date.

## 418i (31 Dec 2026): second set, objects from the effect, 31 of 50 drawn
Sample only, no game file changed, no gate, values same. Verdict: **OPEN: he sorts both sets; 19 of the second set left.**
- **Owner, own words:** "ทำสำรองมาอีกชุดหน่อยเป็นตัวเลือกเพิ่มเติมเน้นออกแบบมาให้เข้ากับสกิล เดะชื่อตั้งใหม่เอาได้" = a second set as extra choices, designed to fit the skill; names may change later. Nothing picked yet, the first set stays.
- List with the reason per object: list-418i.md. Pictures h2/px-<ID>.png, sheets r8-b1 to b3.jpg (small picture on the right = first set).
- **Left (19):** U3 C4 C6 U5 F2 S4 F3 X10 X11 C8 U2 X4 T8 D1 D2 D3 D4 D5 D6 = batches i12 to i18. Work folder automon-scratch/s418-food/h2: delete QUOTA, `bash run.sh batches.txt` (skips finished ones) -> cut5.py -> look.py -> `bash ../mock6.sh h2 "ID,ID,ID" ...` -> sheet6.py.
- **Quota:** stopped 31 Dec 22:46 after 11 pictures. 418j tried again 1 Jan 22:20 (one call, i12): still out, "reset after 109h30m16s" = **6 Jan ~11:50**, the same moment as the long answer of 31 Dec; the short one (4 h 57 min) was wrong. Nothing drawn in 418j, do not try before that.
- D1 to D6 are one family on purpose (six eggs, "born into the tribe"); S1 and C3 are both red potion (row of three / one big).
- First set fixed: X4 (crossed broken arrow, 32 tall) and F3 (yellow steel blade, eight blade rows taken out, 42 -> 34). Old ones h/v1-X4.png, h/v1b-F3.png. Sheet r7-s6.jpg. Sheets r7-s4 / s5 still show the old two.
- Weak, seen by Claude: T10 (fallen pawns look like stones), C5 (two steel plates more than shields), C7 (gaps in the fountain a little like eyes at 36 px).

## 418h (31 Dec 2026): all 50 drawn, he sorts (418i above adds to it)
Sample only, no game file changed, no gate, values same. Verdict: **OPEN: 50 of 50 shown (r7-s1 to r7-s5.jpg), waits for his pass / fail.** Pictures h/px-<ID>.png, real dots.
- (418i: both fixed) **Two still fail Claude's check, new words ready in objs.py (_re), not drawn: X4** (broken arrow, only 15 tall, thin) and **F3** (dagger still flame-shaped). Quota back about 18:25 on 31 Dec: delete the file QUOTA in the work folder, then `bash run.sh redo.txt` (b18 = X4 F3 X10; b19 is skipped).
- Drawn a second time, better: S5, S1, D4 (first ones = h/v1-*.png). D4 lost its two lowest tail rows (37 -> 35). Recoloured dot by dot, not redrawn (recolour.py): X10 (was black on black), F3 (orange -> yellow).
- **Quota:** first stop after 7 calls (back in 31 min), second after 12 more (back in 4 h 54 min).
- Weak, his call: T9 (ring with teeth), X7 (Christmas bells), X6 (20 tall), F2 (dark grip on the dark card), X11 (little rust).
- **What made it work:** the reference sent to Gemini = the three passed objects at 16 px per dot, "style only, remove them". Every answer came back at exactly 13 px per dot, 1248x832, clean grid. 
- **Height:** tall objects are 31 to 34 dots; square and wide ones stop at about 28 wide and are 20 to 30 tall (same box as the passed three, 28 x 34). Told to him.
- The C runes are not in the sample build s339zzf/g: mock5.gd writes their name and effect on a stand-in card of the same rarity.
- Steps (work folder automon-scratch/s418-food/h, copies in h/): bash run.sh batches.txt -> python cut5.py <tag> <ids> -> python look.py -> bash ../mock5.sh "ID,ID,ID" ... (one game start, ~15 s) -> python sheet6.py. PROVENANCE + PICKS only for the ones he passes.

## 418g (31 Dec 2026): object list drafted, nothing drawn (history)
Docs only, no game file changed, no gate, values same. Verdict: **OPEN, the list may be drawn as it is; he judges the pictures, not the list** -> list-418g.md.
- **Owner (buttons, 31 Dec): A1** = objects as in the list, also the six that do not match their name · **B** in his own words: "ทำไปก่อนๆเรื่อยๆเลยเดะผมคัดเองอันไหนผ่านไม่ผ่าน" = draw all 50 without stopping for an OK after each batch, he sorts pass / fail himself. Not a pass of any single object.
- **Count is 50, not 48:** 48 = 51 base runes - 3 drawn, but 5 of the 51 are deleted (T2 S3 S9 F4 F5) and his 7 own runes (C1 C3 C4 C5 C6 C7 C8) were not counted. Live = 46 + 7 = 53. Set 346's "51 names" has the same miscount. The 5 deleted ones have spare objects at the end of the list.
- Rules used: effect first, then the current name · one outline per object · no face, skull, religious thing, writing or round metal medallion · not the small icons already in use (heart, sword, hourglass, open book, six tribe signs).
- Gemini (gemini-4-neon-high, 29,615 tokens, one call on the first draft) named look-alike pairs and unreadable objects; 15 objects changed after it. The changed list was not sent again.
- Picture and today's name do not match on six, by choice (looks or effect won): S8 ดาบ = hatchet, S6 คทา = mortar, T6 โล่ = wall block, C5 โล่เหล็กคู่ = iron doors, C3 พุ่งชน = gourd, C7 ข่ายแสง = watering can.
- Hard to read at 36 px, test early: T12 glass cannon, T11 snowballs, X1 pitcher plant.
- **Next (418h):** a new version of gen4.py that takes any three ids (objects from list-418g.md, no cord, 34 dots tall) -> batches of three, one after the other, no stop between them -> each picture cut and looked at by Claude first (outline, dots on one grid, colours), clear failures drawn again -> sheets with rune name + object, x5 and 36 px, for him to sort. Start with the three hard ones (T12, T11, X1). 50 = 17 calls, about 23k Gemini tokens each. PROVENANCE + PICKS only for the ones he passes.

## 418f (31 Dec 2026): pixel look picked, cord removed
Sample only, no game file changed, no gate, values same. Verdict: **pixel, no cord, x5 picked (D2, buttons, 31 Dec); set OPEN for the other 48.**
- Owner (buttons): A1 = PIXEL look (3D dropped) · fixes, own words: "ไม่ต้องมีเชือกหิ้ว เอาเป็นของไปเลย" = no cord, no bead, just the object, at every size · C1 = no loop at 36 px. He was offered solid lantern walls and a black outline and picked neither: both stay as they are, do not offer again.
- nocord.py: loop + bead cut off, the dots the cord had covered repainted by hand in the object's own colours (pouch 4, lantern 9, shield 12). Every other dot is the 418e dot. Results: r6-px-pouch / lantern / shield.png, 26 to 28 wide, 33 to 34 tall.
- Two sizes shown: x4 (dots about the creatures' size, more empty ground) and x5 (fills the old picture place, dots one step bigger). x4 keeps the 418e card size exactly, x5 is 2 px lower. Objects stand on one bottom line.
- 36 px: native dots, no shrinking.
- For the other 48: ask Gemini for objects WITHOUT a cord (change SHARED in gen4.py), 34 dots tall. Without the cord they read as items more than charms: raise it when he opens the wording, not before.
- Not checked: light theme, phone size, English, design-critique (skill not in this session), tell count (page layout unchanged).
- Rebuild: nocord.py -> mock3.sh f1-nc4 (192) + f1-nc5 (190) -> sheet5.py.
- **Next (418g):** a list of one object per rune for the other 48 (from the rune effects; he approves the list first), then draw in batches of three. Words and corner icon: only when he says so.

## 418e (31 Dec 2026): F1 charms, three pictures in two looks
Sample only, no game file changed, no gate, values same. Verdict: **OPEN, waits for the owner's look at r5-cards.jpg + r5-small.png.**
- Owner: "ลองออกแบบ f1 มาดูหน่อย". Answers (buttons): A = BOTH looks, pixel and smooth 3D ("ลอลมา ทั้ง 2") · B1 = Gemini draws, Claude snaps to a real pixel grid · C1 = coin pouch (T1), stall lantern (T3), turtle-shell shield (S2) · D = no wording yet, "ยังก่อนขอลองดูก่อน": the cards keep today's names and the word อาหาร. Do not change words before he says so.
- Told to him before drawing: the clash list (346 A1 B1, 339zw W1, 339zzd C1, 415j, 415r, 415z-2 X4, 413 English, 418c pictures, his 30 Dec "no pixel").
- Research pass: thin. Found: outline shape first, few colours (Pixune, Bugnet); Hollow Knight already has a charm system, so no round metal medallions and no gothic grey. No source compares food with charms. Gemini (gemini-4-neon-high, 21,493 tokens) agrees with charms and native pixels; its warning: 51 things on the same cord look alike, so keep the cord small.
- Pixel look: px1 = 48 px tall, 26 to 28 wide, shown x4 (192 px), about the same dot size as the creatures on the shop cards (about 4 px). px2 (64 px tall) not used: its dots would be smaller. Smooth look: s1.
- 36 px: cutting the loop off leaves exactly the lower 36 of 48 rows = the same dots, no shrinking. With the loop it must shrink and gets soft.
- Steps: gen4.py (px or 3d, ~1 min, ~23k Gemini tokens for three charms) -> charm_cut.py -> mock3.sh (mock3.gd.txt) -> sheet4.py. Work folder automon-scratch/s418-food/f1.
- Weak spots seen by Claude: the pixel lantern is open, the dark ground shows through · charm outline is dark wine, the creatures' is black.
- Not checked: light theme, phone size, English, design-critique (skill not in this session), ui-patterns tell count (page layout unchanged). PROVENANCE line only when a picture is picked.
- PixelLab: the key on this PC is refused (401 on /balance, 31 Dec); the owner must renew it before any PixelLab work.
- **Next:** his pick of the look, or fixes -> then words (อาหาร -> เครื่องราง), the corner icon, and only then the other 48.

## 418d (31 Dec 2026): less real, two levels; owner now doubts the whole look - this block wins
Sample only, no game file changed, no gate, values same. Verdict: **OPEN, the look is no longer settled.**
- He first asked: "แก้อาหารเพิ่มอีกนิด มันยังดูเหมือนจริงไปนิด". Picks: two levels to compare, dish surface stays, both dishes at once. Page after the pictures: BOTH layouts as samples (gold cards and FF15 meal page).
- Made with gen3.py: s1 = our 418c picture edited, smooth surfaces · s2 = from the empty dish, bigger rounder pieces. Camera within 1 % and 0.2 deg on all four. Shown: r4-dishes.jpg, r4-cards.jpg (top s1, bottom s2). Raw + cut-outs only in automon-scratch/s418-food/c (*-s1, *-s2).
- Seen by Claude: s1 soup almost the same as before, s1 rice looks like ice cream · s2 rice + mango look most like a game · s2 prawns still look real (Gemini pulls back to real).
- Owner after seeing them: "ผมว่าอาหารดูไม่เวิคภาพมันดูไม่ค่อยเข้าปะ คุณคิดว่าไง" = the food does not fit the picture; he asks Claude's opinion. No level picked. Do not make more dishes in the 418c look until he has decided.
- Claude's answer to him: agreed. A smooth 3D dish next to hard-edged pixel creatures and icons is another kind of picture; making it "less real" does not solve that. Offered E1 turn the 3D picture into pixels, E2 new pixel food, E3 keep 3D on a full-screen FF15 page. (E1 E2 clash with his 30 Dec "no pixel"; told to him.)
- He picked none: "มีไอเดียมั้ยเปลี่ยนอาหารเป็นอย่างอื่นได้นะ" = the FOOD THEME itself may be replaced.
- **Theme ideas given 31 Dec (Claude alone, from memory: no research pass, no Gemini opinion yet):** F1 charms / เครื่องราง (small objects: bell, knot, tooth, coin pouch, mask, lantern; original, no real sacred Buddha amulets) = recommended · F2 food stays, but one single piece without a dish (chili, mango, rice ball), pixel · F3 creature treats / ขนมของมอน (berries, biscuits, candy; keep away from the famous berry game) · F4 camp flags / ธงค่าย (one shape, the mark changes; easiest to make, dullest, close to the tribe icons).
- Why a change is cheap now: the 51 food names are not typed yet (346 step 2). Why it is not free: set 346 A1 / B1 (word อาหาร, cloche), 339zw W1, 339zzd C1, 407i / 415j buttons and lists, 415z-2 X4, 415r opening order wording, 413 English texts. Rule-side: display only, no effect or value changes.
- **Next (418e):** his pick of F -> skill rule-change (conflict list, one research pass, one Gemini opinion) -> 3 example pictures on the gold card next to the creatures -> only then words and names.

## 418c (30 Dec 2026): tom yum + mango sticky rice from ONE camera, owner OK ("ผ่าน", 30 Dec; doubted again 31 Dec, see 418d)
Sample only, no game file changed, no gate, values same.
- **Owner's answers (buttons):** A2 = cut out, no table · B1 = empty dish from Blender, Gemini puts the food in · C1 = cream stoneware · D1 = second dish mango sticky rice on a flat plate. Page layout NOT started; the food pictures are OK, so it is the next step.
- Shown: r3-card.jpg (gold cards, 256 px) + r3-dishes.jpg (big, outline proof, 72 px, 36 px). Raw: r3-raw-*.jpg.
- **Camera proof (fit.py):** both dishes moved < 1 px and are within 0.4 % of the Blender size, camera about 35.1 deg against 35.0. fit.py also moves the dish back exactly. The script was tried on a picture with a known shift: right.
- Fixed for every dish, never change: stage.py PITCH 35, LENS 85, DIST 62, AIM z 4.9, both lamps; canvas 1024; card frame (80,170,944,860); 36 px frame (80,120,944,984). Never crop to the dish, that breaks the same scale.
- Steps for a new dish (work folder automon-scratch/s418-food, results in c/): a new dish shape only: blender stage.py -> stage_post.py · add the food text in gen2.py FOOD -> gen2.py (~1 min, ~22k Gemini tokens, several dishes can run at once) -> fit.py -> sheet2.py -> mock2.sh.
- Violet rim from the blue ground: fixed in fit.py (outer 6 px kept warm).
- Claude's own calls, told to the owner: no FF15 tilt of the plate (without a table it looks like it falls) · the bowl is a little narrower than the plate (real sizes 19 / 21.5 cm) · bowl and plate sit at different heights in the frame.
- 36 px: orange bowl and yellow mango read; single prawns do not; the picture is wide and low, so it fills about 60 percent of the square's height.
- Verdict: **COMPLETE WITH NOTES** for the food pictures. Cut-outs, full 1024 canvas: r3-tomyum.png + r3-mango.png (not in art/library yet: no rune is tied to a dish before set 346 names them).
- **Next = page layout (FF15 meal page idea, his 418b A2):** first tell him it changes the food offer page he already passed (gold cards, 339zw R2) and ask: change the whole page, or only give the picture its place on the gold cards. View only for the FF15 screens. Put bowl and plate on one base line there.
- Not checked: design:design-critique (skill not in this session). PROVENANCE.csv line only when a picture is picked.

## 418b round 2 (30 Dec 2026): owner REJECTED both 418b pictures; FF15 pictures now studied (history; 418c above wins)
Owner: "ผมอยากคงมุมกล้องเดียวกันทุกจาน เลยแบบ ff และที่คุณเจนมามันภาพจริงเลยอะ ไม่เหนเหมือน ff" = the SAME camera for every dish, and the look of a dish in the game, not a real photo. Do not offer raw-white / raw-pot again.
Source he sent (view only, never save, trace or send to Gemini): https://www.metalbridges.com/15-dilicious-recipe-final-fantasy-xv/ (14 meal screens; Claude saw them all).
| What | FF15 (seen; angles = Claude's estimate from the plate ovals) | Our 418b picture |
|---|---|---|
| Camera | low, about 30-35 degrees above the table for most dishes (dumplings, skewers on the split plate steeper), turned a little so the plate leans up to the right | about 55 degrees, straight |
| Light | one warm yellow lamp from the upper right / behind, bright spot on the table right, long soft shadow to the lower left | neutral white from the upper left |
| Colour | everything under an amber tint: white plates look beige, no pure white, brown shadows | clean white bowl, all colours at full strength |
| Food | a 3D game model: few BIG simple chunky pieces, smooth faces, broad soft wet shine, little fine detail, one sprig of herb as the accent | many small things, thin feelers, hair-sharp skin = stock photo |
| Focus | front of the food sharp, far edge + table soft, slight glow | everything sharp |
| Dish | same plain stoneware plate / bowl again and again, dish fills most of the picture, edges may leave it | whole bowl floating |
| Page | the picture fills the whole screen; small dark see-through box lower right over the plate edge: camp name, dish name, up to 3 effects (small blue icon + name + level, grey line under it) | - |
**Clash with his answer B2 (cut-out):** every FF15 dish stands on the same wooden table, and the table light + shadow make much of the look. Ask again: table in the picture, or cut out with the same light.
**Same camera for every dish, two ways to ask:** W1 (Claude recommends, cheap) = one own stage picture (own wooden table + empty bowl, fixed camera + lamp, rendered in Blender) sent to Gemini with every dish: "put the food in this bowl, change nothing else" · W2 = each dish as a 3D model (skill asset-3d) shot in Blender with one camera: exact same angle, the most game-like, much more work per dish.
Words for the prompt: "in-game 3D render of food from a 2016 console game, real-time engine, simplified chunky model, smooth surfaces, broad soft highlights, amber lamp light, shallow focus"; drop "photograph, hero, crisp, 85mm". Tom yum with 3 big peeled prawns with tails (no heads, no feelers), 2 mushrooms, 1 lemongrass, 1 herb sprig. Never name the game to Gemini.
Order: stage -> tom yum -> a second dish (e.g. mango sticky rice) with the same stage, to prove the angle holds -> only then the page.

## 418b (30 Dec 2026): both dishes made and shown, waits for the owner's pick
Verdict: **COMPLETE WITH NOTES** for the pictures, the page layout (A2) is not started. Sample only, no game file changed, no gate, values same.
- **Owner's answers (buttons):** A2 = the FF15 page layout too, not only the picture · B2 = dish cut out on the gold card, no table · C1 = Gemini makes it new from the CC0 photo · D1 = 256 px wide at 1920 (the window may grow and cover shop + bench).
- Shown: r2-card.jpg (white bowl card 1, clay pot card 2, card 3 = today) + r2-dishes.jpg (big, 72 px, 36 px). Raw pictures raw-white.jpg / raw-pot.jpg; cut-outs white.png / pot.png in automon-scratch/s418-food.
- **Known flaw:** both handle tips of the clay pot are cut straight, the picture was too tight. If he picks the pot: make it again with "the whole pot including both handles fills only 75 percent of the width, wide blue margin on every side". The white bowl is whole.
- At 36 px the white bowl reads better (light rim on the dark plate); the pot's brown rim sinks into the plate.
- Realistic dish next to pixel creatures = a different hand on one screen; told to the owner, his call.
- **FF15 meal page not seen by Claude:** Game UI Database id 123 (42 screens) has none, interfaceingame has no FF15, one web search gave no layout. Id 1380 (Pocket Edition) not opened. Do not design it from memory: ask the owner for a screenshot. View only, never copy or trace it, never send it to Gemini.
- Layout change = the food offer page he already passed (gold cards 339zw R2 in PICKS.md): tell him again before changing it.
- Way that works: `python gen.py <white|pot> <reference> <empty folder>` (in the background, ~1 min, tries again only on 503) -> `cut.py raw out.png` -> `sheet.py` -> `mock.sh`. The second bowl used the first as its reference: same food in the same places. ~23k Gemini tokens each; first call = 503.
- PROVENANCE.csv line: only when a picture is picked. mock.gd draws card 3 at random, no pick of ours.
- Claude's own calls: ask = no steam in the picture (steam on a cut-out looks dirty, could move in the game later) · ask = 3 to 4 prawns with heads, half lime, coriander.

# 418a (history)
Verdict 418a (30 Dec 2026): **BLOCKED on the look** - the owner changed it to FF15 before any food picture existed. No game file changed, no gate, values same.
## Done
- Photo picked and downloaded (owner yes): "Tom Yum Goong Noodle Soup - Nok Nok Kitchen at The Cow 2024-03-28.jpg", Wikimedia Commons, Andy Li, CC0, 4032x3024, 3,506,148 bytes. Original: D:/GitHub/automon-scratch/s418-food/tomyum-src.jpg. Crop of the bowl: tomyum-cc0-crop.jpg (here).
- Card mock that works: mock.gd.txt + mock.sh (same files in s418-food). It runs the real game page of s339zzf/g and puts a picture on top of cards 1 and 2 while it runs; no game file changes; ~10 s. `bash D:/GitHub/automon-scratch/s418-food/mock.sh <tag> <picA> <picB> lin 256` -> s418-food/out/<tag>.png.
- r1-card-mock.jpg = that page with the plain photo as a stand-in. **The owner has not seen it.** The window grows from 251 to 367 units high and covers the lower part of the shop cards and the bench; the small icon is hidden on those two cards.
- Close-out 0c changed (owner B1): tests/ is never copied as a folder.
## Not used, for later
- A2 mango sticky rice: wordpress.org/photos/photo/54163ef36e (pbonahora, CC0, 2.3 MB). A3 ramen: commons File:Ramen_with_eggs.jpg (Douglas Paul Perkins, CC0, 3.1 MB). Not downloaded.
- rawpixel.com has a bot check: licence cannot be read there, skip it. Commons search that works: words + `haswbstatement:P275=Q6938433`.
## Traps
- Gemini pictures: both first calls failed, "image generation quota exceeded", reset after ~5 min (HTTP 429); ~23k tokens each were still used. Retry was stopped when the look changed: **no Gemini picture exists.** Make one first, then the second.
- For a cut-out ask for a flat blue #0000FF ground (food has no blue; green and magenta clash with herbs and chili).
- The mock log keeps old runs in the same file: read after the last "=== try".
## Claude's own calls
Picture width 256 px at 1920 wide = ask. Small icon hidden when the big picture is there = ask. Window grows = ask.
