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
