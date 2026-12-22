# Set 402 — TFT UI/UX technique library (owner order, 22 Dec 2026) — study finished (402b): all pictures seen, agy asked once

Owner's words, in short: study these links in detail with agy (Gemini 4 Neon); collect EVERYTHING — design method, layout, interaction, techniques, light, shadow, colour, not only light/colour. Adapting it to our game comes LATER, as its own step. All our screens in the end, shop first.
Not a source of art: techniques only. Never copy TFT frames, icons, characters or text. Our shape motif stays two cut corners, never the hexagon (ui-patterns §1c rule 7). No colour-blind topic.
Older TFT notes: ui-patterns.md §1 (Teamfight Tactics) and §1e (set 327). This file adds to them, it does not replace them.

Marks: [M] measured from pixels · [C] seen on the picture · [S] the designer's own text · [I] Claude's reading, not stated by the source · [G] Gemini 4 Neon's opinion from a text description, it saw no picture.
Where to start: **section K = the merged list to adapt from.** A–H = notes per link (402), A2–H2 = the rest of the pictures (402b), J = what agy said.

## Sources and how far each was read
| # | Link | What it is | Read so far | Still to see |
|---|---|---|---|---|
| 1 | https://tewtsmagewts.artstation.com/projects/dOv1kJ | Sam Joy, TFT mobile Galaxies battle pass | all: text, the one sheet at 1:1, popup frame measured | — |
| 2 | https://www.munlum.com/tft-store-revamp | cosmetics store redesign (NOT the in-match shop) | all: text, hero, before/after PC + mobile, 4 shop types, both videos (still frames, not every second), card frame + footer measured | — |
| 3 | https://www.munlum.com/designed-the-ui-for-teamfight-tactics-lunar-new-year-seasonal-event-including-the-event-hu | event reskins | all: text, 10 pictures, the hub video (still frames) | — |
| 4 | https://munlum.com/full-in-client-tournament-experience-design-with-exclusive-cosmetic-rewards-earned-by-top- | page title says Treasure Realms (loot screen), not a tournament | all: text, both before/after, UI kit, arena sheet (9 screens, seen at ~0.6×) | reward tiles and labels of the kit seen, not measured |
| 5 | https://dgomezq.com/teamfight-tactics-ui-sprint | Daniela Gomez-Quintero, 14-day FAN sprint (not Riot): item planner | all: text, mockups, sketches A–E + C.2/E.2, idea table | — |
| 6 | https://www.behance.net/gallery/133371555/Teamfight-Tactics-UI-Design | Zach Roberson, in-match UI — closest to our shop | all: text, all 23 pictures, the moving ones opened at several moments, shop grid measured | — |

Behance opened in the built-in browser this time (the first answer is a 403, then the page loads). Pictures: open the image URL itself in a tab, then canvas `getImageData` works (same origin). Image URLs: `document.images` on the page; the big ones load only after scrolling (10 of the Behance ones were missed in part 1 for that reason). Moving GIFs: `ImageDecoder` in the page gives any frame and its time. munlum.com pictures: the size in the URL (`;640x359.png`) can be raised to `;1920x1080.png`.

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

