# UI pattern library — what similar games do, what to copy as an idea, what to avoid

V2.16 · 28 Dec 2026 (set 414: §4 row "Symbols instead of words", owner) · V2.15 · 24 Dec 2026 (set 407b: §1f battle HUDs seen) · V2.14 · 23 Dec 2026 (set 339zzf: §4 row "Hover text on everything", owner) · V2.13 · 21 Dec 2026 (set 339zc: D6 colour-blind check removed, owner) · V2.12 · 16 Dec 2026 (set 369b, owner one by one: 12 hallmark clashes decided (§10 last block; Fight glow dropped, DO 39) + picks: §5 H1–H20 review habits · §9 E states + controls · §10 C4–C9, T4–T9, P layout, M7–M20, V pictures, K dark mode; tool-page rules → claude/workflow/ui.md) · V2.11 · 16 Dec 2026 (set 369, owner J1: §4 +15 tells from hallmark (MIT, ideas only; full list claude/review-2026-12-16-hallmark.md) + §5 step 9) · V2.10 · 16 Dec 2026 (set 366, owner G1 H1 = set 363 round 2: §9 D8 back / Esc / entry-exit / focus on open; D2 keeps no default merge time) · V2.9 · 16 Dec 2026 (set 363: §9 D spec + review habits from Donchitos CCGS (MIT, ideas only) · §5 screen brief + state list + ✓/✗/ไม่ได้ตรวจ + acceptance list; owner A1 B1 C1–C4 D2) · V2.8 · 1 Dec 2026 (set 327: §1e TFT deep study, whole game, PC vs mobile, compare table, visual language) · V2.7 · 30 Nov 2026 (set 323: §11 shop screen as built) · V2.6 · 30 Nov 2026 (set 318 chat 4: §10 T1 font is chosen) · V2.5 · 30 Nov 2026 (set 318 chat 3: fonts recorded · shape motif pointer · art-style §2 link) · V2.4 · 30 Nov 2026 (set 318 doc audit: S301 picture on the owner PC) · V2.3 · 27 Nov 2026 (set 302, owner set 301 B1: Fight = exactly the owner target picture S301-owner-target.webp — dark blue plate, gold frame, glowing cyan inner edge, crossed swords; DO 39 + §4 glow row + §6 + L3 follow) · V2.2 · 27 Nov 2026 (set 300 review, owner B/C "adjust as fits" → kept owner picks: DO 39 Fight = brightest raised plate in the set 212 pale blue, S1 cut size from the set 299 sample; D1 no desaturation; E1 nine clarity fixes: px unit, S2 even, M1 two speeds, M2 motion priority, C1 meaning colours apart, one scrim, L3 measure + art-look boundary, T1 per font, I3 wording) · V2.1 · 27 Nov 2026 (set 300 side-task, owner A1: §10 craft rules — light/value, colour, shape, Thai type, motion, readability over 3D; Gemini second opinion; GitHub game-UI skills looked at, none installed) · V2.0 · 26 Nov 2026 (set 299 side-task, owner: "study TFT UX/UI in detail — why it looks smoother than ours": TFT craft lines [S: TFT UI designer portfolio] in §1 + DO 33–40 polish techniques; Gemini second opinion merged) · V1.9 · 24 Nov 2026 (set 299, owner: two-opposite-cut-corner box = main shape for every design, §6 motif line) · V1.8 · 24 Nov 2026 (docs side-task beside set 293, owner A1: §9 sources opened — A7–A12 added: flash limit, 15 mm phone targets, looks-tappable, stationary targets, settings remembered, text/UI size option) · V1.7 · 23 Nov 2026 (set 290, owner A1: §9 usability + accessibility rules — Game Accessibility Guidelines basic tier, Pinelle CHI 2008, NN/g game heuristics; §5 step 6 walks §9) · V1.6 · 12 Nov 2026 (owner order: study both Octopath versions — §1d, console original + mobile COTC, 9 screens; O1–O6) · V1.5 · 12 Nov 2026 (owner order "study 4–5 games like ours": §1c — Dota Underlords mobile · FF Resonance · Triangle Strategy · Balatro · Marvel Snap, ~20 screens seen on Game UI Database; DO 25–32; hub H9–H10) · V1.4 · 12 Nov 2026 (owner order: one UI knowledge hub — §0 where to look up other games' screens + how, §7 hub/home screen + result screen patterns, §8 idea mode; skill step "owner says an idea → find 2–3 real-game ideas") · V1.3 · 12 Nov 2026 (set 212: §6 glass / motif / temperature closed by the owner's set 208 picks, built in Godot) · V1.2 · 12 Nov 2026 (set 211: tell fix never changes what the owner picked) · V1.1 · 12 Nov 2026 (set 210: §1b screens actually seen — 3 owner screenshots + 6 found by Claude; DO 19–24 added) · V1.0 · 12 Nov 2026 (set 210, user order: research the UX/UI of games close to ours, focus Final Fantasy Resonance · Auto Chess · TFT, so designs stop looking AI-made and look professional). Runbook: skill `ui-patterns`. Open this file before any design sample (ui-preview) or UI build (ui-work) for the Godot game.

**Legal line (CLAUDE.md scope):** this file records layout ideas and principles only. Never copy another game's names, art, icons, frames, fonts, texts or exact screen. A pattern used by 3+ games (shop row at the bottom, cost colours, star ranks) is a genre convention and is safe as an idea; a look owned by one game is not.

**Evidence marks:** [S] = read in a source this session (list at the bottom) · [K] = Claude's memory of the game, not re-checked this session — confirm on a screenshot/video before relying on it · [R] = review opinion (one writer). Final Fantasy Resonance came out 22 Oct 2026, after Claude's training data: §1 lines are [S]/[R] from reviews; real screens seen on Game UI Database are in §1c (V1.5) and win. The owner's own screenshots beat every line here.

---

## 0. Where to look up other games' screens (reference hubs, checked 12 Nov 2026)

Look here first: Game UI Database for "many games, one screen type", interfaceingame for mobile games it lacks. View only: never store a picture in the repo, never trace, never copy a frame/icon/font (legal line above).

| Hub | What it holds | How Claude reads it | Weight |
|---|---|---|---|
| **interfaceingame.com** | 406 games, every screenshot titled + tagged (Menu 6347 · In game 5366 · Overlay 3021 · Stats 2021 · Progress 1400 · Inventory 1284 · Store 729 · Lobby 217). `/games/` filters: Platform → Mobile (34 games), Genre, Theme. Clips too. | Built-in browser. URL patterns `/games/<slug>/` (title list) and `/screenshots/<slug>-<screen-title>/` (one shot, e.g. `brawl-stars-main-menu`, `teamfight-tactics-mobile-main-menu`, `dota-underlords-mobile-game-summary`). **Trap:** the first capture after a page load is black — wait 3 s, then `zoom` the region 0,40–800,500 twice; the second one shows the image. WebFetch sees only titles/tags, no images. Some slugs 404 (marvel-snap, afk-arena, hearthstone shot pages) → open the game page and use the link. | Best for real shipped mobile screens |
| **gameuidatabase.com** (Game UI Database 2.0, Edd Coates) — **main hub** (owner pick 12 Nov 2026) | Largest, updated daily: 1,995 games · 79,532 screens · 2,566 videos (homepage, 12 Nov 2026). Screen categories: Title & System menus (title, mode & screen select, load/save, loading, settings), Modals & overlays (popups, tutorial, character intro, feature unlocked), Game states (rewards & experience, pause, change party, world map), Stats & resources (inventory, equipping, buying & trading home/browse/confirm), HUD (vitals, rank & position, enemy health, notifications, timer, objectives, minimap). Search box takes games, filters, #hex colours and text inside images. Game tags: platform, genre, look (e.g. "3D Stylized", "Retro", "Flat 2.0"). Free, no login for browsing. | WebFetch gets 403 → **built-in browser works**: `get_page_text` on a game page (`gameData.php?id=N`) lists every screen title by category (cheap); `zoom` to view a screen (first capture after load can be blank → capture again). **Final Fantasy Resonance = id 2598, ~70 screens** (title, party/class change, 4 rewards, inventory, equip, shop home/browse/confirm, world map, battle HUD, targeting, tutorials) — the screens §1 never had. | Best for "how do 20 games solve screen X"; first stop |
| YouTube gameplay / GDC Vault talks | Flow, motion, timing, what happens after a tap | Search by game + screen; read transcripts only when the owner sends a link (the youtube-transcriber skill is not installed in this repo or on the PC — set 318; ask the owner for the transcript or read the page) | Motion/flow questions |
| Mobbin | Real app screens (not games) | Only for plain patterns: settings, lists, forms, onboarding | Low for game look |
| Dribbble · Behance · ArtStation · Pinterest | Concept shots, mostly never shipped | Ideas for material/ornament only; a concept is not proof a layout works (Behance blocked WebFetch before) | Low |
| The Spriters Resource and other ripped-asset sites | Ripped game art | **Never** — no licence (HARD RULE 9 part 2) | — |

**Which games to look up for which screen** (start here, add more only if the owner asks):
- Prep / shop / bench / board: TFT mobile · Dota Underlords mobile · Super Auto Pets · Auto Chess (§1, §1b). Not on Game UI Database (checked 12 Nov 2026): Auto Chess, Chess Rush, TFT, Hearthstone Battlegrounds, Octopath Traveler II → interfaceingame or owner screenshots.
- Hub / home / lobby, mode picker, result: Brawl Stars · TFT mobile · Clash Royale · Underlords (§7).
- Look / material / HD-2D feel: FF Resonance (§1c) · Octopath Traveler + Champions of the Continent (§1d).
- Card / tooltip / item text: Hearthstone · Backpack Battles · The Bazaar · Slay the Spire [K].
- Collection / roster grid: Brawl Stars "Brawlers" · TFT "Little Legends" · Genshin "Character Archive" (titles seen on interfaceingame, pictures not yet seen).

**Game UI Database how-to (V1.5):** the URL search page (`index.php?search=`) hits a bot check — never try to pass it; instead, on any game page, set the value of the header search input by `javascript_tool` and read the `a[href*="gameData.php"]` results (game ids). On a game page every screen is an `a.galleryimage` (title in `data-title`, full image in `href`, size in `data-size`); listing those is cheap. To view, overlay the chosen full images in a 1-column grid (4 columns for portrait phone shots) and `zoom` 0,0–800,600 twice (first capture blank) — 2 landscape or 4 portrait screens per image. Ids found: Underlords mobile 550 · FF Resonance 2598 · Triangle Strategy 1539 · Balatro 1935 · Marvel Snap 1785 · Brawl Stars 465 · Clash Royale 1299 · Hearthstone 628 · Octopath Traveler 741 · Sea of Stars 2196 · Into the Breach 483 · Fire Emblem Three Houses 419 · Octopath COTC (mobile) 1533.

**Evidence for new lines:** a screen Claude actually saw = [C: hub, date]; titles/tags only = [S-text]; memory = [K]. A new game block goes in §1 (prep) or §7 (hub/result) with its source URL in §6 "Image sources".

---

## 1. Per-game notes

