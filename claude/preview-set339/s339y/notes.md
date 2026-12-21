# set 339y (21 Dec 2026, PC) — shop, one spot at a time, outside samples only (no port, s342h/g files untouched)

## Spot 1 — odds strip under the shop (owner picked O2: equal gaps by real number width; changes set 325 B1)
Rule for placement: "Lv" keeps its x (lines up with the button names above) · all gaps equal · the divider sits in the middle of the first gap (Lv → gem).
Render: `s339y_odds.gd.txt` moves the real nodes at run time in s342h/g, then `s339y_sheet.py <shots> <out>` (sheet labels: A = script mode A, B = script mode C). The home folder copy must be renamed .gd to run.
Measured at 1920 (ink, ±1 px rounding):
- now: 100% → gem 9, 2 digits → 20–21, 0% → 32; Lv → divider 21 (1 digit) / 8, divider → gem 8.
- A (plate as wide as the content, gap 9 u): 22–24 at every level; plate end moves with the level, about −22 px (Lv.1) to +24 px (Lv.14) against today.
- B (plate as wide as today): 27 px at Lv.1 down to 18 px at Lv.14, equal within a level.
Shop level = round number up to 15, so the strip changes at most once per round.
At the build: snap the divider to whole pixels (it draws 2 or 3 px wide now and in the sample).
critique ✓ (inline) · only a spacing move, tell count unchanged.
Owner pick: **A** (21 Dec).

## Spot 2 — tribe shield icon on the grey Steel cards
Cause (x8 zoom of the real card + the source): glyphol_steel.png has two rim lines ~8 px wide in a 480 px picture; at 28–35 screen px each is ~0.6 px, so white mixes with the dark outline into grey. Only the blade stays white. The other tribe icons are solid shapes.
Variants (`s339y_shield.py` → shield/glyphol_{A,B,C}.png, same 480 px size, same 18 px dark outline): A = the two lines filled into one thick white band · B = outer line only, thinner · C = solid white shield, blade dark.
Shots: `s339y_shield.gd.txt` swaps the texture at run time on the real shop + bench cards (1920 + 1600), sheet `s339y_shield_sheet.py`. "ตอนนี้" column = the untouched game texture.
Same picture elsewhere: detail_panel.gd loads glyphol_steel.png (follows by itself) · left tribe column tribe_emb_steel_0..3.png has it baked in (same grey rim, needs a re-bake: ../s339k_emb_border.py / s339t_tribes2.py).
critique ✓ (inline) · tell count unchanged.
Owner pick: open.

## Then: ask which shop part is next; the 4 found spots are in ../s339x/notes.md — bring each up when its part comes.
