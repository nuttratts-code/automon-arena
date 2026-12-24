# set 407 (24 Dec 2026, PC): battle screen, bottom team cards · picture mocks only · OPEN (waits for the owner's picks)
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