### Teamfight Tactics (Riot) — layout reference for prep/shop
- **Level + XP + shop odds sit together, next to the Buy-XP button** [S]. Riot added the level bar because players could not see how XP, level and odds connect — they "had to learn it from a friend or a guide". Rule: things that affect each other sit together. (We already did this in set 207 P4: odds line, tap = shop popup.)
- **Moving a habit button costs 3–5 games of mis-taps** [S] (Riot swapped Buy XP / Refresh once and promised no more swaps). Rule: fix button places early; never move reroll / fight / lock after the owner has learned them without a strong reason.
- **"Tough choices, not tough execution"** [S, GDC 2020]: Riot cut board juggling (unit cap, auto-merge) so the hard part is deciding, not dragging. Rule: any step that is only finger work (make room, re-sort, confirm twice) is a design bug.
- **Trait tracker on the left edge, tiers as bronze → silver → gold → prismatic, each trait its own colour** [S, fan case study]. Count shown as "have / next step" [K].
- **Item bench moved to a left toolbar for visibility and cleaner clicks** [S, designer portfolio].
- **Docked unit-info panel fits phones; PC players wanted it optional** [S, dev tracker]. Rule: on a phone, info goes to a fixed dock, not a floating tooltip under the finger.
- Shop card = art + name + cost + trait icons, frame colour = cost tier; a card that completes a star-up glows [K]. Star rank shown above the unit's health bar; health bar segmented, mana bar under it [K]. Mobile shop is a drawer that opens over the board [K].
- Weak spot [R]: best-looking UI of the genre but hides information from new players.
- **Craft lines [S: Zachary Roberson, TFT UI designer portfolio, read 26 Nov 2026]:** every shop card's art crop is tuned by hand per unit so the face/identity shows first and the rarity gem never covers it (weapon/power source second) · text sits on softer, darker patches painted into the art (crop + lighting + blur), not on a box · rarity also shown inside the art (lighting/colour tweaks per cost) · per-trait colour target so traits never look alike · board lighting + saturation tuned so units read against the floor · item icons drawn exaggerated because they show at 12–16 px · star level built INTO the health bar · near-upgrade cards have an animated state · dragging an owned unit onto the shop shows the gold refund · round-type icon + phase timer + a quick stage announcement at each phase change. Visual Design Lead (Dave Felton) owns a written "quality and style bar" + a motion language — polish is a written system, not per-screen taste.

### Auto Chess (Drodo / Dragonest) — what a cramped phone port looks like
- Reviews: "some options are simply too small on mobile", frustrating on small screens [S]; the weakest interface of the three big ones [S].
- Shop is a full-screen popup of 5 cards that covers the board [K] → player cannot see their team while buying. Underlords' "PC mode" was liked precisely because the board stays visible while buying [S].
- Rule: never cover the board with the shop; never shrink a PC layout onto a phone — re-lay it out.

### Dota Underlords (Valve) — the clarity reference
- Praised as the most fluid/intuitive and best for newcomers; "gives the key information needed while buying units" [S].
- Valve ran a design pass for "more legible, tappable/clickable, visually balanced" on both PC and mobile [S] and split **screen size** from **input type** (big/small layout chosen separately from touch/mouse) [S]. Rule for our Godot port: layout picks by screen shape, hit sizes by input — two switches, not one.
- Shop cards show alliance icons and mark units you already own [K] (we have: yellowish = owned, ribbon = star-up, set 207 P9).

### Super Auto Pets — proof that less UI reads as more confident
- Reviewer: far easier to parse than TFT/Underlords [S]. Why: only two stats (attack, health), one price, a handful of buttons, abilities in a tooltip, all thinking happens in the shop phase [S].
- Weak spot: rules hidden in wording ("until end of battle" vs permanent) [S]. Rule: a rule that changes a decision must be visible on the card, not only learnt by losing.

### Hearthstone (Battlegrounds) — physicality and "UI is game design"
- Team chose a **physical, tactile UI** over the flat style that was fashionable, and it made objects feel valuable [S, GDC 2015].
- "If the UI is too complicated, the design is too complicated" [S]; the board is capped at 7 because 7 fit, instead of shrinking units [S]. Rule: when a screen does not fit, cut content before cutting size. (Matches our bench = 5.)
- Buy/sell by dragging to a character, golden frame for a triple, tavern tier as stars [K].

### Backpack Battles · The Bazaar — tooltip lessons
- Tooltips cut off by the frame; tooltips covering the cards the player wants to tap; dev had to add tooltip settings; fewer tooltips "felt less cluttered" but new players then miss them [S, player comments]. Overlapping UI elements reported [S].
- Cooldown-heavy boards need a lot of reading [S]. Rule: one tooltip at a time, never over the thing being dragged/tapped, always inside the screen, shortest wording first with detail on demand.

### Final Fantasy Resonance (Square Enix, HD-2D, turn-based) — look reference, NOT layout reference
- Not an auto-battler. Useful for: how flat sprites sit in a lit 3D scene (our art-look), battle HUD, menu feel.
- Battle HUD [S]: turn-order timeline in the top-left corner; each enemy has an HP bar with a second (stagger) bar directly under it; command menu for a party of 4; battle speed slow/medium/fast. Field: minimap top-right with a ring that turns red and pulses when a fight is close [S] — a warning carried by one small animated element, no text.
- Big attacks play a short cutscene over the battlefield; limit bursts animated in the sprite style [S]. Heavy effects cost frame rate on handhelds [S] — relevant to phones.
- **The split verdict is the lesson** [R]: art praised as the best HD-2D so far, while reviewers called menus plain, the battle UI the weak part, and said clunky menus turned the game's best system into "admin". One preview found the UI smooth. Beautiful scene + average chrome = reviewers notice the chrome.
- **Portraits not cohesive** [S]: one character's portrait looked out of place next to the rest and distracted every time it appeared. Rule: one mismatched asset breaks the set — relevant to our mix of CC0 tiles, generated art and owner art.
- Other HD-2D games (Octopath line) [S, weak sources]: plain readable type for menus/commands, ornate lettering only on title/chapter cards; with 8 party members the worry is turn-order and status readability.

---

## 1b. Screens actually seen (12 Nov 2026) — these lines beat the [K] lines in §1

Owner screenshots [O] · found by Claude [C] (interfaceingame.com 4K captures; MobyGames; a fan wiki).

**FF Resonance — battle [O]**
- Turn order = one thin line across the top with small diamond nodes; ally portraits sit above the line, enemy markers (red, lettered A/B) hang below it; the current actor gets a large diamond emblem at the far left. The same letter A/B is repeated as a small tag beside each enemy's bars → the line and the scene are linked by one tiny mark, no lead lines.
- Command list top-right: 6 rows, icon + label, selected row brighter + a diamond cursor outside the box; disabled row greyed, not hidden; the acting character's portrait peeks out behind the list header.
- Party cards bottom-right: name top-left, HP/MP label left + number right-aligned + a thin bar under each; the active card is lifted a few px and gets the diamond mark. Nothing else changes.
- Enemy bars: thin HP bar, second thin bar directly under; state as one small capital word under the bars.
- Active unit = bright outline around the sprite, not a UI arrow.
- Style: cool teal-slate translucent panels, 1-px light border, square corners, plain white sans text. Scene is dark and warm (lantern points, vignette) → **UI is cool, scene is warm: temperature separates them.** One shape motif (diamond) used for emblem, nodes, cursor and active mark.
- Flaws visible: the tooltip covers the next menu row; bars are too thin for a phone.

**FF Resonance — equipment menu [C]**
- Title in thin serif capitals with a hairline rule; everything else plain sans. Portrait in an arched frame with the pixel sprite under it. Rows = icon · label · right-aligned number.
- Why reviewers called it plain: ~35 near-identical row strips at the same weight in 4 columns — a clean system with a flat hierarchy. Lesson: consistency without emphasis reads as "admin".

**TFT mobile — shop open / prep [C]**
- The shop drawer opens at the TOP and covers the enemy half; the player's own board and bench stay visible. Cards: art, 2 trait rows on the left of the art, coloured footer with name + cost, frame colour = cost tier.
- Round thumb buttons in the bottom corners: Buy XP bottom-left (level ring around it, XP count above), gold bottom-right with Refresh just above it. Odds strip sits under the shop on the right. Items = 2-wide column on the left edge.
- Shop closed: traits down the left edge (hexagon icon, name, "2/4"; active = coloured, inactive = grey), stage plate top-centre with timer bar, scoreboard down the right edge (round portrait + HP). **Unit cap ("4/5") is written on the board floor, not in a UI box.** Bench is a stone ledge of the arena.

**TFT PC [O]**
- Same map of the screen, shop at the bottom because a mouse reaches it: Refresh / Buy XP stacked at the shop's left, gold on a tab above the shop centre, everything hugging the edges, board clear. Dark navy panels, thin gold trim, hexagon motif.

**Auto Chess mobile — shop [O]**
- Shop = dark band across the middle with no cards: 3D units stand in a row, 2 round race/class icons, name (text colour = rarity), coin + price (**price turns red when unaffordable**). Lock on the left edge, reroll + price on the right edge, odds strip (coloured chess pieces + %) under the band with the level. Round buttons in the bottom corners (XP left, close right).
- Flaws visible: the big "BATTLE / Round 2" title shows through the shop band (two layers fighting); the band hides the middle of the board; icons and names are tiny.

**Dota Underlords mobile — shop / combat [C]**
- Shop = light veil over the enemy half, units as 3D figures, cost in a coin badge, alliance icons as coloured square tiles under each unit, and **under those, pips showing how many of that alliance the player already has** (the consequence of buying, shown before buying); stars under units already owned. Odds list on the left edge. Unit cap "8/8" on the floor. Combat: small round title top-centre, duel list left, own/enemy leader portraits in the bottom corners.
- Caution: its glowing blue-violet round buttons and purple haze were its 2019 identity; today that palette is on the AI-tell list (§4).

**Super Auto Pets — shop [C]**
- 4 resource chips top-left; team row above shop row on the same ground; 2 stat badges under every pet in the same order; 3 very large bottom buttons, each with its icon inside (die, snowflake, arrow). **Frozen = the item is drawn inside a block of ice** (state shown as material, not a badge). Tooltip = a speech card beside the pet with a pointer, never over it: name, tier coin, bold trigger → effect. One thick dark outline on every object and button = one hand.

**What all of them share (safe genre conventions)**
1. UI lives on the edges; the centre is the board.
2. Shop covers the enemy half (or sits below the board on PC), never the player's own units.
3. Traits/tribes on the left edge as icon + "have/next".
4. Money actions under the thumbs (bottom corners on phones).
5. Cost tier = frame or text colour; trait icons on the shop item itself.
6. Odds strip touching the shop.
7. One shape motif per game (FF diamond · TFT hexagon · Auto Chess round/chess piece · SAP thick-outline rounded block). **Ours = cut corners (closed in §6, sets 212 / 299: main box = two opposite cut corners) — never the diamond or the hexagon.**

## 1c. Five games like ours, screens seen on Game UI Database [C: gameuidatabase, 12 Nov 2026]

Why these five: Underlords = same genre on a landscape phone · FF Resonance = our look reference (HD-2D) · Triangle Strategy = HD-2D units on a tilted board, closest to our 3D rune plaza · Balatro = pixel art + run loop with shop / reroll between rounds · Marvel Snap = modern premium mobile hub, collection and result. (Not in the database: TFT, Super Auto Pets, Backpack Battles, The Bazaar, Auto Chess — use interfaceingame / §1b for those.)

**Dota Underlords (mobile, id 550)**
- Title/hub: character art centre-right over a painted town; 3 plain word links top-left (rulebook, loadout, pass); FIGHT! = slanted banner bottom-right. Mode select: 2×2 art tiles, right detail panel (mode name, 3 option rows, a red warning box), BEGIN MATCH bottom-right — same corner as FIGHT!.
- Prep: unit info docked on the left as a tall narrow panel (portrait, tier, stat list, SELL with gold value at its foot); round name + timer top-centre; unit cap "3/3" written on the board edge; bench along the bottom; action buttons small, right edge.
- Combat: player list with HP on the left edge (portrait + bar per player); the rest is the board.
- Item pick: 3 cards over a dimmed board, REROLL under them, "SHOW BOARD" toggle, countdown top, both players' level/gold/HP in the bottom corners.
- Result: newspaper sheet ("EIGHTH PLACE" headline) — the result told as a world object; PLAY AGAIN top-right largest.

