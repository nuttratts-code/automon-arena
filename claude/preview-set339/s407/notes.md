# set 407 (24 Dec 2026, PC): battle screen, bottom team cards · picture mocks only · OPEN (round 2 = ideas for the whole bottom area)
Order: "หน้าร้านค้าโอเคแล้วเหลือเก็บดีเทลอีกนิด ต่อไปแก้หน้าต่อสู้ต่อ". Shop page = OK, its small details rest.
Picks round 1: **A1** Claude designs round by round (closes set 350, GPT plays + redesigns: never started) · **B1** only the team cards for now (detail panel, tags under the units, top-right corner not picked) · **C1** keep the cards, redo the inside (bigger picture inside the frame, numbers + buffs fill the card) · **D1** result window after the battle page is OK.
Base: fresh shot of D:/GitHub/automon-scratch/s339zzf/g (1920x1061), paused fight, statuses put on by the script. No game code or sample code touched.

## Finding: the cards and the detail panel fell back to an inside the owner had turned down
- battle_team.gd `IN299 = true` draws the r35w5 inside (heads breaking out, bare numbers). Owner, set 299 note 96: "the old inside is nicer" → r35w5 stayed only behind env S299IN=1. Later picks (notes 97, 99, 130, 131): head in a cut-corner frame, fire / bolt symbol + number, 2 rows of chips, armour moved to the HP bar.
- Likely how it came back: slot_cell's corner fix (note 341, r38a) used the same env name S299IN=1, and the shot command carried it; set 325 step 5 (04e4a4e6) baked the switches as they stood. Proven: the code + the picture with IN299 false = the picked look. Not proven: the exact bake command.
- Same switch on the detail panel: no skill text, no second page; "+1 อย่าง" printed over the third status line.
- Also in the card now: with 4-character armour both burn and shock vanish ("1.2K ·"); picture = hub icon for 12 creatures, whole body for 36, always form 1 even when form 3 fights.
- The set 403 review lists `_sym299`, `_area299` … as dead code: they are the owner's picked look, do NOT delete.

## Mocks (shot407.gd → mock407.py)
| Row | What |
|---|---|
| now | IN299 true |
| 0 | IN299 false = the picks of set 299 |
| 1 | face close-up ×2 of the form on the field, dark ground |
| 2 | the same on the shop card's tribe picture (Claude's advice) |
| 3 | whole body, dark ground |
s407-1-cards.png · s407-2-foe-side.png (ก picture left / ข foe cards turned round) · s407-3-panel.png · s407-full-B.png (whole screen, row 2).

Placement (px at 1920, card 168x57): picture 50x45, 6 from the edge, on the card's centre line · numbers 5 right of it · chips 20, 10 from the right edge · two rows = the picture's top and bottom edge, one row = the centre line · fallen = whole card grey and dark, not only the picture.
References: Triangle Strategy turn row (portrait cards along the bottom) for layout, our own shop card for feel. Not default: tribe picture as ground · cut-corner portrait · whole card goes out when a creature falls. Tells: 0 counted by Claude; design-critique skill not installed here = ไม่ได้ตรวจ.

## Open points for the build
- Close-up needs a face spot per picture (48 × 2 forms); the mock has 10 by hand. Build = list by Claude → sheet for the owner.
- ×2 is whole pixels only at 1920; other window sizes ไม่ได้ตรวจ.
- `_area299` has Thai written in the code → must move to ui_th / ui_en (game ships TH + EN).
- Four-digit burn / shock, more than 4 chips ("+N") not drawn in the mock.

Rebuild: shot407.gd (godot-run.sh, args: out folder) → `python -I mock407.py <out> <out>`.

## Round 2 = the next chat (407b): "คุณมีไอเดีย อย่างอื่นมั้ย ด้านล่างมันดูอึดอัดอะ ลองหาไอเดีย หรือข้อมูลมาหน่อย"
The owner answered round 1 with this order instead of picking: no look 0–3, no foe side, no panel choice is agreed. Not started (chat at 263k tokens).
What is there now, measured at 1920x1061: 12 plates of 168x57 in 2 rows (y 924–1043) + the detail panel (about 790 wide) = about 95 % of the width when a unit is picked; every plate has its own gold frame, most are empty, and armour repeats the shield under the unit.
Do: skill `ui-patterns` idea mode (library first: TFT = main reference, Triangle Strategy, Octopath, Underlords) → one web research pass on battle HUDs of auto-battlers → 2–3 ideas + a recommended one → one ChatGPT opinion on the real shot (workflow/chatgpt.md) → mocks on ground.png of shot407.gd → owner picks.
Starting ideas by Claude, NOT researched:
- **I1** no plates: one row of small heads per side, burn / shock / buffs as small badges on the head, only what is active.
- **I2** no team cards at all: burn / shock / buffs at the unit itself, bottom empty until a unit is tapped (this is C2 of round 1, passed over then; the units already carry tags + bars).
- **I3** heads up at the top beside the clock, bottom only for the detail panel.
- **I4** one calm band per side instead of 6 framed plates.
Ask first: may the cards go away completely · must burn / shock / buffs of all units be readable at the same time · does the detail panel stay at the bottom.
Still true for any idea: picture = the form on the field · fallen unit = out · numbers never vanish · the panel's skill text must come back · TH + EN.

## Round 2 done (407b, 24 Dec): research + 3 ideas + panel on the other side · pictures only, no game or sample code touched
Owner answers before the pictures: **A1** the cards may go completely if the picture looks good · **B2** burn, shock AND buffs of every unit readable without a tap · **C** (own words) detail panel "ทำเหมือนหน้าร้านค้า": tap a unit of one side → the panel opens on the opposite side.
Research (screens seen, → ui-patterns §1f): TFT mobile + Underlords have no team cards in a fight, states sit at the unit's bar, a unit list is a side panel you can fold; Slay the Spire = one icon row under the HP bar, shield at the bar's end. Measured on our screen: cards = 43 % of the bottom strip (y 920–1061), 77 % with the panel; 6 of 12 cards were empty in the test fight.
ChatGPT (gpt-6.3-astra, 7k tokens, once): picks the small heads (idea 2), the field is full already; new idea = heads in a column on each outer edge (not drawn: it covers the outermost units).

