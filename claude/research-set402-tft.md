# Set 402 — TFT UI/UX technique library (owner order, 22 Dec 2026) — PART 1, study not finished

Owner's words, in short: study these links in detail with agy (Gemini 4 Neon); collect EVERYTHING — design method, layout, interaction, techniques, light, shadow, colour, not only light/colour. Adapting it to our game comes LATER, as its own step. All our screens in the end, shop first.
Not a source of art: techniques only. Never copy TFT frames, icons, characters or text. Our shape motif stays two cut corners, never the hexagon (ui-patterns §1c rule 7). No colour-blind topic.
Older TFT notes: ui-patterns.md §1 (Teamfight Tactics) and §1e (set 327). This file adds to them, it does not replace them.

Marks: [M] measured from pixels · [C] seen on the picture · [S] the designer's own text · [I] Claude's reading, not stated by the source.

## Sources and how far each was read
| # | Link | What it is | Read so far | Still to see |
|---|---|---|---|---|
| 1 | https://tewtsmagewts.artstation.com/projects/dOv1kJ | Sam Joy, TFT mobile Galaxies battle pass | text + the one sheet | 1:1 zoom + measuring of frames, popup, level track |
| 2 | https://www.munlum.com/tft-store-revamp | cosmetics store redesign (NOT the in-match shop) | all text, hero, before/after, 4 shop types | second half of the before/after, last video, 1:1 measuring of card frame + footer |
| 3 | https://www.munlum.com/designed-the-ui-for-teamfight-tactics-lunar-new-year-seasonal-event-including-the-event-hu | event reskins | text only | all ~10 pictures |
| 4 | https://munlum.com/full-in-client-tournament-experience-design-with-exclusive-cosmetic-rewards-earned-by-top- | page title says Treasure Realms (loot screen), not a tournament | all text, both before/after, UI kit | arena sheet at 1:1, rest of the kit measured |
| 5 | https://dgomezq.com/teamfight-tactics-ui-sprint | Daniela Gomez-Quintero, 14-day FAN sprint (not Riot): item planner | text | mockups + sketches A–E |
| 6 | https://www.behance.net/gallery/133371555/Teamfight-Tactics-UI-Design | Zach Roberson, in-match UI — closest to our shop | all text, shop bar, refresh roll frame, trait icons, old hub | trait tracker, scoreboard/damage, stage tracker, health bars, item chart, splash before/after, crops, end screen, planner, near-upgrade card animation |

Behance opened in the built-in browser this time (the first answer is a 403, then the page loads). Pictures: open the image URL itself in a tab, then canvas `getImageData` works (same origin). Image URLs: `document.images` on the page; the big ones load only after scrolling.