## A2. In-match screens, part 2 [link 6]
**Shop grid [M, 1200 px GIF, ±1 px]:** card 159 × 119, gap between cards 7–8 · the Buy XP / Refresh button is 160 wide = exactly one card, 55 high, the two + their gap = one card height. So the bar is 6 equal columns. The gap between buttons and first card is ~14 = double the card gap: the wider gap alone separates "actions" from "goods". Art 78 % / footer 22 %.
**Rarity gem [C]:** 1-cost has none · 2 = green round · 3 = blue triangle · 4 = pink pentagon · 5 = orange hexagon. The metal wings behind it grow with the cost too: small silver → wide gold. 5-cost footer also has gold specks and a diagonal light. Rank is told by shape, metal, width and texture, not by hue alone.
**Card that completes an upgrade [M, frame times]:** ~0.3 s after the refresh a yellow light starts running round the border, then small gold stars pop in at the top-left one by one (a third star joins while it is hovered), the footer turns lighter. The light loops until the card is bought. Nothing else in the shop moves.
**Refresh, buy, sell mode = 1 frame, no flip, no slide [M].** A bought card leaves an empty dark slot; the other cards keep their places. The spectacle happens in the world instead: copies fly together on the bench, a flash, the new unit.
**Sell mode [C]:** the cards are replaced by one plain dark field with one centred line, "Sell for 3g", pale yellow. Level, XP, Refresh stay. Legal bench cells get a cyan outline, the cell under the pointer a filled cyan glow. The whole card area is the target, so it cannot be missed.
**Tooltips [C]:** open directly above the thing, never over the cards; skill picture left, name + plain sentence right, numbers in the damage-type colour with its small icon.
**Trait tracker [C, M]:**
- Active: metal icon plate (bronze → silver → gold; the special one adds a magenta outline + small badge) + count in a grey box + name + breakpoints `2 › 4 › 6 › 8`, where only the reached number is white.
- Inactive: hollow grey icon, name and `1 / 3` in grey. Two different number formats: "how far on the ladder" against "how many are missing".
- Order = strength; active and inactive are split by a gap of 1.5 rows, no line, no heading.
- Each row lies on its own soft dark strip only as long as its text; there is no big panel over the world. The side rail grows and shrinks with the number of rows.
**Damage panel [C, M]:** you and opponent mirrored, portrait with a health ring + number, "VS" gem between. Row = portrait with stars, number ABOVE the bar, bar split by damage type. Unused rows stay as dark slots. 3 small tabs hang from the bottom edge, the active one is lit. Changing a tab makes the rows SLIDE past each other to the new order for ~0.6 s, so the eye can follow one unit. A side arrow folds the opponent half away in ~0.35 s; your half never moves.
**Scoreboard [C]:** your row sticks out of the list and is about 1.3× bigger; win streak = flames round the portrait; dead players grey, still in the list.
**Stage tracker [C, M]:** trapezoid hanging from the top edge: stage number left, round icons centre, clock right. Past = blue (won) / red (lost), now = yellow on a lighter plate with a small arrow under it, next = nearly invisible, but special rounds (carousel, creeps, boss) are lit ahead of time: only what the player should plan for. Timer = cyan bar under the edge, shrinking.
**Phase announcement [M]:** a wide dark plate with one word: drops in with a fade ~0.2 s, stays ~1.8 s, leaves upward with a fade ~0.2 s. It lies over the bench line, not over the fight.
**Health bar [C]:** star level = a small metal badge at the left end of the bar, ticks inside the bar show amount; items hang under it, two small or three larger, so the space above the head never grows.
**Item chart [C]:** a table of parts × parts; the repeated half is left empty and a thin line leads the eye from the row's part to its first result. Left column faded because it repeats the top row.
**Two families, one system [C]:** normal / shadow items share picture and place; only an outline + corner flourish in teal is added, and headings take the same teal.
**Lobby, end screen, popup, planner [C]:**
- Lobby: your own plate is twice as tall and in the middle, empty places are ghost frames with "+". One bright button.
- End screen: top 3 have gold / silver / bronze arrow plates, 4–8 grey; own row = light bar + yellow name; teams as rows of small portraits, empty cells kept, so the rows can be compared downwards. The personal result is a big round seal at the right.
- News popup: objects spill over their picture area; art fades into the text half; title → thin divider with a small gem → grey body → ONE button sitting in the bottom frame line.
- Planner: left = pool by tier (picked ones get a gold frame and brighter picture), right = your team in big cards, bottom = trait totals in the same plates as in the match. Behind it the game stays, strongly dimmed.

