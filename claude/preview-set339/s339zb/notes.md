# set 339zb (21 Dec 2026, PC) — one popup design for the whole game: 3 variants (samples only, s342h/g untouched)
Continues ../s339za/notes.md. Owner's paste-message kept A3 B1 C1 D1 unchanged and ordered: design it together with Gemini, study light / colour / shadow of the 3 TFT links in detail, keep our two-cut-corner rectangle (top-left + bottom-right).
Sheets: s339zb-1-compare-th.png / -en.png (tip · empty-board message · give-up window, x1.5) · s339zb-zoom.png (x4). Full screens 1920 + 1600 are re-rendered by the script, not stored.
## Measured in the references (screenshots, principles only, nothing stored)
- Panels near-black blue-teal: window #0f161e, detail area inside #030a14 → depth = darker inside, no bevel. Body text #b9b8bd, hairline #272c32.
- Gold line 1-2 px with a dark stroke outside it. Our library §1e: gold = can be pressed; read-only boxes have a hairline or none.
- Main button (store page): thin bright rim #24576a inside the frame, middle #18254f. Second button brown-black, lighter in the upper third #4e432f, bottom #14100f.
- Phase announcement: dark see-through band, no outline, large light text, short. Tiles of every size keep the same parts in the same places.
## Gemini (gemini-4-neon-high, 24,795 tokens, from a text description, saw no picture)
Weak spots it named: grey hairline melts into sunny stone → 2 px dark outer stroke on all · open outline breaks the cut silhouette → keep a closed hairline (B) · solid coloured plate fights the Fight button → colour only on icon + cut corners (C). Its own direction "sunk core, cut corners carry the kind colour" = variant C, and it would ship that one. Message: 10 px over the button, no pointer, in 140 ms / hold 2.4 s / out 180 ms (not decided, samples are still).
## Variants (light from the upper left in all; 2 px #070c11 outer stroke; shadow: message 0/5/14 60 % · tip 3/8/20 62 % · window 0/16/38 75 %)
- A flat slate: today's plate darker, grey line = read only, gold line = window; centred text; both buttons as today.
- B light on the edge: near-black body, lighter header zone, light on the cut + top + left edge fading out; left-aligned; buttons at the right, Give up = red plate; message as wide as the Fight button.
- C cut corners tell the kind: grey line, both cuts red (warning) / blue (info); icon at the left; Cancel = the blue Reroll plate.
Placement rules: message centred on the Fight button, 10 px above it · tip centred on the heart, 10 px above, moved left so it stays 10 px off the first bench card · window centred where today's is.
Checks: TH + EN at 1920 + 1600 ✓ no clipping or overlap with cards · contrast title ≥ 11, body ≥ 6.8, red text on button plates not measured · red #eb6064 on the panel 3.7-4.5 · tells: 0 of 3 found needing a fix · colour-blind sims ไม่ได้ตรวจ · design-critique skill ไม่ได้ตรวจ (not in this session).
Known: the plates are script-drawn for the sample; after the pick they become painted pieces (owner rule: no code-drawn lines). Tip text (lives) is new sample text, from rule set 119 (last chance once per run); "ชีวิต / Lives" = the word round_box.gd uses.
Found: Fight button on an empty board is drawn at 70 % (prep.gd:1569 modulate 1,1,1,0.7), also after the press → grass shows through. Samples show 100 % (owner's 339z pick); the port must change that line, and _place_fight_warn (1733) divides by it.
## Rebuild
Two runs of s339zb_base.gd.txt (1920x1080, 1600x900; ~18 s in parallel) → `python s339zb_mock.py <shots root> <s342h/g> <out>` (~20 s; 4th argument sheet / zoom / full = only those).
## Owner's pick (21 Dec)
"เอากรอบ แบบ B แต่การแสดงผลแบบ C" = FRAME of B + DISPLAY (layout) of C. No mix drawn yet.
Claude's reading (not confirmed): from B = near-black body, light on the cut + top + left edge fading out, dark outer stroke, shadows · from C = icon at the left, title + text left-aligned beside it, two equal buttons (Give up red text · Cancel blue plate), message only as wide as its text.
Unsure, ask first (recommended = first):
- E: B's lighter header zone. E1 leave it out in all 3 (C's icon spans title + text, a band would cut through it) · E2 keep it.
- F: C's coloured cut corners (red = warning, blue = info). F1 leave out, the cuts keep B's light, the icon alone tells the kind · F2 colour the cuts.
- G: Give up button. G1 as C (red text, dark plate, Cancel blue) · G2 as B (red plate).
## Next (339zc)
1. Ask E F G → set the mix as a 4th variant in s339zb_mock.py (ST + layout branches) → 1 sheet TH + EN + full screen 1920 + 1600, x4 zoom, tell count, colour-blind sims (not done in 339zb).
2. Owner OK → rest-slot warning (D1: only on press, black button) in the same design → painted-pieces brief. No port.
3. Then: lives number near the first bench card · battle result button corners.