**Final Fantasy Resonance (id 2598)** — first real screens (until now only reviews)
- Battle: turn timeline = thin line across the top with diamond nodes and small character heads, current actor in a big diamond at the left end. Command menu top-right: translucent dark-teal panel, portrait cut-in strip on its top edge, 6 rows with small icons. Party status bottom-right: 3 slim cards (name, HP/MP numbers + thin bars). Enemy HP = short bar under each enemy + a letter tag. Tips bottom-left in small text. Sprites lit inside the 3D set; UI is thin and translucent so the set reads.
- Party / equipment: full-screen translucent teal over a blurred scene; serif all-caps title with a thin rule ending in a diamond; left list of rows = cropped face strip + class diamond; centre portrait card with level/HP/MP; attribute list with an icon per stat; equipment/abilities lists right; button hints bottom-right. Reviews' "many identical rows" holds: every row the same weight.
- Shop: buy list left (name, coin price, "held" count) over the dimmed shop interior; right side = each party member's face strip with the stat change in red/green numbers (compare while browsing).
- Battle result: rows of label / value / icon on the left (EXP, gold, rank points), bonus callout in orange italic, the field scene visible behind.
- Takeaway for us: FF uses ONE motif (diamond + thin rule) on every small thing — the DO 19 idea; ours stays the cut corner (set 212), never the diamond (line "One shape motif per game"); panels are cool teal over a warm scene — matches DO 20 and our set 212 cool-slate pick.

**Triangle Strategy (id 1539)**
- Battle: tilted diorama board; turn order = row of portrait cards across the bottom centre on a thin timeline, next actor raised; selected unit card bottom-left (portrait, name, class, HP bar, level); terrain info top-right as bare text on a rule; facing/target marks = glowing bracket corners on tiles, no big arrows.
- Battle preparation: left menu column of plain words with diamond cursor, "Begin Battle" at the foot of that column; mission card centre (title, victory condition on a blue header, defeat condition on a red header, weather / wind); 2 resources top-right as icon + number on a rule; the battlefield stays visible behind.
- Roster: unit cards in a 3-wide grid (sprite + level + EXP bar) with a large portrait of the selected unit on the left.

**Balatro (id 1935)** — pixel art, run loop
- One left status column on every screen: round goal + reward, round score, chips × mult as a big blue box × red box, hands / discards, money, ante / round, Run Info and Options buttons. Never moves.
- Shop: one framed panel in the centre; "Next Round" (red) and "Reroll $5" (green) stacked as chunky buttons on its left; dark price tabs ($5) sitting on top of each item; slot counters "0/5", "0/2" at the row corners; deck pile bottom-right with "52/52".
- Scoring: "+8" pops above the card that scored; numbers in a thick pixel font, very large.
- Game over: red tint over the whole table, a stat table panel (best hand, most played), table visible under it.
- Every button = flat pigment colour, dark outline, hard drop shadow, chunky pixel font: one hand everywhere.

**Marvel Snap (id 1785, portrait phone)**
- Hub: centre = big featured art (season content); top bar: settings, 2 currencies, pass chip, missions chip; PLAY = huge, bottom-centre, deck chip on its left, rank number on its right; bottom tab bar of 5, home tab centre and raised, red count badge on the collection tab.
- Collection: 4-wide card grid under a title and a filter chip; tab bar stays.
- Battle: 3 lanes side by side, each with its rule card; enemy cards above, mine below; energy as a big number in a circle bottom-centre; Retreat bottom-left, End Turn bottom-right with "2/6" turn count.
- Result: one word ("VICTORY!") on a slanted banner, nothing else at first.

## 1d. Octopath Traveler — console original + mobile [C: gameuidatabase, 12 Nov 2026]

The HD-2D line our look comes from. Champions of the Continent (COTC, id 1533) is the **HD-2D game built for a landscape phone** — the gap §6 listed.

**Octopath Traveler (2018, id 741, console/PC)**
- Battle: turn order = small heads on a thin line top-left (this turn · next turn); party status = right column of dark translucent strips (name, HP/SP numbers + thin bars, boost pips); one-line message banner top-centre; enemy weakness icons in a row under the enemy. The scene takes ~75 % of the screen.
- Main menu: the world map (parchment) IS the background; dark tab list left (category words, the active one with a small diamond); party column right (sprite, level, HP/SP); play time + money top-right; button hints on a bottom strip.
- Shop: one small dark panel (vendor name, item, price, a one-line description) over the full-colour town — the town is not dimmed; money top-right.
- Victory: large serif "Victory!" top-left; reward rows (money, EXP, JP) each with a "+bonus"; bonus names in gold italic on the right ("Untouched", "Break"…); party cards along the bottom with level-up marks; battlefield visible behind.

**Octopath Traveler: Champions of the Continent (2022, id 1533, mobile landscape)**
- Hub = the town itself: the 4-member party stands in the HD-2D street at night; 2 currencies as plain chips top-centre; minimap top-right; a diamond marker over the door you can enter; along the bottom **9 icon + word buttons** in one row over the scene, 6 of them with a red "!" badge — badge overload (H6 broken in practice).
- Party: parchment map background in a dark leather frame; top bar = back arrow, title, currencies, close ×; left = vertical arrow-shaped dark tabs (party, equipment, skills, status); rows = sprite + stars + level + HP/SP bars; front / back columns ("Not set" slots); page dots at the bottom.
- Battle (phone): turn heads on a line top-left and top-centre; party status = right edge stacked cards (HP/SP numbers, boost pips, the chosen action under each); enemy shield number + weakness "?" icons under the enemy; bottom bar = Target Focus, Settings, **2× speed toggle**, 4 diamond buttons (flee, allies, switch, boost all) and one huge teal **Attack** button bottom-right.
- Exchange shop: parchment panels; left tabs with red "N days remaining" badges; item rows = name, Details button, held count, price, − / + stepper; "Total required" + Trade button bottom-right.
- Reward modal: 3 round emblems with rank + a progress bar each ("Left 90"), one OK button, a thin ornate frame with corner ornaments on black.

**What the HD-2D line teaches us (idea level, not copied)**
- O1. Battle UI lives on the **edges** (turn line top, party column right, actions bottom-right); the middle is the diorama. Same as FF Resonance → this is the HD-2D convention.
- O2. **The world is the menu background** (map parchment, the town at night) instead of a flat panel; panels are dark translucent strips with thin rules. Ours: menus over the rune plaza scene, not over a flat colour.
- O3. On a phone the main battle action becomes **one huge button bottom-right** and the rest shrink to small buttons — matches H1 / DO 5.
- O4. Ornate type only on big words ("Victory!", titles); numbers and lists in plain type (confirms the §1 [S] line, now seen).
- O5. A speed toggle (2×) sits in the battle bar on mobile — worth a thought for our auto-battle (owner decides; it touches battle pacing, ask first).
- O6. Warning: COTC's 9 bottom buttons + 6 red badges is what our offline hub must NOT become (H4, H6).

---

## 1e. TFT deep study — whole game, PC vs mobile (set 327, 1 Dec 2026, owner order "study TFT UX/UI in detail")

Seen: 10 TFT mobile 4K captures on interfaceingame.com [C] (prepare fight · buy champion · sell champion · trait info · damage dealt · carousel + 4 menu screens listed only) · Riot posts [S] (9.24 interface update, Dec 2019 · mobile update, Feb 2020). PC lines = owner screenshot of set 210 [O] or [K]. Game UI Database blocked by a bot check this time; Behance + item-bench portfolio pages failed (403 / gone).

**Mobile screen map, shop closed (prep) [C]**
- Top-left: a pill with two icons + a yellow number badge (meaning not checked) and a round emote button. Top-right: two round buttons (cosmetics/settings) + a pill toggle (combat stats ↔ players).
- Top-centre: stage plate "3-3" + one row of round-type icons for the stage (done = dim, now = gold, monster/carousel rounds have their own icon) + timer; a thin cyan time bar under it. In combat and on the carousel the plate shrinks to that bar only.
- Left edge: traits. Hex badge (tier colour when active, grey when not) + trait NAME + "have/next" (3/5). Active traits first, inactive greyed below. Tap → card beside the list (never over it): title, rule text, tier lines (reached = white, next = grey), portraits of the trait's units with owned ones lit.
- Right edge: scoreboard, 8 rows sorted by HP: small name above, HP number, round portrait with a coloured ring.
- Board: **unit cap "4/5" drawn as huge glowing numerals on the empty enemy half of the floor during prep**; hex grid shows only while dragging. Player avatar stands in a board corner with name + level + XP bar.
- Bench = the stone ledge along the bottom of the arena; units stand on it, no boxes.
- Bottom-left: big round "Buy XP" thumb button (label + cost), XP ring around it, level in a small circle on its corner, "18/20" XP text above.
- Bottom-right: big round gold disc (coin + "11") with a streak badge (flame + number) on its corner.

**Shop open [C, S]** — opens by itself at the start of each round, NEAR THE TOP, over the enemy half, so you can still place units while buying [S]. 5 cards across the full width (~30 % of the height); big art, the unit's traits written ON the art (icon + name, white with shadow) bottom-left, footer bar in the cost colour with name left and coin + cost right. Odds strip (5 coloured marks + %) under the shop at the right, lock + one round button beside it. Refresh = round gold button stacked above the gold disc. The stage plate hides while the shop is open; only the timer stays [S: "keep the battlefield view complete"]. Left edge swaps to the item grid (2 columns of item icons).

**Unit pieces [C]** — bar over each unit: a small chevron tab at the left (star level lives in it) + segmented green HP + thin blue mana under. Unit info = a DOCKED full-height panel on the right edge: portrait + stars + cost chip, HP bar with "500 / 500", traits (icon + name), ability (icon + name), 3 item squares. Damage chart = collapsible right-edge panel with a tab arrow: portrait + stars + number + bar per unit, 3 tab icons under it (dealt / taken / healing).

**Carousel [C]** — shared round island; every player's avatar has name + level over it; one big round action button bottom-right; scoreboard stays on the right.

**PC vs mobile — what Riot changed and why**
1. Shop: always-on bar at the bottom (mouse reach) [O] → drawer at the top, opened by a button, auto-opens each round [S]. Why: a fixed shop would eat the board.
2. Stage tracker → time only while the shop is open [S].
3. A layout grid that pushes every button to the screen edges for one- or two-hand holding [S]; the centre is only the board.
4. Money actions → large round thumb buttons in the two bottom corners [C]; PC stacks Refresh / Buy XP at the shop's left, lock at the shop's right corner, gold on a tab above the shop [O, S].
5. Hover tooltips → tap; information goes to docked side panels, never under the finger [C]. Players on PC asked for the dock to be optional [S, §1].
6. Chat dropped on mobile (keyboard would cover the screen); emote menu rebuilt for touch [S].
7. Items get their own finger-sized inventory column; drag to preview / equip / combine like PC [S]. 2024 PC item bench = left toolbar, 20 slots, hold to combine [S-search].
8. Same game look on both (parity), mobile a bit brighter and more approachable [S].
9. Habit buttons: 9.24 swapped Buy XP / Refresh once (3–5 games to re-learn) and promised no more swaps [S].

**Visual language — shape, material, light (4K crops, set 327 [C])**
- **Shape follows job:** every TAP thing is round (circle thumb buttons, capsule pills, round icon buttons); every READ thing is a near-square rectangle (cards, docked info panel, tooltip); the hexagon is kept for identity only (trait badges, board tiles, odds marks); the stage plate is a trapezoid with angled ends.
- **Material:** one base = very dark teal-slate, near-opaque; lists (scoreboard rows, odds strip) are NOT boxes but dark translucent bands that fade out toward the board. Icons flat, one colour (cream or teal), no gradient.
- **Gold = "you can press this":** a thin gold/bronze ring sits on every round button and pill, with a dark outer stroke that cuts it off the scene. Read-only panels (info dock, tooltip) have no gold — only a hairline or nothing.
- **Light = value or state, never decoration:** the UI is flat (no bevel, no gloss). Lit things: the Refresh button (gold dome — lighter top, darker rim), the 5-cost card (warm footer gradient + sparkles), the streak (flames round the portrait), an active trait (filled badge colour). Everything else is matte.
- **Colour budget:** saturated colour only on the cost tiers (grey/green/blue/purple/gold card frame + footer) and HP/mana bars; panels and text stay neutral (cream text, dark shadow under small text).
- **Shadow:** soft drop shadow under the round buttons + a dark outline ring, so they float above the bright board; panels cast none.
- **Temperature:** sunlit warm board vs cool dark-teal UI (same lesson as FF, §1b).