## B2. Card art edit, measured [link 6, 14 cards before → after, windows placed by eye]
| | Text area | Face / right area |
|---|---|---|
| Mean brightness (0–255) | 72 → 67 | 94 → 107 |
| Local contrast (std) | 42 → 36 | — |
| Saturation | 0.33 → 0.37 | — |
- So the text area is hardly darkened. It gets CALMER (light streaks and sharp edges removed or blurred) and tinted in the picture's own hue; the face side gets lighter. No black gradient lies on top. [M, I]
- Crops: the subject moves right and grows until the face clears both text and gem; weapon tip may be cut, face never. [C]
- Whole-set control sheet: one row per trait, all its models on the real ground + its colour target as a small pie (main ~60–70 %, accent, light) + its card arts + a comment column ("feels very dark still"). A before/after of the whole sheet shows whether a group reads as one. [C]
- Models are pushed to the target by 2–3 saturated accents (hair, blade, glow), not by tinting the whole body. [C]

## C2. Trait icons, more [link 6]
- Plate = one flat gradient with a hard horizon just under the middle; black glyph fills ~60 % of the plate, no thin lines, 1–3 masses, openings as wide as the strokes. [C]
- Same glyph works at three jobs: on the plate, white on a dark hexagon in the card, grey hollow when inactive. Drawn once, coloured by state. [C]

