# set 339zf (21 Dec 2026, PC) — shop redrawn with the frame rule R (samples only, s342h/g untouched)
Rule R (owner, 21 Dec): a frame holding anything to press = GOLD border · nothing to press = SILVER border. Continues ../s339ze/notes.md. Owner's paste-message: C1 D1 E1 F1; P1 Q1 K2 M1 stay.
Sheets (1920, now above / new below): s339zf-1-shop-{th,en}.png lives popup (the picks: C1 + B4) · s339zf-2-odds.png now / dull / bright silver ×1.6 · s339zf-3-gold-{th,en}.png now / C1 / C1b · s339zf-4-window-th.png give-up window beside the panel · s339zf-5-strip.png the picks ×1.6. 1600 + EN window rendered, not stored.
## How each piece is made
- C1 panel: body P1 as 339ze; line = the give-up window's (2 px dark stroke, 2.2 px line, #ffdf8c lit → #2a2a24 dim), 1920: 136,23–1784,255, cut 26. Panel divider stays gold (it follows the panel).
- C1b (added by Claude, not picked): the same line with the dim side #a08243 instead of #2a2a24 = gold on all four sides. Why: the window recipe goes almost black along the bottom; on a 1650 px wide panel the bottom gold is gone between the corners (seen at ×4), so the panel hardly reads as "gold frame".
- D1 strip, own divider included, in two strengths: dull = #6d8798 (last round's A1) · bright = #cfe3ee (the popups' silver). Gems keep their small gold rims (icons, not frames).
- E1 cards untouched.
## Owner's picks (21 Dec, after the first sheets)
- Panel = C1 (the window's line, bottom edge fades to near black); C1b not taken, the give-up window stays as it is.
- Odds strip = B4: neither silver; the border takes the colour the panel's bottom edge really has where it touches the strip (measured 36,36,31 at 1920; 38,38,32 at 1600), so strip and panel read as one piece. **Exception to rule R:** the strip counts as part of the shop panel (owner told of the clash with D1 first).
- Claude's small choice: the divider after "Lv.6" stays gold as today, like the panel's own divider.
## F1 list: other frames against rule R (code read in s342h/g; nothing changed)
| Frame | Press inside? | Now | Rule R |
|---|---|---|---|
| Pause menu, settings, give-up (m338_info) | yes | gold | ok |
| Battle result card (3 buttons) | yes | gold | ok |
| Battle result chips (m338_lock look) | no | gold | → silver |
| Battle clock plate (m338_lock look) | no | gold | → silver |
| Battle tap console (m338_info; a tap does nothing) | no | gold | → silver |
| Battle team cards, enemy rune button | it is a button | gold | ok |
| Rune offer window | yes | gold (old code-drawn) | ok, repaint later |
| Tribe strip (tap opens it) | yes | dark steel | → gold? ask |
| Old popups (pop.gd: scout, runes, log, replays, legend…) and credits | at least the ✕ | slate, code-drawn | → gold if ✕ counts, ask |
| Prep message bar | no | slate | ok (silver family) |
| Detail panel | no | rarity colour, like a card | E1 exception? ask |
| Shop / bench cards | yes | rarity colour | E1 exception |
| Lives popup, Fight message (samples) | no | silver | ok |
| Run end, name screen, resume | — | no frame found, text buttons with a line | nothing to do |
Questions for that batch: does a lone ✕ count as "something to press" · tribe strip · detail panel as a card.
## Checks
4 runs (1600x900, 1920x1080 = real 1920x1061; TH + EN), 0 SCRIPT ERROR · corners ×4 ✓ · tells 1 (thin line + soft shadow = the owner's popup recipe, kept) · design-critique ไม่ได้ตรวจ (not in this session) · phone sizes ไม่ได้ตรวจ.
## Rebuild
run.sh (paths = that session's scratch, edit S; needs one earlier run's r-*.log for the rects) : `python s339zf_sheet.py <root> <s342h/g> <out> bake` → run.sh → same with `sheet`.
## Owner, round 2 (21 Dec) — NEW ORDER, not drawn yet
"เพิ่มไล่สีมุมล่างหน่อย" (add a bit of colour gradient at the bottom corner), said about the C1 + B4 sheets. Given at 219k tokens → recorded only.
Facts (1920, C1 panel): the gold line is lit at the cut top-left + top + left and at the cut bottom-right, then fades; the bottom-left corner (square) and the bottom edge over the strip are near black (36,36,31), bottom x=1300 already (85,107,105) incl. background.
Unsure → ask before drawing:
- G where: G1 (recommended) the panel's two bottom corners: gold line fades in at the bottom-left corner like it does at the bottom-right cut, middle stays dark · G2 bottom-right cut only, stronger and longer · G3 the strip's own cut corner (bottom-right) as well.
- H what: H1 (recommended) the border line only · H2 the panel body also gets a soft colour toward the bottom corners.
- I the give-up window has the same line recipe: I1 (recommended) the same change there, one family · I2 shop panel only.
B4 follows: the strip's border colour is read from the panel's bottom edge, so with G1 its left end may need the same fade (edge() in s339zf_sheet.py).
## Next (339zg)
1. Ask G H I, then redraw (s339zf_sheet.py PANEL / plate line colours), TH + EN, 1920 + 1600, now vs new.
2. Painted-pieces brief for popup plates + shop panel together (one GPT call, sample first) → 3. the F1 batch. Rule R goes into claude/ui-patterns.md at the port; no port until the owner orders it.
