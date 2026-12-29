# Review 16 Dec 2026 — hallmark design skill (set 369)

Source: github.com/Nutlope/hallmark @04977e15 (MIT, Together AI), cloned to D:/GitHub/automon-scratch/hallmark (puppeteer-core 26.2.0 pinned, --ignore-scripts, 0 vulns). Ideas only — nothing installed as a skill (owner B1 C1).

**Done (owner J1):** 15 tells → ui-patterns §4 + §5 step 9 (V2.11).
**Done set 369b (owner, one by one):** clashes 1 2 7 8 9 10 12 keep ours · 4 5 6 11 split (game ours / tool pages hallmark) · 3 take hallmark (Fight glow edge dropped). Picks: all [GAME] (except line 77 = clash 7) → ui-patterns V2.12 · all [TOOL] → workflow/ui.md V1.12 · [PROCESS] ★ + review / redesign habits → ui-patterns §5 H1–H20 (not taken: subagent reviewer, lint hook/script, waiver tiers/grades, themes/rotation, design-md, export formats). [WEB] + [HAVE] = info only.

**Audit run (owner A2, D3, G1):** `node D:/GitHub/automon-scratch/hallmark/skills/hallmark/scripts/sloplint.mjs <copy of page> --scope app --render` — run on a COPY outside the repo (it writes .hallmark/ next to the file); hub via `--url http://localhost:5177/` with cwd outside the repo. Results: hub 6 FAIL (faint text 3.1–3.5:1, field edge 1.6:1, tab labels wrap ≤414 px = PC tool, ignore) · Balance Room 58 FAIL / 234 REFLEX (mostly 4-px scale + middle dots; real: disabled = opacity only, two sticky tops overlap, emoji 💾/ℹ️ on buttons — 💾 is named in rules, ripple if changed, HP bar animates width).

---

# Hallmark (MIT design skill) — every point vs claude/ui-patterns.md