## A. In-match shop bar [link 6] — closest to ours
- **Order left → right:** level + XP (tab on top-left) · odds strip · gold tab in the centre top · streak tab · then one row: Buy XP / Refresh stacked at the left, 5 cards. [C]
- **The panel edge is the layout:** level, gold and lock sit in raised tabs that break the panel's top line; the line steps up and down at 45° around them. No separate boxes. [C]
- **One line weight:** a single thin bronze line (~#906c48 [M]) runs along the whole top edge, tabs included; the panel body is near-black navy (~#0e111e [M]).
- **Level bar is segmented** (one dash per XP step), cyan, under "Lvl. 6", with 34/36 small at the right. [C]
- **Odds strip:** tiny shape + % in the rarity colour, dimmest text of the bar: reference info, not an action. [C]
- **Buttons = two tones split by a diagonal:** the text side (left) is darker, the icon side a little lighter. Buy XP is blue (#0d1721 → #101d27 [M], icon bright blue); Refresh is warm brown (#1e1a20 → #28221f [M], icon pale gold). Name on line 1, coin + price on line 2, large icon at the right. The two actions differ by hue, not by size. [C]
- **Hover card on Refresh** names the action, its hotkey and one plain sentence. Opaque near-black (#0e1020 [M]), thin line, no shadow seen. [C]
- **Card = art ~75 % + footer ~25 %.** Trait icon + name sit ON the art at bottom-left, stacked upward from the footer; footer = name left, coin + price right. [C]
- **Footer carries the cost colour as a horizontal gradient:** dark at the left under the name, colour at the right by the price. 1-cost flat #17252e · 2-cost #152a2f → #0f362a · 3-cost #1d2349 → #1f3e63 [M]. The name keeps its contrast, the colour sits by the price. [I]
- **Rarity gem** is a tiny notch on the card's TOP centre edge, a different shape per cost, half outside the art. [C]
- **Value order:** card art brightest → name/price text → buttons → odds → panel. The bench ledge above is a bright orange (#c8873b [M]) against the dark bar: the contrast of UI and world is by temperature AND value. [C, I]
- (Colours come from a GIF with a small palette: good to about ±5 per channel.)

Interaction [S]: near-upgrade cards have an animated state · dragging an owned unit onto the shop turns it into a sell zone showing the refund · the shop has spare room for a temporary set mechanic · side panels highlight the matching units on the board on hover · the scoreboard/damage panel switches by itself with the phase, manual tabs on top · damage rows re-sort live, coloured by damage type · stage announcement comes and goes fast at each phase start · star level lives inside the health bar, which frees room for items.

## B. Making art readable in a small card [S, link 6]
1. The test is speed: a player rerolls quickly and must tell units apart at once AND read trait icon + name on top of the art.
2. Four manual edits per card: own crop · own lighting · blur · soft darker areas painted where the text will sit.
3. Crop priority: the character's identity (face) first, weapon or power source second; the crop avoids the rarity gem.
4. Every trait has a target colour scheme; models, VFX and splash art are all pulled to it.
5. Rarity also shows in the art itself: higher cost = richer art.
6. Item icons are colour-coded by role (physical red/orange · health green · magic/shield purple/blue) and drawn exaggerated, because they show at 12–16 px.

## C. Trait icons [link 6]
- One dark glyph on a gold hexagon with 3–4 flat bands: light top, mid, darker lower half with a hard horizon line, light thin rim, dark outer stroke. No soft glow. [C]
- 3 ways to find a glyph [S]: shrink an existing emblem · draw the effect literally · use the character's theme when the effect is too complex. Many variants in one row, the pick lit and the others faded = a good review sheet. [C]
- Priority [S]: unique against each other first, theme second, readable tiny always.

## D. Store redesign [link 2]
- **Goal words [S]:** agency, clarity, delight. From a static catalogue to a gallery.
- **Before → after [C]:** small art in a heavy bronze frame + a big hexagon price button under each → art fills the tall card, thin light frame, name over the art, price in a slim footer. The frame got thinner and the art 2–3× bigger; the whole card is the button.
- **Card layers, back to front [C]:** full art → dark gradient rising from the footer → name (cream, centred, max 2 lines) → hairline → footer in a dark tint of the shop colour → 1 frame with a vertical gradient (icy cyan top → lilac bottom) → gem on the top edge with small gold wings.
- **Corners are a fixed grid [C]:** top-left = item type icon · top-centre = rarity gem · top-right = time left, in a dark pill · above the name = discount (red pill + old price struck through) · footer = price.
- **Urgency is one colour change:** the time pill goes dark → solid yellow with dark text when time is short; same in the kit ("3d 15h" dark, "24h" yellow). [C]
- **Owned** = the whole card dimmed + ✓ Owned in the price's place; it keeps its position. [C]
- **Scalable tile:** the same tile exists as tall, wide and small; wide = featured. The size says importance. [C, S]
- **Shop identity by frame + backdrop, not by layout [C, S]:** Mythic = cyan/lilac frames on purple space · Catalog = bronze frames on a brown backdrop, small tiles. Same grid, same places. Each shop signals value through colour, icons, texture and motion.
- **Side menu:** icon over a label; selected = a lighter gradient panel, brighter toward the content edge, no outline. [C]
- **Top bar:** back button is the only bronze plate; currencies sit in dark pills; "+" is a gold ring; system icons are flat cream. [C]
- **Detail view [C]:** picture first, text column left, one action bottom-right; video opens in a popup over a strongly dimmed screen with a thin gold line and the ✕ OUTSIDE the corner.

## E. Loot screen redesign (Treasure Realms) [link 4]
- **Why [S]:** the old layout fitted few content types; it failed on scale, clarity and emotion. The new one is built to scale.
- **Before → after [C]:** a chest + small framed picture on a generic blue backdrop → the prize itself is the full-screen backdrop; the chest is gone. Centred title → title top-left + info pills under it. "43 attempts until…" as a sentence → a milestone track with marks at 10, 20, 30…, the current one yellow, done ones ticked.
- **Dark only where text sits:** the art fades to dark at the right edge and into a tinted band at the bottom; the middle stays clean. [C]
- **Odds are one tap away** ("Drop rates") and always visible as a button: trust. [C, I]
- **Two states in one picture:** base and upgraded arena split by a themed diagonal line. [C, S]
- **Action row:** price INSIDE the button, verb UNDER it; the special action (Redeem) has a violet frame + soft outer glow, the normal ones bronze. Only one glowing button per screen. [C]

### UI kit, button states [M] (1920 px sheet, column through the frame)
Button ≈ 51 px high. Edge from outside in: 1 px near-black keyline → ~4–5 px frame → 1 px near-black keyline → fill. The two dark keylines keep a light frame crisp on any backdrop.
| State | Frame top | Frame bottom | Fill | What changed |
|---|---|---|---|---|
| Default | #c2e8f9 | #8d82e5 | #1d2328 | vertical gradient, light on top |
| Hover | #dff3fa | #a284f2 | #1d2328 | only the frame, lighter |
| Pressed | #a07ff7 | #5e37ed | #1d2328 | only the frame, darker + more saturated |
| Disabled | #5d5f5e | #5d5f5e | #0c0e10 | flat grey, no gradient; fill halves; icon and number faded |
- The fill is flat, with no gloss, no bevel. **Light lives in the frame.** A disabled thing loses the gradient, not only its opacity.
- Palette bar: 9 swatches from ice blue to violet; two named gradients are cut from it (cyan → lilac → violet, lilac → violet) and used for every frame. [C]
- Icons have 4 states: cream · white (hover) · gold (selected) · grey (disabled). Frames have 5 (default, hover, dim, selected, disabled). [C]
- **Regular + thematic set share size and position:** an event swaps the skin (crystal pill button), never the layout. [C]
- Reward tiles: grey-blue frame normal · dim · dim + tick for taken; bundles add corner ornaments, amount bottom-right. [C]
- Labels are pills: dark = info, coloured = rarity, yellow = urgent. [C]

## F. Battle pass [link 1]
- One idea for the whole screen (deep space) carried by backdrop, frame details and VFX; the base UI stays dark navy + bronze. [S, C]
- **Three reward tiers by SILHOUETTE, not only colour [C]:** Free = plain square, grey frame, "FREE" on the picture · Premium = blue frame + a round gem on the lower edge · Keystone = taller frame that breaks out, gems top and bottom, bronze feet.
- **Level track:** taken = dim + tick · current = bigger, lifted, lit column behind it, yellow number · next = normal · numbers in small hexagons on one line. [C]
- **Popups:** picture bleeds under the title and fades into the dark text area; bronze outer line + a thin inner blue line that breaks at the main button; the button sits ON the bottom edge; soft wide drop shadow. Section titles gold caps, body grey, one gold tag for the paid part. [C]
- Selected reward is shown large in the middle, facts at its right, pass state at its left. [C]

## G. Event reskin system [S, link 3]
- A theme is a wrapper: frames, colour system and wrappers change; layout and use stay.
- Same theme on every surface the player meets: hub, store banners, pass, tickets. Clarity and continuity come before theme.

## H. UX process from the fan sprint [S, link 5]
- Method: list what I know / what I want to know → talk to players and watch one play → table of ideas → pick one → five rough versions A–E → refine two → mockup.
- Main question: how much help supports a player without solving the strategy for them? Answer there: a planner OUTSIDE the match.

## I. Rules that repeat in 2+ sources (candidates for the later "adapt" step, nothing decided)
1. Art large, frame thin; the frame says rank and state. (D, E, F)
2. Light only in frame, icon and price area; fills flat and dark. (A, E)
3. Vertical frame gradient, light on top, with a dark keyline on both sides. (D, E)
4. State = change ONE layer (hover/press the frame, disabled removes the gradient). (E)
5. One bright or glowing action per screen. (A, E, F)
6. Dark gradient only where text sits, painted into the picture. (B, D, E, F)
7. Fixed corner for each kind of information. (A, D, F)
8. Yellow = now / urgent / current. (D, E, F)
9. Rank shown by shape too, not only colour. (A gem shapes, F silhouettes)
10. Themes change skin, never places. (D, E, G)
Clashes to check when adapting: our gold/silver frame rule (gold = pressable, 339ze) · Fight without glow (set 369b) · yellow already means gold/money · two-cut-corner shape.

## Next steps
1. [ ] See the pictures in the "Still to see" column; measure cards, popups, bars, spacing and type sizes at 1:1; add to A–H. Also motion: open the GIFs at two or three moments.
2. [ ] agy, once: `gemini-4-neon-high`, text only (it cannot see pictures), per claude/workflow/gemini.md: which techniques are missing, which are misread. Mark its lines [G].
3. [ ] Finish this file, short Thai summary to the owner with sample crops described by section.
4. [ ] LATER, only when the owner says so: compare with our shop (newest look: claude/preview-set339/s339zh and s339zm) and offer options per spot; then set 339 goes on.