## D2. Store, measured [link 2, 1920 px]
- **Tiles [M]:** narrow 331 wide · gap 24 · wide tile 686 = 2 narrow + the gap · footer ~60 high in tall, wide and small tiles alike. One footer height, the art takes whatever is left.
- **Frame [M]:** 1 px black · 5 px gradient (#e1ffff top → #aba7ff near the bottom) · 1–2 px near-black, dark blue. The same recipe as the button kit in E.
- **Cannot afford it:** only the price NUMBER turns grey; art, name and coin icon stay bright. The item still sells itself; owned dims everything. [C]
- **Time pill** sits inside the art on a dark pill; when little time is left all pills turn yellow, so nearly every tile shouts at once (visible in the mobile "after"). [C, I: a weak spot, do not copy]
- **PC before → after [C]:** a filter column with 8 controls + equal small tiles → no filters on the curated pages, a mix of one big and small tiles; filter and search only in the full catalogue.
- **Mobile before → after [C]:** icon + label menu kept; the selected item changed from a bright white gradient to a faint one, "NEW" = small yellow tag on the corner.
- **The grid can be re-laid at will [C, video 2]:** same tiles swap between big, half and quarter size without any new art frame.
- **Purchase, step by step [C, video 1]:** detail page → click → the page dims, the currency's own icon bursts in the middle → full-screen scene ~4 s → the picture on a wide band between two thin gold lines, name and gem above → "Continue" appears ~1.5 s later → back on the SAME page, button now grey "Owned", currency count changed. The later button stops a skip by accident; the return place never changes.

## E2. Loot screen, more [link 4]
- Nine arenas, one template: title, pills, side list, buttons and milestones never move; even the split line changes only its style (light ray, ribbon, water, neon). [C]
- The lower band is tinted from the picture, not fixed navy. [C]
- Side list = square pictures only, no names; the selected one is told by a brighter frame. [C]
- Milestones: number on the line, reward tile above; done = tick + dim, now = yellow number, later = dark. Loop arrow at the end = it starts again. [C]

## F2. Battle pass, measured [link 1, 1724 px sheet]
- **Popup frame [M]:** ~4 px bronze (#7a5a2c) outside · ~4 px dark gap · ~4 px dull blue-grey line (#41434a) inside. Two lines of different brightness = depth without a shadow or bevel. The inner line opens round the button; the button stands on it, just inside the outer line.
- Panel body is darker at the top (#040d16) and a little lighter at the bottom (#1e2126). [M]
- Button 180 × 58 on a 815 × 468 popup, brown gradient, lighter in the middle, bronze frame. [M]
- Text steps by colour, not only by size: white title · gold section heading · warm grey body · dark on gold tag. [C]
- Tag = gold bar with two opposite cut corners. [C] (same shape idea as ours)
- Level bar and reward row share one dark panel whose top edge steps down at 45°: the bar gets a tab, the hero picture gets the free height. [C]

## G2. Event kits, seen [link 3]
- **Hub [C]:** character in the middle, 3 text-only menu entries left, one glowing Play bottom-right, small news card top-right that turns by itself with 6–8 dots, pass progress bottom-left. Text on the busy scene has no box, only a dark edge vignette.
- **Same Play button in every theme;** the frame round it is themed. The most used button never changes its look. [C]
- **Match found [C]:** a circle on a dimmed screen, theme picture inside, a cyan ring that runs down as the clock + the seconds as a number under it, one button breaking the ring's lower edge, ✕ small and outside.
- **Pass [C]:** the band under the rewards takes the theme (red pattern), its top edge drawn with cut corners; the picked reward has a lit column down to its number.
- **How the palette was found [S, C]:** one button, ~20 versions side by side: first the base gradient (3 colours each), then border × fill. Compared at real size with the real icon and number on it.
- **Final kit [C]:** 2 cool ramps + 1 metal ramp of 8 golds; banner, tile frame, round frame, buttons, menu icons, avatar frames in 4 states. Ornaments sit only on corners and at the middle of edges, so the frame can stretch.
- **States on an ornate button [M]:** the whole texture changes brightness: hover ~+9 %, pressed ~−15 %, disabled ~−35 % (one point in the middle of the blue button). On the plain button (E) only the frame changes. The designer's sheet has hover and disabled in opposite order in its pink row.
- **Text on a light button is dark navy,** on a dark button cream: the text follows the button, not the theme. [C]
- **Linked items [C]:** two tiles that work together get a small chain icon on their shared gap, plus one sentence and a round video preview above.
- **Not enough money [C]:** the popup says so in one line above the button; the button stays gold.

## H2. Fan sprint, seen [link 5]
- Idea table: idea · complexity (low / medium / high in colour) · thought. The question "does it tell too much?" is written per idea. [C]
- The five sketches differ in ONE question: where do parts, chosen pair and result go (columns, rows, one or two part grids). C.2 and E.2 = the two best redrawn with real content. [C]
- Result card order: picture + name → numbers → rule text → one plain sentence "good for…" → three example units → "list is not complete". Official text first, plain help second, separated by hairlines. [C]
- Weak spots [I]: very small text, a third of the panel empty, the switch button is as quiet as a label.

## J. agy, one call (gemini-4-neon-high, 23,238 tokens, 22 Dec) — checked against the pictures
| agy said | Claude's check |
|---|---|
| Gem shape per cost is probably a misread | **Wrong:** seen on shop GIF, card crops and prototypes |
| "Data changes are instant" is half true: decisions instant, telemetry moves | **Right, corrected:** damage rows slide ~0.6 s; refresh / buy / sell and the trait list do switch in 1 frame |
| "Fills are flat" is too strong: low contrast, not flat | **Right for panels and shop buttons** (slight gradients [M]); the store kit's button fill is one flat colour [M] |
| Yellow is overloaded: money, 5-cost, gold trait, own row, now, urgent; only place and shape keep it apart | **Agreed**, matches the clash noted in I |
| Only one looping motion: really a strict motion budget (timer, flames also move) | **Agreed** |
| Empty places stay only in clickable grids; ranked lists re-sort | **Mostly:** the damage panel re-sorts AND keeps empty slots |
| Trait plates also have a tier above gold and a unique one; stage 1 has fewer rounds | Not in these pictures, plausible, not checked |
| Ornate buttons also move bevel and inner light | Not seen: measured change is brightness of the whole texture |

Missing techniques agy adds, none visible in our sources, from its own knowledge [G]: equal-width digits so running numbers do not jitter · tooltip as second layer (hover / long press) · preview before release (dragging shows the result) · 80–150 ms press reaction that never blocks the next click · sounds that rise with the upgrade, ticks in the last 5 s · HUD only on the edges, middle free · hotkeys on PC, thumb zones and long press on touch · friction by danger: none for frequent actions, some for rare or costly ones.
Its top 5 for a 30-second shop [G]: 1 instant state changes · 2 fixed places with empty slots · 3 motion only for the card worth buying · 4 card read in one glance · 5 fast, forgiving input with sound.

## K. Merged technique list to adapt from (nothing decided)
**Layout** 1 one module: button column = one card wide, double gap between groups · 2 the panel edge steps to make tabs, no extra boxes · 3 fixed corner per kind of information · 4 one footer height, art takes the rest · 5 big tile = 2 small + gap · 6 own row / own plate bigger or sticking out.
**Text** 7 levels by colour (white, gold, grey) before size · 8 reached number white, others grey · 9 different number format for active and missing · 10 text strip only as long as the text · 11 equal-width digits [G].
**Shape** 12 rank by shape, metal and width · 13 two thin lines with a dark gap = depth · 14 ornament only at corners and edge middles · 15 button breaks the frame line.
**Light and colour** 16 light in frame, icon, price; bodies dark and low in contrast · 17 frame gradient light on top, dark line both sides · 18 calm + tint the art under text, lighten the face · 19 band tinted from the picture · 20 one colour target per group, 2–3 strong accents.
**State** 21 change one layer · 22 cannot afford = grey number only, owned = all dim · 23 now lit, past coloured, future faint except what must be planned · 24 disabled loses its gradient.
**Motion** 25 decisions switch in 1 frame · 26 re-sorted statistics slide ~0.6 s · 27 panels fold ~0.35 s · 28 announcements 0.2 in / 1.8 stay / 0.2 out · 29 one loop: the card worth buying · 30 the show happens in the world, not in the bar.
**Use** 31 drop target = the whole area with one line of text · 32 legal cells outlined while dragging · 33 bought slot stays empty · 34 tooltip above, never over the goods · 35 return to the same page after a purchase · 36 late Continue button.
**Method** 37 one component, many versions side by side at real size · 38 control sheet for a whole group, before / after · 39 five sketches that differ in one question · 40 theme = skin, most used button stays the same.

## I. Rules that repeat in 2+ sources (candidates for the later "adapt" step, nothing decided)
1. Art large, frame thin; the frame says rank and state. (D, E, F)
2. Light only in frame, icon and price area; fills dark and low in contrast (flat only in the store kit, see J). (A, E)
3. Vertical frame gradient, light on top, with a dark keyline on both sides. (D, E)
4. State = change ONE layer (hover/press the frame, disabled removes the gradient). (E)
5. One bright or glowing action per screen. (A, E, F)
6. Quiet the picture only where text sits: shop cards by calming + tinting (B2), store / popups by a dark gradient. (B, D, E, F)
7. Fixed corner for each kind of information. (A, D, F)
8. Yellow = now / urgent / current. (D, E, F)
9. Rank shown by shape too, not only colour. (A gem shapes, F silhouettes)
10. Themes change skin, never places. (D, E, G)
Clashes to check when adapting: our gold/silver frame rule (gold = pressable, 339ze) · Fight without glow (set 369b) · yellow already means gold/money · two-cut-corner shape.

## Next steps
1. [x] 402b: rest of the pictures seen, main parts measured, moving ones opened at several moments (A2–H2). Type sizes were not measured in px.
2. [x] 402b: agy asked once (J).
3. [x] 402b: file finished, Thai summary given in chat.
4. [x] 402c: compared with our shop → section L.
5. [ ] 402d: samples, ONE spot at a time, the shop panel first (owner, 22 Dec: "ขอดูตัวอย่างหน่อย เอาแก้ทีละจุด เริ่มจากจุด แผงร้านค้าก่อน"), skill `ui-preview`. Then ask the two open questions at the end of L.

## L. Our shop against section K (402c, 22 Dec 2026)
Owner's answers: base = s339zh row S1 (s339zm is a texture check sheet, not a screen) · dark theme only · shop bar + popups (s339zk) · written here. Read from stills and the s342h/g sample code; not played. **Picks (samples first, one spot at a time):** spot 1 = A1 (22 Dec, preview-set402/s402d-1) · spot 3 = A1 (22 Dec, preview-set402/s402e-3) · spot 2 = keep as now (22 Dec, preview-set402/s402e-2) · spot 4 = A1 (22 Dec, preview-set402/s402f-4) · spot 5 = A1 (22 Dec, preview-set402/s402g-5). All 5 decided.

| # | Spot | Ours now (evidence) | TFT | Options (★ = recommended) | Clash |
|---|---|---|---|---|---|
| 1 | Card footer (name + price) | card_frame_{mute,r-unc,r-rare,r-epic,r-legend}.png, footer right end = luma 132 / 111 / 67 / 74 / 121: the COMMON one is the brightest. Contrast by the price, white 3.6 / 3.1 / 7.7 / 8.5 / 4.0 · cannot-pay red (#ff6a5a) 1.3 / 1.1 / 2.7 / 3.0 / 1.4 (outline not counted). Footer already runs dark → colour | 1-cost footer flat #17252e, the quietest; colour grows with cost (A) | A1★ bring mute, green, gold down to luma ~67 (red → 3.5 / 2.5 / 3.3) · A2 mute only · A3 keep | none: the 5 rarity hues (set 326 C1) and card border (339ze E1) stay. 3 pictures, no code; same files in r38port |
| 2 | Looping cards | card3d.gd:289 `_sway_on = owned or upstar`: duplicate AND up-star sway 6° + glow; only glow strength and the word UPGRADE differ | one loop in the shop: the card that completes an upgrade (A2, K29) | A1★ duplicate = still glow, up-star = sway + glow · A2 keep | A1 reverses owner's 342n (A1 B1 C2 D1). Side gain: 342zn found swaying cards stay soft. r38port has neither yet |
| 3 | Reference text | "รอบหน้า +25" ≈ (237,224,194), about as bright as main text; 0 % odds in full rarity colour | odds = dimmest text of the bar; future faint (A, K7, K23) | A1★ dim both · A2 only 0 % · A3 keep | none: 0 % still shown (323), slots as set (339y); no new yellow |
| 4 | Rune popup rows | popups.gd:198 name + rarity in ONE white bold label | text levels by colour first (K7) | A1★ rarity in its colour, as popups.gd:237 · A2 rarity grey · A3 keep | A1: legend word = gold, near money |
| 5 | Legend popup (a mismatch found, not a TFT technique) | popups.gd:547 teaches tribe = square / triangle…, common = no ring, merge "automatic"; the cards show glyph icons + silver frame, shop-merge-rules says drag, not automatic | — | A1★ real glyphs + frames + text · A2 text only · A3 keep | none; the old shapes are still loaded by unit_view / unit_card, check which screens show them first |

Untouched by all five: gold / silver frame rule · Fight without glow · two cut corners.
**Already the same, leave:** button column = exactly 2 cards + gap (442 px of the sheet) · gap to cards 36 vs 14 between cards (K1) · Reroll / Lock differ by hue · sold slot stays empty (K33) · whole shop = sell area with one line (K31) · odds as a tab on the panel edge (K2). Cannot-pay price stays red, not TFT's grey (owner 339p E1 F2); the 0.4 s deal swing stays (owner 342m), the 3D card ignores the mouse, so input still reaches the slot.
**After the port:** gem shape per rarity (K12, new art) · calmer ground under the stat chips (K18; never the sprite itself) · Reroll tip + hotkey (none found in prep.gd) · thin divider under popup titles · one bright frame per popup (K20; clashes with rule R + 339zl A1 B1). The other K items: no shop / popup spot worth a change now.
**Asked 22 Dec:** ① the 6 links ARE the TFT reference set 339 waited for (owner: yes). ② the picked spots go in WITH the set 339 port (owner: "ใส่จุดที่เลือกพร้อมพอร์ตชุด 339 เลย").