| Picture | What |
|---|---|
| s407b-0-compare.jpg | now / 1 / 2 / 3, lower half of the screen |
| s407b-1-none.jpg | 1 no cards: burn, shock, chips in one dark strip under the bars |
| s407b-2-heads.jpg | 2 one row of small heads per side on a thin line (**Claude's advice** with B2) |
| s407b-3-band.jpg | 3 one band per side, 3 × 2 cells, one frame |
| s407b-0-panel.jpg | ก own unit → panel right · ข foe → panel left (the shop's real panel) · ค low panel in the opposite bottom corner |

Placement at 1920: idea 2 head 54x48, step 118, line y 1006, numbers 4 px right of the head (one = head's centre, two = ±12), chips 20 px 8 under the line, margin 38 = the shop panel's margin. Own order = left to right as they stand. Idea 1 strip 24 high, 4 under the bars, centred on the bar.
Seen on the pictures: idea 1 strip covers the face of the unit in front (lion, knight) · panel ก / ข covers most of the other team (it hides 3–5 units), the front row's bars stay free · ค covers no unit but hides that side's heads while open.
References: Triangle Strategy turn row (layout) + TFT fight (feel). Not default: no frame at all · fallen = grey head stays in its place · states only when active. Tells: 0 counted by Claude; phone, English text, four-digit burn / shock, more than 4 chips = ไม่ได้ตรวจ.

### For the build (whichever idea)
- The shop panel blacks out the picture of a form 3 the player has not unlocked (Phoecock ★★★ as a foe = black shape) → must be off in a fight.
- It shows start values only: live HP, armour, burn / shock and the buffs in words are missing; price and ★ tabs have no use in a fight.
- `_panel_rect()` is fixed to the right half; the foe case needs the mirrored place (margin 38 left).
- Already in the game now: armour of 1000+ ("1.2K") is printed over the end of the HP bar.
- Heads need a face spot per picture (48 × 2 forms), as in round 1.
Rebuild: shot407b.gd (godot-run.sh, --resolution 1920x1061, args: out folder) + in0_pick.png of shot407.gd → `python -I mock407b.py <that folder> <out>`.

## Round 3 (407c, 24 Dec): idea 3 wide + live info in the shop panel · pictures only
Owner on round 2: "ลองแบบ 3 ตรงกลางเราไม่มีแล้ว ใช่มั้ย ลองขายไป แต่อย่าลืมสิ่งที่ตรงกลางทำได้แต่ในดีเทลยังไม่มีด้วย" (Claude reads "ขาย" as "ขยาย" = make it wider) + **E1** the shop's own panel on the opposite side, although it covers most of that team.
The old middle panel could do, the shop panel cannot yet: HP now / max with bar (orange under 30 %) · armour (white part of the bar + number) · cooldown now, with buffs, + running bar · burn on the unit per second · shock on the unit · every buff / debuff in words with % and time left · "ล้มแล้ว" for a fallen unit · the six values as they are NOW (the shop shows start values + added).

| Picture | What |
|---|---|
| s407c-0-bands.jpg | now / 3ก low band 66 / 3ข tall band 92 |
| s407c-1-band-low.jpg · s407c-2-band-tall.jpg | whole screen, nothing picked |
| s407c-0-panel.jpg | A ★ tabs kept (HP row runs into a three-line skill) · B HP + cooldown in the place of the ★ tabs (**Claude's advice**) |
| s407c-3-panel-own.jpg · s407c-4-panel-foe.jpg | whole screen with 3ข + B, own / foe unit picked |

Placement at 1920: two bands 908 wide, 28 apart in the middle, 38 from the edges, bottom y 1043 · 6 cells of 149, left to right as the units stand · 3ข: face ×3 64x78, lines (burn, shock, chips) 25 apart, centred on the band · 3ก: face ×2 46x52, chips right behind their own numbers · picked = light cell with a white cut-corner line · fallen = grey face in its place.
Panel B: HP | cooldown side by side in the old tab row, states at the bottom of the skill box in rows of two, 26 apart, thin line above. Price off. Room checked with the second longest skill (120 letters; longest = 132, PT-7).
Open for the build: 5+ effects ("+N" on the band, rows of two in the panel) · worn-food box of own units needs the same place · four-digit burn / shock on the band · armour far above HP squeezes the green part to a sliver (same rule as the old panel) · phone, English, live stat values, fallen unit's panel = ไม่ได้ตรวจ.
Rebuild: shot407c.gd → `python -I mock407c.py <folder> <out>` (uses the first part of mock407b.py).

## Round 4 = the next chat (407d): owner's order after round 3, NOT started (chat at 306k tokens)
Owner, word for word: "แถบทีมไม่เอาละ ย้ายไปไว้บนตัวละครให้หมด ถ้าเป็นพวกบัฟดีบัฟ เอาไว้ติดด้านล่างของหลอดคูลดาว ส่วนไฟ ใช้เป็นคำว่า เผา / ช็อต ด้านมุมขวา คนละบรรทัดกัน"
Claude reads it as: no team band at all (ideas 2 and 3 are out, back to idea 1) · buff / debuff chips touch the underside of the cooldown bar · burn and shock = the WORDS เผา / ช็อต, one line each, at the right corner · nothing at the bottom of the screen. Still standing: burn, shock and buffs of every unit readable without a tap (B2) · shop panel on the opposite side with the live info of the old middle panel (E1).
Ask first (chat rule set 299), then pictures, then the owner says when it goes into the sample:
1. "มุมขวา" = right of the HP + cooldown bars (Claude's guess: two lines beside the two bars) or the creature's upper right corner?
2. The number behind the word ("เผา 120" / "ช็อต 48")? Claude's guess: yes, both number and colour (red-orange / yellow).
3. The armour shield + number sits at the right end of the HP bar today = the same spot → where does it go (left end of the bar as in Slay the Spire = Claude's advice)?
4. ★ tabs of the panel in a fight: owner did not answer; Claude's advice = B, HP + cooldown in their place (s407c-0-panel.jpg).
Measured at 1920: bars 102 wide; back row bars start 190 apart at the closest (341 / 531 / 721; foes 1097 / 1287 / 1478) = 88 px free on the right of a bar, "เผา 120" at 18 px is about 62 · chips 20 px in a row of 4 = 86 wide, fits under the bar · the back row's bars end at y 696, the front unit's head starts at about 690 when it stands in the same column (knight, lion) → a chip row there covers the top 20 px of that head: show it, smaller chips (16) or drawn behind the front unit are the two ways out · a stat tag row of 4 is 163 wide.
English words: Burn / Shock (texts go to ui_th / ui_en). Units at the screen's edge: check the right side.
Start: mock407b.py `idea1()` + `panel()` of mock407c.py on the shots of shot407c.gd (run it again, ~15 s).

## Round 4 done (407d, 24 Dec): everything at the units · pictures only
Owner's answers: **number behind the mark = yes** · **armour stays at the right end of the HP bar** · asked to see what the shop panel lacks first (→ s407d-0-missing.jpg, not answered yet). Then, after the words were shown (s407d-0-corner.jpg): "ตีช่องตัวละครเป็นสีเหลี่ยมก่อน เพราะความสูงต่ำ มันไม่เท่ากัน และเอาคำว่า เผาช็อตออกไปใช้สัญลักเดิม ตำแหน่งที่อยุ่คือ เริ่มจากด้านมุมบนซ็าย สูงสุดคือขอบบน ของ และขอบ หลังสุดของตัวละครนั้นๆ ฝ้ายตรงก็ตรงข้่ามกัน"
**Rule now:** box = the creature's own picture without empty edge · old symbols (flame, bolt) + number, NO words เผา / ช็อต · first row at the box's top edge, block at the BACK edge (own = left, foe = right, mirrored) · burn above shock, 24 apart, symbol 20, number mono 19 · chips 20 px touch the cooldown bar's underside, centred like the tags · no team cards / bands.

| Picture | What |
|---|---|
| s407d-0-marks.jpg | boxes drawn / **H1** marks start in the corner, inside the box (Claude's reading of the order + advice) / **H2** behind the back edge, outside |
| s407d-0-stack.jpg | back unit over front unit: **J1** chips 20 · **J2** back row chips 16 · **J3** back row's tags + bars + chips 20 px up (advice) |
| s407d-1-inside.jpg · s407d-2-outside.jpg | whole screen H1 / H2 |
| s407d-0-missing.jpg | shop panel against the old middle panel: HP now, armour now, cooldown now + time to the next hit, 6 values now, burn / shock, buffs in words = missing |

Seen: H2 puts the rhino's marks on the bull's head and the bull's next to the lion's face (reads as theirs) · H1 covers a wing / the cannon · with J1 / J2 the front lion's flame covers the armour number of the crab behind it, J3 nearly clears it (J3 covers the back row's own feet; a few stray pixels at the lion = mock only).
Open questions for the owner: H1 / H2 · J1 / J2 / J3 · panel G1 six live things, HP + cooldown in the place of the ★ tabs (advice) / G2 keep the tabs, panel ~40 px taller.
Build: box per form = union over all idle frames, else the marks jump with the idle · mirror for foes · 4-digit numbers, 5+ chips, phone, English = ไม่ได้ตรวจ. design-critique count not done.
Rebuild: shot407d.gd with --resolution 1920x1061 (~15 s; the window can open at 1600x900 without it) → `python -I mock407d.py <d folder> <shot407.gd folder> <out> ask|mock`.

## Round 5 done (407e, 24 Dec): marks half outside, chips under them, bars up to the foot line · pictures only
Owner's answers to round 4: H = "เอาครึ่งทางให้ สัญลักกับตัวเลขแรกอยุ่นอกกรอบจะยังทับอยุ่มั้ย" · J = none of J1-J3: "บัฟย้ายไปต่อบรรทัดด้านล่าง ของเผาช้อต และขยับทั้งเซทด้านล่างขึ้นให้ขอบล่างของหลอดเลือดเท่ากับเส้นเท้าตัวละคร" · **G (panel) = parked until this part is done** (s407d-0-missing.jpg, G1 / G2 still open).
**Rule now:** symbol + first digit stand outside the box's back edge (33 px), the rest inside · chips 20 px = the next line under burn / shock (pitch 24), first chip right under the symbols · tags + bars of every unit 14 px up: HP bar's lower edge = the row's foot line (the line the game already places the bar from: shadow middle + 0.40; real toes lie 2-8 px around it), cooldown bar just under it.

| Picture | What |
|---|---|
| s407e-0-chips.jpg | round 4 / **K1** all chips in one line / **K2** two per line (advice) |
| s407e-0-foe.jpg | foe side: **M1** symbol first, half the symbol on the box, numbers outside (advice) / **M2** mirrored: number first, symbol at the outer end |
| s407e-0-foot.jpg | bars before / after with the foot line drawn |
| s407e-1-line.jpg · s407e-2-pair.jpg | whole screen K1 + M1 / K2 + M1 |

Measured (share of the mark's pixels on its own creature, mean of 9 units): H1 33 % (cannon 83, WN-8 69) · H2 0 % · **half 2 %** (worst WN-8 10) · chips K1 9 % (WN-8 34) · K2 6 % (foe cannon 22). Marks and chips on tags / bars / other creatures: 0 %.
Claude's own addition, told to the owner: a short body with 4 chips (foe cannon, box 88 px high) would push its chips onto its own tags → the whole block starts higher, just enough (K1 12 px, K2 33 px above the box). Only that unit in this shot.
Seen: the rhino's marks stand 5 px behind the bull's face (box to box), the rhino's own body starts further right at that height · tags now cover the lower third of the foe cannon.
Not checked (ไม่ได้ตรวจ): box as union over the idle frames · 4-digit burn, 5+ chips · unit with chips but no burn / shock (rule meant: chips move up to the first line) · foes / own at other forms and in attack step · phone · English · design-critique (skill not in this chat). Tells ✓ 0 new (positions only).
Build: `_bar_rect` + `_feet_bars` `low.y + 4.0` → `low.y - HP_H` (also battle_view.gd R8J_BAR) · tags hang on the bar.
Rebuild: shot407e.gd (godot-run.sh, --resolution 1920x1061, args: out folder, ~10 s; bars + tags come as their own layer tm_k / tm_w) → `python -I mock407e.py <that folder> <out>`.

## Round 6 done (407e, 24 Dec): the owner's picks in one picture · pictures only
Picks: **K1** "เอาบรรทัดเดียว และให้ขอบซ้ายของบัฟ เท่ากับขอบไฟ" · **M2** foes fully mirrored (number first, symbol at the outer end, chips from the outer end inwards).
Rule: chips' outer edge = the flame's own edge (the flame fills 4..16 of its 20 px cell → chips 4 px in from the cell; same line also when only a bolt is there; the bolt keeps its place under the flame's middle) · one line, pitch 21 · the rest = round 5.
Pictures: s407e-4-full.jpg (screen) · s407e-4-zoom.jpg (own) · s407e-4-zoom-foe.jpg (foe). Checked on the pixels: own chip left = flame left, foe chip right = flame right, every unit; marks + chips on tags / other creatures / other marks = 0 %.
Seen: 4 chips in one line lie on the own body: WN-8 38 %, HL-1 23 %, foe cannon 61 % (its block is raised 12 px, short body). Not checked: the same list as round 5.
**Owner after this round:** one more move, see "Round 7" (the panel waits until this part is OK). Was: is this part OK → then the panel: draw G1 and G2 as pictures on this screen (only the list of missing things exists so far).
Rebuild: as round 5 (mock407e.py writes both rounds).

## Round 7 done (407f, 24 Dec): symbol outside, all digits inside · pictures only · waits for the owner's OK
Pictures: s407f-0-compare.jpg (round 6 / round 7 + dashed box edge) · s407f-1-full.jpg · s407f-1-zoom.jpg (own) · s407f-1-zoom-foe.jpg (foe) · s407f-2-lion.jpg (the one clash). Rebuild: `python -I mock407f.py <shot folder> <out>` (~5 s, prints the checks).
Checked on the pixels: 13 of 13 numbers stand wholly inside the box edge, 13 of 13 symbols wholly outside (only the dark outline sits on the edge) · on other creatures / other marks = 0 %.
On the own body now, digits / chips (round 6 in brackets): WN-8 39 / 52 % (14 / 38) · foe cannon PL-5 43 / 74 % (16 / 61) · PL-4 37 / 46 % (0 / 19) · HL-1 0 / 35 % (0 / 23) · own cannon PL-5 30 / 2 % (5 / 0) · PL-7 14 / 0 % · SF-3 1 / 3 % · HL-8, PL-1 0 / 0 %.
New clash: foe PL-1's "36" touches the "K" of the "1.2K" shield number of PL-5 in front of it (12 px, 3 % of the digits). 8 px lower for that block clears it by 2 px (drawn, asked, not decided).
**Owner:** back row = OK as drawn. Front row: "ตีเส้นแบ่ง ตรงกลางระหว่างบนล่าง และให้ไฟแถวล่างเริ่มจากเส้นนั้นแทน จะได้ไม่ไปกินแถวบน" → round 8.

## Round 8 done (407f, 24 Dec): front row starts at the middle line · pictures only · waits for the owner's OK
Rule: back row (upper on the screen) = round 7, starts at the box's top edge (+ the raise for short bodies). Front row = first line starts at LINE = middle of the free gap between the back row's bars / shield numbers (end y 685) and the front row's tags (start y 838) = 762 at 1920x1061. The same line for every front-row unit, own and foe. The line itself is a guide, not drawn in the game (Claude's reading, told). Middle of the two foot lines would be 771: then flame + bolt + chips run 2 px into the own tags; at 762 they end at 831.
Pictures: s407f-3-compare.jpg (dashed line) · s407f-3-full.jpg · s407f-3-zoom.jpg · s407f-3-zoom-foe.jpg. Same script.
Checked: front row marks + chips on tags / other creatures / other marks = 0 % → the "36" on "1.2K" clash is gone (s407f-2-lion.jpg = old). On the own body now, digits / chips: HL-8 52 / 40 % (0 / 0 in round 7) · own cannon PL-5 73 / 5 % · PL-1 92 / 0 % (on its tail).
**Owner:** "เส้นกลางใช้เส้นสีแดงที่ผมวาดแทน ถ้าตัวไหนเตี้ยกว่าเส้นกลางนี้ให้ยึดเส้นตัวเอง" (red line drawn on s407f-3-compare.jpg) → round 9 replaces the 762 line.

## Round 9 done (407f, 24 Dec): the owner's red line · pictures only · waits for the owner's OK
Rule: front row starts at max(red line, the round 7 start = own box top) · red line = y 694 at 1920x1061 (measured on the owner's picture, ± 1 px) = 9 px under the lowest end of the back row's bars / shield numbers (685) = back row's foot line + 19. Guide only, not drawn in the game. Back row = round 7.
Front row here: HL-8 (box top 655) and PL-1 (671) start on the line · own PL-5 (749), HL-5 (736), PL-2 (716) are shorter → own top.
Pictures: s407f-4-compare.jpg (old line dashed / red line) · s407f-4-full.jpg · s407f-4-zoom.jpg · s407f-4-zoom-foe.jpg. Same script.
Checked: front row marks + chips on tags / other creatures / other marks = 0 %. On the own body, digits / chips: HL-8 0 / 37 % · PL-1 0 / 0 % · own PL-5 30 / 2 %.
Not checked: moving creatures (idle, attack step), other screen sizes.
**Owner:** no word against round 9, new order → round 10.

## Round 10 done (407f, 24 Dec): 5+ stat tags + shield number · pictures only · waits for the owner (N1 / N2, OK for rounds 9 + 10)
Order: "ตัวละครที่เตี้ย ถ้ามีค่าพลังเยอะจนเพิ่มแถวสอง ให้ขยับด้านบนของไฟขึ้นไปบรรทัดนึง" + shield number narrower, first digit inside the shield, the next ones pushed out.
- **Tag rows = the OLD rule (owner: "ไปดูกฎเก่า"):** set 326 G1 / 342zl, `shop_card.chip_rows`, ROW_N 4: tags 1-4 on the row at the bar, 5+ on the row ABOVE, each row centred. Shop + board use it; the fight does not yet (`battle_team._place_chips` = one long row) → port it there. Row step in the fight = tag height + the 1 unit gap = 21 px (Claude's call, told).
- Marks: same "raise" rule as before, counted from the upper tag row → the foe cannon's block goes up exactly 21 px (starts y 554, was 575), marks on tags 0 px. Tall bodies with room do not move.
- **Shield number: B1 picked** = every length the same rule. Two samples: **N1** (recommended) first digit in the middle of the shield, next digit from the shield's edge, the dot right behind the first digit · **N2** first digit against the shield's right edge, digits closest together. Shield stays where it is.
Pictures: s407f-5-two-rows.jpg · s407f-5-shield.jpg (old / N1 / N2) · s407f-5-full.jpg (rounds 9 + 10, N1). Script: mock407g.py (runs mock407f.py first).
Not checked: moving creatures, other screen sizes, 6-7 tags, a shield number of 100-999 on its own picture.
Next: the owner's pick → the panel G1 / G2 (below).

## Round 11 done (407g, 24 Dec): one outline width, shield number + violet mark off · pictures only · waits for the owner (E1-E3, F1 / F2)
Owner's answers to round 10: shield number = "เอาออกไปก่อน" (neither N1 nor N2) · rounds 9 + 10 = "ปรับให้มันเข้ากันหน่อย ไฟ ช็อต โล บางของหนาขอบบางมั่วไปหมด" · ◆ 3 (RuneMark, battle.gd 633) = "เอาออก" · panel too tall = question skipped, NOT decided (D1 grow down = Claude's advice, D2 up hits the food button, D3 same height).
Cause (measured, Claude's own mock script): dark outline = symbol 1 px · its digits 3 px · chips 0 · shield 2 px, its digits 1 px. Stat tags' frame = 1 px.
**New rule:** the same outline on symbol, digits, chips (and the shield, should it come back). **E1** 1 px · **E2** 2 px (advice: digits readable on grass and on a body, shield still a shield) · **E3** 3 px (shield number hides the shield). Chips' pitch = 20 + outline. Places = rounds 9 + 10, the owner said nothing against them.
**Shield number off:** the shield symbol goes with it (Claude's reading, told). Then nothing on the field shows armour: ARM299 also switched the white part of the HP bar off. **F1** nothing · **F2** the white part back (the look before set 299; 1,250 armour squeezes the green to a fifth). Not picked.
Pictures: s407g-0-edges.jpg · s407g-0-armour.jpg · s407g-1-full.jpg (E2 + F1) · s407g-1-zoom.jpg · s407g-1-zoom-foe.jpg.
Checked on the pixels, E1 E2 E3, 9 units with marks: marks + chips on tags / bars / other creatures / other marks = 0 px. Not checked: moving creatures, other screen sizes, phone, English.
Build: one shared outline constant for `_dicon` (now 0.5 unit), `_vs299(3)` and the chips · `ARM299` false gives F2 · RuneMark label out of `_place_runes` (slot_runes stays, the panel reads it).
Rebuild: shot407h.gd (= shot407e.gd, RuneMark hidden, + tb_k / tb_w = bars without shields; godot-run.sh, --resolution 1920x1061, 12 s) → `python -I mock407h.py <that folder> <out>` (~10 s).
**Owner after round 11:** **E1 picked** (1 px on everything) · F1 / F2 = "ผมให้เอาออกตอนไหนนะ" → the owner did NOT mean to take the shield off; Claude read "เอาออกไปก่อน" wrong. The shield is back in; what "เอาออกไปก่อน" meant is asked with s407g-2-shield.jpg (E1 edge): **S1** all digits outside the shield · **S2** = N1 · **S3** = N2 · **S4** shield without a number. F1 / F2 are void. The full pictures s407g-1-* still show E2 without shields → draw again after the answer.
Next: the owner's pick → the panel G1 / G2 (below). For the panel: the shop's panel already has a worn-food box, own units only; fullest case (skill 3 lines + burn, shock, 4 chips) just fits today's height, 3 foods need ~110 px more, the ★ tabs of G2 ~40 px more.

## Round 12 = the next chat (407h): shield number, NOT started (chat at 232k tokens)
Owner, word for word, after S1-S4: "เลขโล่เอางี้ ให้อยุ่กึ่งกลางเหมือนเดิม 3 หลักแรก  แต่ถ้าเกิน 3 ค่า เช่น 1234 ให้ 4 อยุ่ดันออกไป"
Claude reads it as: none of S1-S4. The first 3 digits stand centred on the shield, as in the game today (the row "เดิม" of s407f-5-shield.jpg) · a 4th digit goes on to the right, outside the shield, and the first 3 do NOT move for it (1234 → "123" on the shield, "4" behind it). 1, 2 and 3 digits = centred. Outline = E1 (1 px on shield and digits).
Ask first (rule set 299), Claude did not ask because of the token limit:
1. The game shortens 1,000+ to "1.2K" today (`R_num`). With this rule: the whole number 1234 (Claude's reading of the owner's example), or keep "1.2K" with the K pushed out?
2. 10,000+ (5 digits): both extra digits pushed out, or short from there ("12K" fits the 3 places)?
Do: `bars11(how=…)` in mock407h.py, new mode 'three': `pos` of digit k = shield middle - 1.5 * ADV + k * ADV for 4+ digits; fewer = centred by their own count. 3 digits are ~32 px wide, the shield 27 → they stick out ~3 px on both sides, the left one onto the HP bar's end. Look at 7 / 70 / 125 / 1234.
Shot to reuse if it still exists: `C:/Users/nuttr/AppData/Local/Temp/claude/s/865579131784/scratchpad/h` (else shot407h.gd, 12 s).
Then: the whole screen again with E1 + shields (s407g-1-* still show E2 without shields) → the panel G1 / G2 on that screen, both as full pictures and side by side. Ask with it: panel taller than today when it is full (D1 down = Claude's advice / D2 up / D3 same height, skipped by the owner).
Rounds 9 + 10 (places, red line, two tag rows): the owner said nothing against them, never a plain "ผ่าน".

## Round 12 done (407h, 24 Dec): shield number, first 3 characters centred, the 4th to the right · pictures only · waits for the owner's OK
Owner's picks: 1,000-9,999 = **A2 "1.2K"** (short, as the game does today) · 10,000+ = **B1 "12K"**. So `short_num` stays as it is, only the places change.
Rule: characters 1-3 are centred on the shield as one group, character 4 goes on to the right and the first 3 do not move for it. 7 / 70 / 125 / 12K / 1K = centred · 1.2K = "1.2" centred, K behind it, wholly outside the shield. The dot's cell is 5 px, not a full digit (10.8), else "1.2" is as wide as "125" with a hole in it (Claude's call, told). Outline E1 = 1 px on shield, number, marks, chips.
Measured at 1920x1061: the shield you see is 19 px wide (the 27 in the round 12 order was the picture with its empty edge) · 3 digits = 32 px → 6-7 px out on each side, the left digit on the HP bar's end.
Pictures: s407h-0-number.jpg (7 / 70 / 125 / 1.2K / 12K) · s407h-1-full.jpg (whole screen, E1 + shields, no violet mark; foe PL-4 set to 125 to show 3 digits) · s407h-1-zoom.jpg · s407h-1-zoom-foe.jpg.
Checked on the pixels, 9 units: marks + chips on shields / tags / bars / other creatures = 0 px. Seen: with 3+ stat tags the shield covers the lowest 6 px of the last tag, the same as in the game today (asked, not decided). Not checked: moving creatures, other screen sizes, phone.
Rebuild: `python -I mock407i.py <folder of shot407h.gd> <out>` (~15 s).
Build: battle_team.gd `_arm299` / `_vs299` = draw by character, not one centred string.
Next, on the owner's OK: the panel G1 / G2 on this screen (order in "Round 12 = the next chat").

**Owner after round 12:** "ผ่าน" → the field (places, red line, tag rows, E1, shield number) is OK.

## Round 13 done (407h, 24 Dec): the panel in a fight = the shop's panel with two pages · pictures only · waits for the owner
Owner, word for word (instead of answering height / food box): "เอาแทปดาว ออก ใส้เลือด คูลดาวนแทน · ค่าพลัง ก็ทำให้ของร้านขยับตามไม่ได้หรอ · เผา ช้อต / บัฟ ให้มุมล่าง มีเครื่องหมายกดเปิดไปได้ เพื่อไปดู แทนตำแหน่ง ช่องสกิล และ เอาแทปดาวกลับมาแทน เลือดในนี้นี้ ส่วนค่าพลังอยุ่ที่เดิม" → G1 / G2 are both replaced:
- **Page 1:** HP + armour + cooldown bars in the place of the ★ tabs · skill box as in the shop · a mark in the box's lower right corner turns the page.
- **Page 2:** ★ tabs back in the place of the bars · burn / shock / buffs in whole words in the place of the skill, one per line, 32 apart, 6 lines fit · the same corner turns back.
- **Stat cells** stay where they are on both pages and show the value NOW with the shop's own green "(+n)".
- Panel height = the shop's: with two pages everything fits, so the height question and D1-D3 are gone; the worn-food box stays as in the shop (Claude's reading, told).
Pictures: s407i-0-panel.jpg (own + foe, both pages) · s407i-0-mark.jpg (**M1** arrow · **M2** count + arrow · **M3** flame, bolt, buff symbol + arrow = advice, drawn in the panels: shows without a press if anything is on, dim when not) · s407i-1-page1.jpg · s407i-2-page2.jpg (whole screen).
Rebuild: `python -I mock407j.py <folder of shot407d.gd> <out>` (~40 s; run shot407d.gd again if the shots are gone).
**Asked, not answered:** ① M1-M3 · ② a press on another ★ on page 2: **S1** (advice) that star's values + its skill in the box, a press on the unit's own ★ brings the states back · **S2** only the values change · ③ burn / shock digits of the units behind the panel shine through it (see "48" beside คูลดาวน์, foe picture): **T1** (advice) hide the marks under an open panel · **T2** leave.
Claude's own calls (`ask`): corner = right · gold line on the mark (frame rule 339ze) · one state per line · "(+16)" = an example, 80 + 20 %; the real number comes from the fight.
Not drawn / not checked: worn-food box with 1-3 foods, 7+ states, stun with time left, a fallen unit, values going down (colour?), English, phone, moving bars.

## Round 14 done (407i, 24 Dec): last pictures of the fight panel + the food button, shop page too · pictures only · waits for the owner's OK
Owner's picks: **M3** · **S1** · **T1** · worse values = **B1** red, by good / bad and not by the sign (HP (-80) and cooldown (+1.2) both red) · fallen = **C1** empty bar "HP 0/160", "ล้มแล้ว" in the place of คูลดาวน์, card picture dark as on the field, skill still there · nothing on the unit = **D1** page 2 shows that star's skill, the mark's symbols dim.
Food, word for word: "อาหารแก้หน้า ร้านค้าด้วย ให้มีปุ่มดูอาหารฝั่งมุมล่าง ซ้าย กดไปดูได้ ใช้ทั้งช่องสกิลดูอาหาร เรียง 3 แถวก็ได้ถ้าใส่พอ ถ้าเลยอีกก็ให้เลื่อลงไปด้านล่าง ได้ไปเลย" → the shop's worn-food box goes away on BOTH pages; a button (cloche + count) in the skill box's lower left corner opens the food over the whole skill box, 3 rows, 4+ = scroll.
Why: with 3 foods the shop's own box leaves the skill 83 of 227 px, text in the smallest font and cut at the edge (a flaw in the sample's shop today, detail_panel.gd ~620-646).
Claude's own calls (told): one row = picture 32 px + name + what it does (runeDesc of labels.json) · open = the button becomes the arrow back · the button is there wherever a skill is shown, not on the state list (the 6th line needs the place) · foes have no button ("อาหารศัตรู" plate stays) · T1 hides everything of the field under the panel: digits, chips, stat tags, bars, shield numbers; creatures stay faint.
Measured: all 129 skill texts (43 x 3 stars) at the normal font end at 140 px or higher in the skill box, the buttons start at 187 → no text meets a button (Thai, 1920x1061). 6 states fit on page 2. 3 foods = 146 of 171 px.
Values that can get worse in a fight, as found in battle.gd: max HP (maxHpCut), cooldown (cdSlowPct, boss cdSlow).
Pictures: s407k-0-own.jpg (page 1, page 2, other star, food) · s407k-0-cases.jpg (worse values, 6 foods, fallen 1 + 2) · s407k-0-foe.jpg · s407k-0-shop.jpg · whole screens s407k-1-own / 2-foe / 3-fallen / 4-shop.jpg.
Rebuild (~35 s): shot407k.gd with run.sh of s339zzf, `th 1920x1061 <tag> <shots> X4 D1 X6` → `python -I mock407i.py <shots> <tmp>` → `python -I mock407k.py <shots> <tmp> <out>`.
Not drawn / not checked: 7+ states, stun with time left, a food text of two lines, English, phone, moving bars, the press itself. Food names + pictures = the runes of today (set 346 renames them).
Build (on the owner's order, sample first): detail_panel.gd = food button + scroll list for shop and fight, `_val` red by good / bad · battle.gd / battle_team.gd = open that panel instead of the old one, two pages, marks clipped under it, tags + shield number of rounds 9-12.

## Round 15 order (407j): the panel's upper part goes up
Owner on a crop of the shop panel's top (s407k-owner-top.png), word for word: "ขยับพื้นที่ด้านบน ขึ้นให้หาเส้นขอบบนหน่อยด้านล่างจะได้เหลือเยอะๆ". Nothing said about the rest of round 14 → not a "ผ่าน"; ask once with the new pictures.
Claude reads it as: card, stat cells and the bars / star tabs go up together towards the top border, the panel keeps its size, all the room won goes to the skill box. Shop and fight = the same panel → both.
Measured on s407k-4-shop.jpg (1920x1061, y): panel's top line 287 · gem badge 266-307 · star picture 313 (yellow 318) · card's top line 331 · heart 357 · skill box 582-809. The stars stand ~18 px above the card, so they are the limit: 18 px up = 8 px of air under the line (Claude's advice), 26 = the stars touch it. Badge (x 1580-1622) stands between the card (ends 1560) and nothing else; after 18 px the heart is 32 px under it.
18 px → skill box 227 → 245 high: 7 states instead of 6.
Ask first (rule set 299): how far, **V1** 18 px (advice) · **V2** about 24 px, stars almost on the line. Everything else is clear.
Do: mocks first. In the shot script set `dp._top` smaller after `_build` is not possible (it is set inside, detail_panel.gd:543 `_top = 7.0 + rise`; card, column, tabs and skill box all follow from it, the bottom stays) → shift the layers in mock407k.py (cut the panel layer at the skill box's top edge, everything above and inside the frame goes up, the skill box is drawn 18 px taller), or a scratch copy of the sample with that one line changed (truer; s339zzf/g itself stays untouched).
Then the four sheets + whole screens again as s407l-*.
Verdict of round 14: COMPLETE WITH NOTES (pictures). Claude's own calls, all `ask`: food row = picture + name + effect · button only where a skill is shown · foes without the button · T1 hides tags and bars too · "3 แถว" read as one food per line.

## Round 15 done (407j, 24 Dec): the panel's upper part 18 px up, shop + fight · pictures only · waits for the owner's OK
Owner's pick: **V1** = 18 px (in the paste-message). Card, stat cells, bars / star tabs and the skill text up together, panel size and bottom unchanged.
Measured (1920x1061): every part moved 18 px, icons and numbers alike (own, worse, fallen, other star) · stars' dark outline 5 px under the panel's line, yellow 10 px (the 8 px of the plan was counted to the picture's edge) · skill box 227 → 245 px · food window 171 → 189.
**Trap for the build:** a smaller `_top` alone moves the numbers 20 px and the icons 18 (Controls are floored to whole UI units, 18 px = 8.14 units). Hang everything between fill and frame on one Node2D at -18 screen px (`_lift` in shot407l.gd, the StatShift trick) and make the skill box plate 18 px taller; `sk_top` in `_g` / `_fit` must follow.
Changed with it: 4+ foods = the list still ends after 171 px, under the 4th name; with the full 189 px the cut ran through a text line.
Pictures: s407l-0-compare.jpg (round 14 | 15, fight + shop) · s407l-0-own / -cases / -foe / -shop.jpg · whole screens s407l-1-own / 2-foe / 3-fallen / 4-shop.jpg.
Rebuild (~35 s): shot407l.gd with run.sh of s339zzf and env UP=18, `th 1920x1061 <tag> <shots> X4 D1 X6` → `python -I mock407i.py <shots> <tmp>` → `python -I mock407l.py <shots> <tmp> <out>`.
Not drawn / not checked: 7 states (room by arithmetic only), English, phone, 1600x900, the design critique (its skill was not in this chat). The rest = round 14's list.
Rounds 14 + 15 = **OK** (owner 24 Dec: "ผ่าน"), with the food button + list, foes without the button, worse values red and the fallen look. Verdict: COMPLETE WITH NOTES (pictures); the calls listed under round 14 = `kept`; 4+ foods end at 171 px = told in the notes only, `ask`.

## Round 16 = the next chat (407k): build in the Godot SAMPLE + a thorough bug test, NOT started (chat at 185k tokens)
Owner, word for word: "ผ่าน เอาเข้าตัวอย่าง Godot เลย และเทสบัคให้ละเอียดด้วย เทสลองใส่ค่าให้มาก บัฟมากสุด ทุกอย่าง มากสุดไรงี้ ว่าเจอไรแปลกๆ มั้ย"
Scope: sample only = D:/GitHub/automon-scratch/s339zzf/g, patch **p19.py** after s406/p18.py (backup of the touched files first, s342h/g and godot/ stay untouched, no merge, no game values).
**Build:** ① field = rounds 5-12 (marks half outside, chips under them, stat tags 5+, one outline, shield number 1.2K / 12K, no violet mark, no team cards / bands) ② panel in a fight = the shop's panel, two pages (M3 S1 T1), foes on the left ③ food button + list, shop page too, the worn-food box goes ④ upper part 18 px up (Node2D, see the trap above) ⑤ red by good / bad ⑥ fallen. Files: detail_panel.gd · battle.gd · battle_team.gd. Also from "Open points" / "For the build": Thai text inside `_area299` → ui_th / ui_en · a form 3 the player has not unlocked must not be black in a fight.
**Test (the owner asked for thorough, so the short check of ui-preview 5c ⑪ does not apply this time):** two levels of values: (A) the highest a real run can reach, (B) far above it.
- numbers: HP / attack / burn / shock / heal / shield at 0, 999, 1,250, 12,500, 999,999 · cooldown 0.1 and 99 · bonus (+n) of 4+ digits beside the value · decimals.
- all states at once = **13** (7 buffs + 3 debuffs of battle_team.gd BUFF_KEYS / DEBUFF_KEYS + stun with time + burn + shock): page 2 holds 7 → see the open question; chips on the field, stat tags, shield number together, short and tall bodies, front row against back row, all 12 units at once.
- food 0 / 1 / 3 / 6 / all, long text of two lines, scroll to the end.
- panel: every character x 3 stars x both pages (43 x 3), every corner button, own → foe → fallen in quick taps, open while the unit falls / is summoned / a state ends, pause, speed, the fight ends with the panel open, fight → shop → fight.
- TH + EN, 1920x1061 · 1600x900 · 1366x768 (phone stays skipped). `click.sh` (s339zzh) once at the end. Script errors and warnings in every log = 0.
Report: each odd thing = crop + cause + in-build or older. Then open the Godot editor on the sample for the owner.
**Ask first (rule set 299):** 13 states on page 2: **W1** scroll like the food list (advice) · **W2** two columns. Bugs found: **X1** fix what the new build causes, only report older ones (advice) · **X2** report all, fix nothing before a yes. More than 4 chips on the field: **Y1** 4 + "+N" (advice) · **Y2** a second line.

**407k (24 Dec): answered W1 X1 Y1, helper + English words = A1 B1. Only read and planned (242k tokens), NO sample file changed → build16.md (plan in 3 steps + code map + measured values), start there.**

## Round 16 result (407l, 24 Dec): BUILT in the sample + bug test, waits for the owner's play test
Sample = D:/GitHub/automon-scratch/s339zzf/g. Scripts = `p19/` here (work folder automon-scratch/s407): `patch.sh` = p19a.py (field) then p19b.py (panel, takes panel407.gd); both start from their own backups (`*.bak-s407` = before set 407, `*.bak-s407b` = after p19a), so they can be run again. Files of the game touched: battle_team.gd · battle.gd · battle_view.gd · detail_panel.gd · app.gd · ui_th.json · ui_en.json · new hole407.gdshader (port = 8 files). `automon-scratch/s407/base` = the sample before set 407 (for before / after runs).
**Test (all by script, real mouse events):** 48 characters x 3 stars x own / foe x pages 1 + 2 + star tabs, level A (highest of a real run) and B (999,999, 13 states, 53 foods) = no text outside the panel or under a button, TH and EN 1920x1061; 1600x900 + 1366x768 = one character. Live fights: 160 quick taps, 3 units falling with the panel open, summon x2, pause, speed, end of the fight, replay, fight → shop → fight, bosses of rounds 5 / 10 / 20 = 0 broken checks, 0 script errors. `click.sh` 216/216 (TH). Unit tests: ui + project 43/43; save, stage, shop golden fail the same way before set 407.
**Found and fixed (all from the new build):** ① a line or chip cut at the edge of a scrolling list → lists rest on whole rows ② a boss was not known as a boss (the unit carries no mark) → `_boss_of` ③ boss rules ran down into the button row → they scroll ④ a state with the same text as the last one shown did not come up (`_skey`) ⑤ food count of 2 digits touched the frame ⑥ the ring stayed on another unit after a tap on the body beside its slot ⑦ the panel opened again on the food list → page 1.
**Older, NOT fixed (X1), report to the owner:** boss rules are size 5 in the shop too (≈ 11 px) · English: food names + texts, skill texts, "no skill", the replay label, boss names stay Thai · 7 stat tags with long numbers touch the neighbour in the back row (≈ 10 px at level A, ≈ 25 px at B; needs all 7 stats at once) · 6 script errors in the headless ui test (`get_tree()` null in detail_panel.open) · golden save / stage / shop · list in build16.md.
**Frame cost (one run each, same PC, 12 units, ms per frame before → after):** no states 6.9 → 6.4 · all 13 states 9.9 → 11.4 · + panel open 10.7 → 14.5.
**ไม่ได้ตรวจ:** golden battle test (does not end within its 200 s limit here; its files are unchanged) · web export · phone · `click.sh` in EN.
**Claude's own calls (`ask`):** wheel = one row per notch · food button 10 px wider from 10 foods · boss rules scroll at the shop's size 5 · closing the panel = page 1 next time · numbers in a fight get smaller, then K · red cooldown when slower. The English words = list sent in chat, `ask`.

## Round 17 result (407m, 24 Dec): the owner's play-test fixes, BUILT in the sample, waits for the owner's play test
Owner's picks: tribe column **both sides** (A2), closed like the shop (B1), buffs above burn / shock on the field AND on page 2 (D1) · "บัฟเผ่า เอาออกไป เพราะมีแถบเผ่าอยุ่แล้ว" = a tribe's buff is never a chip on a creature nor a line on page 2.
Patch = `p19/p19c.py` + `p19/tribe_col.gd`, after p19b (own backups `*.bak-s407m`; `patch.sh [root]` runs all three again, checked on a copy = the same files). Files: battle_team.gd · battle.gd · stage3d.gd · detail_panel.gd · popups.gd · app.gd · new tribe_col.gd (port = these + the 8 of round 16).
| Owner's point | Cause (proved) | Fix |
|---|---|---|
| edge of the numbers thinner than the symbol's | symbol = 8 stamps of 1 px, number = the font's outline, half hidden under the digit | numbers use the same 8 stamps (`EDGE8`): burn, shock, "+N", shield |
| 8 not in the middle of the shield | centred by the font's ascent - descent, which holds the Thai fallback font's (0.79 UI too high at size 8) | centred by the digit's own ink (`DIG_MID`) on the drawn shield |
| fallen ones stay bright | `flash` of a skill ends in LIT over the dark colour: 6 of 19 in 3 fights; two skills in one picture = two flashes | one flash at a time, killed by `set_down` |
| fallen ones move | `_process` had no check: 19 of 19 | the picture it fell in stays, a revived one moves again |
| steel 2 shows nothing | only wind + bolt are stats with a chip; steel, fire, spirit, fiend had no place at all (the buff itself works) | tribe columns; the wind / bolt part is taken off the chips (`_tribe_part`) |
**Test:** same 3 fights + 1 more, 25 fallen = 0 bright, 0 moving (before 6 / 19) · l407.gd now checks this and the columns in every frame: quick taps, replay, fight → shop → fight, bosses 5 / 10 / 20, summon = 0 broken checks, 0 script errors · m407.gd (real taps on both columns, row → table, panel each side) TH 1920x1061, 1737x960, 1366x768 + EN 1920x1061 = all ok.
**ไม่ได้ตรวจ:** frame cost · `click.sh` (once before the port) · unit tests · phone · web export.
**Claude's own calls (`ask`):** the open panel stands 11 px over the column of its side → that column is off while the panel is open · tap a row = the tribe's table, the fight goes on behind it, no "back" / "highlight" buttons there · number in the column counts foods that add to a tribe (5 creatures + food = 6) · no buffs → burn / shock move up to the first line · the page button shows buff, burn, shock in the new order · own column's count = the shop's order of tribes.
**Older, found now, NOT changed (report):** the SHOP's column does not count such a food (`prep.gd` count_tribes without `tribeExtra`), so shop 5 (step 4) and fight 6 (step 6) can differ for the same team.
Pictures: s407n-1-full.jpg · s407n-2-before-after.jpg · s407n-3-tribes.jpg.

## Round 18 result (407n, 24 Dec): second play-test fixes, BUILT in the sample, waits for the owner's play test
Owner's picks (after trial pictures of 10 / 16 / 22 px): upper row **A3 = 16 px down** · shield **S1** = under the stat tags · shock before burn **B1** = field + the fight's panel, NOT the stat tags · shop column **A1** = counts like the fight.
Patch = `p19/p19d.py`, after p19c (own backups `*.bak-s407n`; `patch.sh [root]` runs all four again, checked on a copy = the same files). Files: battle_team.gd · detail_panel.gd · app.gd · battle.gd · tribe_col.gd · prep.gd (NEW in the port list) · popups.gd.
| Owner's point | Cause (proved) | Fix |
|---|---|---|
| tags of the upper row cover the faces | tags stand on the feet (HL-1: body ends y 672, tags start 646 at 1920x1061); the shop has them under the feet | `BACK_DN` 16: tags + HP + cooldown bar of the upper row lower, both sides; the owner's red line (round 9) goes down the same 16 px · a boss on several cells does not move |
| shield covers the last stat tag | it was centred on the HP bar, its top reached over the tag | starts at the HP bar's top edge (~4 px lower) |
| burn above shock | order of `_row1` (round 5) | shock first: field, page 2, page button |
| shop column lower than the fight | shop counted creatures only | one count for all: `app.tribe_counts` / `board_tribes` (built team + foods) → shop column, tribe table, both fight columns |
**Found while fixing:** 407m's FIGHT column missed the "blood" foods (D1-D6, a creature gets one more tribe): only the tribe flag (T8) was added. Fixed by the same count. The bonus itself was always right.
**Test:** n407t.gd: tribes, 8 teams (flag, blood, both, two flags, flag of a tribe not there, same creature twice, empty): shop = table = fight = step of the real fight, 0 wrong · all 48 characters in all places (95 units), shield numbers 7 to 999K: 0 shields on a tag, TH 1920x1061 + EN 1366x768 · bosses 5 / 10 / 15 / 20 seen · l407.gd taps / loop / boss / summon = 0 broken checks · m407.gd EN = all ok · 0 script errors. The count takes ~1 ms per shop redraw.
**ไม่ได้ตรวจ:** frame cost · `click.sh` (once before the port) · unit tests · phone · web export.
**Seen, not changed (`ask`):** a tall creature in the front row (big lion, foe side) is touched on its head by the upper row's HP bar, more than before (s407o-3-tall.jpg) · A3 leaves the toes of the lowest creatures under the tags (up to 14 px) · ui_en.json has no `no_skill` → the panel shows "ไม่มีสกิล" in English (→ 339zzo) · the flag picker still says how many stand "on the board" (creatures only, true as worded).
Pictures: s407o-1-before-after.jpg · s407o-1-row.jpg (10 / 16 / 22 px) · s407o-2-shield.jpg (S1 / S2) · s407o-2-tribe.jpg · s407o-3-tall.jpg. Trial shots: o407n.gd (the owner's own team).

## Round 19 result (407o, 24 Dec): all tall creatures side by side · pictures only, sample untouched · answered = round 20
Owner on the 407n play test: **passed**. English words + older point B = later, with 339zzo. A, C, D of the older list = not now. (Pasted message was the old 407m one; the owner confirmed 407o.)
**Order:** "ลองเอาตัวสูงๆทั้งหมดมาวางดูหน่อย" (after A1 leave 16 px / A2 10 px).
**Measured** (t407o.gd, trial copy, 1920x1061 TH): 48 creatures x 1 star / 3 stars x 3 columns x 2 sides = 576 places; the highest solid pixel of all idle pictures over the columns of the upper row's bar and shield, against their lower edge (bar with its edge = 18 px high).
| | touches at 16 px (now) | at 10 px | at 0 (before 407n) |
|---|---|---|---|
| 1 star (form 1; 2 stars = the same picture) | 12 of 48 (4 by more than 18 px) | 9 (2) | 5 (1) |
| 3 stars (form 3) | **48 of 48** (44 by more than 18 px), median 44 px, worst 97 | 46 (43) | 44 (35) |
- Setting 10 moves the bars 7 px, not 6 (whole UI units: 3 UI = 6.6 px).
- 1 star, worst first: Ultistaga 50 (glowing antlers), Ifrira 30, Lunabear 19 (its staff), Mantimmor 19 (tail), Onithunda 16, Shamonba 15, Vulturiest 13, Windragon 12, Pufferbomb 10, Axoloty 6, Craler 4, Log-Log 1.
- 3 stars, worst first: Ifrira 97, Onithunda 96, Windragon 89, Swaerow 83, Snaitle 76, Jellight 73. Least: Spidlood 0, Bhameleon 3, Steerhino 10.
- The outer column of the front row has no bar over it = always free. Own and foe side the same.
**So:** 16 or 10 does not decide it; the form 3 pictures reach over the whole gap between the rows (they also cover the lower body of the creature behind).
**Ideas told to the owner, not drawn, not checked:** upper row's tags + bars over the heads of the upper row · whole upper row ~45 px higher (clears about half of form 3; shop uses the same places = check).
Traps: SF-6 blows itself up at the start of a fight (no bar) → its picture is taken before the first ms · info_<first>.json is overwritten when a list with the same first name is shot again.
Pictures: s407p-1-star1.jpg (12) · s407p-2-full1.jpg, s407p-2-full3.jpg (whole field, 16 over 10) · s407p-3-star3-a.jpg, s407p-4-star3-b.jpg (all 48, worst first) · s407p-5-zoom.jpg (x3). Script: t407o.gd (needs a copy with `static var BACK_DN` and `next_foe` reading the meta "foe407").
**ไม่ได้ตรวจ:** creatures in an attack step or a skill · other window sizes · bosses in the front row.

## Round 20 (407p order): guide line on the hub page "ปรับขนาด" · DONE in round 21 (its 157 px = 140 px on the hub)
Owner, instead of picking A1-A4 of round 19 (with a shot of the hub's size page, ทุกตัว, ภาพใหญ่, row เหล็กกล้า ร่าง 3): "ไปเขียนเส้นขอบล่างของตัวด้านบนไว้ที่หน้านี้หน่อย เดะผมไปปรับบน Hub เพิ่มเอา".
**Reading:** on every strip of the size page one line at the height where the upper row's things end in the fight; the owner then makes the creatures smaller by hand until their heads stay under it. So the bars stay at 16 px (A1 for the sample), the sizes change = the owner's own work, Claude changes no size.
**Numbers (measured, 1920x1061; strip units of sizes.js are the same px, `SZ_COL` comment):** feet line of the front row y 858 (median of all 48, 856-860) · lower edge of the upper row's HP + cooldown bar with its edge y 701 → line = **157 px above the ground line** · lower edge of the shield number y 705 → 153 px.
**Where:** tools/asset-hub/sizes.js, the strip's draw function, beside `g.fillRect(0, st.up, W, 2)` (the shared ground line) → the same at `st.up - 157`. README §"Size page" + test tests/e2e_sizes.py.
**Unsure = ask before the edit:** line at the bar (157) or at the shield (153) · on ร่าง 1 rows too, or only ร่าง 3 · in front of the creatures or behind them · also in the view "ดูในสนาม 6 ตัว" and in ภาพเล็ก · how it looks (colour, a short label) · the outer column of the front row has no bar over it, so a creature that stands only there could stay tall.
**Watch:** the hub at 127.0.0.1:5177 runs from the home folder, the owner's live hub.json is changed and not committed: test on a test copy (README "Testing on a test copy"), never reload or open their tab, tell them to press F5 when it is in. Code = branch + gate before main. A size set here also moves the shop's creatures (same `scale` / `scale3`).
**After the owner's sizes:** "ส่งค่าเข้า Godot" → copy unit_shadows.json into the sample → t407o.gd `m 3 0 48` again (list of those still touching). Trial copy with the two test switches: C:/Users/nuttr/AppData/Local/Temp/claude/s/426313207873/scratchpad/g (else make it new, see round 19).

## Round 21 result (407p, 25 Dec): guide line on the hub size page, IN MAIN · the owner resizes next
**Round 20's number was wrong for the hub:** 157 px is right on the fight's screen, but the hub's k is made for the BOARD CENTRE (`stage3d.gd wpp()`), and the front row stands nearer the camera → the fight draws it **1.118 x larger** than the strip (612 measured places of t407o, 1.1175-1.1200). 157 / 1.118 = **140 strip px**. Proof: a line at 140 with all idle frames gives the fight's own list at 1 star (11 of 11 that touch the bar); at 157 it named only 2.
**Owner's picks:** A1 line at 140 (after seeing 157 / 140 / the fight side by side: s407p-6-line.png) · B1 one line only, no tick per creature for the idle frames · from the order: both forms, in front of the creatures, "ทุกตัว" big + small view, not in the 6-slot view · upper row's bars stay 16 px.
**Built:** sizes.js `SZ_BAR` 140, pink #ff4fd8 with a dark upper edge, lower edge of the pink = the limit; README "Guide line"; e2e_sizes.py +2 checks.
**Claude's own calls (`ask`):** pink colour · no label on the line · thickness 3 px (big) / 5 px (small view).
**Over the line today (still):** 10 of 48 ร่าง 1 (Snaitle, Ifrira, Onithunda, Windragon, Craler, Lunabear, Ultistaga, Shamonba, Vulturiest, Mantimmor) · 46 of 48 ร่าง 3 (all but Bhameleon, Spidlood).
**The page shows the first idle frame; these heads rise more while idling (hub px):** ร่าง 1: Pufferbomb 10, Jellight / Xpirit / Lunabear / Anglerer / Wholy / Bhameleon 8, Axoloty 6, Shamonba 4, Mantimmor 3 · ร่าง 3: Pufferbomb / Swaerow / Wholy / Jellight 8, Anglerer 7, Volcanmole / Metehawk / Foxlash / Onithunda / Pangofan / Wildsel / Windtoise / Log-Log / Lunabear / Bhameleon / Mantimmor / Vulturiest / Barvier / Ottsmith / Spidlood 4, Shieldoat 3.
**Next (after the owner's sizes):** the owner presses "ส่งค่าเข้า Godot" → copy unit_shadows.json into the newest sample (the button fills s342h/g, not s339zzf/g) → t407o.gd `m 3 0 48` + `m 1 0 48` again = list of those still touching. A size set here also moves the shop's creatures.
**ไม่ได้ตรวจ:** a fight with changed sizes (none changed yet) · other window sizes.

## Round 22 result (407q, 25 Dec): the owner's new sizes are IN the sample s339zzf/g · pick answered = A1 → round 23
**Order:** "ผมปรับขนาดตัวละครใหม่ลองเอาเข้ามาใหม่ หน่อย". Hub rev 5354 (saved 15:56). The button "ส่งค่าเข้า Godot" was NOT pressed (repo unit_shadows.json still 21 Dec) → values made from a copy of hub.json (`HUB_ROOT=<copy> server.mjs --export`) and copied into the sample only; repo file and s342h/g untouched. Backup: `data/unit_shadows.json.bak-s407q`. Pictures: export_pics.py on a copy = no file differs. `s393_check` 96 / 96.
**Changed:** ร่าง 1: 22 sizes (13 up, 9 down) · ร่าง 3: 43 sizes, all down · feet point of ร่าง 3 Ifrira, Onithunda, Windragon moved up in the picture (= they stand lower).
**Measured again** (t407o.gd `m`, trial copy, 576 places, 1920x1061 TH; worst place per creature, bar or shield):
| | touching before → now | by more than 18 px |
|---|---|---|
| 1 star | 12 → 11 of 48 | 4 → 1 (Mantimmor 19) |
| 3 stars | 48 → 48 of 48 | 44 → 41 · worst 97 → 71 |
- 1 star now: Mantimmor 19, Ifrira 18, Onithunda 16, Ultistaga 16, Lunabear 15, Windragon 12, Pufferbomb 10, Shamonba 7, Axoloty 6, Crowash 3 (new, it grew), Vulturiest 0.2. Free now: Craler, Log-Log.
- 3 stars now, worst first: Swaerow 71 (wing tip), Crabomb 49, Owleaper 47, Snaitle 45, Jellight 43, Wholy 42, Windtoise 41, Xpirit 40, Foxlash 40, Ultistaga 39. Ifrira 97 → 19, Onithunda 96 → 33, Windragon 89 → 26.
**Found: the ground cuts what lies under the feet point.** Ifrira ร่าง 3: 7.4 picture px lie under the new feet point → the front half of its fire ring is cut off flat, shop + fight (s407q-7-ring.jpg). Proof: same values with `use_z_clip_scale` / `z_clip_scale` 0.96 in `stage3d.gd unit_mat()` (drawn nearer the camera, same place on the screen) = whole ring. Next most px under the feet: Onithunda 5.1, Spidlood 4.9, Crabomb 3.6, Cowterry 3.5.
**Asked (not built):** A1 = fix it in the sample for all creatures · A2 = leave. **Watch for A1:** a summoned creature comes up OUT of the ground (set 406) = it needs that cut → only for creatures standing still; flowers in front of the front row must stay in front; the cast shadow uses its own shader.
**Seen, not changed:** the hub's `SAMPLE` in server.mjs still points at s342h/g, so the owner's button does not reach the newest sample (tools/ code = branch + gate).
**ไม่ได้ตรวจ:** creatures in an attack step or a skill · other window sizes · bosses · `click.sh` (once before the port).
Scripts: t407q.gd (= t407o.gd, 16 px only, + a shop shot for names starting with "full"). Pictures: s407q-1-star3 · 2-star1 · 3-shop · 4-star3-a · 5-star3-b (all 48, worst first) · 6-star1-touch · 7-ring.

## Round 23 (407r, 25 Dec): the ground must not cut a standing creature = DONE in the sample, result below
**Owner's order (pick A1 of round 22):** "แก้ให้ทุกตัว / แก้ในฉากตัวอย่างให้ทุกตัวที่ยืนนิ่ง คงท่าโผล่จากพื้นไว้" = in the sample s339zzf/g only · all creatures, both forms, shop + fight · only while they stand still · a creature coming up out of the ground keeps the cut as today. This is the yes for the edit.
**Cause (proved in round 22):** `stage3d.gd` puts the feet point on the ground, picture px under it lie below the plaza and fail the depth test. Trial that worked: in `unit_mat()` `m.use_z_clip_scale = true` + `m.z_clip_scale = 0.96` (s407q-7-ring.jpg, right column). The trial was set for ALL sprites all the time and looked at in one fight + one shop shot, so it is not the finished fix.
**Do:** 1. find what makes a creature rise (set 406 summon light, `_follow()` comment; vfx / battle scripts) → switch the setting off while it rises, on again when it stands. 2. `unit_mat()` is swapped for ShaderMaterials (stage3d.gd ~1082 and ~1102: picked / merge line) and used in battle_team.gd ~1099 → the cut must not come back while those are on. 3. `.bak-s407r` of each file first, patch script beside p19 for the port list.
**Check:** t407q.gd full3 + all 24 of r3_* (Ifrira 7.4 px under the feet, Onithunda 5.1, Spidlood 4.9, Crabomb 3.6, Cowterry 3.5) · a summon, frame by frame = same as before · flowers / grass in front of the front row still in front · front row still in front of the upper row · cast shadows unchanged · hover / pick / merge in the shop. Then before/after shots + the editor open.
**Trial copies are gone:** make them again (copy s339zzf/g, ~8 s): `static var BACK_DN` in battle_team.gd, first line of `app.next_foe()` = `if has_meta("foe407"): return get_meta("foe407")`; run.sh of s339zzf; at most 6 Godots at once (8 gave fork errors).
**If the owner resizes again:** copy hub.json + godot/data/game.json into `<T>/art/hub` + `<T>/godot/data`, `HUB_ROOT=<T> node tools/asset-hub/server.mjs --export`, copy the result to s339zzf/g/data (backup first), t407o.gd `m`.

## Round 23 result (407r, 25 Dec): built in the sample s339zzf/g · owner's look = open
**How:** every creature is drawn 5 % nearer to the camera (`NEAR := 0.95` in stage3d.gd, engine z_clip_scale / Z_CLIP_SCALE): same place and size on the screen, only the depth changes. ONE share for all, so who stands in front of whom stays (a share per creature was tried and dropped: up to 1.2 world units apart, a lunging one could land behind its neighbour).
**The only place a creature comes up out of the ground** = summon_fx.gd style 3 (shop). There it is off until it stands (0.6 s), then comes on within 0.1 s. A creature summoned inside a fight just stands there (no rise).
**Also carried along:** white line of the picked one (shop + fight), merge line, white flash copy, orb + sparks of the merge light (they were hidden by the nearer creature in the first try; now as before, and still cut by the ground). Style 1 (light pillar) is not used by the game and was not adapted.
**Patch:** p20/p20.py (after p19a-d; backups `*.bak-s407r`; 5 files: stage3d.gd, battle_team.gd, summon_fx.gd, unit_outline.gdshader, merge_line_3d.gdshader) = goes on the port list.
**Checked** (t407r.gd, 1920x1061 TH, the same frozen picture off / on): all 48 creatures x form 1 + 3 x shop + fight, both sides, 576 places: 141 changed, only in the lowest 29 % of the picture, 1 px outside a creature's box · worst need 0.9534 (Ifrira form 3) = NEAR is enough for all 96 pictures · rise: 0 px changed up to 0.58 s (Ifrira, Spidlood, Guarilla) · merge light, white line, merge line: nothing changed above the ground line · sample booted once after the patch, no script error.
**Seen:** the lower half of the HP bar is see-through, so feet that are no longer cut show a little through it (Ifrira's ring most). The dark red strip under Ifrira's ring is in the owner's own picture. Not changed.
**ไม่ได้ตรวจ:** bosses · other window sizes (the shop camera's height was read only at 1920x1061) · a creature in an attack step · mouse hover / drag by hand · `click.sh` (once before the port).
**When the owner resizes in the hub:** run t407r.gd `l` on a trial copy; FAIL = lower NEAR.
Scripts: t407r.gd (modes l, s, b, u, p in its head). Pictures: s407r-1-before-after · 2-rise · 3-shop. Trial copy + shots: automon-scratch/s407r (1.5 GB, Claude's own, can go when the round is OK).

## Round 24 (407t, 25 Dec): the fight panel opens on the states, the skill is on page 2 · built in the sample s339zzf/g · owner's look = open
Owner, word for word (on a shot of the fight panel): "สลับหน้านี้หน่อย ให้เแิดมาครั้งแรก เจอพวกเผา ช็อตเลย และย้ายสกิลไปอยุ่หน้าถัดไปแทน".
Owner's picks: **A1** page 1 = HP + cooldown bars + burn / shock / buffs, page 2 = star tabs + skill · **B1** nothing on the unit = "ไม่มีสถานะ" / "No effects" (replaces round 14 D1 "show the skill") · **C2** corner button = the arrow alone on both pages (replaces M3, the lit bolt / flame) · **D1** food button on both pages.
**How:** patch p21/p21.py (after p20; one file, detail_panel.gd, backup `*.bak-s407t`) = goes on the port list. The words use the text key `g_b_none` that was there already, placed and coloured like "no skill". The shop's panel has no pages: unchanged. A press on a star stays on page 2 and shows that star's skill; back on page 1 = the unit as it stands there.
**Checked** (g407.gd, 1920x1061, real mouse events): TH 4 / 4_p / 4_1 / 4_pf / 7 / 7_p / 5 / 0 / shop / shopfood, EN 4 / 4_p / 7 · no script error. Pictures: s407t-0-pages.jpg · s407t-1-cases.jpg (`python -I p21/sheet407t.py <shots> <out>`).
**407u (owner: "ขยับให้ชิดขึ้น · ลดระยะบรรทัดเฉพาะตอนมีปุ่มอาหาร ยังเห็นครบ 6 บรรทัด"):** state lines 30 px apart instead of 32, only when the food button is there (in p21.py too). Measured, last flame pixel to the button's top line: 5 → 14 px, TH and EN; a unit without food keeps 32. All 13 states + food (first view): 6 whole lines, scroll bar, clear of the button. Picture: s407u-0-lines.jpg (p21/sheet407u.py).
**Seen:** more than 6 states = the list scrolls and shock / burn stand last (407m D1: buffs first), so they are below the edge then.
**ไม่ได้ตรวจ:** bosses · scrolling the 7+ list by hand · other window sizes · `click.sh` (once before the port) · design critique and tell count (parts only changed pages, nothing new drawn).

## Round 25 (407v, 25 Dec): the shield gets its own line in the state list · built in the sample s339zzf/g · owner's look = open
Owner, word for word (on a crop of the shield + "70" at the HP bar's end): "เพิ่มคำอธบายจุดนี้หน่อย ให้มันเป็นแบบเผากับช็อตอะ".
Owner's picks: **A1** "กันดาเมจได้ {n}" / "Blocks {n} damage" · **B3** the shield on top, the rest as before (buffs, shock, burn). Question C (keep the number at the HP bar?) was skipped → left as it was, not a pick.
**How:** patch p22/p22.py (after p21; detail_panel.gd + ui_th.json + ui_en.json, backups `*.bak-s407v`) = goes on the port list. New text key `st_armoron`. Symbol, size, line step = the burn / shock lines; blue = the shield's blue at the HP bar. A unit with only a shield shows this line instead of "ไม่มีสถานะ".
**Checked** (p19/g407.gd, 1920x1061, real mouse events): TH 4 / 1 / 7 / 8 / 11, EN 4 / 1 / 11 · no script error. Picture: s407v-0-shield.jpg (p22/sheet407v.py).
**Seen:** shield + 4 buffs + shock + burn = 7 lines, so burn is below the edge until the list is scrolled (it was the 6th and visible before).
**ไม่ได้ตรวจ:** bosses · the line while the number falls in a running fight · other window sizes · `click.sh` · design critique and tell count (one line added in the list's own style).

## Round 26 order (407w, 25 Dec): DONE, result below
Owner after 407v, word for word (on a crop of the panel's HP line, s407w-owner.png = "HP 861/861 … shield 70"): "เอาไปใว้บรรทัดเดียวกับเลือด แทนที่เดิมไปเลยได้มั้ยนะ".
Claude's reading (not confirmed): the words of 407v's new line go up on the HP line, in the place of the shield + "70"; the line on top of the state list goes away again (so burn is back in the first 6 lines).
**Measured on s407v-0-shield.jpg (1920x1061):** HP bar 251 px wide. "HP 861/861" 105 + shield 24 + "กันดาเมจได้ 70" 112 = 241 → fits with ~10 px left. A 4-digit HP or shield does not fit in Thai. "Blocks 70 damage" 151 → English is ~29 px too wide even here.
**Ask first:** 1. is the reading right (line in the list goes away)? 2. what when it does not fit: shorter words (e.g. "กัน 70" / "Blocks 70") everywhere = Claude's advice, one look for every unit · or smaller text · or HP and cooldown lines of other widths (moves the cooldown bar).
**Do:** detail_panel.gd `_draw_vitals()` (shield part) + take the "armor" line out of `_rows()`; new patch p23 after p22; shots p19/g407.gd th 4,1,11 + en 4,11 and one unit with 4-digit HP + shield; PICKS.md line "Detail panel" (407v A1 B3) changes with it.

## Round 26 result (407w, 25 Dec): shield words on the HP line · built in the sample s339zzf/g · owner's look = open
Owner's picks: **A1** the shield line leaves the state list (replaces 407v B3) · **B3** full words, HP part wider, cooldown part narrower (Claude had advised short words).
**How:** patch p23/p23.py (after p22; detail_panel.gd, backup `*.bak-s407w`) = goes on the port list. Shield symbol + "กันดาเมจได้ {n}" / "Blocks {n} damage" ends at the HP bar's right end, number blue, words white (as in 407v). Claude's own call, told to the owner: cooldown part = 180 px, HP part = the rest (322), were 251 each; the SAME for every unit, shield or not, so the bars never jump when a shield comes or goes. Too long anyway → HP in short form (4.6K), as before.
**Checked** (p23/g407w.gd = g407.gd with 4888 HP + shield 888 on unit 8; 1920x1061, real mouse events): TH 4 / 1 / 8 / 11 / 5, EN 4 / 8 / 11 · no script error. EN with a 4-digit HP and a 3-digit shield still fits. Unit 4: all 6 states visible again, no scroll bar. Picture: s407w-0-hpline.jpg (p23/sheet407w.py).
**Seen:** a unit with only a shield shows "ไม่มีสถานะ" in the list (told before the pick).
**ไม่ได้ตรวจ:** bosses · the number falling in a running fight · other window sizes · `click.sh` · design critique and tell count.

## Round 27 (407x, 25 Dec): position test, big / small creatures x lowest / highest numbers · NO sample file changed · order for A1 = open
**Order:** "ลองเทสเล่นหลายๆแบบหน่อย ตัวใหญ่ตัวเล็ก ตัวเลข max min … เน้นดูตำแหน่งที่เราปรับกันไปทั้งหมดว่ามีจุดไหนแปลกๆ มั้ย", then "ขอดูตัวอย่าง a1 หน่อย" (not started: chat over 200k).
**How:** x/pos407.gd, started by x/one.sh <small|big|backbig|frontbig|boss> (~20 s each, own APPDATA; its folder paths = the old chat's scratchpad, change them first). The foe team comes from a subclass made in the script, the sample is not touched. 18 shots, 1920x1061 TH: 4 teams x min (all 1) / real (round 20's highest) / over (999,999) + boss rounds 5, 10, 15 x min / over. 0 script errors.
**Found:**
- **A. Off the right edge:** HL-3 form 3, foe, front row, outermost column: body box ends at ~1915 of 1920 px, so the burn / shock symbols (they stand 22 px outside the box) and part of the first chip are gone, at every number. Only the creatures of these teams were tried, not all 48. Cause = `_marks_of` in battle_team.gd puts x at the box edge and never looks at the window edge.
  - **A1 (Claude advised, owner asked to SEE it):** when the block would leave the window, move the whole block (chips + numbers + symbols) inwards until it fits; all others stay. A2: smaller size in the hub.
- **B. Stat tags of the upper row overlap the neighbour's:** 8 px at "real" ("32" reads "3"), 34 px at 999,999; only with 4 wide tags in the lower tag row on neighbours, all high at once = rare. B1 (advised): row too wide → 3 tags per row. B2: leave. Owner has NOT answered B.
- **C. (look, no fix proposed)** foe front row, wide creatures side by side: the burn / shock block lies on the back of the next creature (24x70 px), may read as that one's number.
- **D. Bosses:** round 5 (B5) = plain green plate, the sample's unit_shadows.json has only B1 and B6. The boss name floats on the ground at several cells (rounds 5 and 10): cause NOT known.
**Clean:** nothing on the tribe column, no shield number or bar hit, no marks on their own tags.
**ไม่ได้ตรวจ:** other window sizes · EN · attack steps · the detail panel with these teams · all 48 at the edge.
Pictures: s407x-0-zoom.jpg (A + B) · s407x-1-big.jpg · s407x-2-small-boss.jpg.
**Next (A1 sample) = DONE, round 28:** trial first, sample file only after the owner's OK: all 48 x form 1 + 3 at both outer front cells (left edge too, own side) → list who leaves the window · then before / after picture of A1 for HL-3 and the worst others, min and real numbers, zoom x2.

## Round 28 result (407y, 25 Dec): A1 shown from a TRIAL copy · sample file NOT changed · owner's OK = open
**Trial copy:** D:/GitHub/automon-scratch/s407y/g (copy of s339zzf/g; the only change = y/a1-trial.diff, 2 lines of A1 in `_marks_of` + a trial switch and a record, both to be left out of the sample).
**A1:** the block needs 23 px outside the body's back edge (20 px symbol + gap + dark edge). x is limited so that these 23 px stay inside the window; the whole block (chips, numbers, symbols) moves together.
**All 48 x form 1 + 3, outer front cell, both sides, min / real numbers (y/rows.csv, 1920x1061 TH):** 3 leave the window, all form 3, the same on both sides and at every number: **HL-3 18 px · WN-2 12 px · SF-5 7 px**. Form 1: nobody. Next closest = PT-1 form 3 with 1 px left. With A1: nobody leaves, exactly these 3 change.
SF-6 dies in the first moment of a fight, so it was not measured in one: worked out from its picture (same sum gives the other 94 cases within 0.1 px) → about 20 px left at form 3, stays inside.
**ไม่ได้ตรวจ:** other window sizes · EN · during attack steps · bosses.
Trap: `_rects` in y/pos407y.gd repeats the OLD sums, so its "OFF … marks" lines for a1 are false; the ROW lines read what was drawn.
Run: y/one.sh <name> all <from> <to> (4 windows of 12 creatures = ~50 s) · y/one.sh <name> pic HL-3:3. A new fight needs `app.start_new_run` first.
Pictures: s407y-1-HL-3-foe.jpg · s407y-2-HL-3-own.jpg · s407y-3-WN-2-foe.jpg · s407y-4-SF-5-foe.jpg.
**Owner's first answers:** A and B were read as "the creatures move" (they do not, only numbers / tags) · then "the upper row still overlaps, can it be fixed?" = B → B1 built in the trial copy. C + D not answered: C taken as C1 (leave).
**B1 in the trial copy** (`_rows407y`, switch `b1_407y`): a creature whose widest tag row is wider than the distance to the next cell gets 3 tags per row. Two teams (form 1 small, form 3 big), 7 tags each: "real" 8 px overlap → 0 · 999,999: 34 px → 3 px · lowest numbers unchanged (2 rows). Lower line at "real": only its middle/narrow cells checked by eye, stays 2 rows. Price: 7 tags = 3 rows, ~20 px more of the body covered (small form 1: up to the chin). Rows may change during a fight when a value grows wide. Pictures: s407y-5-B1-small.jpg · s407y-6-B1-big.jpg. Run: y/one.sh <name> row small|big.
**D cause found (code + count):** battle_view.gd `_place_cells` writes the boss's name (label "BossTag") on every cell of the boss except the first = left from the old card screen (step 7c). Round 5: 6 cells = 5 names, round 10: 2 cells = 1 name, as in the picture. Fix (needs the owner's yes) = do not make the labels.
**Next:** round 29.

## Round 29 order (owner after seeing B1, 25 Dec): NOT started (chat over 200k) · sample file s339zzf/g still NOT changed
**Order (word for word):** "เองงี้งั้นให้เช็คก่อนว่าจะซ้อนกันกับตัวอื่นมั้ย ถ้าซ้อนค่อยเด้งไปใช้แบบ 3 แถว และเพิ่มนี่ถ้าในสนามต่อสู้จะไม่เห็นค่าลดคูลดวาน จะเห็นแค่ในร้านค้า กับเลือด"
**Claude's reading, to be confirmed first (set 299):**
1. B: go to 3 tags per row only when the tags would really overlap ANOTHER creature's tags. The trial now switches on the row's width against the cell distance, also with nobody beside it → change `_rows407y` to a real check against the neighbours of the same side and line (4-per-row boxes of both, so the test does not depend on its own result and does not flicker).
2. No cooldown tag (hourglass, `_place_chips`, set 347 r8l) on the creatures in the fight; the shop keeps it. Changes an earlier pick of the owner (r8l: cooldown right after attack). Then at most 6 tags = with 3 per row only 2 rows, so B1's third row is gone.
**Unsure, ask:** (a) "ค่าลดคูลดาวน์" = the hourglass tag (3.4), or a buff chip? (b) "กับเลือด" = the HP number also only in the shop, or the fight shows only the bars (HP + cooldown bar)? The fight has no HP number now. (c) "3 แถว" = 3 tags per row, or 3 rows? (d) the fight's detail panel: does it keep the cooldown? (e) only one of two overlapping creatures switches, or both?
**Still without a yes:** A1 (block inside the window) · D (remove the floating boss names) into the sample file. C = left as it is (Claude's assumption, owner did not answer).
**Claude's own calls (ask):** the whole block moves to exactly the window edge, no margin · B1 compares with the cell distance (replaced by point 1).
**Do:** questions → trial copy s407y/g → y/one.sh (row small|big; add a team with gaps between the creatures) → before / after x2 → owner's OK → s339zzf/g, patch p24.

## Round 29 result (407z, 25 Dec): owner OK · IN the sample s339zzf/g as p24
**Owner's answers (buttons):** A1 the fight shows only the HP bar, no HP number (as now) · B1 the fight's detail panel keeps the cooldown · C1 both creatures switch · D1 A1 of round 28 (numbers inside the window) goes into the sample · E1 the floating boss names go. "3 แถว" = 3 tags per row (owner's paste).
**Built (z/p24-trial.diff, battle_team.gd + battle_view.gd):**
- No cooldown tag on creatures in the fight, both sides (`_place_chips`). Replaces the owner's r8l pick for the fight only; shop unchanged. At most 6 tags = 2 rows.
- `_tight407z`: tag boxes at 4 per row of ALL living creatures against each other; a true overlap → both go to 3 per row. Tested with the 4-per-row places, so no flicker. Replaces B1's `_rows407y`.
- `_place_cells`: no "BossTag" labels, `v["tags"]` removed.
**Measured (1920x1061 TH, every tag against every tag, small + big teams, both sides; old → new):** highest numbers seen so far on neighbours in the upper row: 8 px overlap → 0, 3+3 tags · lower row at the same numbers: no overlap, stays 4+2 · middle column empty: stays 4+2 · low numbers: 4+1 · high beside low: no overlap, stays 4+2 · all 999,999: 34 px → 3 px still left. Real fight 25 s at normal speed: no cooldown tag, no row change, no bar moved (that team only had 1-2 tags in one row, so a switch DURING a fight was not seen). Panel still has the cooldown, shop tags still have it, bosses round 5 + 10: 0 name labels. 0 script errors.
**ไม่ได้ตรวจ:** other window sizes · EN · a switch while numbers grow in a running fight · bosses of rounds 15 + 20.
Pictures: s407z-1-overlap-small.jpg · s407z-2-overlap-big.jpg · s407z-3-gap.jpg · s407z-4-front.jpg · s407z-5-bossname.jpg (its "before" is an older shot with low numbers). Run: z/onez.sh <name> z small|smallgap|big|biggap · z/onez.sh <name> play (~30-50 s, can run side by side).
**Owner: OK, all of it into the sample (25 Dec) = DONE.** s339zzf/g has it as patch **p24** (z/p24.diff, no trial switches; old files = .bak-s407z). Short check on the sample, once: 0 script errors · tags per row = the trial in all cases · no cooldown tag in the fight, shop + detail panel still show it · HL-3, WN-2, SF-5 form 3 inside the window · 0 boss name labels.
Trap found by that check: `_cd_now` in battle_team.gd is also called by detail_panel.gd:434 (cooldown line), so it must stay; the first port removed it.
**Next:** nothing left of round 29. Port to the game only on the owner's order.

## Round 7 order (owner after round 6)
Order: "ขยับหน่อย ให้ไฟอยุ่นอกกรอบตัว แต่เลขอยุ่ในกรอบทั้งหมด" → this replaces "symbol + first digit outside" (round 5).
Reading: the symbol (flame, bolt) stands wholly outside the box's back edge, ALL digits inside, the number starts at the edge · foes mirrored: number ends at the back edge, symbol outside · the rest of round 6 stays: chips one line under them, outer edge = the flame's own edge (so they move with it), M2 mirror, bars on the foot line.
Do: mock407e.py `STICK` = IC + 2 (22 px) instead of IC + 2 + DIG (33 px), only for round 6's block (`R6`) → everything moves 11 px towards the body · foe flip uses the same STICK. Then the same pixel check as round 6 + ×2 zoom of both sides, and tell the owner how much of the numbers / chips lies on the own body now (round 6: WN-8 mark 10 %, foe cannon mark 13 %, its chips 61 %).
Shot: reuse `C:/Users/nuttr/AppData/Local/Temp/claude/s/208969136542/scratchpad/e` if it still exists, else shot407e.gd (~10 s).
After the owner's OK: the panel, G1 (HP + cooldown bars in the place of the ★ tabs) and G2 (keep the tabs, ~40 px taller), both drawn on this screen.
**Claude's own calls so far (owner told, not answered = `ask`):** short body with 4 chips → its block starts higher (12 px in round 6) · one foot line per row, not per creature (real toes 2-8 px around it) · only a bolt → chips still on the flame's line.