**Against our prep screen (r38 shot, set 326) — idea level, owner decides**
| Spot | TFT | Ours now | Idea |
|---|---|---|---|
| Unit cap | huge "4/5" on the floor, prep only | none (slots show only while dragging, B1) | count on the floor in prep |
| Star on board units | in the HP-bar tab | stars on bench only | small star mark at the feet / bar |
| Mid-field icons | nothing mid-field; stage plate top-centre | 3 white icons mid-right | move into a top plate with labels |
| Money buttons | big thumb circles, bottom corners | reroll + lock = rows inside the shop, top-left | reroll near a thumb (fight stays BR) |
| Gold | big number bottom-right + streak | small, shop top-left | bigger, nearer the thumbs |
| Traits | name + have/next, active first, tap card with tiers | icon + count only | add names or a tap card with tiers |
| Shop | hidden when not buying, auto-opens | always shown | keep (we have no round timer) or add a hide |
| Bench | ledge of the arena, no boxes | recessed sockets (R1) | keep R1 or try a ledge |
| Unit info | docked side panel | (check) | dock on the right edge |

## 1f. Battle HUDs of auto-battlers + card battlers (set 407b, 24 Dec 2026, owner order "ด้านล่างมันดูอึดอัด") [C: interfaceingame.com]
- **TFT mobile, fight (2020 captures; newest version not checked):** no team cards. Bottom = bench ledge + one round button per corner. Per unit: star tab + HP + mana bar above it, item icons right under the bar. Unit list = "Damage dealt" panel on the right edge (portrait + number + bar), folds away with an arrow.
- **Dota Underlords mobile, fight:** no team cards. State icon at the left end of each unit's HP bar. Bottom corners = the two leaders with 3 small squares; alliances / items / damage share ONE side panel with 3 tabs.
- **Slay the Spire:** shield + number at the left end of the HP bar, buffs / debuffs = one row of small icons with numbers right under it; the bottom belongs to what the player presses.
- **The Bazaar:** each side has one HP bar with its state numbers on it, no per-item panel.
- Shared: what a unit HAS sits at the unit · the bottom is for pressing or stays scenery · a list of all units is optional and folds away. Caution for ours: two rows of units stand close, so a strip under the back row's bars covers the front row's faces.

## 2. DO — patterns worth using (idea level)

Layout
1. Board stays visible in every prep action (shop, bench, unit info). Popups cover at most the side that is not being dragged to.
2. Group by cause and effect: level · XP · odds · reroll together; gold next to what spends it; tribe count next to its next step ("3/4").
3. Fixed places for habit buttons (reroll, lock, fight). Same place at every screen size.
4. Phone: info in a docked panel; tap = show, tap elsewhere = hide. No hover-only information.
5. One clear main action per screen (fight). Everything else is quieter in size and colour.

