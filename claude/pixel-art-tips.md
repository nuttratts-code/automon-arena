# Pixel art tips — combined summary (set 309, 29 Nov 2026, owner G1 H1)

Sources (paraphrased, no copied text): Saultoons YouTube playlist — "The Ultimate Pixel Art Tutorial" (lfR7Qj04-UA), "Pixel Art Character Design Tutorial" (vXm5VjZA4Ys), "How I Made Shiny 3D Pixel Art" (cSoicq0WJqU), "12 Animation Principles" (vwk5UA927Ok) · Derek Yu "Pixel Art Tutorial: Basics" + "Common Mistakes" (derekyu.com/makegames/pixelart.html, pixelart2.html).
Use: open when making / judging a creature still or idle (char-idle) and when changing the hub "ทำตามขั้น" panel (claude/archive/plan-hub-derek-steps.md · tools/asset-hub/README.md; the set 310 step check it replaced: claude/archive/plan-hub-pixel-check.md).
Not a rule file: where a tip clashes with a decided rule, the rule wins (column "ours").

## The order both sources agree on
1. **Reference + base template** — gather pictures of the real animal/thing for anatomy and a style reference; one size template for all characters so sizes match (Saultoons char design). Ours: hub size/feet (C1) + bestiary refs (char-idle).
2. **Silhouette first** — solid shape, readable and recognisable before any detail; try several, too simple vs too complex, pick the middle; the key shapes should survive to the end (Saultoons). Squint test: big light/dark masses must still read (Derek).
3. **Line work / outline** — 1 px lines; remove stray pixels and **doubles** (L-corner pixel that makes a line thick/dark); smooth **jaggies**: a curve is smooth when its segment lengths grow or shrink steadily (e.g. 3-2-1), a break in that rhythm is a jaggy. Jaggies may be kept on purpose (a sharp brow). (Both.)
4. **Flat colour** — bucket-fill with a limited palette; each colour has a clear role; similar colours blend and get lost; avoid "obvious" colours (pure green, pure grey) — try brightness/saturation; saturated colours sparingly, for focal points (both).
5. **Shading = value** — value (light/dark) matters more than hue; each hue has its own perceived value (yellow light, blue/purple dark), so check in greyscale (Saultoons: black layer in Color mode; Derek: desaturate). One light source, above and slightly in front; dark on bottom/back; think of forms as clay/simple volumes (spheres, bowls). Light model: highlight · mid · terminator · core shadow · bounce light · cast + occlusion shadow (use only what the size allows). Materials: matte = soft, glossy/metal = strong highlight + reflections.
6. **Avoid pillow shading** — darkening inward from the outline on every side: flat and blurry (both).
7. **Avoid banding** — two shades (or AA) running parallel along a whole outline/edge: looks flat or noisy (both).
8. **Anti-aliasing (AA)** — an in-between colour at the step where two segments meet; longer segment = longer AA run; too much changes the shape. Never AA the OUTER edge when the background is unknown (both).
9. **Selective outline (selout)** — outline lighter where light hits, removed in places, inner lines in dark shade instead of black (both). Broken outline can help a shape read (Saultoons).
10. **Clusters** — group pixels into chunks; single "orphan" pixels add noise, but are fine for eyes / glints / small details (Saultoons).
11. **Chunky pixel rule** — no limb/protrusion only 1 px thick: hard to shade, looks flat (Derek).
12. **Dithering** — checker pattern = fake extra shade; noisy on small sprites; use sparingly, mainly large flat areas or rough texture (both).
13. **Final touches** — highlights + small details last; details must not hide the big forms; **flip horizontally** to spot proportion/shading errors; desaturate to check shading; leave it and come back later; zoom out / preview at real size often (both).
14. **Small sprites (≈32 px)** — sketch in colour blocks, not lines; compromise (smaller head if limbs read); chibi proportions; selout + AA make a small canvas feel bigger (Derek).
15. **Contrast** — high contrast pulls the eye, low contrast = rest; too much detail everywhere kills the focal point (e.g. textured beard steals from the face) (Saultoons).
16. **Hue shifting** — shadows shift hue (e.g. toward purple), lights toward yellow, not only darker (Saultoons; a style choice).
17. **Retro refs looked blurrier on CRT** — raw old sprites show jaggies/banding the CRT hid; don't copy those faults (Saultoons).
18. **Files** — PNG/GIF, never JPG; scale up only by whole numbers with Nearest Neighbour (Derek).

## Animation (idle) — 12 principles, the parts that matter for a creature idle
Arcs (living things move on curves) · pose-to-pose: key poses first, then in-betweens · slow in / slow out around key poses · squash & stretch **keeps volume** (squash = wider, stretch = thinner) · anticipation before an action (also telegraphs attacks in games) · overlap & follow-through (ears, tail, hair stop later than the body) · timing = weight (heavier = slower) · exaggeration · appeal = clear design, not over-detailed · secondary action must not upstage the main one.

## "Shiny 3D" video — little technique
Mostly a story; useful bits only: silhouettes can fail several times — keep iterating ("finished, not perfect"); match sizes against references; values wrong = fix before colours.

## Where tips meet our rules (ours wins until the owner changes it)
| Tip | Ours | Note |
|---|---|---|
| Selout / coloured outline (9) | One pure black outline (set 298 owner B; hub `olblack` warns) | Option for the owner later (rule-change), not checked as "good" |
| No outer AA (8) | Same: alpha must be 0/255, outline black | Agrees |
| Hue shifting (16) | Colours stay the ★ still's (G1, art-style V2.7); A2 allows ≤ 4 ramp shades | Info only |
| Dithering (12) | 56 px creatures, none used | Avoid; no check needed |
| Single pixels (10) | Glints are normal (set 309 D1); hub `orphan` warns only above PMD p90 | Agrees |
| Value first (5) | Set 309 run 3: grey value pass → recolour from ★ ramps | Agrees — the strongest shared tip |
