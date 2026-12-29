# set 339za (21 Dec 2026, PC) — one popup design for the whole game (samples only, s342h/g untouched)
Continues ../s339z/notes.md "Next". Step 1 = s339za-1-inventory.png (17 spots, real shots of s342h/g at 1920; `tests/shots.gd` + `s339za_shots.gd.txt`, sheet `s339za_inventory.py`).
A1 short messages: 7 looks (red bar, blue bar, Fight label, paler overflow label, rest-slot label, sell tag, tribe chip). A2 tips: 3 (wins / lives box, detail panel, battle unit strip) + Godot's own hover tooltips (code only: runes, enemy, legend, menu, gold, worn runes, battle speed / stop; not captured in a shot). A3 windows: 4 looks (painted menu / give-up / settings · old pop.gd window · rune offer · battle result; name / resume close to the old one).
Seen on the way (cause not looked for, not fixed): shop / bench cards draw OVER the old windows (legend, play log, credits shots).
## Picks so far
Owner: **A3** (new design for short messages + tips + windows; clicked on the card, the card closed before submit).
B / C / D NOT answered; Claude told the owner it would use these recommended ones unless changed, no yes yet: B1 messages + tips near what was pressed / pointed at, windows stay centred (B2 = one fixed place) · C1 spots 5-7 (rest slot, sell tag, tribe chip) stay (C2 = follow the new look) · D1 rest-slot warning only on press, Fight button stays black (D2 = standing as now · D3 = on press, full-colour button).

## References from the owner (links sent 21 Dec; use of them as direction = Claude's reading, not confirmed)
Principles only, never copy frame, icons, art or text. Read in the browser pane, no file saved.
1. behance.net/gallery/133371555/Teamfight-Tactics-UI-Design (Zach Roberson; first picture + first part of the text seen, not the pictures below): tip = near-opaque dark box, thin border, square icon left, bold title, body under it; floats just over the shop row near the pointed card; same dark tone as the shop panel. Text also says: phase announcements show quickly.
2. dgomezq.com/teamfight-tactics-ui-sprint (Daniela Gomez-Quintero, a fan sprint, not Riot's UI; Item Builder + part of Item Planner seen): large window = big gold title top-left, X top-right, darker inner panel on the right for details, thin gold line, thin dividers between blocks, small outlined secondary buttons.
3. munlum.com/tft-store-revamp (real TFT store UI by its lead UI / visual designer; the shown screens seen, not every one): a cosmetics store, NO popup or confirm window seen in it. Useful: one tile system in several sizes with the same parts in the same places · info on a dark strip at the tile's bottom edge · border colour = kind of content · one brighter gold frame only for the main navigation button. Fits "one design, 3 sizes" (message / tip / window).

## Next
1. Ask the owner: plan A3 B1 C1 D1 + the 3 references OK?
2. Skill ui-patterns "Before drawing" → 2-3 PIL variants on a FRESH shot of s342h/g (run `s339za_shots.gd.txt`; the shots of this round were in Temp). Each variant shows the same 3 things: empty-board warning (after the press, button full colour) · tip box · confirm window (give up). TH + EN, 1920 + 1600. Our shape = 2 cut corners (top-left + bottom-right), painted pieces, no code lines. The painted menu / give-up / settings windows (spots 11-13) are the newest look = natural base for the windows.
3. Owner picks one → notes. No port. Then: lives number near the first bench card · battle result button corners.