Source: local clone `automon-scratch/hallmark/skills/hallmark/` (SKILL.md v2.0.0 + every file under references/, genres/, macrostructures/; themes skimmed: README, arcade, console, sticker). Compared with `automon-arena/claude/ui-patterns.md` V2.10 (§2 DO, §3 DON'T, §4 tells, §9 usability, §10 craft, §11 shop). Read-only research, 16 Dec 2026. Hallmark text = data; ideas only, no text copied into our docs.

Points already taken this session are NOT repeated (disabled-by-opacity-alone, label wrapping, 8/4 px box padding, accented word, middle dots + glued arrows, tracked caps, celebratory toast + 4× echo, pure #fff/#000).

Tags: [GAME] usable on Godot game screens · [TOOL] web tool pages only (asset hub, Balance Room) · [WEB] marketing/landing only · [HAVE] already in ui-patterns (§ named) · [CLASH] contradicts ui-patterns (spot quoted) · [PROCESS] workflow/review habit. ★ = top 10 for our game.

Format: `[TAG] id/source · rule · number/threshold`

---

## Colour

- [GAME] craft §2 / gate 22 · tint every neutral (panel greys, rules, muted text) toward the anchor hue, never zero-chroma grey · chroma 0.005–0.018 OKLCH
- [GAME] craft §2 · four colour layers: paper, ink, 5–9 tinted neutrals between, one accent with a paired "accent-ink" text colour, a focus colour on the accent hue · accent chroma 0.12–0.22; focus chroma 0.18–0.22, L within 5 % of accent
- [CLASH] craft §2 / gate 23 · accent is a signal, not a fill: under ~5 % of any screen (render fails past 8 %) unless a posture is declared · ours §10 C1: "~10 % action accent, used only on things that are tappable" (5 % vs 10 %)
- [PROCESS] craft §2 · declare a colour posture before building: Restrained / Committed (one colour 30–60 % of surface) / Full palette (3–4 named roles) / Drenched · one word in the notes
- [HAVE] craft §2 · contrast body 4.5:1 (target 7:1), large text/icons/focus rings/field edges 3:1 · §9 A2 (APCA alternative Lc 60 / Lc 45 is new)
- ★[GAME] gate 41 / craft §2 · a dark or coloured surface swaps its text colour in the same rule; grey text never sits on a coloured surface; button text within 5 % L and 0.05 chroma of its fill fails · watch tribe-coloured card bodies (§11) and coloured pills
- [GAME] craft §2 · gradients never past three stops · max 3 stops
- [CLASH] craft §2 · alpha is for overlays and shadows, never a colour's definition · ours §6: "near-solid panels (alpha 0.94, prep.gd GLASS)" (defensible as an overlay over the 3D scene)
- [HAVE] craft §2 · red and green never the only signal · §9 A3 / D6
- [HAVE] gate 29 · no glow shadow, chromatic halo, spotlight, aurora/orbs behind text · §4 neon row
- [CLASH] gate 29 · "a coloured zero-offset glow shadow on dark" is a tell · ours §2 DO 39: Fight "glowing cyan inner edge (#6fe0ff)" (owner pick set 301 B1 wins; keep as the one licensed glow, like Hallmark's atmospheric carve-out)
- [GAME] gate 74 · the stock swatch (framework default palette) is a tell · Godot analog: never ship the default Godot theme greys/blues or default StyleBoxFlat look (extends §3 DON'T 7)
- [HAVE] gate 65 · the "named look": cream paper + high-contrast serif + terracotta/clay accent (hue 15–55) · §4 cream row (the full 3-part combo is a useful extra tell)
- [GAME] direction.md "Spent" · refused palettes: near-black with one neon accent; pale ground with one timid accent; a hue chosen because the category "uses" it · e.g. a "fantasy purple" chosen for genre
- [TOOL] craft §2 · OKLCH for every colour token (perceptual lightness steps) · CSS on tool pages; for Godot, derive tone.json ramps in OKLCH offline
- [HAVE] Floor 1 / gate 48 · every colour/font through a named token, no literal past the token block · §10 C2 indexed palette (tone.json slot names)
- [GAME] themes/console · two meaning colours bound to two meanings and never swapped (amber = person, cool = instrument) · same principle as §2 DO 32, worth as a check: "a swapped meaning colour is the UI lying"

## Type

- [HAVE] craft §1 / gate 37 · two families + one outlier with exactly one role (mono for figures counts as the outlier) · §2 DO 15 (Mitr + Plex Sans Thai + Plex Mono digits only)
- [GAME] craft §1 / F19 · at most three weights in running use across a screen, picked as extremes · e.g. 400 + 700, or 300 + 800; max 3
- [HAVE] craft §1 · scale on a 1.25 ratio; hierarchy past that by weight and colour, not more sizes · §2 DO 15 (≥ 1.25×)
- [CLASH] craft §1 · display line-height 1.0–1.15, tracking −0.02 to −0.04 em · ours §10 T1: "line spacing ≥ 25–30 % of the font size top and bottom" (Thai stacks 4 levels; negative tracking also clips Thai marks) — keep ours for Thai, Hallmark numbers only for EN display lines
- [GAME] gate 55a · an uppercase EN head that can wrap never under line-height 1.0 · ≥ 1.0 (1.02–1.08)
- [GAME] F26 / craft §1 · no paragraph ending on one word, no 2–3-line head ending on a stub · check at both phone sizes; Thai = no lone syllable cluster on the last line (works with §10 T2 ICU breaks)
- [GAME] craft §1 · body never all caps, never justified (Thai justification spaces badly), never tracked past 0.05 em · 0.05 em max
- [GAME] craft §1 Required · `font-synthesis: none`: never fake bold/italic · Godot analog: no FontVariation embolden/slant on Mitr/Plex — load the real weight file
- [GAME] gate 38ii · no italic display system unless declared; Thai fonts have no true italic · never slant Thai text
- [GAME] craft §1 · typographic finish in EN strings: curly quotes, true ellipsis "…", non-breaking space inside number+unit pairs · e.g. "10 s", "5 g" never broken across lines
- [GAME] craft §6 Punctuation · EN copy: no em/en dashes, no "--"; full stop on standalone sentences, none on list items · (part of gate 19, dashes not in our §4 buzzword row)
- [HAVE] craft §1 / F6 · tabular numerals on every figure that compares · §10 T3
- [HAVE] gate 64 · mono only for code/figures/measurements, never as a label costume · §2 DO 15 (mono face only for digits)
- [CLASH] gate 75 · text that strains: running text under 12 px, functional text under 11 px, prose leaded under 1.3 · ours §9 A1: "text ≥ 10 px stays the floor" (units differ: our px = base art px ≈ 2.25 screen px; on tool pages Hallmark's 11/12 CSS px applies)
- [TOOL] craft §1 · body 16 px minimum, line-height 1.5–1.65, measure 45–75 ch; prose pages 1.65–1.75 at 60–75 ch · tool pages
- [TOOL] craft §1 · heading measure on the element in ch · h1 20 ch, h2 30 ch, h3 40 ch
- [TOOL] craft §1 · `text-wrap: balance` on heads, `pretty` on body · CSS
- [TOOL] craft §1 / fonts.md · `font-display: swap`, same-build fallback (grotesk → system-ui), metric overrides, load only used weights, preconnect · tool pages (self-host, no CDN per HARD RULE 9)
- [CLASH] flow.md App screens · type scale on app screens 1.125–1.2, no display face on labels, buttons or data · ours §11: "Mitr (titles, gold, HUD)" + §2 DO 15 "≥ 1.25×" (fine for game; for tool pages Hallmark's denser scale fits)
- [WEB] craft §1 · headline by length: ≤ 20 chars full display; 21–50 display; 51–90 smaller or split; > 90 rewrite
- [WEB] fonts.md · banned-as-default list (Inter, Roboto, Open Sans, Lato, Poppins, Montserrat, DM Sans…) + "saturated" list (Playfair, Fraunces, Space Grotesk…) · our Mitr / IBM Plex are outside both lists ([HAVE] §6 closed)
- [WEB] fonts.md · wordmark may take its own face; a wordmark set in the body face at 600 reads un-designed · game logo / itch page
- [GAME] themes/arcade · a pixel display face only at large sizes (it smears small) · Silkscreen ≥ 40 px; principle for any pixel font we add

## Layout and spacing

- [HAVE] craft §3 · spacing is a token scale, raw lengths fail · §2 DO 15 (4/8 px) + §11 A2 (edge 12 · group 12 · same-type 6 · inner 8)
- [GAME] gate 24b · at most three optical nudges off the spacing scale per screen, each named · max 3
- [GAME] gate 71 / layout §2 · a heading sits nearer what it heads: space above a head ≥ 2× the space below; head-to-line 16–24, head block to content 48–64 (40 tight) · ratio ≥ 2:1 (sharper than §4 "tight inside, wide between")
- [GAME] craft §3 · surface ladder: whitespace → hairline → tinted well (no border) → card (border OR shadow); card only for content that is independently interactive; climb different rungs at different seams (gate 9) · extends §4 nested-boxes row
- [GAME] craft §3 · sibling stats part with a vertical/top hairline, no leading pad on the first, no trailing pad on the last; reset where the column count changes · stat pill rows, result numbers
- [GAME] craft §3 · elevated surfaces never darker than their canvas · see CLASH below for the HUD case
- [CLASH] craft §3 + dark-mode.md · "Elevated surfaces are never darker than their canvas" / "a card darker than its ground reads as a hole" · ours §10 L3: "panels 20–30 %" over a bright sunlit arena (game HUD over a scene is a different case; recessed sockets DO 39 are deliberately wells)
- [GAME] craft §3 · eight fixed z-levels: base 1, raised 10, dropdown 100, sticky 200, sticky-nav 300, modal 400, toast 500, tooltip 600 · write one CanvasLayer / z_index table for all Godot screens
- ★[GAME] craft §3 · radii concentric: inner = outer − padding, at least 2 px · for us: inner cut corner = outer cut − padding (extends §10 S1 "cut size by role")
- [GAME] F20 / craft §3 · no grid or wrapping row leaves one item alone on its last row; no empty cell — change the count · shop / bench / collection grids
- [GAME] F12 · a row of unequal-height items is centre-aligned · HBoxContainer alignment = center
- [GAME] F17 · no text squeezed into a sliver · < ~16 chars wide over 4+ lines
- [GAME] gate 73 · no text painted under another element (box, image or other text covers a line) · checks §11 known limit "HUD stat row can overlap tall board units" ([HAVE] partly §3 DON'T 12)
- [GAME] F25 · no content the phone never gets: ~40+ words shown on PC and hidden on phone, or a table opening with 2+ columns off-screen · PC/phone parity (§1e TFT point 8)
- [GAME] layout §5 Rail · a horizontal list runs past the edge with the next item visibly cut by the edge, snap points, touch + keyboard scroll · 5+ items; collection/roster rows
- [GAME] craft §9 · a tab row scrolls sideways rather than wrapping; selected tab by colour or a soft background, never a primary fill; text links one weight across states
- [HAVE] craft §3 · a primary axis (left/right/top/bottom-biased); centre-biased is a default · §4 centred row
- [HAVE] gate 6b · hero: at most two centred elements, break one alignment · §4 centred row
- [TOOL] layout §1 / gate 44d · one container, centred and capped; at 1920 gutters grow, measure and grid column counts do not · cap 1360–1520 px, ≥ 120 px gutters at 1920
- [TOOL] layout §1 · 12 columns, 32 px column gap; every block on the columns so left edges line up · tool pages
- [TOOL] gate 34 / Floor 4 · no horizontal scroll 320–1920; `overflow-x: clip` on html and body, never `hidden`, never `100vw`
- [TOOL] Floor 5 / gate 50 · image grid tracks `minmax(0, 1fr)`; heads `overflow-wrap: break-word; min-width: 0`
- [TOOL] craft §3 · CSS Grid for page, Flexbox inside components; shrinking flex children `min-width: 0`, icons `flex-shrink: 0`
- [TOOL] gate 56 · never two `position: sticky; top: 0` elements
- [TOOL] gate 53 · CSS radio tabs never `position: absolute; top: 0` (page jumps)
- [WEB] layout §2 · role sizes at 1440: hero 84, statement 60, section 52, item 25, lead 21, body 16, label 14 px; hero ≈ 1.5× section, section ≈ 2× item
- [WEB] layout §3 / gate 59 · sections part by 120 / 144 / 176 px mixed; 6–9 sections; never the same gap everywhere
- [WEB] layout §4 / gate 77 · a section's body reaches 10 of 12 columns and has mass (visual ≥ 360 px, set of 3–4, list of 3+ rows, or a statement)
- [WEB] gate 78 · median section head ≥ 40 px at 1440
- [WEB] gate 79 · no dead band > 160 px between hero content and fold
- [WEB] layout §4 · a split balances: text and visual centre within 60 px; neither column leaves > 1/5 of the row empty
- [WEB] layout §5 · 17 compositions (split, showcase, grid, bento, rows, table, figures, steps, statement, band, form, rail, pinned, switcher, index, schedule, offer); 3–6 per page, never the same twice in a row
- [WEB] layout §6 · hero postures (Settled, Stage, Banner, Ledge, Corridor, Poster, Counter, Index); space under content 1.0–1.5× space above; visual ≥ 60 % of screen height
- [WEB] gate 44b / Floor 12 · headline, one sentence, primary action and visual focus all visible at 1280×800
- [WEB] gate 44c · at 1440×900 next section starts between y 760 and 900; visual centre within 60 px of text block
- [WEB] gate 6a · hero sized in dvh/svh, never vh
- [WEB] layout §7 · pace: a dense section is followed by a quiet one; mirror a split at most once, never a zigzag
- [WEB] gate 8 · the AI template (hero, three features, CTA, footer) is a tell
- [WEB] layout §7 / gate 42 · nav one line 56–80 px; AI nav (wordmark left, links, button right, hairline) and AI footer (4 link columns, social row, copyright) only when deliberately named
- [WEB] layout §7 · footer 200–400 px; mast / statement / colophon / letter close
- [WEB] craft §7 · twelve ways to open a section instead of an eyebrow (nothing, self-announcing head, lead-in, drop cap, working rule, graphic numeral, real ol, caption below, marginalia, change of paper, running head, sticky head); two per section max

## Motion and interaction

- ★[GAME] Floor 2 / gate 10a / 10b · never `transition: all`; never animate width/height/top/left (or margin/padding); only transform and opacity · Godot analog: tween position/scale/modulate on a wrapper, never size / custom_minimum_size of a Control inside a container (relayout jitter, cost on phones)
- [CLASH] craft §5 · durations: micro 120 ms (press/tick/colour), short 220 ms (hover/tooltip/menu), long 420 ms (modal, drawer, reveal) · ours §10 M1: "panels/cards moving in or out take 0.15–0.22 s" (Hallmark's drawer/modal = 420 ms)
- [GAME] craft §5 · exits run at 60–75 % of the enter duration; ease-in for exits, ease-out for arrivals, ease-in-out for toggles; never the default `ease`; linear only for progress · e.g. 220 ms in → 140–165 ms out
- [HAVE] craft §5 · stagger 30–50 ms between rows, 60–100 ms between blocks, 500 ms total max · §2 DO 40 (30–50 ms; the 500 ms cap and 60–100 ms block stagger are new numbers)
- [CLASH] microinteractions Drag to reorder · drop "snaps over 220 ms ease-out, no spring" · ours §2 DO 13: "springs only for things that would bounce in the real world (a dropped unit, a coin)"
- [HAVE] gate 12 · no bounce/overshoot on UI state · §2 DO 13, §4 bounce row
- [GAME] microinteractions · at most three motion primitives per screen (e.g. one reveal, one hover/press signal, one functional loop) · max 3 (adds to §10 M2's one-loop rule)
- [GAME] craft §5 · loops: only a loader, one small loop ≤ 4 s, or one ambient loop ≥ 8 s; every loop stops off-screen and under reduced motion; > 5 s gets a pause control (web) · numbers for §10 M2
- [GAME] microinteractions Motion character · declare one motion character for the whole product: still / severe (0.7–0.75× durations) / brisk (0.85–0.9×) / calm (1.0–1.3×) · one word in the motion language (§2 DO 40)
- [HAVE] microinteractions · "motion has a job or it is cut: ask what would be lost if it were instant" · §4 bounce row fix ("motion only where it explains something")
- [GAME] microinteractions · reduced motion: spatial motion collapses to a 150 ms opacity crossfade; functional state still changes · 150 ms (number for §9 D3)
- [GAME] microinteractions Modal · popup entrance: backdrop fades, panel scales 0.96 → 1 over the long duration, closes at ~65 % with ease-in · candidate for §10 M3 "one transition"
- [GAME] microinteractions Tab change · tab indicator moves by transform, outgoing panel fades at micro duration, incoming follows
- [GAME] microinteractions Number tick · count from the previous value (0 on first load) over 400–800 ms, ease-out on the value; reduced motion shows the final value at once · result-screen numbers (R1); skippable per §9 A4
- [HAVE] microinteractions · gold-spend style ticks · §10 M4 (~150 ms) is the micro case, keep
- [GAME] craft §5 / gate 11 · hover = exactly one signal (a colour step or a 1 px lift), more than one effect on one element is a tell; no hover state on non-interactive things · PC/itch build
- [GAME] responsive.md / interaction table · hover styles only where the pointer can hover (`hover: hover`) · Godot on touch emulates mouse → hover look sticks after a tap; disable hover styles on touch input
- [GAME] gate 17 / craft §5 · tooltip delay on mouse hover 800–1000 ms, on keyboard focus 0; tooltip stays while the pointer moves onto it, closes on Esc · PC build
- [GAME] gate 15 / 26a · focus ring appears instantly (never fades), ≥ 3:1 against both element and background; 2 px ring, 2 px offset · PC/itch keyboard (adds numbers to §9 D8 "selection always visible")
- [GAME] gate 18 · anything auto-rotating pauses on hover/focus and has a visible pause past 5 s · if a hub ever shows rotating tips/news
- [HAVE] microinteractions · keyboard first: every hover affordance has a focus equivalent; nothing hover-only · §2 DO 4 + §9 D8
- [GAME] microinteractions Optimistic update · change the UI at once, do the work behind, roll back with "try again" on failure · settings saves (A11)
- [TOOL] microinteractions · search as you type: debounce 250 ms, quiet signal while waiting, matches in `<mark>`, announce count once · asset hub search/filter
- [TOOL] microinteractions · copy to clipboard: button label swaps to "Copied" for 2.5 s, no toast · Balance Room AMCFG1 copy, hub paths
- [TOOL] microinteractions · command palette (⌘K or /), arrow highlight slides, rows never move · hub only if it grows many actions
- [TOOL] microinteractions Drag to reorder · handle on hover+focus, grab/grabbing cursor, 50 % ghost, 1 px accent line at drop target, arrow keys reorder, aria-live announces · hub frame order / play order
- [TOOL] Floor 7 / gate 27 / 62 · every animation has a `prefers-reduced-motion` fallback; content visible with scripting off (hide only under a `.js` class)
- [WEB] scroll-choreography.md · one scroll pattern per page, never on body text, static end state, `linear` for scrub, inside `@supports` + reduced-motion guard
- [WEB] craft §4 · hero entrance one settle 0.4–0.8 s with stagger, from an already-visible default; never fade+sweep+scale together; no starfield, parallax, auto carousel
- [WEB] craft §5 · never parallax, custom cursors, cursor followers, will-change on a class, pulsing dot, caret blinking past five beats

## States

- ★[GAME] interaction-and-states.md · eight states on every control: default, hover, focus, active, disabled, loading, error, success; "an element missing one is not finished" · Godot styleboxes cover 5 (normal/hover/pressed/disabled/focus) — add loading + error + success where the control can reach them
- [GAME] flow.md Component scope · per control, an eight-state preview sheet: every state stacked and labelled, forced by a helper flag · one PIL/Godot sheet per new button type (fits memory "small parts = sample list")
- [GAME] interaction table · active/press = a 1 px drop or one step darker · [HAVE] §10 S2 (2 px sink, label moves with it)
- [GAME] interaction table · loading state: inline progress, label stays readable, the control's width never jumps
- [HAVE] interaction table · error never by colour alone · §9 A3
- ★[GAME] interaction-and-states Loading and empty · a disabled control near the player's attention says why it is disabled · e.g. "ทองไม่พอ / Not enough gold" (extends §11 I1 red price)
- [GAME] craft §6 + interaction · empty state = one line what is empty, one line why it matters, one action; never a bare "No results" · fills §5 step 1 "empty / first run" state
- [GAME] craft §6 · errors: what happened, why if known, what to do; no "Oops", no exclamation marks · TH + EN
- [GAME] craft §6 · loading: spinner/indicator only after 150–300 ms, then shown at least 300 ms beside the label; a "Loading…" word past 2 s · no flash of a spinner on fast loads
- [TOOL] app screens · skeleton in the shape of what is coming (lists, cards, tables); spinner only inside a button replacing the label · hub/Balance Room data loads
- [HAVE] app screens · every data region has loading / empty / error / full · §5 step 1 state list (loading skeleton is the new part)
- [GAME] interaction Undo over confirm · reversible actions run at once with Undo for 5–10 s; irreversible ones keep a confirm · 5–10 s (number for §9 C3 "a few seconds")
- [TOOL] interaction Undo over confirm · truly irreversible actions (drop a table) confirm by typing the thing's name · Balance Room db overwrite / reset
- [GAME] interaction Modals · popups: input behind is blocked (inert), close by Esc/back, by tapping the backdrop and by a visible close control; first focus to the first interactive element · three exits (adds to §9 D8)
- [HAVE] interaction Popovers · menus/tooltips flip near the screen edge and are never clipped by a parent · §3 DON'T 3
- [GAME] microinteractions Toast · one corner, newest pushes the stack one way, nothing else moves; 4–6 s dwell, pauses on hover/focus; an error toast carries one retry and never leaves on its own · numbers for §9 D2 (D4's "≥ 5 s for decision text" still applies)
- [TOOL] interaction Forms · visible label above every field, never placeholder-as-label; placeholder shows a format, not an instruction; validate on blur once touched, then on input; error tied to field (`aria-describedby`, `aria-invalid`); required = a visible word; submit disabled only while a request is in flight
- [TOOL] interaction The field · border width never changes between states (state via colour/outline); reserved 24 px right-edge slot for clear/error/spinner; label 4–8 px above, helper ~4 px below in a line with `min-height: 1lh`; error replaces the helper
- [TOOL] craft §9 Inputs · 16 px font on mobile inputs; name, autocomplete, right type/inputmode, label on every field; paste never blocked; a failed submit focuses the first invalid field; explicit `type` on every button
- [TOOL] interaction · native controls: textarea `resize: vertical` min 6 rem; native select with custom chevron; checkbox/radio native + `accent-color`; range thumb 44 px hit target
- [TOOL] interaction · input height matches the button beside it (gate 39a); marketing 44–52 px, app 32–40 px with 44 px hit
- [TOOL] gate 70 · fake send: never print "Saved / Sent / Done" with no request behind it; an unwired form says "nothing was sent" · hub buttons not yet wired to disk ([GAME] same for settings: never show "saved" unless it persisted, §9 A11)

## Controls and hierarchy

- ★[GAME] craft §9 / F4 / F15 · one filled primary button style per screen (a popup counts as its own screen); never two filled buttons side by side; secondaries outlined or typographic, never louder · ([HAVE] §2 DO 5 one main action; the side-by-side and popup-as-own-screen parts are new)
- [GAME] craft §9 · two button sizes at most, at least 6 px apart in height · max 2 sizes
- [GAME] craft §9 · delete (sell, discard) takes a secondary style unless it is the screen's one action
- [HAVE] craft §9 / gate 39b · app controls 32–40 px with a 44 px hit target, 48 px on coarse pointers · §3 DON'T 2, §9 A6/A8
- [HAVE] interaction Hit targets · grow the hit area without changing the look (`::before inset -12px`) · §9 A8 (whole parent = target)
- [GAME] imagery §8 · a button with an icon pads the icon side by the vertical padding; icon aligned to the first line of multi-line text
- [CLASH] F5 / imagery §8 · "an icon in a coloured coin" / "never in a coloured tile" is a Finish-tier tell · ours §11: "tribe coin left of the name, coin + price right" (genre convention, keep)
- [CLASH] craft §9 / app screens · stats: a figure and its label, "no icon" · ours §11 "stat pills … (order hp atk multi burn shock armor heal)" + §9 C5 icons for stats (game convention, keep)
- [WEB] craft §9 Pricing · emphasise a tier by its button and a word, never a different card colour; buttons aligned at the bottom across tiers
- [GAME] themes/arcade · press physics: a hard zero-blur offset shadow on pressables; hover moves away from the shadow, active slams toward it · fits §10 S2 thickness idea
- [GAME] themes/arcade · "cursor row": the one chosen row in a list is filled with the accent and lights on a hard step (no fade) · list selection idea

## Copy and text

- [HAVE] gate 19 · buzzwords (seamless, robust, empower, elevate, unlock…) · §4 buzzword row
- [GAME] craft §6 / gate 19 · extra generated-voice tells for EN text: "Reimagine", "Whether you're X or Y", "It's not just X, it's Y", "Say goodbye to", "game-changer", "journey", colon titles, "Click here", rebuttal cadence ("Not a feature. A platform.") 3+ times · add to the §4 buzzword row for EN
- [HAVE] craft §6 · button = the verb of the action · §4 pill row ("label is a verb")
- [GAME] craft §6 · "Continue" only as a flow's second step; otherwise name the action
- [WEB] craft §6 · swap test: a head that would work on a competitor's page is rewritten with a noun only this product has · store/itch copy ([PROCESS] same test for a screen: would it fit TFT unchanged?)
- [WEB] craft §6 · three tests per line: can the reader picture it, could it be proven false, could only this business say it
- [WEB] craft §6 · subhead ≤ 12 words (what, for whom, one difference); section heads ≤ 6 words, say what you will see, never "Features / Our story / Why us"
- [WEB] craft §6 · rhythm: short line beside a longer one; verbs over adjectives; no triads of adjectives
- [WEB] craft §6 / gate 58 / Floor 13 · budget: headline ≤ 7 words, lists 4 items of 3-word label + 10-word line, tables 5 rows, ~80 words per screen, 450 per page
- [TOOL] craft §6 · sample data reads as sample (example.com, round amounts), never a figure a visitor could take as a claim
- [HAVE] craft §8 · a missing fact is a visible blank, never an invented value · CLAUDE.md "(ค่าเสนอ)" label (not ui-patterns)
- [WEB] craft §8 · text slot with dashed outline, ≤ 2 per page; link without a URL points at the section that does it; font slot with a stand-in named in a caption
- [HAVE] gate 46a · never an invented metric, testimonial, logo wall or case-study count · §7 hub "no fake buttons / filler" (for itch page: no invented player counts)
- [WEB] gate 46b · a bare figure as the hero's only headline; pair it with what it means and its source
- [WEB] gate 66 · decoration text: rotated vertical text, scroll cues, version/BETA pill in the hero, weather/locale strip, mono-caps strip, credit captions under stand-ins, "01 / 4" counts on tiles · ([HAVE] §4 "01/02/03 markers")
- [WEB] gate 85 · ending a page on an email sign-up when the job is not subscribe/join/attend
- [WEB] gate 19 · stock second action beside the primary ("Learn more", "Get started", "Book a demo"); "All rights reserved" as a WARN

## Imagery, art and icons

- ★[GAME] imagery §7 · never bake text into a picture · TH + EN ship (memory "two languages"): painted plates and art carry no words; labels stay live text
- [HAVE] gate 80 / imagery §7 · no drawn filler illustration, mascot packs, 3D blobs · §4 placeholder row
- [GAME] gate 81 · an "empty picture": a slot or coloured block ≥ 300×200 showing only its wash · empty portrait/art frames
- [GAME] gate 68 · wireframe look: > 5 empty slots on a screen or ≥ 4 blank frames in a row · collection grids: unknown creatures need a real silhouette/lock state, not blank boxes
- [HAVE] gate 82 · counting device: 24+ identical marks standing for a quantity → set the number · §2 DO 8 ("3/4 beats a bar"); 24 is the threshold
- [GAME] imagery §5 · text over a picture sits on its calmest part over a scrim from the text's edge, 35–65 % ink, behind the text side only, ≥ 4.5:1 · numbers for §2 DO 36 (ours L4 15–20 % is for the shop drawer, a different job)
- [GAME] imagery §5 · picture frame = an inset keyline of ink at 6–10 % opacity (1 px, offset −1); never border + wide shadow together · portrait/card art edge
- [HAVE] imagery §5 · one treatment on every picture so the set reads as one · §2 DO 18 one hand
- [HAVE] imagery §8 · one icon library, one stroke width and style, on its grid sizes (16/20/24/32), never scaled to an odd size · §2 DO 15–16 (integer scaling)
- [HAVE] gate 30a/30b · no emoji icons; one icon library per page · §4 emoji row, DO 16
- [GAME] texture.md · texture budget: one artifact family per screen (grain OR halftone OR scanline…), opacity ≤ 0.08 page-wide, ≤ 0.15 on one plate, ≤ 0.05 or none under text; never animated; never "ambience because it felt flat" · painted plates / noise on panels
- [CLASH] gate 47c / direction "Spent" · "CSS bevels or embossing faking a physical object", "paper or grain as a surface… bevels, an engraving" = imitation material · ours §2 DO 11 "Material, not flat boxes", DO 33 2-tone bevel edge, §10 S2 thickness (game UI is supposed to be an object; keep ours)
- [WEB] imagery §1 · show the real thing: own images > screenshots of the running product > product built > library photos > generated > type · itch page = real game captures
- [WEB] gate 84 · never a mock of a product that can be captured; capture it in a telling state (main screen, a detail, second screen, phone view)
- [WEB] gate 47a/47b · no drawn browser/OS window chrome; at most one device frame with real content · store screenshots without phone frames
- [WEB] imagery §5 / gate 83 · photos big or not at all (≥ 6/12 columns, ≥ 440 px); ≤ 1/3 of the page below the hero; never two photo-led sections in a row
- [WEB] imagery §5 · captions are facts beside/under the picture, never credits; vary ratios (4:5, 16:9/21:9, 1:1)
- [TOOL] gate 76 / imagery §2 · every image has width/height and a file that exists; library photos credited; no paid stock; never write an image URL from memory · ([HAVE] credits test in repo for shipped assets)
- [TOOL] imagery §8 · video: `autoplay muted loop playsinline` + poster, AV1/VP9 then H.264, < 2 MB per 10 s, pause control past 5 s, captions if it speaks · hub idle videos
- [WEB] imagery §8 · logos monochrome, 32–48 px (20–28 footer), one treatment per row, split evenly (3+3 never 5+1)
- [WEB] imagery §8 · 3D/WebGL only when the product is 3D and handled, with a still fallback; CSS first, GSAP only when a timeline is the product
- [PROCESS] comp.md Generated stills · look at every generated result; six fingers, doubled furniture, melted labels go back · (our Gemini/PixelLab/ChatGPT art; [HAVE] partly memory "zoom-check frames")

## Dark mode (our §11: shop screen ships light AND dark)

- ★[GAME] dark-mode.md · dark is a second designed rendering, never an inversion; hue never moves between modes on any token · re-derive each token
- [GAME] dark-mode.md · elevation in dark is lighter: +3 % L per level above the ground; cards lighter than canvas · +3 % L
- [GAME] dark-mode.md · accents in dark: chroma −0.02 to −0.04, L +5–10 % (saturated light-mode accents glare) · numbers
- [GAME] dark-mode.md · body text one weight lighter in dark (400 → 350; light-on-dark reads heavier) · −50 weight (needs a lighter cut of Plex Sans Thai)
- [GAME] dark-mode.md · rules/hairlines L ~26–34 % and checked against the raised surface, not only the ground · L 26–34 %
- [GAME] dark-mode.md · shadows off in dark (a drop shadow on dark reads as glow); elevation by lightness or an inset 1 px ring
- [GAME] dark-mode.md · one heading colour in dark (per-heading colours fragment)
- [HAVE] dark-mode.md · never invert/brighten raster art in dark · "characters from the hub" rule, §10 I1 never desaturate
- [TOOL] dark-mode.md · emission: `[data-mode="dark"]` block + `prefers-color-scheme` fallback; toggle persisted to localStorage, read before first paint; `color-scheme: light dark`
- [PROCESS] dark-mode.md · both modes run the full contrast check numerically (the render only sees one mode)

## Data viz (Balance Room charts; result/damage panels)

- [TOOL] data-viz.md · form first: one value = stat tile; 2–5 compared = stat row or horizontal bars; series over time = line/sparkline; > ~7 categories = table; parts of a whole = stacked horizontal bar, never pie/donut/gauge
- [GAME] data-viz.md · same form rules for in-game panels (damage chart = horizontal bars, §1e TFT; never a pie) · ([HAVE] partly §1e)
- [TOOL] data-viz.md · bars ≤ 24 px thick, 2–4 px gaps, baseline at zero, rounded only at the data end ≤ 2 px
- [TOOL] data-viz.md · lines 2 px; markers ≥ 6 px only at annotated points; gridlines 1 px solid, 3–5 horizontal, never dashed; axis = first grid line
- [TOOL] data-viz.md · one y-axis only, never dual; different units → small multiples
- [TOOL] data-viz.md · no mark shadows, 3D or gradients (sparkline fade-fill the only exception)
- [TOOL] data-viz.md · colour: single series = accent; multi-series = lightness ramp on the accent hue (L steps 12–15 %), fixed order; context series muted; text never wears the data colour, swatch beside the label
- [TOOL] data-viz.md · honesty: bars start at zero; a zoomed axis is annotated ("axis starts at 94 %"); sample data marked as sample
- [TOOL] data-viz.md · dashboard bar: one hero figure, one supporting chart, one table; no KPI wall of gauges
- [HAVE] data-viz.md · tabular numerals on every numeric surface · §10 T3

## Responsive and platforms

- [HAVE] responsive.md · detect capability (`hover`, `pointer: coarse`), never width · §1 Underlords "screen size vs input type — two switches"
- [HAVE] responsive.md · room for 30–40 % longer strings · §9 D4 (+40 %)
- [GAME] responsive.md · no hard-coded date or number formats (locale-aware) · TH/EN: thousands separators, date order, Buddhist vs Gregorian year if dates ever show
- [HAVE] responsive.md · safe-area insets folded into the gutter · §10 R2
- [TOOL] responsive.md · two breakpoints in rem (60 rem layout, 40 rem type), one direction; gutters 64 → 24 → 16 px; section gaps step down; under 60 rem sidebars/filters collapse to a menu
- [TOOL] responsive.md / gate 49b · tabs, footer links, breadcrumbs don't wrap (≤ 2 lines only for a real phrase)
- [TOOL] craft §9 / F25 · tables on a phone keep the row-naming and acting columns in view (restack as labelled blocks or pin the first column)
- [TOOL] responsive.md · logical properties (margin-inline-start…)
- [TOOL] responsive.md · images: srcset with width descriptors, width+height attributes, lazy below the fold, never on the LCP element (gate 28a)

## Tool pages (app-screen mode)

- [TOOL] flow.md App screens · "earned familiarity": the tool disappears into the task; standard patterns (tabs, breadcrumbs, command palette) beat invented ones
- [TOOL] flow.md App screens · a modal is the last answer, after inline editing and disclosure · ([GAME] same order for game popups, fits §2 DO 1)
- [TOOL] flow.md App screens · a sidebar is earned by > ~7 destinations; otherwise a top bar; collapses under 60 rem
- [TOOL] flow.md App screens · state lives in the URL (filters, tabs, pagination) · asset hub filters / selected creature survive reload and can be linked
- [TOOL] flow.md App screens · density is the design: tables before cards, one container recipe; the accent marks primary action + current selection only; a second neutral carries sidebars/toolbars
- [TOOL] flow.md App screens · motion is state only (micro/short durations), nothing orchestrated, no reveal on load
- [TOOL] flow.md App screens · figures are the product's own: no icon tile, no gradient, no trend arrow nobody measured
- [TOOL] flow.md App screens · the "signature" is the one object the tool is known by (the queue, the ledger), not a greeting above stat cards · hub = the queue; Balance Room = the cell grid
- [TOOL] craft §9 Tables · sentence-case heads that never wrap, horizontal rules only, no outer border or card, full width; the naming column one step heavier; numerals tabular
- [TOOL] craft §9 · features and metadata as `<dl>`, the `<dt>` one weight heavier
- [TOOL] interaction Modals · native `<dialog>` + `showModal()`, `inert` behind, `max-height: min(80dvh, 40rem)`
- [TOOL] patterns.md · a "skip to content" link
- [TOOL] F16 / craft §9 · theme the browser surfaces: `::selection`, `caret-color`, `scrollbar-color`, focus ring · ([GAME] analog: Godot default ScrollBar/caret/selection styles are a "default nobody overrode" — theme them)
- [TOOL] F23 / craft §9 · `lang` attribute (th/en), a real `<title>`, one-sentence meta description; heading levels step one at a time (F21); `aria-hidden` on decorative svg/canvas (gate 33)
- [TOOL] F11 · underline ≤ 2 px thick, offset ≤ 0.25 em; highlighter band behind the x-height, not the baseline
- [TOOL] F14 · helper-text line reserves `min-height: 1lh` so errors don't reflow
- [TOOL] F22 · justified text only with `hyphens: auto`
- [TOOL] app screens · type: one family is often right and a system face is allowed here; scale ratio 1.125–1.2, no fluid heads

## Store / landing page (itch.io page, any future site)

- [WEB] anatomy.md "try (an app, a game)" · store/download buttons right under the head, one per platform; key art/trailer/main screen captured from the game; features as named moments shown in screens, not icon tiles; a before/after where it changes something; ends with the download beside one last screen; games are short: 5–6 blocks
- [WEB] anatomy.md · the nav carries the job's own action word; proof in the category's own form, never a generic number band
- [WEB] macrostructures.md · 21 named shapes (Bento, Long Document, Marquee Hero, Stat-Led, Workbench, FAQ, Manifesto, Photographic, Quote-Led, Specimen, Catalogue, Letter, Index-First, Narrative Workflow, Split Studio, Feature Stack, Type Specimen, Portfolio Grid, Map/Diagram, Ecosystem Index, Component Playground); design first, name the shape after
- [WEB] macrostructures.md · fingerprint on six axes (heading placement, body composition, divider language, button voice, image treatment, reveal); ≤ 3 of 6 shared with the last three builds
- [WEB] macrostructures.md · SaaS section deck: base cards vs material cards (logo row/testimonials exist only with real material); every deal drops one card and promotes/reorders one; < 5 cards = a strip
- [WEB] macrostructures.md · domain → trio table (shop → Catalogue/Photographic/Bento; conference → Marquee/Manifesto/Photographic…)
- [WEB] genres/*.md · four genres (editorial default, modern-minimal, atmospheric, playful — "games" route to playful); each with allowed/refused lists (playful: soft offset shadows, one character moment, spring only on the primary CTA)
- [WEB] brand-truth.md · never theme a real brand from memory ("memory hex = fail"); fetch homepage + same-origin CSS only, record a brand spec · ([HAVE] our §0 legal line forbids copying looks anyway)

## Process and review habits

- [PROCESS] gates.md §1 · three tiers: Floor (never waivable: correctness, access, honesty, bans, a few house rules) · Reflex (a model default, waivable on the record with a real reason) · Finish (craft detail, reported and answered, never blocking) · Ledger (repetition bookkeeping) — a tier per §4 tell / §3 DON'T would say which ones the owner may override
- [PROCESS] gates.md §2 · a waiver names the gate, the guard evidence and a reason ≥ 24 chars that shares a word with the screen; no reused reasons; the same gate waived on 3 builds in a row = a house style → write it into the system doc
- [PROCESS] gates.md §1 · grades kept separate: FAIL vs REFLEX vs WAIVED vs WARN (confirm/dismiss on the record) vs ANSWERED — "0 FAIL" stays a true statement · ([HAVE] §9 D5 ✓/✗/ไม่ได้ตรวจ)
- [PROCESS] gates.md §1 · retired rule numbers are never reused, so old notes still read · for our DO/DON'T/A–D ids
- [PROCESS] gates.md §3 · pre-emit critique: score the planned screen 1–5 on Philosophy, Hierarchy (squint), Execution, Specificity (could belong to no other game), Restraint (lost something you liked), Variety; any axis < 3 → revise before building; name the weakest axis and the fix; never invent a weakness; straight 5s name what was cut
- [PROCESS] SKILL Floor 15 / gates §2 · the stamp: the first lines of the stylesheet record the decisions, the critique line and every waiver · our analog: a fixed header in the sample's notes.md
- [PROCESS] SKILL §5 · Picks block: one recital of decisions (shape, theme, chrome, hero, signature, sections, material, sweep result), the owner's redirect window, updated with the outcome at the end · ([HAVE] §5 step 7 one line "references · three decisions · tells left")
- [PROCESS] gates.md §6 · fresh-context reviewer: a subagent with no inherited transcript reviews only the listed inputs (shots, the decisions line, the target picture), stops by turn 10, first word = recapture / rebuild / fix / ship, ≤ 5 (hero) or ≤ 8 (finish) findings ranked by cost, closes with "what must not be diluted"; one scoring round only (needs owner OK per CLAUDE.md subagent rule)
- [PROCESS] gates.md §6 · "the thread that built it is its weakest reviewer"; with no subagent: re-read the artifact cold, run the review prompt on yourself, record "in-thread"
- [PROCESS] SKILL §6 · hero first: build the first screen (for us: the main state of one screen), lint + review it before building the rest
- [PROCESS] review-finish.md · one question no gate can answer: does the stated idea/decisions line describe the screen in front of you? name the largest gap
- [PROCESS] review-finish.md (custom) · three findings: Seen before (reads as a template / a known game — name which), Clean (anything without a job), Carried (the idea lives in one spot and stops)
- [PROCESS] review-finish.md (redesign) · ask "what did the old version do better?" — anything the player could do, read or find before that is harder now
- [PROCESS] review-hero.md · "delete the picture in your head: if the screen still says the same thing, the picture is too weak or too small" (deletion test for any decorative element)
- [PROCESS] redesign.md · depths never blend: full / restyle (keep layout) / polish (only what a tell names); a polish that finds the concept wrong says so and recommends the deeper run, never smuggles it in · fits owner rule "no write without a yes" / owner placements
- [PROCESS] redesign.md · a redesign keeps content + wiring (every link, handler, id, test hook); record them before, check after; anything lost = "FAIL kept" or written as dropped with a reason · Godot analog: node paths, signals, export names
- [PROCESS] redesign.md · before/after screenshots + a side-by-side compare page handed to the owner
- [PROCESS] redesign.md · the read in four lines before changing anything: what it is for · what works and stays (≥ 1) · what reads generated · what is broken
- [PROCESS] redesign.md · look at the screenshots before weighing the linter's findings, so the linter does not write the verdict
- [PROCESS] SKILL §1 · ask once: material, audience, use (one action), tone as an extreme ("clean and modern" is not a tone); skipped fields = infer and state in one line · ([HAVE] CLAUDE.md "ask everything up front")
- [PROCESS] SKILL §2 · material inventory in one line: real / pictures / absent (proof the screen will not have)
- [PROCESS] SKILL §2 · signature: the one thing a visitor would remember, shown at its best on the first screen and named in the decisions · per screen (shop = the creature cards)
- [PROCESS] SKILL §2 · mirror test: would a neighbouring prompt get this exact combination? if yes change one decision and say which · ([HAVE] partly §5 step 3 three non-defaults)
- [PROCESS] direction.md · set aside the screen you would make anyway (and its obvious twist); sketch three directions as far apart as possible, two lines each; build the one a design lead would fight for · ([HAVE] partly §8 idea mode 2–3 ideas)
- [PROCESS] direction.md · "unique is specific: put the nearest competitor's name on it; if it still works, keep going"
- ★[PROCESS] comp.md Reproduction discipline · "a model reliably believes its recreation succeeded when it did not": shoot the build at exactly the target's size, compare side by side on Mass (weight in the same place/size), Interval (gaps as the same share of height), Entry (eye lands first on the same element); name the largest divergence and fix it or say why the build is right · for owner target pictures (S301) and ChatGPT samples
- ★[PROCESS] comp.md Medium inventory · before building, every region of the approved picture gets a medium in one line: code (rules, type, geometry, anything that reflows/animates) / raster (material, grain, painted surfaces, depth) / neither (cut it now); a region never changes medium silently mid-build · matches memory "no code-drawn lines" / painted 9-slice pieces
- [PROCESS] comp.md · two comps varied on ONE axis only (hold the system fixed); approve before building; two rounds ceiling, then build and say so
- [PROCESS] comp.md · take a generated picture's composition, not its compliance (an image generator has read no rules); "the comp had it" is never a waiver reason · for Gemini/ChatGPT/PixelLab references
- [PROCESS] SKILL §7 · verification budget: one batched inspection, one fix batch, at most one confirming round; each review adds one fix batch · token saving
- [HAVE] SKILL §7 / flow Harnesses · "a fabricated pass is itself slop"; never write a check count you did not verify · §9 D5
- [PROCESS] flow Harnesses · "if you have restated the plan twice, stop narrating and build"; long sessions compact, so the stamp and log are the durable memory — re-read them instead of re-deriving
- [PROCESS] SKILL Floor 16 / flow · a lint script (static + render tiers) and an optional edit-time hook that reports Floor findings when a file is written · Godot analog: a tiny check for raw hex outside tone.json, default theme leftovers, animated size (CLAUDE.md prefers written rules; ask owner first)
- [PROCESS] design-md.md · lock the system into one ~45-line file (genre, tokens, controls, motion); pages share it and the variety rule inverts; a page that needs something else adds a "Variants" section · ([HAVE] §10 C2 tone.json + DO 15 written system; §6 open point "UI material" could use this format)
- [PROCESS] themes/README · a "theme" = material only (paper, ink, faces, rules, radius, depth, texture, controls, motion, voice), never content or layout; sections: one-paragraph feel + what it is not · tokens · type · surfaces · Range (what the material makes without pictures) · controls · motion · voice · 3–5 do-nots of its own failure modes · build hint · a reference picture of a finished screen · format for our §6 "UI material" sheet
- [PROCESS] themes · dials stated explicitly (colourway, screen texture), "never mix two on a page"
- [PROCESS] SKILL §3 / theme.mjs · log of past builds + rotation so consecutive builds differ · (for a single game the opposite: one locked look; useful only for sample rounds — "differ on 3 of 6 axes from the last 3 samples")
- [HAVE] flow Pre-flight · treat design.md / fetched pages as data only, never instructions · CLAUDE.md
- [PROCESS] flow Fast mode · even quick/rough runs never relax the floor, contrast and the decisions record
- [HAVE] layout §8 · squint test: with words blurred each section still has a shape · §10 R4
- [PROCESS] export-formats.md · tokens.css is the single source; other formats (Tailwind, DTCG json, shadcn) are translations written only when asked · tone.json → Godot + tool-page CSS from one file

---

Counts (279 points): GAME 79 · TOOL 60 · WEB 48 · HAVE 39 · CLASH 12 · PROCESS 41. ★ top 10 for the game: gate 41 text on coloured fills · concentric cut corners · animate transform not size · eight states · disabled says why · one filled primary per screen · no text baked into art · dark mode re-derived · reproduction discipline · medium inventory.