Information
6. Colour carries exactly one meaning per screen. Cost tier colour ≠ tribe colour ≠ state colour (owned / star-up / locked). Add a shape or mark as the second signal (already our tribe rule in art-style §3).
7. Numbers the player compares sit in the same spot on every card, same size, right-aligned or centred consistently.
8. Show the consequence, not the rule: "buying this makes a 2★" beats a glow that needs explaining; "3/4" beats a bar.
9. Two-level text: a 2–5 word line on the card, full rule on tap.
10. Cut content before shrinking it (Hearthstone's 7 minions).

Feel
11. Material, not flat boxes: the UI should look like it is made of something from the game's world (wood, stone, metal, cloth, paper) with one consistent light direction — the same top light as the sprites (art-style §2, set 309 F1).
12. Every tap answers within ~100 ms with a small physical move (press-in, snap, slide); big juice only on rare events (star-up, legend, boss kill). Feedback after structure is stable, not before.
13. Motion uses ease-out; springs only for things that would bounce in the real world (a dropped unit, a coin).
14. Warnings by one small animated element (pulse, colour shift), not a text banner (FF Resonance minimap ring).

Craft
15. A written system before pixels: spacing unit (4/8 px), 2 fonts max (one display with character, one plain for numbers/body — ours since set 196: display Mitr · body IBM Plex Sans Thai · numbers IBM Plex Mono, the mono face only for digits), 3–4 text sizes with clear steps (≥ 1.25×), one icon style (same stroke/outline weight, same pixel density as the sprites).
16. Pixel-art consistency: UI art at the same pixel size as the sprites, integer scaling only, no smooth-scaled pixel icons next to crisp ones, no vector icons mixed with pixel icons.
17. Check every screen with the game running behind it, at phone size, late-game state (ui.md phone audit).
18. One set of art = one hand. A new asset that looks different from its neighbours is redone or removed.

Seen on screens (§1b)
19. One shape motif, used for cursor, active mark, nodes and emblem. Pick ours once; use it everywhere small.
20. UI colour temperature opposite to the scene's (warm scene → cool UI, or the reverse), so panels never need heavy shadows to stand out.
21. Active/selected = a small lift, an outline on the sprite, the motif mark. Not a new colour block.
22. State as material or as a price colour: frozen in ice, unaffordable price in red, disabled row greyed in place.
23. Counts that belong to the board are written on the board (unit cap on the floor); the bench is furniture of the arena where the layout allows.
24. A link between a list and the scene is one repeated tiny mark (letter/number tag), not a line.

Seen on screens (§1c)
25. **One status column that never moves** across every phase of a run (Balatro): goal, score, money, round, run info, options always in the same strip; only the centre changes between shop / pick / fight. Ours: the prep HUD strip should stay put in battle and result.
26. **Price on the button that spends it** ("Reroll $5") and a price tab on top of every item (Balatro, Underlords) — never a separate cost legend.
27. **Compare at the moment of buying:** while browsing the shop, each owned unit shows the +/− change the item would make, in green/red (FF Resonance shop). Ours: hovering/holding a shop unit lights the tribe count it would change ("3/4 → 4/4") on the board.
28. **Pick-one overlays keep the board one tap away:** 3 choice cards over a dimmed board + a "show board" toggle + the countdown on top (Underlords item pick).
29. **Turn order / timeline as a thin line with small heads** across the top or bottom (FF Resonance top, Triangle Strategy bottom), next actor raised. Information on a line, not in a box.
30. **Terrain / state info as bare text on a thin rule** in a corner (Triangle Strategy "Pavement · Height 6"), no panel behind it — the scene stays the hero.
31. **Mission card before the fight:** title, win condition on one coloured header, lose condition on another, 2 small facts (Triangle Strategy battle preparation). Ours: the stage/boss intro could show "win = … · watch out = …" in this two-header form.
32. **Colour = one meaning, kept for the whole game** (Balatro: blue chips, red mult, gold money on every screen). Pick ours once (gold, HP, tribe) and never reuse those colours for decoration.

Polish techniques (V2.0, TFT study 26 Nov 2026 — why a HUD reads "smooth"; idea level, never TFT's gold/hextech look)
33. **Frames have light, not a flat line:** 2-tone edge (light on the light-facing side, dark on the other) + a thin inner shadow inside the frame, so a box reads as a solid plate. Same light direction as the sprites. A uniform 1–2 px grey outline on every box = wireframe look.
34. **Value steps between layers:** scene → HUD plate → card well → art → text, each clearly darker or lighter than the one under it. Two layers at the same value (card = plate colour) blur together.
35. **Edge scrim:** a soft gradient darkening the 3D scene under the top and bottom HUD bands, so a translucent plate never sits on bright, busy ground.
36. **Text never sits bare on art:** a soft dark patch / gradient under stats and names (TFT paints it into the crop); stat numbers in one fixed strip, not floating over the creature.
37. **Crop per creature, by hand:** each card shows the creature's face / identity; one generic scale + clip shows a wall's grey smear. Store the crop per creature (hub setting at ทำจริง).
38. **Tier colour as light inside the card** (backdrop glow, gem, name sheen) while the frame stays calm — or the frame colour, but never both loud.
39. **Main action looks pressable:** Fight = a raised game object (frame + thickness, S2) that wins the screen by its own frame + size (**no glow edge since set 369b, owner clash 3 = hallmark gate 29**; built samples still carry it until the next shop sample round), **owner set 301 B1 (set 302): exactly as the owner target picture (owner's PC only, set 318 D1) `claude/preview-set301/S301-owner-target.webp`** — dark blue plate (#13456a → #0a2238), gold frame, ~~glowing cyan inner edge (#6fe0ff)~~ (dropped set 369b), crossed-swords icon left of the label, the only shape with four cut corners (sample r43, claude/ui-sample-268 note 221). It is no longer required to be the brightest plate in grey (replaces the set 212 / set 300 pale-blue brightest-plate rule); a flat grey box still reads as disabled. Empty bench slots = recessed sockets (inner shadow) with a "+" mark (owner target), not see-through boxes.
40. **Motion language written once:** press-in on tap, cards slide in with a small stagger (30–50 ms), ease-out, near-upgrade state animated, phase banner on phase change. Small and consistent beats big and random.

## 3. DON'T — genre failures

1. Shop/popup that hides the board (Auto Chess mobile).
2. PC layout shrunk onto a phone; tap targets under 44 px for main actions (ui.md floor is 24).
3. Tooltip under the finger, clipped by the frame, or covering the next tap target (Bazaar/Backpack comments).
4. Decision-changing rules that live only in the wiki or in fine print (SAP "until end of battle", TFT odds before the level bar).
5. Moving habit buttons between versions.
6. Finger work with no decision in it (manual juggling, double confirms on cheap reversible actions).
7. Beautiful scene with default-looking menus on top (FF Resonance reviews).
8. Assets from different hands side by side (FF Resonance portraits).
9. Effects heavy enough to drop frames on a phone.
10. Everything the same size and weight — when all is emphasised, nothing is.
11. Many identical rows at one weight (FF Resonance menu) — pick what the eye lands on first in every panel.
12. A big title or banner left visible under an open panel (Auto Chess "BATTLE" under the shop).
13. Bars thinner than ~6 px on a phone.

## 4. "Looks AI-made" tells — and the fix

A tell is a default nobody overrode. One or two is coincidence; six or more reads as generated [S]. Before showing a sample, count them.

| Tell | Fix for this game |
|---|---|
| Purple/violet or cyan-on-dark gradient palette | Palette taken from the arena art (art-style: warm high-fantasy, rich not neon) |
| Dark panel + glowing neon accents | Light comes from the scene; UI accents are flat pigment colours | — the Fight glow edge is dropped too (set 369b clash 3, DO 39); clash 3 covered Fight only, other owner-picked light (card body glow, 342o duplicate gold edge) stays
| Glass/blur panels everywhere | Blur only where a layer truly sits over the 3D scene; otherwise a solid material. **Audit: set 207 P2 "glass panels".** |
| Gradient text | Solid colour text with a 1-px dark outline or drop on busy ground |
| Rounded card with a thick coloured stripe on one side | Full frame in the tier colour, or a corner mark; no side stripe |
| Very large corner radius; same radius on everything | Small radius or cut/pixel corners; radius differs by role (card vs chip vs button) |
| Hairline border + wide soft shadow together | Pick one: hard pixel edge (ours) |
| Identical card grid, icon tile above a heading | Vary by role; icon beside the label |
| Nested boxes in boxes | Flatten: spacing, dividers, type weight |
| Equal spacing everywhere | Tight inside a group, wide between groups |
| One default sans font (Inter-like) for everything; flat size steps | One display face with character + one plain face; ≥ 1.25× steps |
| Emoji as icons | Drawn icons in the game's pixel style. **Audit: any emoji left in game screens.** |
| Bounce/elastic on everything; fade-up on every element; hover zoom | Ease-out; motion only where it explains something |
| Pill button with "→" | Button shaped like a game object; label is a verb |
| Tiny uppercase label above every section ("eyebrow"), 01/02/03 markers | Remove; let layout show structure |
| Cream/beige "safe" background | Ground colour chosen from the scene |
| Buzzwords, filler subtitles, every label explained twice | Short Thai verbs the owner approved; no helper text unless a tester got stuck |
| Centered everything, perfect symmetry | Layout follows the hand: thumbs at the bottom corners, eyes on the board |
| Rough "placeholder" mascot/illustration | Ship nothing rather than a weak drawing |
| Disabled shown by fading alone [hallmark 39a, set 369] | Three signals at once: grey fill + dimmed label + no press response/sound; stays in place (DO 22); if the player is looking at it, say why ("ทองไม่พอ") |
| A button label wrapping to two lines [49a] | Shorten the label; check TH and EN at the narrowest screen |
| Text crowding the edge of its box [72] | Inner gap ≥ max(8 px, 0.5 em) at the sides, ≥ max(4 px, 0.3 em) top/bottom |
| One word in a heading set apart by colour, weight or underline [38iii] | Whole heading one way; a line break or a second line at a second size |
| Meta text joined by 2+ middle dots "A · B · C"; arrow glued to a label "ดูต่อ ›" [63] | Line breaks, columns or a thin rule; one dot at most (DO 30 "Pavement · Height 6" = one dot, fine); the label is a verb |
| Small labels in tracked capitals (EN build) [67] | Body face, a step smaller, sentence case, no extra letter spacing |
| A celebration popup for something the player already sees; one fact printed in 4+ places [16, 69] | Silent success (the change on screen is the feedback); each fact once, where it does work |
| Pure white / pure black as a UI colour [7a] | Tint toward the UI tone (godot/data/tone.json); pixel-sprite outlines are art, not UI: leave them |
| Grey or same-tone text on a coloured or dark surface [41] | Each surface has its paired text colour; button text never within ~5 % lightness of its fill; check tribe-coloured card bodies |
| Nested cut corners that do not match [craft] | Inner cut = outer cut − the padding between them, ≥ 2 px |
| Animating a box's size [10a] | Tween position / scale / modulate on a wrapper, never size or min-size of a Control |
| Controls with only the stock states [26b, interaction-and-states] | Plan 8 states: default, hover, focus, pressed, disabled, loading, error, success (Godot StyleBoxes give 5) |
| Two filled (primary) buttons on one screen [patterns] | One filled primary per screen; a popup counts as its own screen; the rest outline/flat |
| Hover text on everything, sentences that explain how to click [owner, 23 Dec, set 339zzf] | Text only where it says something the screen does not: icon-only button = its name, number with a hidden sum = the breakdown; a label is never repeated |
| Symbols instead of words, manual-like texts [owner, 28 Dec, set 414] | Player text = a plain Thai sentence, no "→" and no "·" inside it, one word per thing, no maker's notes; counts + guideline: claude/research-set414-wording.md (exact words wait for the owner's OK on the table) |
| Text baked into art [imagery] | Never: the game ships TH + EN; text is always a Label over the art |
| Dark mode made by inverting colours [dark-mode] | Re-derive: hue stays, each raised level ~3 % lighter, accent a bit lighter and less saturated, body text one weight lighter, shadows off |

Why it happens: a model falls back to the most common pattern when nobody decides. So the cure is a decision made **before** drawing and written down — see §5.

## 5. Pre-design check (the skill runs this)

1. **Name the screen's one job** and its one main action. **Screen brief (V2.9, set 363 A1):** one line "the player arrives wanting to ___ · came from ___ (what they just did) · leaves to ___", and the screen's **state list** — default · empty / first run · locked · can't afford · full (bench/board) · error, where each applies — every state drawn or written in one line before ทำจริง.
2. **Pick 2 references by name** from §1 for this screen (one for layout, one for feel) and say what idea is taken and what is deliberately different.
3. **Write the three decisions that are not defaults** for this sample (e.g. material = carved stone tabs; corners = 2-px cut; reroll = a physical dice object). No three decisions → not ready to draw.
4. Draw / build.
5. **Tell count** against §4 on the screenshot; list each tell found; ≥ 3 → fix before showing the owner, except anything the owner picked (agreed list / notes.md / docs / Relay) — that one is never changed on Claude's own, ask A1/A2 (set 211 A1).
6. **Genre check** against §3 (board visible, tap sizes, tooltip place, fixed buttons) + §9 A2 contrast · A3 greyscale · A6/A8 tap alternative + size · A7 flash rate · A10 still targets · C3 confirm/undo (V1.8) · D1/D2/D4 when the screen has a HUD, pops or player text (V2.9).
7. Show the owner with one line: references used · three decisions · tells left and why. Every check of steps 5–6 ends as ✓ / ✗ / ไม่ได้ตรวจ (+ why) — not checked never counts as a pass (§9 D5).
8. **At ทำจริง:** notes.md gets the screen's acceptance list (§9 D7) for the owner to tick on the build.
9. **Same-size compare + medium list (V2.11, set 369, from hallmark):** shoot the build at the reference's exact size, compare mass / spacing / entry point and name the single biggest difference; label each screen region "drawn in code" or "picture" and never switch a region's medium without saying so.

**Review habits (V2.12, set 369b, hallmark MIT ideas — owner pick; no subagent reviewer without the owner's OK (set 343), no lint hook/script (set 300/363)):**
- H1. Pre-build score: rate the planned screen 1–5 on idea · hierarchy (squint) · execution · specific (could belong to no other game) · restraint · variety; any < 3 → revise before building.
- H2. Decisions header: the sample's notes.md opens with a fixed block — decisions, the critique line, every rule waived + its reason.
- H3. Signature: name the one thing a player remembers on each screen (shop = the creature cards) and show it at its best.
- H4. Mirror test: would a neighbouring game get this exact combination? yes → change one decision, say which. Nearest-competitor test: put its name on the screen; still works → not specific yet.
- H5. Directions (with §8): set aside the screen you would make anyway; three far-apart directions, two lines each; build the one a design lead would fight for.
- H6. Material inventory in one line: real / pictures / absent.
- H7. Hero first: build the main state of one screen, check it, then the rest.
- H8. Two comps differ on ONE axis only (the rest held fixed). The owner still decides the number of rounds (ui-preview).
- H9. Generated pictures (Gemini / ChatGPT / PixelLab): take their composition, not their compliance; "the reference had it" never excuses breaking a rule.
- H10. Review question: does the decisions line describe the screen in front of you? Name the largest gap.
- H11. Three findings: Seen before (template / known game, name it) · Clean (anything without a job) · Carried (the idea lives in one spot and stops).
- H12. Deletion test: remove a decorative element in your head; the screen still says the same → it is too weak or too small.
- H13. Redesign: ask "what did the old version do better?"; depths never blend — full / restyle (layout kept) / polish (only what a tell names); a polish that finds the concept wrong says so and asks (owner rule set 339j).
- H14. Redesign keeps content + wiring: note node paths, signals, export names, test hooks before; check after; anything dropped is written with a reason.
- H15. Read in four lines before changing: what it is for · what works and stays (≥ 1) · what reads generated · what is broken. Before/after shots side by side for the owner.
- H16. Look at the shots before weighing any checker's findings.
- H17. Self-review in the same chat: re-read the shot cold, run H10–H12 on yourself, write "in-thread".
- H18. Verification budget: one batched inspection, one fix batch, at most one confirming round.
- H19. Plan restated twice → stop narrating and build; long chats compact, so notes.md + the decisions header are the memory — re-read them.
- H20. Quick / rough rounds never relax contrast, the floor rules or the decisions record.

## 6. Open points for the owner (struck-through items are closed)
- ~~Glass panels~~ → **closed set 212:** near-solid panels (alpha 0.94, prep.gd GLASS). Emoji in game screens: still to audit.
- ~~Display font~~ → **closed (set 318, owner A1):** display Mitr · body IBM Plex Sans Thai · numbers IBM Plex Mono — shipped since set 196 (godot/scripts/ui/theme.gd, credits in test_credits).
- UI material: which world material the frames are made of (links to art-look target sheet, Gate 1).
- ~~Shape motif (DO 19)~~ → **closed set 212 (owner B1):** cut corners (chamfer, radius ≤ 7, theme.gd box) = the arena floor slabs. Same cut on every box stays a known tell (owner pick). **Set 299 (owner, 24 Nov): the MAIN shape from now on = box with TWO opposite cut corners (top-left + bottom-right, straight 45° cut, 1 px edge line) — the set 299 slot head frame / E4 card (`_cutpts299` in the g286 sample). Every new design (cards, chips, buttons, panels, frames, tags) uses this shape; rounded corners / diamonds only when the owner asks.**
- ~~UI temperature (DO 20)~~ → **closed set 212 (owner R5-A2):** cool slate panels + steel-blue line + pale blue Fight plate (godot/data/tone.json). Revisit only if art-look Gate 1 changes the arena light. · **Fight colour reopened set 301 B1:** dark blue + gold frame + cyan glow (DO 39); panels in the owner target = dark navy + gold trim (sample r43, not yet ทำจริง).
- FF Resonance screens seen (§1c, V1.5). Still unseen: Hearthstone Battlegrounds tavern, Backpack Battles, The Bazaar board. (HD-2D on a phone: seen, §1d COTC.) §1 lines for those stay [K]/[S-text].
- Image sources (12 Nov 2026): https://interfaceingame.com/games/teamfight-tactics-mobile/ · https://interfaceingame.com/games/dota-underlords-mobile/ · MobyGames Super Auto Pets screenshot · a fan wiki capture of the FF Resonance equipment screen (via image search). No image is stored in the repo.
- Image sources (12 Nov 2026, V1.4): https://interfaceingame.com/screenshots/brawl-stars-main-menu/ · https://interfaceingame.com/screenshots/teamfight-tactics-mobile-main-menu/ · https://interfaceingame.com/screenshots/dota-underlords-mobile-game-summary/ · title/tag lists of clash-royale, brawl-stars, hearthstone, genshin-impact game pages. Not seen yet (page failed to show): Clash Royale main menu, TFT lobby.

## 7. Hub / home screen and result screen (the "game hub")

The hub is the first screen and the one seen most often. Its one job: **start the next run in one tap**, while showing what the player owns and what is next. MVP1 is offline single-player (CLAUDE.md scope), so the genre's shop / season pass / chat / clan slots are NOT ours — never fill those slots with fake buttons to make the screen look full (that is an AI tell, §4 "filler").

### Screens seen [C: interfaceingame, 12 Nov 2026]
- **Brawl Stars main menu (phone, landscape):** centre = the chosen character, big, standing on plain bright ground, with rank + power badges floating over it. Top-left: profile chip + trophy progress. Top-right: 2 currencies + menu button. Left edge: 3 stacked icon buttons (shop, characters, news), each with a red **count** badge. Right edge: 3 (friends, club, chat). Bottom-left: season-pass card with a progress bar "33/100" + badge. Bottom-centre: current mode card (mode, map, time to the next event, info button). Bottom-right: PLAY — the widest, warmest, thickest-outlined object on screen.
- **TFT mobile main menu:** centre-right = the player's mascot, big, over a painted landscape. Thin top bar: avatar + name left; one currency + 4 small icons (profile, collection, bell, settings) right. Left: only 3 large rows, each = round icon + word (Rewards with its level bar under the word, Store, Team planner) — words, not an icon grid. Bottom-left: pass banner card. Bottom-right: round mode button (shows the mode name under it) touching a wide chevron PLAY button. About 6 choices on the whole screen.
- **Underlords game summary (result):** a large paper sheet on the left 2/3: placement title + mode, the commander portrait, the final team as a grid with star ranks, the alliance icons row, then 3 big numbers with labels (rounds won · unit damage · gold earned), then a story strip "scroll to read more". Right side: PLAY AGAIN largest, LEAVE MATCH smaller under it. The 3D board stays visible behind the sheet.
- Titles seen only [S-text]: Clash Royale "Main menu" / "Battle Deck" / "Chest reward" / "Match over"; Brawl Stars "Choose event" (mode picker) / "Victory" / "Collect the rewards"; TFT "Select mode" (27 shots = the mode picker is a big screen of its own); Hearthstone "Dalaran" (hub drawn as a map).

### Hub DO (H-rules, idea level)
- H1. **Play = bottom-right, biggest, warmest colour, a game object** (Brawl, TFT; Clash Royale puts it bottom-centre in portrait [K]). The mode in use sits on or touching Play, so the player sees what they start.
- H2. **Centre = what the player owns, not a menu.** A hero, mascot or team on a stand. Ours: the player's last or favourite team standing on the 3D rune plaza — the hub becomes a display case for the game's own art.
- H3. **Status is thin and on top:** identity top-left, resources top-right, small. Nothing to tap there except settings/profile.
- H4. **Few choices in view (≤ 6), split by hand:** often-used near the thumbs, rare things behind a menu. TFT shows 3 big word rows instead of 9 icons.
- H5. **Progress lives on the button:** a bar + "n/m" on the card that leads there (pass card, rewards row). The hub answers "what is next for me" without a tap.
- H6. **Badges only for something new, as a count,** and they clear when seen. A hub full of red dots = noise.
- H7. **Mode/event card next to Play** with what changes (name, map, a timer when one exists).
- H8. **Word + icon on hub buttons** (TFT rows, Brawl's labelled icons). Icon-only is for the small top bar.
- H9. **Play carries its context on both sides** (Marvel Snap: deck chip left of PLAY, rank number right; Underlords mode select: 2×2 art tiles + detail panel + BEGIN MATCH bottom-right). Ours: team/mode chip beside Start.
- H10. **Bottom tab bar only when there are 4+ real places**; the home tab is centre and raised (Marvel Snap, portrait). Landscape games (Brawl, TFT, Underlords) use left/right word columns instead — that fits our landscape phone.

### Result screen DO
- R1. Placement or win/lose as the biggest line; the final team shown as it ended (stars); 3 numbers max, each with a label; story/details below a fold.
- R2. **Play again = biggest button, where Play was** (top-right on Underlords; keep ours on the same hand as the hub's Play). Leave = smaller, under it.
- R3. The scene stays visible behind the result sheet (the sheet is paper/stone of the world, not a dark overlay).

### Hub DON'T
- No empty shop/pass/social slots in an offline game. No "coming soon" buttons.
- No icon grid of 9+ equal tiles (§4 identical grid tell).
- No full-screen modal popups on launch stacking before the hub (daily reward, news…) — one at most, skippable.
- No moving Play between versions (§3.5).

## 8. Idea mode — when the owner says what they want changed

The owner describes a change ("ปุ่มนี้ดูจืด", "อยากให้หน้าแรกน่าเล่นขึ้น", "ช่องร้านค้าอ่านยาก"). Claude:
1. Names the screen and the problem in one line (what job is failing: reading, finding, tapping, feeling).
2. Looks in this file first (§1, §1b, §2, §7). Only if nothing fits: one look-up round in §0 hubs (2–4 games from the "which games" list), noted with [C]/[S-text].
3. Offers **2–3 ideas, each from a named real game**: what that game does · how it would look in ours (our cut-corner slate panels, pixel sprites, Thai labels) · what we deliberately do differently · cost (small / medium / big). Recommend one. Label A1/A2/A3 (replies.md), then the buttons.
4. Checks each idea against §3 DON'T, §4 tells and MVP1 scope before offering it; an idea that needs a system outside MVP1 is named as such, not offered as a pick.
5. After the owner picks: the normal path (ui-preview sample, or ui-work build). New facts learned go into §1/§7 the same commit.

## 9. Usability + accessibility rules (V1.7, set 290 — owner A1: general game-UX rule sets folded in, no outside skill installed)

Three rule sets, cut to what fits ours (phone landscape · auto-battler · Thai text · many small icons · no voice). Evidence: [S] = page read 24 Nov 2026 (gameaccessibilityguidelines.com basic + full list, NN/g article, Unity blog) · [S-search] = web-search excerpts 23 Nov 2026 · [K] = Claude's memory of the source (the Pinelle PDF link returned 404 on 24 Nov, so B stays [S-search] + [K]). Lines already in §2/§3 or ui.md are only pointed to.

**A. Game Accessibility Guidelines — basic tier, the parts that apply [S-search]**
- A1. Readable default text size; text ≥ 10 px stays the floor (ui.md phone audit). Thai needs more than Latin: tone marks stack, so key numbers and names one step bigger than body.
- A2. High contrast between text/icons and what is behind them: aim ≥ 4.5:1 for small text, ≥ 3:1 for big text and icons (WCAG figures). Text over the 3D scene always gets a plate or a 1-px dark outline (§4 "gradient text" fix).
- A3. Never colour alone for anything that changes a decision (tier, tribe, owned, buff/debuff, ally/foe): add a shape, icon or number (§2 DO 6 · art-style §3). Check one screen in greyscale before showing the owner.
- A4. Game speed can be changed (battle ×1/×2) and long or repeated content can be skipped (battle replay, intro, result count-up) — see also B5.
- A5. Subtitle-style text (story lines, boss intro, if any): solid or semi-opaque plate, ≤ 40 characters per line [S-search].
- A6. Controls: our input is taps/drags only, so remapping does not apply; the motor part becomes: no time-pressured precision drags, a tap alternative for every drag (tap unit → tap slot), targets ≥ 24 px (aim 44, §3 DON'T 2).
- A7. Flash safety: no element flashes more than 3 times per second, and no large saturated-red flashes [S, Unity]. Hit flashes on cards/units (set 293 ③) are capped — one flash per card per 1/3 s, merged when many hits land at once.
- A8. Phone touch targets ≈ 15 mm square where possible [S, Unity] — larger than the 44 px aim; when a part is smaller (e.g. card stat slots), make the whole parent (the card) the tap target instead.
- A9. Interactive things look interactive: a frame, plate, bevel or press state on anything tappable; plain text/icons are never secretly tappable [S, full list].
- A10. Targets that need a precise tap stay still: cards, buttons and slots do not slide, reorder or resize while the player may be aiming at them (animate around them, or reorder only between phases) [S, full list].
- A11. Every setting is remembered between sessions (speed ×2, sound, text size…) [S, basic].
- A12. (Later, with the settings screen) text size and UI scale can be raised; layouts must survive one step bigger without clipping Thai text [S, full list].

**B. Pinelle, Wong, Stach — "Heuristic evaluation for games", CHI 2008 (10 heuristics from usability problems in reviews of 108 PC games [S-search]; names [K])**
- B1. Consistent response to the player's actions — the same tap does the same thing on every screen.
- B2. Settings for video, audio, difficulty and game speed.
- B3. Predictable, reasonable behaviour of computer-controlled units — for us: the targeting rule must be readable from the battle (who hits whom); a surprise target = a UI/feedback bug even when the rule is right.
- B4. Unobstructed view for the current action (§2 DO 1 · §3 DON'T 1, 3).
- B5. Skip non-playable and often-repeated content.
- B6. Intuitive input mappings (here: drag = move, tap = info, long-press never the only path).
- B7. Controls easy to manage, sensitivity right (drag dead-zone, no accidental sell).
- B8. Information on game status always available (§2 DO 25 status strip).
- B9. Instructions, training and help (tap-for-rule, §2 DO 9; first-run hints only where a tester got stuck).
- B10. Visuals easy to read and little micromanagement (§3 DON'T 6).

**C. Nielsen's 10 usability heuristics applied to games (NN/g) — the ones that add something [S-search + K]**
- C1. Visibility of system status: every state change is shown where the eye already is (HP bar on the unit, gold change at the gold number, a "+1" pop) — NN/g's example is the always-visible health meter.
- C2. Recognition over recall: the player never has to remember something from another screen — show tribe progress, item effects and enemy traits on the screen where they matter (§2 DO 27).
- C3. Error prevention + undo: cheap, reversible actions have no confirm; costly or irreversible ones (sell a 3★, end run) get one confirm or an undo for a few seconds — never both missing, never a double confirm (§3 DON'T 6).
- C4. Contextual HUD: show an element only in the phase that uses it (e.g. shop hidden in battle) instead of permanent clutter — but the status strip stays (DO 25).
- C5. Match the real world: icons and words the player already knows (sword = attack, shield = armour, flame = burn); new names only for things with no real-world match.

**D. Spec + review habits from a game-studio skill set (V2.9, set 363, 16 Dec 2026 — owner A1 B1 C1–C4, D2)** — ideas only from Donchitos/Claude-Code-Game-Studios (MIT; skills ux-design, ux-review, team-ui, art-bible + agents ux-designer, ui-programmer, accessibility-specialist, art-director, read-only via gh api at commit abc0de79). No text, template, script or hook taken; their multi-agent pipeline (team-ui), keyboard/gamepad/screen-reader/RTL/remap/subtitle parts and WCAG audit tables do not fit us (phone taps, no voice, one owner + sample loop).
- D1. **HUD tier table** (C1): every HUD screen (prep/shop, battle, result) gives each element one tier — **must show** (always) · **by phase** (only in the phase that uses it, = C4) · **on demand** (tap to open) · **hidden** (+ what carries that information instead) — plus a **dropped-first order** for when space runs short (740×330, the longer language). Written in the sample's notes.md; works with §10 R3's budget.
- D2. **Notification queue** (C2): each pop / toast / banner type is written once: trigger · place · how long · how many on screen at once · priority · what happens to the rest (wait in a queue, merge as "+3", or drop). The numbers are picked per screen in the sample round and asked to the owner — no default count here.
- D3. **Reduced motion** (C3): a setting "ลดการเคลื่อนไหว / Reduce motion" (with the settings screen, A11 remembered, A12): slides and pulses become an instant cut or a short fade; screen shake and big flashes off; looping motion (§10 M2) stops. Every motion in the M1 language also states two things: **interruptible?** (a new tap finishes or cancels it at once — default yes for panels) · **under reduced motion** → cut / fade / keep.
- D4. **Text room + timing + sound** (C4): every label with player text is laid out for the longer of TH / EN **+ 40 %** extra room (later wording and font changes); layout-critical labels get a max character count in notes.md. Text that needs a tap or a decision never disappears by itself in **under 5 s**. Sound has separate volumes for music · effects · UI (+ master), remembered (A11).
- D5. **Not checked ≠ pass** (B1): every check of the tell count, the genre check and the §9 walk is reported as ✓ / ✗ / ไม่ได้ตรวจ (+ why, e.g. "no battle shot this round"); a missing shot or state is never counted as passed.
- D6. (removed set 339zc, owner 21 Dec: no colour-blind checks or simulations any more; do not add back. Greyscale A3 stays.)
- D7. **Acceptance list at ทำจริง** (A1): notes.md gets at least 5 checkboxes the owner can tick on the built screen without other docs — the screen's main job works · the way back / close · the empty or first-run state · one accessibility item (contrast, greyscale, or tap size) · no visible wait after the tap that opens it. More lines when the screen needs them.
- D8. **Back, Esc and focus on open** (V2.10, set 366 G1 — set 363 round 2 E1): every screen or popup writes its **entry ↔ exit pairs** (each way in has a way back out, written in the sample notes) · **Esc / Android back = close the top popup or go back one screen, never quit the game** (quitting only from a menu item with one confirm, C3) · each popup names the **one control selected when it opens** (keyboard / itch.io PC: Enter presses it, arrows move the selection, the selection is always visible) — usually the safe choice, never a destructive one.

**E. States + controls (V2.12, set 369b — hallmark MIT, ideas only, owner pick)**
- E1. Eight states per control (§4 row): Godot styleboxes cover 5 — add loading / error / success where the control can reach them. A new button type gets one stacked, labelled 8-state sheet (memory "small parts = sample list").
- E2. Press = a 1 px drop or one step darker (= §10 S2). Loading = inline progress, the label stays readable, the width never jumps.
- E3. A disabled control near the player's attention says why ("ทองไม่พอ / Not enough gold"; extends §10 I1).
- E4. Empty state: one line what is empty, one line why it matters, one action; never a bare "No results".
- E5. Errors: what happened · why if known · what to do; no "Oops", no "!" (TH + EN).
- E6. Loading indicator only after 150–300 ms, then shown ≥ 300 ms; a "Loading…" word past 2 s.
- E7. Undo over confirm: reversible actions run at once with Undo for 5–10 s (number for C3); irreversible ones keep a confirm.
- E8. Popups: input behind is blocked; three exits (Esc / back, tap the backdrop, a visible close); first focus on the first control (D8). A popup is the last answer, after an inline change or disclosure (§2 DO 1).
- E9. Toasts: one corner, the newest pushes the stack one way, nothing else moves, 4–6 s, pause on hover / focus; an error toast carries one retry and never leaves by itself (D2; D4's ≥ 5 s for decision text still applies).
- E10. Never show "saved / done" unless it really persisted (A11).
- E11. One filled primary per screen, a popup = its own screen, never two filled side by side (§4 row); ≤ 2 button sizes, ≥ 6 px apart in height; sell / discard in secondary style unless it is the screen's one action.
- E12. Icon button: the icon side is padded by the vertical padding; an icon aligns with the first line of multi-line text.
- E13. Ideas: press physics (with S2) = hard zero-blur offset shadow under pressables, hover moves away from it, press slams onto it · list selection "cursor row" = the chosen row filled with the accent, hard step, no fade.
- E14. Copy: "Continue" only as a flow's second step, otherwise name the action. EN generated-voice tells (extends the §4 buzzword row): "Reimagine", "Whether you're X or Y", "It's not just X, it's Y", "Say goodbye to", "game-changer", "journey", colon titles, "Click here", rebuttal cadence ("Not a feature. A platform.") 3+ times.
- E15. No hard-coded number / date formats: TH / EN thousands separators, date order, Buddhist vs Gregorian year if dates ever show.
- E16. In-game data panels: damage chart = horizontal bars, never a pie (§1e).

**How the skill uses §9:** in §5 step 6 (genre check) also walk A2 (contrast), A3 (greyscale check), A6 + A8 (tap alternative, target size), A7 (flash rate), A10 (still targets), C3 (confirm/undo) and, when the screen has them, D1 (HUD tiers), D2 (pops), D4 (text room) and D8 (back / Esc / focus) on the screenshot; list any miss with the tells, each check as ✓ / ✗ / ไม่ได้ตรวจ (D5).

## 10. Craft rules — light, colour, shape, type, motion, Thai text (V2.1, set 300 side-task, owner A1, 27 Nov 2026)

Owner order: "how do pro game UIs handle light, colour and shape — find detail, or helper skills on GitHub". Claude research pass + Gemini second opinion (gemini-3.8-flash-high, judged from a text description, no screenshot). Lines already in §2 are only pointed to. **px in §10 = one pixel of the base-resolution game screen (the art pixel the sprites are drawn in), not a phone-screen pixel** (on a 1920-wide phone one base px is ~2.25 screen px). Reviewed for clashes the same day (set 300 review: B1, C1, D1, E1). Evidence: [S] page read · [S-search] search excerpt · [G] Gemini idea, not checked in our build yet · [K] Claude's knowledge. **GitHub skills checked (set 300): none installed** — set 290 A1 + HARD RULE 9 ②; their useful ideas are folded in here instead (list at the end of this section).

**Light + value**
- L1. **Greyscale first** [S-search]: convert the shot to grey before judging colour; main action + numbers must still lead. Same check as §9 A3, but run it FIRST, not last.
- L2. Bevel = §2 DO 33. **Chamfer corner rule** [G]: on a 45° cut the diagonal pixels take a mid tone (between the light and the dark edge), so the cut does not turn into a muddy stair-step.
- L3. Value tiers (refines §2 DO 34) [G], measured as lightness on the greyscale shot: **text + glyphs are the brightest thing on screen (90–100 %)** · main button plate 65–75 % (the brightest PLATE, DO 39 — except the owner-picked dark-blue Fight of set 301 B1, which wins by frame + size instead; no glow since set 369b) · panels 20–30 %. Not "button plate brightest overall" — that kills light text on it. If sunlit floor out-shines the UI, the fix is a scrim (L4) on the UI side; capping the arena exposure is arena light = skill `art-look`, never a UI change.
- L4. **One scrim system** (extends §2 DO 35, not a second scrim): the same soft darkening covers the top/bottom HUD bands AND, in prep/shop, the area behind the shop/bench drawer (15–20 % darker), because 0.94 panels still let bright floor speculars through [G].

**Colour**
- C1. **60-30-10** [S-search]: ~60 % panel colour (tone.json slate) · ~30 % secondary · ~10 % action accent, used only on things that are tappable or change a decision. The meaning colours of §2 DO 32 (gold, HP, tribe…) are a separate small fixed set, outside the 60-30-10 count, and never used as the action accent.
- C2. **Indexed palette** [S: Beastieball]: one colour table in tone.json; every UI part refers to a slot name, never a raw hex. Global tweaks + theme swaps in one place.
- C3. **UI less saturated than the scene** [S-search]: saturation is kept for creatures, VFX and rewards; a UI as loud as the scene turns to mud.
- C4. Tint every neutral (panel greys, rules, muted text) toward the UI hue; never zero-chroma grey (OKLCH chroma 0.005–0.018) [hallmark, set 369b].
- C5. Four layers in tone.json: ground · ink · 5–9 tinted neutrals · one accent + its paired accent-ink text colour; focus colour on the accent hue (chroma 0.18–0.22, L within 5 % of the accent); ramps derived in OKLCH offline.
- C6. Gradients: at most 3 stops.
- C7. No stock look: never ship Godot's default theme greys / blues, default StyleBoxFlat, default ScrollBar / caret / selection styles (extends §3 DON'T 7).
- C8. Refused palettes: near-black + one neon accent · pale ground + one timid accent · a hue picked because the genre "uses" it (fantasy purple).
- C9. Each meaning colour (§2 DO 32) is bound to one meaning and never swapped — a swapped meaning colour lies.

**Shape**
- S1. Motif = §6 (two opposite cut corners). **Cut size by role** [G, set 300 review C1]: the cut of the owner-picked set 299 sample frame (`_cutpts299`) is the MAIN size for panels/cards; chips/badges use half of it, rounded to an even number. Even numbers preferred (odd steps break at integer scale); if the sample's cut is odd, keep it (owner pick) and tell the owner at ทำจริง.
- S2. **Main button = a game object** (with §2 DO 39): 2 px thickness under the plate (even, S1); on press the plate sinks AND its label/icon move down the same 2 px, the bottom thickness flattens [G].
- S3. **9-slice frames** [S-search + G]: NinePatchRect margins = cut size + line width (e.g. 5 px for 4 + 1); centre and edges set to Tile, not Stretch; ornate edges as separate pieces, never stretched.
- S4. **Icon silhouette test** [K]: fill each icon solid black at its real size; still recognisable = pass.

**Type (Thai + numbers)**
- T1. **Thai stacks four levels** (below-vowel · consonant · above-vowel · tone mark) [G + K]: line spacing ≥ 25–30 % of the font size top and bottom; no vertical clipping on labels; test with "ที่ น้ำ ปู่ ญี่ปุ่น". The 25–30 % is a starting value: measure it on our fonts (Mitr display · IBM Plex Sans Thai body, §6) before fixing it. **EN display titles only (set 369b clash 4, hallmark):** line-height 1.0–1.15 (an uppercase head that can wrap never under 1.0), tracking −0.02 to −0.04 em; Thai lines are never tightened or tracked negative (clips marks).
- T2. **Thai line breaks** [G + K]: Thai has no spaces — Godot's Advanced TextServer with the ICU break data must be on (check the export includes it), or lines break mid-word.
- T3. **Fixed-width digits** [K] for gold, HP, prices and timers, so numbers do not jitter while they change.
- T4. At most 3 weights in use per screen, picked as extremes (e.g. 400 + 700) [hallmark, set 369b].
- T5. No paragraph ending on one word, no 2–3-line head ending on a stub; Thai: no lone syllable cluster on the last line — check both phone sizes (with T2).
- T6. Body never all caps, never justified, letter spacing ≤ 0.05 em.
- T7. Never fake bold / italic: no FontVariation embolden / slant on Mitr / Plex — load the real weight file; Thai is never slanted.
- T8. EN strings: curly quotes, a true ellipsis "…", a non-breaking space inside number + unit ("10 s", "5 g"); no em / en dashes or "--"; a full stop on standalone sentences, none on list items.
- T9. A pixel display face only at large sizes (≥ 40 px); it smears when small.

**Layout + spacing (set 369b, hallmark)**
- P1. At most 3 optical nudges off the spacing scale per screen, each named.
- P2. A heading sits nearer what it heads: space above ≥ 2× the space below.
- P3. Surface ladder: whitespace → hairline → tinted well (no border) → card (border OR shadow); a card only for something tappable on its own; different seams use different rungs. (Dark HUD panels over the bright arena stay — clash 7.)
- P4. Sibling stats part with a hairline, no pad before the first or after the last; reset where the column count changes (stat pills, result numbers).
- P5. One z-level table for all Godot screens: base 1 · raised 10 · dropdown 100 · sticky 200 · top bar 300 · popup 400 · toast 500 · tooltip 600 (CanvasLayer / z_index).
- P6. Concentric cuts: inner cut = outer cut − padding, ≥ 2 px (§4 row, S1).
- P7. No grid row leaves one item alone or an empty cell — change the count (shop, bench, collection).
- P8. A row of unequal-height items is centre-aligned (HBoxContainer alignment = center).
- P9. No text squeezed into a sliver (< ~16 characters wide over 4+ lines).
- P10. No text painted under another element (checks the §11 known limit: HUD stat row vs tall units).
- P11. PC / phone parity: nothing the phone never gets (40+ words hidden on phone, a table opening with columns off-screen).
- P12. Rail: a sideways list of 5+ runs past the edge with the next item visibly cut, snap points, touch + keyboard scroll.
- P13. A tab row scrolls sideways rather than wrapping; the selected tab by colour or a soft background, never a primary fill.

**Motion + feedback**
- M1. Motion language = §2 DO 40. **Two speeds:** the press answer (sink, colour) shows at once, within DO 12's ~100 ms; panels/cards moving in or out take 0.15–0.22 s. **Frame-rate-safe smoothing** [G]: not "move 30 % per frame" (speed changes on 60/90/120 Hz, never reaches the target, keeps redrawing = battery). Use a Tween 0.15–0.22 s ease-out, or `lerp` with `1 - exp(-k * delta)` and snap when < 0.5 px. Each motion also states "interruptible?" and what it does under reduced motion (§9 D3, set 363).
- M2. **Still UI rests** [K]: idle screens do not loop motion, except by this priority: Fight when ready > near-upgrade cards (DO 40) > nothing else. At most one KIND of looping motion at a time; one-shot motions (press, slide in, gold tick) are not counted.
- M3. **One transition for the whole game** [K] (e.g. plates slide in along the cut-corner diagonal).
- M4. **Gold ticker** [G]: gold counts down over ~150 ms + a small "-2" floats up from the button that spent it.
- M5. **Damage numbers** [K]: 1 px dark outline, pop then fade; type shown by shape/icon, not by colour alone (§9 A3).
- M6. **Press vs release sound** [G]: soft low tap on press (with the sink), crisp click on release inside the button; dragged out = cancel, no click.
- M7. Tween only position / scale / rotation / modulate on a wrapper; never size or custom_minimum_size of a Control inside a container (§4 row) [hallmark, set 369b].
- M8. Exits take 60–75 % of the entry time: ease-in for exits, ease-out for arrivals, ease-in-out for toggles, linear only for progress (0.20 s in → 0.13–0.15 s out).
- M9. At most 3 motion kinds per screen (one reveal, one press signal, one loop — with M2's one-loop rule).
- M10. Loops: a loader, one small loop ≤ 4 s or one ambient loop ≥ 8 s; every loop stops off-screen and under reduced motion.
- M11. One motion character for the whole game (still / severe 0.7× / brisk 0.85–0.9× / calm 1.0–1.3× durations), one word in DO 40.
- M12. Reduced motion: spatial motion becomes a 150 ms fade; the state still changes (§9 D3).
- M13. Popup: backdrop fades, panel scales 0.96 → 1 inside M1's 0.15–0.22 s, closes at ~65 % of that with ease-in (not hallmark's 420 ms — clash 8).
- M14. Tab change: the indicator moves by position, the old panel fades fast, the new one follows.
- M15. Number tick: count from the previous value over 400–800 ms ease-out; reduced motion = the final value at once; skippable (§9 A4).
- M16. Hover (PC build) = exactly one signal (a colour step or a 1 px lift), none on non-tappable things; hover styles off on touch input (Godot emulates the mouse, so a hover look sticks after a tap).
- M17. Tooltip: mouse delay 800–1000 ms, keyboard focus 0; it stays while the pointer moves onto it; Esc closes.
- M18. Focus ring appears at once (no fade), ≥ 3:1 against the element and the ground, 2 px ring + 2 px gap (§9 D8).
- M19. Anything auto-rotating (hub tips / news) pauses on hover / focus and shows a pause past 5 s.
- M20. Optimistic update: the UI changes at once, the save runs behind, roll back with "try again" on failure (settings, §9 A11).

**Pictures + texture (set 369b, hallmark)**
- V1. Never bake text into a picture (§4 row).
- V2. Empty picture (a slot ≥ 300×200 showing only its wash) and wireframe look (> 5 empty slots, or ≥ 4 blank frames in a row) are tells — unknown creatures get a silhouette / lock state.
- V3. Text over a picture: on its calmest part, over a scrim from the text's edge, 35–65 % ink on the text side only, ≥ 4.5:1 (§2 DO 36; L4's 15–20 % is the shop drawer, a different job).
- V4. Picture frame = an inset 1 px ink keyline at 6–10 % opacity; never border + wide shadow together.
- V5. Texture budget: one family per screen (grain OR halftone OR scanline), ≤ 0.08 screen-wide, ≤ 0.15 on one plate, ≤ 0.05 or none under text; never animated; never added "because it felt flat".

**Dark mode (§11 D1: the shop ships light AND dark; set 369b, hallmark)**
- K1. Dark = a second designed rendering; a token's hue never moves between modes (§4 row).
- K2. Raised surfaces are lighter in dark: +3 % L per level, cards lighter than their ground (inside a dark screen; HUD over the arena = clash 7, kept).
- K3. Accents in dark: chroma −0.02 to −0.04, L +5–10 %.
- K4. Body text one weight lighter in dark (400 → 350; needs a lighter IBM Plex Sans Thai cut).
- K5. Rules / hairlines L 26–34 %, checked against the raised surface too.
- K6. Shadows off in dark (they read as glow): elevation by lightness or an inset 1 px ring · one heading colour.

**Hallmark clashes decided (set 369b, owner one by one; full lines: claude/review-2026-12-16-hallmark.md):** 1 accent ~10 % kept (C1; hallmark ≤ 5 %) · 2 near-solid alpha 0.94 panels kept (§6) · 3 **Fight glow edge dropped (DO 39)** · 4 Thai spacing kept, EN display titles tight (T1) · 5 game floor 10 art px kept, tool pages 11 / 12 CSS px (workflow/ui.md) · 6 game ≥ 1.25× steps + Mitr on HUD kept, tool pages 1.125–1.2 (ui.md) · 7 dark HUD panels over the bright arena kept (L3, P3, K2) · 8 0.15–0.22 s kept, no 420 ms (M1, M13) · 9 spring on a dropped unit / coin kept (DO 13) · 10 tribe coin + price coin kept (§11) · 11 stat icons kept in game (C5), tool pages figure + label (ui.md) · 12 material + bevel kept (DO 11, DO 33).

**Readability over the 3D scene (Godot)**
- R1. **UI on its own layer** [G]: 3D arena in a SubViewport (or 3D post effects kept off the UI layer); UI on a CanvasLayer with Nearest filtering, so DoF/bloom/fog never blur pixel text. Check what the current Godot build does before changing it.
- R2. **Safe area** [G]: root margin from `DisplayServer.get_display_safe_area()` so notches/punch-holes never cover corner buttons; habit buttons stay in the thumb zones (bottom corners), passive meters top centre.
- R3. **HUD budget** [S: openai game-ui-frontend]: persistent HUD ≤ 20–25 % of the screen; centre + lower-middle belong to the fight; everything else contextual. Per-element tiers + dropped-first order: §9 D1 (set 363).
- R4. **Squint test** [K]: squint at the shot — the first thing seen must be the board or the main action.

**Shop states + input**
- I1. **Card states** [G]: normal · can't afford (price red + frame dimmed; the creature keeps its hub colours — never desaturated, owner D1 27 Nov, "characters from the hub" rule; still tappable for info) · locked (a small drawn latch on the frame, not only a tint) — fits §2 DO 22.
- I2. **Drag onto the 3D board** [G]: ray from the finger to the ground plane, highlight the target tile on the floor, the dragged creature floats with a shadow.
- I3. **Tap = info stays** (§9 B6). Gemini proposed "short tap = buy, hold = info"; **not taken (27 Nov):** Claude recommended keeping §9 B6 and the owner accepted the merged list with that note (A1) — tap-to-buy causes mis-buys and makes hold the only info path.

**GitHub skills looked at (27 Nov 2026, not installed):** openai/plugins `game-ui-frontend` (useful: HUD budget, playfield protection, reduced motion; web-only otherwise) · omer-metin `game-ui-design` (generic persona text) · Donchitos `ux-design` (studio workflow, runs a bash helper on every call — risk; set 363: its UX/review/accessibility ideas folded into §9 D, still not installed).

## 11. Shop screen as built (set 323, 30 Nov 2026 — from the set 307→322 sample loop, final eq11)
Look decisions the owner picked in the sample (keep them; a change = ask, §5 step 5):
- Painted pieces (ChatGPT, godot/data/ui_shop/) drawn as 9-slice with a corner scale (nine_frame.gd), not flat boxes: main plate · Lv/odds tag tucked under it · bench tray · sockets · card body (tribe colour) + rarity frame · 3-slice pills and Fight.
- Card: tribe coin left of the name, coin + price right (red when you cannot pay), creature picture right 3/4 with feet on the body glow, stat pills in a left column (order hp atk multi burn shock armor heal). Locked card = gold ring; owned = small gold mark; star-up = gold "อัปดาว" tag.
- Fight = DO 39 (dark blue plate, gold frame, crossed swords); the cyan inner edge is dropped (set 369b clash 3) but still in the built sample until the next shop sample round.
- Fonts: Mitr (titles, gold, HUD) + IBM Plex Sans Thai SemiBold (names, numbers, tabular figures for prices). Text centred by visible ink (H1, ±0.5 unit, measured on a flat black shot).
- One look in light AND dark mode (D1); other screens keep their modes.
- Spacing A2: screen edge 12 · group gap 12 · same-type gap 6 · inner pad 8.
Known limits (set 323 shots): on small phones (667×375, 844×390) card numbers / pills / Lv row render at 7 px and the Lock button is 22 px high (§9 A8 says ≥ 24) — owner's sample was judged at 1688×780; the HUD stat row (right) can overlap tall board units on small phones (old arena, B1).

## Sources (read 12 Nov 2026)
- Zachary Roberson, Teamfight Tactics UI Design (portfolio, read 26 Nov 2026): https://zacharyrobes.com/teamfight-tactics-ui-design
- Dave Felton, TFT Visual Design Lead (bio): https://getfelt.cargo.site/
- Riot, TFT Interface Update (level bar, button swap): https://teamfighttactics.leagueoflegends.com/en-gb/news/game-updates/tft-interface-update/
- Pocket Tactics, GDC 2020: three design lessons from TFT: https://www.pockettactics.com/teamfight-tactics-design
- TFT UI case study (Zach Roberson, Behance; opened 22 Dec 2026, set 402) + 5 more TFT links → notes in claude/research-set402-tft.md: https://www.behance.net/gallery/133371555/Teamfight-Tactics-UI-Design
- TFT item bench update (designer portfolio, search summary): https://ilariacogo.myportfolio.com/tft-itembench-update
- TFT dev replies on the info panel (search summary): https://devtrackers.gg/teamfight-tactics/p/f1f557f2-please-allow-us-to-move-the-champion-information-panel
- Inven Global, Underlords UI "less like a mobile port": https://www.invenglobal.com/articles/8439/valve-has-changed-dota-underlords-ui-to-look-less-like-a-mobile-port
- Underlords patch notes (legible/tappable pass; screen size vs input): https://dotaunderlords.fandom.com/wiki/August_15,_2019_Patch
- Pocket Gamer, Auto Chess PC vs mobile (search summary): https://www.pocketgamer.com/auto-chess/the-best-place-to-play-auto-chess-pc-vs-mobile
- Upcomer, TFT vs Underlords (search summary): https://upcomer.com/teamfight-tactics-vs-dota-underlords-which-one-is-better
- Indie Hell Zone, Super Auto Pets: https://indiehellzone.com/2021/10/26/super-auto-pets/
- League of Gamemakers, core design lessons of Hearthstone (search summary): https://www.leagueofgamemakers.com/the-heart-of-hearthstone-core-design-lessons/
- The Bazaar / Backpack Battles player comments and reviews (search summary): https://www.pcgamer.com/games/card-games/after-its-disastrous-launch-last-year-im-here-to-tell-you-that-2025s-most-promising-auto-battler-finally-lives-up-to-its-potential · https://playwithfurcifer.itch.io/backpack-battles/comments
- FF Resonance: Noisy Pixel review https://noisypixel.net/final-fantasy-resonance-review/ · Twisted Voxel review https://twistedvoxel.com/final-fantasy-resonance-review/ · UnGeek preview https://www.ungeek.ph/2026/09/final-fantasy-resonance-first-impressions-breaking-the-hd-2d-limits/ · Final Weapon and Absolute Geeks reviews (menu/battle-UI criticism — search summary only, pages did not load): https://finalweapon.net/2026/10/20/final-fantasy-resonance-review/ · https://www.absolutegeeks.com/games/gaming-reviews/final-fantasy-resonance-review-brilliant-battles-painfully-predictable-story/
- AI-design tells: Impeccable "visible tells of AI design" https://924b8765.impeccable-2rv.pages.dev/slop · other catalogues (search summary): https://github.com/Laith0003/ux-skill/wiki/How-to-detect-AI-slop-in-your-design · https://www.saasui.design/blog/saas-ui-looks-ai-generated
- Indie game UI basics (search summary): https://bugnet.io/blog/ui-design-basics-for-indie-developers · https://bootcamp.uxdesign.cc/7-obvious-beginner-mistakes-with-your-games-hud-from-a-ui-ux-art-director-d852e255184a
- §9 (searched 23 Nov 2026; pages opened 24 Nov 2026 except the Pinelle PDF = 404): https://gameaccessibilityguidelines.com/full-list/ · https://gameaccessibilityguidelines.com/basic/ · https://gameaccessibilityguidelines.com/if-any-subtitles-captions-are-used-present-them-in-a-clear-easy-to-read-way/ · https://unity.com/blog/video-game-accessibility-basics · https://www.nngroup.com/articles/usability-heuristics-applied-video-games/ · https://dl.acm.org/doi/10.1145/1357054.1357282 (Pinelle et al. CHI 2008) · http://cc.oulu.fi/~mrajanen/paper19.pdf
- §10 (27 Nov 2026): https://gamedeveloper.com/art/deep-dive-developing-a-clear-and-consistent-visual-language-in-the-ui-of-beastieball · https://create.roblox.com/docs/production/game-design/ui-ux-design · https://respawn.outlookindia.com/gaming/gaming-guides/ui-and-ux-in-games-building-menus-huds-and-feedback-systems · https://itch.io/blog/478705/a-short-recommendation-color-palettes-and-the-60-30-10-rule · https://code.tutsplus.com/enhance-your-pixel-art-with-a-stylized-beveled-pixel-effect--cms-19833t · https://tessl.io/registry/skills/github/openai/plugins/game-ui-frontend · https://skills.sh/omer-metin/skills-for-antigravity/game-ui-design · https://skills.sh/donchitos/claude-code-game-studios/ux-design
- §9 D (16 Dec 2026, set 363 — read-only via gh api, commit abc0de79, MIT licence, ideas only): https://github.com/Donchitos/Claude-Code-Game-Studios
