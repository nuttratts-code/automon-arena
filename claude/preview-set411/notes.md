# Set 411 — attack VFX, look target FF Re (sample only, no game code, no values)

Owner 25 Dec: fight page passed, details later; next = study the VFX of each attack kind, look like FF Re.
Picks: **A1** study the owner's clip + the demo files (method + timing only, never its pictures) · **B1** lightning first, one kind at a
time · **C1** plain attack small, skill big · **D3** make it two ways (code · code + AI pictures) and compare.

## What the reference does (measured)
Clip: owner's recording 14 Nov (boss fight, 30 pictures/s; fast-forward may have been on → times approximate).
| Time from the hit | What is on screen |
|---|---|
| −0.33 … −0.1 s | attacker dashes in, dust along the ground |
| −0.23 … 0 s | whole scene gets 14 % darker |
| 0 | 4–5 bolts from the sky, body all white, star of long rays, white cloud at the feet (screen +37 % brighter in ONE picture) |
| +0.03 … 0.17 s | one thick bolt, new shape every picture, rays shrink; ring on the ground starts at +0.07 and grows to ~4 bodies wide |
| +0.13 … 0.6 s | many small SQUARE sparks (same squares as the sprites' pixels), white splash at the feet fades |
| +0.3 s | scene darkest (−25 %), normal again at +0.5 s |
| +0.4 … 0.9 s | small arcs crawl over the body |
- Camera never leaves its place (25 of 1,371 demo battle sequences have their own camera).
- Demo's plain lightning spell (file names only): bolt · small arcs · flash · light column · ground light · burn mark · ring · square dots · 1 light.
  187 skill folders share ONE library (749 pictures, 372 meshes): variety = same parts, other colour + timing. We can do the same.

## Round 1 (code version) — shown to the owner
- Sample folder: `D:/GitHub/automon-scratch/s411fx/g` = copy of s339zzf/g (p24) + `scripts/ui/attack_fx.gd` (new) + a hook in
  `scripts/ui/battle_view.gd` (`files/battle_view.patch`) + owner page `scenes/fx411.tscn` (keys 1 big · 2 small · 3 real fight · S slow).
- Big = dark layer (creatures stay bright: stencil 7) · charge arcs on the attacker · 4 bolts → 1 · white body · 22 rays · splash · ground light ·
  ring · 64 squares sized in the target's own picture pixels · arcs · neighbours lit blue · body shakes 2 picture px. Small = 1 short bolt, 8 rays, 14 squares.
- The strike starts 0.2 s before its event (the fight is computed before it plays), so it lands on the event. Results untouched (scripts/battle.gd = same file).
- **Found:** all events of one beat carry the same time, and the skill event may stand before the attack (SF-7) or after other attackers
  (SF-8) → the hook reads the whole beat. First version looked only behind the attack: 0 big of 5.
- An attack on several foes (SF-7): big on the main target, small on the others.
- Proposed limits (ค่าเสนอ, not decided): x1 x2 = both sizes · x4 = small only · x8 x16 = none · at most 2 big at once.
- Check: real fight x1 = 5 lightning attacks → 3 big + 7 small; x2 3 big; x4 0 big; x8 none. Frame time 1920x1061, owner's PC, median
  8.65 → 9.11 ms, p95 11.2 → 13.7 ms. **Not checked:** phone / web export, phone sizes, effect on sound.
- Budget (ค่าเสนอ): big ≤ 64 squares + ~300 quads, 0 extra lights, 0 textures; small ≤ 14 squares.
- Known: the r339 sample draws no damage numbers on the field, the reference does (a number is part of its hit feeling).

## Round 2 (411b, 25 Dec) — Gemini pictures beside the code version + damage numbers, shown (r2-code-vs-gemini.jpg)
Owner answers: **A1** code version = the comparison as it is · **B1** GPT cancelled in the WHOLE project, rule docs to be changed · **C1** limits decided:
x1 x2 big + small · x4 small only · x8 up none · at most 2 big at once · **D1** try damage numbers · **E** "ส่ง FF ไปเลย": Gemini gets a crop of the
owner's FF Re clip as light reference. E replaces "never its pictures" of A1 for this one use: input only, no FF frame in the repo or the game, nothing cut from it.
- Gemini: Nano Banana 3 through agy, 3 sheets (files/gemini_brief.txt), 10 calls in all (7 failed, server full), 233,796 Gemini tokens. Sheets: s411fx/gemini/*.jpg,
  cut by files/prep_sheets.py → g/data/fx411/*.png. NOT in the repo, no PROVENANCE row yet: both only when the owner picks this version.
- attack_fx.gd `look` = "code" / "paint". Paint swaps burst, ground splash, bolts; dark layer, ring, ground light, squares, arcs, shake, timing = the same code.
- Page fx411: key 4 = code / Gemini · 5 = numbers on / off (1 2 3 S as before). The page starts on code.
- Numbers: dmg_num.gd + dmg_digits.gd (px_num digits, dark edge 2 dots). Middle of the body, up at 0-0.10 s, still at 0.17 s, gone at 0.86 s. Big 4 px dots,
  plain hit 3, burn / shock 2; burn orange, shock yellow, storm pale blue; 3 per creature at most; none at x8 up. Above the head was tried: lands under the HP bar of the lane behind.
- Checked: same moments shot in both versions, x3 zoom; real fight x1 = 3 big + 7 small, x4 = 0 big + 10 small; rules file unchanged.
  Frame time (paint, owner's PC, 1920x1061): x1 median 9.05 → 9.67 ms, p95 13.1 → 14.7. x4 p95 15.4 → 33.7 (only 44 frames, cause not looked at).
- **Seen, not fixed:** in a real fight every hit has a number: up to 11 at once at x1, 18 at x4. Busy.
- **Claude's own calls (ask):** number place, sizes, colours, times; burn / shock ticks shown too; paint burst 6.4 units wide (picture enlarged ~1.5x); small paint strike hides the
  creature for one picture more than code does.
- **Not checked:** phone / web export, sound; the paint version INSIDE the real fight was only counted, its live shots fell after the strikes (seen by eye only in the fixed-moment shots).

## Round 3 (411c, 25 Dec) — all 7 gaps built, code only, shown to the owner (r3-lightning-code.jpg; the FF side-by-side sheets stay OUTSIDE the repo: s411fx/r3-ff-vs-ours-1/2.jpg)
Owner picks: **A1** all 7 gaps, the attacker runs in · **B1** both sizes by code, no Gemini pictures · **C1** numbers only when an attack lands · **D1** F5 = fx411, F6 bird key off (this sample only).
| # | Now (big hit) |
|---|---|
| G1 | attacker runs -0.33 → -0.18 s, stops beside the target, small push at the hit, runs back +0.17 → +0.33; dust both ways. Plain attacks run too (x1 x2); x4 up = the old short step |
| G2 | mean brightness 73 → 113 at the hit (+55 %; FF 71 → 105, +48 %), lowest 60 at +0.30 (FF 59), one pulse per big hit |
| G3 | scene multiplied to blue night while the attacker runs, back to day at +0.56; other creatures dimmed less, attacker + target least; the screen pass turns from warm to cool for that time, own value back after |
| G4 | star of 26 thin rays above the body + white cloud at the feet |
| G5 | 4 jagged sky bolts into the star + 4 round the body to the ground, then one thick bolt, new shape every picture |
| G6 | 84 squares, 1-5 picture px, over the body and above it, from +0.05 |
| G7 | filled see-through disc, gone at +0.19 |
- LEAD 0.20 → 0.36 s (fight time). Paint code + key 4 removed; cut pictures moved to s411fx/gemini/cut. Page keys: 1 big · 2 small · 3 real fight · 4 numbers · S slow.
- Numbers: only why = "hit"; burn / shock / storm, and also counter / reflect / downSkill, show none.
- Checked: real fight x1 and x2 = 3 big + 7 small, x4 = 0 + 10, x8 = none; after each fight nobody is away from home, no colour, night or cool grade left on; most numbers at once x1 8 (was 11), x4 11 (was 18); battle.gd = same file as s339zzf.
  Frame time x1 (1920x1061, owner's PC): median 9.20 → 9.79 ms, p95 12.9 → 14.7. x2 / x4 / x8 were run side by side with other runs: their frame times mean nothing.
- **Known:** the HP bar and stat chips stay on the attacker's slot while it runs · neighbours of the target are covered for ~0.05 s · each big hit turns the whole scene dark for ~0.9 s.
- **Not checked:** phone / web export, phone sizes, sound, two big hits at the same moment by eye, F5 pressed inside the owner's open editor (it must reload project.godot first).
- **Claude's own calls (ask if the owner asks):** plain attacks run too, night strength, disc strength, dust amount.

## Round 4 (411d, 25 Dec) — 3 strengths by form, light centre on the body, thin run-back dust, shown (r4-lightning-forms.jpg)
Owner: run-back dust thinner and gone fast, the rest of the dust as it was · **A1** bolts meet on the MIDDLE of the body (was above the head) · **B1** the 411c look = form 3, forms 1-2 below it ·
**C (own words)** "every attack of that form, do not split the big move" → replaces round 1 C1 (plain small / skill big): strength = the attacker's stars (1 / 2 / 3), plain or skill.
| | form 1 | form 2 | form 3 |
|---|---|---|---|
| sky bolts | 1 short, starts just above the target | 2 + a thick one | 4 + a thick one |
| dark scene | none | half, day again at +0.40 | full, day again at +0.56 |
| squares / rays | 14 / 10 | 44 / 16 | 84 / 26 |
| all gone after the hit | 0.50 s | 0.72 s | 0.95 s |
- Kept limits: x4 = form 1 for all, no run · x8 up none · at most 2 of form 2-3 at once, the next is drawn as form 1 · the other targets of a multi-hit get form 1.
- Run-back dust: 26 → 11 puffs, life 0.24-0.40 → 0.09-0.16 s, alpha 0.80 → 0.42, size x0.62. Run-in dust unchanged.
- **Owner's question "does a long skill pause the cooldown?" = no:** the whole fight is computed before it plays, effects are drawn on top. Checked: 23.0 s of fight played in 22.3 s real time at x1. One creature attacks every 5.5-8 s in the sample fight,
  a form 3 strike lasts 1.3 s in all, so it never runs into its own next one.
- Checked: x1 and x2 = 13 / 2 / 2 strikes as form 1 / 2 / 3, x4 = 17 / 0 / 0, x8 none; nobody away from home, no colour or night left; battle.gd = same file as s339zzf. Dark scene 3.4 of 22.3 s, longest 0.90 s.
  Worst case (six lightning creatures, all form 3, x1, first 23.6 s of a 72 s fight): dark 7.7 of 22.4 s (34 %), longest 0.91 s. Frame time 1920x1061, owner's PC, median / p95: mixed team 9.0 / 13.1 ms, worst case 8.4 / 11.6 ms.
- Page fx411 keys: 1 2 3 = form 1 2 3 · 4 numbers · 5 real fight · S slow. Team: SF-1 form 1, SF-8 form 2, SF-7 form 3. Back-up of 411c: s411fx/bak-411c.
- **Known:** form 3 hides the target and part of its neighbours for ~0.07 s · HP bar of the attacker stays on its slot (as 411c).
- **Open:** a lightning BOSS follows its own level number, never looked at · phone / web export, sound.

## Round 5 (411e, 25 Dec) — FIRE, 3 strengths by form, shown (r5-fire-forms.jpg; FF beside ours stays OUTSIDE the repo: s411fx/r5-ff-vs-ours.jpg)
Owner picks: **A1** fire · **B1** dark scene by form in the tribe's colour · **C1** attacker runs in · **D1** recipe into skill art-look · **E3** Claude finds a clip on the web (the owner's own clip has no fire) ·
**F1** both FF fires, small and big · **G1** deep red AND darker (FF tints rose without getting dark; our scene is bright day).
Reference: YouTube TC0mRg0uUIs (Shiva fight, watched in the browser pane, nothing downloaded; two sheets in s411fx/ff2, look only). Fast-forward may be on → times approximate. It is a sword skill, not the Fire / Fira spell.
| | small fire (2:12.9) | big fire (3:11.9) |
|---|---|---|
| before | none | turning ring of fire on the ground, scene turns rose (mean 189 → 176), fire runs along the ground to the target |
| hit | flame from the feet, full at +0.10 s, about 2 bodies high, white-yellow heart, orange edge | almost the whole screen white-yellow (mean 222) |
| after | brown smoke at the tips, gone at +0.40 s, scene 18 % darker | wall of fire ~1 s, burnt line on the ground, colours back at +1.2 s |
Ours (new file `scripts/ui/afx_fire.gd` = drawing only; time, run, dark, limits stay in attack_fx.gd, `kind` = "bolt" / "fire"):
| | form 1 | form 2 | form 3 |
|---|---|---|---|
| before | runs in | + ring of fire, flames on the attacker | + fire on the ground all along its way |
| hit | small burst, flame 3.0 units | burst, flame 4.5 | big burst, wall of fire 6.6, burnt mark |
| scene | bright | half dark red | full dark red |
| all gone | 0.50 s | 0.72 s | 0.95 s (= lightning) |
- The wall stands in front for ~0.15 s, then BEHIND the creatures (stencil 7), so target and number are readable again from about +0.2 s.
- Both kinds at once: the scene colour blends blue ↔ red by strength, no jump. Fire leaves the warm screen pass alone.
- **Lightning untouched, proved:** old and new code in one run, 144 moments, every quad / colour / place compared = 0 different (files/same411.gd). Pixel compare is useless here: the background moves by itself.
- Real fight: x1 8 / 6 / 7 strikes as form 1 / 2 / 3, x2 10 / 8 / 8, x4 26 / 0 / 0, x8 none; nobody away from home, no colour or night left; battle.gd = same file as s339zzf. Frame time x1 alone, 1920x1061, owner's PC: median 10.6 → 11.1 ms, p95 13.2 → 13.9.
- **Known, bigger than lightning:** fire creatures on BOTH sides → dark 8.4 of 22.5 s (38 %), longest 1.4 s; worst case six fire creatures at form 3: 11.4 of 22.9 s (50 %), longest 2.3 s (lightning worst case was 34 %, 0.9 s). Not changed, told to the owner.
- Page fx411: starts with the fire team (PL-1 form 1, PL-5 form 2, PL-7 form 3); new key 6 = fire / lightning. Back-up of 411d: s411fx/bak-411d. Build steps: s411fx/patch_411e.py (first version; the files in files/ are the newest).
- **Claude's own calls (ask if the owner asks):** all numbers above, embers, smoke, ring size, burnt mark. **Not checked:** phone / web export, phone sizes, sound, a fire BOSS.
- Creatures count by MAIN tribe (PL-2 = fire, although lightning is its second tribe).

## Round 6 (411f, 25 Dec) — FIRE form 3 redrawn like the lightning (r6-fire-form3.jpg = 411e above, 411f below; with the reference: s411fx/r6-ff-vs-ours.jpg, stays OUTSIDE the repo)
Owner picks: **A1** thin pointed tongues, new shape fast · **B1** scene as dark as before · form 3 first, forms 1 + 2 only after the owner's OK. Kept: timing, deep red scene, run, ring, burnt mark, embers, smoke, wall behind the creatures after 0.15 s.
How (afx_fire.gd, all `lv == 3` branches; forms 1 + 2 still run the 411e code):
- `_tongue` = one bent ribbon (13 pieces, belly low, pointed top; `cut` = the foot lets go and gets pointed too). `_burn` = one burning place: a tongue lives 0.10-0.17 s, then a new one with another shape; long ones carry 1-3 loose licks.
- `_wall3` (3 layers: 15 high dark ones behind, 14, 15 low bright ones in front) · `_burst3` (38 tongues out of the middle of the body) · trail = 6 per place · runner 9 · feet 20.
- Shader SH_T: colour falls from yellow to red along the tongue, long threads (noise stretched along it), torn upper part. attack_fx.gd: only `_put` got the keys "tu" / "tf" (strips).
- Tried on the way: thin even ribbons = looks like GRASS; wide burst tongues with stripes = looks like LEAVES; loose licks with a flat foot; dotted edges. All four fixed, zoom = s411fx/m4/zz.jpg.
**Checked:** lightning old against new, 144 moments, 0 different. No shader / script error in the last runs.
**NOT checked:** frame time in a real fight (stopped before the run; about 100 tongues per strike are built in GDScript, so measure before the OK: live411.gd x1 alone, 411e = 10.6 → 11.1 ms, p95 13.9; x1 all3 = worst case) · x2 x4 x8 · phone / web.
**Claude's own calls (ask):** number, width and life of the tongues; the hit is less white than 411e.
Tools: s411fx/shot3.sh <folder> (form 3, two runs at once, ~20 s) → z3.jpg + zz.jpg; r6_sheets.py = both sheets. Back-up of 411e: s411fx/bak-411e.

## Round 7 (411g, 25 Dec) — FIRE form 3 after the owner's own clip, shown, NOT OK (owner: not pretty at all) (r7-fire-form3.jpg = 411f left, 411g right; with the clip: s411fx/r7-clip-411f-411g.jpg, stays OUTSIDE the repo)
**The clip** (Firaga on a big boss, cast twice: pictures 91-185 and 264-355; 0 = picture 118.5, the fire catches): scene dark (mean 47) by -0.1 s → red spots on the ground -0.12 → pool +0.05 → the mass covers the body +0.15 → full +0.3 (white = 77 % of the fire, thin yellow edge torn small, everything round it lit red-orange, mean 100) → tears into shreds from the top down +0.7-1.1 → pool alone +1.2 → red bits + square embers +1.5.
Gaps found in 411f: G1 separate tongues, white 5-7 % · G2 no catching fire from the ground · G3 all tongues fade together · G4 ground and body not lit · G5 scene less dark before the hit · G6 about 4 bodies wide and 5 high, hides the neighbours · G7 0.6 s against 1.5 s (do not copy, our fight is faster).
Owner picks: **A1** close G1-G4 · **B1** scene as dark as before (six form 3 creatures = dark half of the time already) · **C1** about 2 bodies wide and high. This replaces the 411f pick "thin tongues" for form 3.
How (afx_fire.gd): new shader SH_M, 1 quad per layer, shape made in the shader. `_mass3` = the same shape twice: "u6" behind the creatures in full, "f6" in front only over the target (so the neighbours stay readable and no second outline shows) · pool "u7" in `ring()` replaces the turning ring for form 3 · runner's way = one strip "f8" · `die` tears it into long strands · 10 loose shreds = the old `_tongue`. attack_fx.gd: draw order + the target stays gold while it burns. `_burn`, `_burst3`, `_wall3` removed (back-up s411fx/bak-411f). Built by s411fx/patch_411g.py from bak-411f.
**Checked:** against 411f in one run: lightning 144 moments, fire forms 1 + 2 96 moments, 0 different (same411g.gd). x2 x4 x8 were played to the end with 411f only. No shader / script error.
**Frame time** (real fight x1, 1920x1061, owner's PC, ms while an effect is on, median / p95): 411e 11.1 / 13.9 · 411f 11.8 / **26.8** · 411g 11.5 / 15.8 (no effect on: 10.9 / 14.9). Six fire creatures at form 3, perf411.gd, one form 3 strike on: 411f 15.1 / 30.0 → 411g 8.8 / 11.8. Cause in 411f = tongues built in GDScript every frame (`_draw` p95 17.7 → 2.9 ms) + GPU p95 13.3 → 4.7 ms.
**NOT checked:** frame time at x2 x4 x8 · phone / web · 411g at x2 x4 x8.
**Claude's own calls (ask):** pool instead of the ring · target hidden 0.05-0.4 s after the hit, as in the clip (number, HP bar and tags stay on top).

## Round 8 (411h, 26 Dec) — FIRE form 3: still pictures of 3 looks at +130 ms, shown, owner's pick open (r8-fire-looks-full.jpg, r8-fire-looks-x3.jpg)
**Owner on 411g (26 Dec): "the fire looks like a liquid, not like fire".** C1: the target stays visible in all 3 looks. This replaces the clip's "target hidden" call of 411g.
What made it liquid (read from SH_M + the x3 zoom): closed outline of one even rim round a flat white inside, noise from round cells, a pool with wavy edges on the ground, glowing burnt mark u4. All 3 looks drop these: separate pointed tongues, yellow low → red tips, no white, no pool, no u4, light on the ground about 1/4.
How: afx_look3.gd (new) + hooks (patch_411h.py from s411fx/bak-411g). `LOOK.look` 0 = 411g (default; same moment 411g against look 0: mean difference 0.48 of 255 round the target), 1 = tongues in the shader, soft strands · 2 = the same tongues on the creature's own pixel size, 4 flat colours · 3 = 2 Gemini pictures (gemini-nano-banana-3, text only, no game picture sent; files/gemini-411h-*.jpg; cut pieces s411fx/gem411h).
Shots: `bash look.sh <out> 0,1,2,3` then `python sheet411h.py <out>`.
**NOT checked:** movement, frame time, other creature sizes, other moments: still pictures only. Look 3 has 1 picture per flame, moving it needs more pictures (flipbook) or bending in the shader. Provenance line for the Gemini pictures only if look 3 is picked.
**To fix in the picked look:** bottom edge of the flames is still a bit straight (1, 3) · low flames cover the attacker's feet.

## Round 9 (411i, 26 Dec) — FIRE form 3: look 4 = Vefects "Free Fire VFX" as a still beside looks 1-3, shown, owner's pick open
**Pictures and code stay OUTSIDE the repo** (licence, below): s411fx/i4/r9-fire-looks-full.jpg + r9-fire-looks-x3.jpg · scripts s411fx/i411 (setup4.py, sheet411i.py, native.gd) · g/scripts/ui/afx_look4.gd (quotes lines of their shader, so not in files/ either) · hook lines "V4" in g's afx_look3.gd + g/out/t411h.gd · back-up before = s411fx/bak-411h.
**Licence (LICENSE.txt in the zip, read; the CC BY-SA link on the store page does not match it):** own EULA, free, perpetual, commercial games OK, may be changed. Only inside the finished game, in a form that cannot be extracted and used alone (= our PCK encryption is needed). NOT allowed: public repositories, for the files, any part, or work derived from them · asset packs / templates · claiming them as ours. Credit is not asked for.
Download: v1.0.3 zip, sha256 710eec92..., s411fx/vefects (zip + untouched pack/). Scripts read before running: no file writes, no network, no OS calls.
**What gl_compatibility breaks, all worked round in the g/Vefects copy by setup4.py:** packUnorm4x8 and emit_subparticle do not exist there (no particles at all) · whole numbers for float settings come back as the default (33 → 1.0; cause inside Godot not looked for, written as 33.0 = fixed) · depth picture handed to a function · colours above white are cut before mixing, so the sharp flame edges turn to smoke → multiplied by the opacity first.
Changed from the original: colours rolled off to dark red / orange / yellow (their own = flat yellow here, look `4r`), wider pattern for the small flames, no sound, no light, no heat haze.
Checked: mean brightness 78.1 with look 4 against 78.1-78.5 with looks 1-3; far left third 54.1 in all (i3, the round before the last tuning of the small flames).
**NOT checked:** movement, frame time (look 4 = 16 fires, 32 particle emitters for one hit; must be cut down or measured first), other creature sizes, web export. Their particles run on their own clock: our seek(time) cannot place them.

**Owner on the r9 sheets (26 Dec): "มันเป็นก้อน" = it is lumps.** Which look was not said. Claude reads it as look 4, NOT confirmed. Same word as on 411e (item 0a). No look picked.
Seen in the x3 picture of look 4, cause NOT proved by a test: (1) about 24 round-masked particles lie on top of each other, the gaps between flames fill up and leave one red mass (2) every small flame is one round clump with a pattern inside, no pointed tongue (3) the tips are the same red all over, little light-dark step inside the mass.

## Round 10 (411j, 26 Dec) — FIRE form 3: look 5 = the way of the owner's tutorial clip, as a still in 2 skins (r10-fire-5ab-full.jpg, r10-fire-5ab-x3.jpg)
**Owner (26 Dec):** "lumps" = ALL of looks 1-4, none kept. A1 both skins · B1 picture made in the clip's web tool · C1 less ground light, look 5 only.
Clip: Le Lu, "Godot 3D VFX - Fire Dynamic" (youtube Y1ZBzIiP-v4). Its recipe: 1 wispy black-white picture → 50 cards that rise, turn at random, start small and grow, 1.2 s each → colour by age (yellow, orange, red, grey smoke) → 35 blinking sparks → flickering orange light. Its Drive pictures only say "free" = not used.
Ours: own code, files/afx_look5.gd. 5 = fine strands (5A) · 6 = same fire on the creature's pixel size, 5 flat colours + smoke (5B). 49 cards behind the creatures, 25 in front, about 100 small ones on the way; every card from seed + time, so seek() works. Old cards are eaten away along the strands (no round mask edge), cards are taller than wide, unequal flames with gaps.
Picture: Effect Texture Maker (mebiusbox), Explosion2, CameraPan .2 Density .12 Emission .6 Bloom .2 Color 0 time 1.1; its page says generated textures are CC0. files/etm-explosion2.png (sha256 42530ee9...) → files/wisp.png (strands evened out by script). PROVENANCE line only if look 5 is picked.
Hooks in g: V5 lines in afx_look3.gd, `LOOK.look < 5` light values + half-size embers in afx_fire.gd, wisp.png load in out/t411h.gd. Back-up before = s411fx/bak-411i. Looks 1-3 unchanged (same mean brightness as r9).
Found: in looks 1-4 the ground under the fire is as bright as the fire (brightness 178 of 255); look 5 = 96. The fire stands out more, so 5 against 1-4 is not the fire alone.
All six side by side: s411fx/j4/r10-all6-x2.jpg, OUTSIDE the repo (look 4 = Vefects inside).
**NOT checked:** movement, frame time (about 170 see-through cards), other creature sizes, forms 1 + 2, web export.
**To fix if picked:** loose red scrap at the bird's wing · flame over the attacker's chest and feet · way flames a bit alike.

## Round 11 (411k, 26 Dec) — FIRE form 3: look 5A with the lightning's way of working, 4 stills (r11-fire-4beats.jpg, r11-fire-4beats-x3.jpg)
Owner picks: **A1** skin 5A · **B1** beats + jumping shape only, the look stays 5 · **C1** stills of 4 moments first · **D1** the 3 flaws of 411j fixed in the same round.
Sample only = look 7 (own file files/afx_look7.gd; hooks by patch_411k.py in afx_look3.gd + afx_fire.gd; look 5's shader and wisp.png reused). Back-up before = s411fx/bak-411j. LOOK.look is still 0 by default, so F5 in the sample shows 411g, not this.
- 0 s: 13 jets out of the MIDDLE of the body + 5 short ones over it (two steps) · from 0.034: near-white column up out of the body · 0.10-0.20 s: whole width burns · after 0.20: lower, redder, gaps · gone by 0.92.
- One shape per 0.034 s, after 0.24 s per 0.067 s (as the lightning's spikes at the feet). Sizes are read at the middle of the step, else the shape creeps inside it.
- Core: only cards of full heat turn near-white (first try too wide = looks like POPCORN). Square sparks back to full size.
- D1: the way and the attacker-side flames lie UNDER the creatures (its chest and feet are free) · way: many small + a few tall flames, uneven gaps, burns out from the far end · red scrap at the wing gone · the 411g mass on the runner replaced by 4 flames.
**Checked:** shape at 104 = 130 ms, other at 140 (hash of all cards) · lightning old against new 144 moments, 0 different, attack_fx.gd same file · looks 1 / 5 / 6 differ from r10 only by the moving background (same amount for all three).
**NOT checked:** movement (stills only) · frame time: 182-198 cards on the target (411j about 170 in all) + the way, so perf411.gd before any OK · other creature sizes, attack from the right side · forms 1 + 2 · web export.
**Seen, left as it is:** small red tip between the back bird's legs at +0.40.
Tools: s411fx/beat.sh <out> <ms,ms> [look] (~15 s) → sheet411k.py <out>.

## Round 12 (411l, 26 Dec) — FIRE form 3 MOVES in the sample (r12-fire-moving.jpg), shown, owner's OK open
Sample only (afx_look3.gd, afx_look5.gd, afx_look7.gd; afx_fire.gd + attack_fx.gd not changed). Back-up before = s411fx/bak-411k. Patches: patch_411l.py, then patch_411l2.py.
- `look` is 7 by default, so F5 plays it. The picture lies in g/art/fx411/wisp.png and is loaded once in afx_look5.gd mats() (needed by looks 5-7) for demo, perf411.gd and shots. Image.load_from_file = editor / PC run only; a web export needs a normal import.
- Red tip between the back bird's legs at +0.40: gone (the middle flames end lower once only leftovers burn).
- Looked through -0.36 … +0.95 s at 28 moments (move.sh, two runs side by side): run in, way burns out from the far end, attacker runs home, side flames come to the front at 0.24, all gone by 0.95. Nothing cut off or popping seen in the stills; judged as stills, not as film.
- **Frame time, 1366x768, x1, one run at a time (ms; median / p95; `_draw` median = rebuilding the shapes):**
  | | 411g (old) | 411l all cards | 411l fewer cards (now) |
  |---|---|---|---|
  | one form-3 fire, normal team | 12.0-12.1 / 17.3-17.7 | 12.8-12.9 / 16.9-17.8 | 12.5 / 17.0 |
  | six form-3 creatures, one fire | 8.6 / 12.0 | 10.0 / 13.7 | 9.6 / 12.7 |
  | six form-3 creatures, two fires at once | 8.9 / 10.4 | 11.2 / 15.2 | 10.2 / 13.6 |
  | `_draw`, one fire (normal team) | 1.1-1.5 | 2.2-2.4 | 2.0 |
- Cards cut by about a third (34 ms: 347 → 237; peak 182 → 130; leftovers 92 → 69), same flames; the peak column is a little thinner than on r11. **Still slower than 411g: +0.5 ms with one fire, +1.3 ms with two at once.** Cause seen in `_draw`: the shapes are built again every frame although one shape stands still for 0.034-0.067 s.
**Checked:** lightning 144 moments, fire forms 1 + 2 96 moments, 0 different (same411.gd, same411g.gd).
**NOT checked:** x2 x4 x8 · fire + lightning mixed · attack from the right side · other creature sizes · web export · phone.

## Round 13 (411m, 26 Dec) — FIRE form 3 keeps its shapes, same picture, measured again; shown, movement NOT OK (owner: jerky)
Only afx_look7.gd changed (patch_411m.py + 2 lines after it; back-up = s411fx/bak-411l). attack_fx.gd, afx_fire.gd, afx_look3.gd, afx_look5.gd byte for byte as before.
- **Measured apart first (411l, one fire, mean per frame, cost411m.gd):** sending to the screen (`_put`) 0.57 ms > building the cards 0.44 ms; the rest of `_draw` ~0.5. So sending was fixed first; the same change also saves the building.
- **Now:** each strike part (runner, way, fire) has an own mesh under fx/"Look7", built only when its step changes. Other frames: fade = one number per mesh (`instance uniform fade`), the runner's mesh is moved. Meshes not drawn in the newest picture hide themselves and are used again. seek() backwards works.
- **Same picture (same411m.gd, 411l beside 411m in one run):** all cards of every 1/60 s step the same (one fire 6322, two fires 11609, 0 different); 32 moments x one / two fires: 1-2 colour values of 3 million off by 1 of 255 in 7 of 64 pictures (the moving runner, rounding), else 0. Lightning 144 moments, fire forms 1 + 2 96 moments: 0 different.
- **Found on the way:** sparks / front flames (both 121) and dust / ground light (both 112) share a number, so the engine picks their order by itself, before 411m too. A few pixels can swap between runs; the test gives them own numbers to compare. Not changed (attack_fx.gd is shared with the lightning).
- **Frame time.** perf411.gd (whole fights) swings up to 25 % for the SAME file, so 0.5 ms cannot be read from it, the Round 12 table included. New way: turn411m.gd = strikes take turns in ONE run, order turns too (`bash turn.sh one|two`; `turn_g.sh` = with 411g). Difference per frame, ms (+- = 2 standard errors):
  | | one fire | two fires at once |
  |---|---|---|
  | 411m minus 411l | -0.5 +- 0.3 (two runs) | -1.6 +- 0.8 |
  | 411l minus 411g | +1.2 +- 0.7 | +1.8 +- 0.4 |
  | 411m minus 411g | +0.6 +- 0.7 | +0.6 +- 0.4 |
  | 411m with ALL cards of r11, minus 411l | -0.6 +- 0.5, -0.8 +- 0.7 | -1.8 +- 0.9 |
  | `_draw` mean 411l → 411m → 411m all cards | 1.95 → 1.30 → 1.36 | 3.87 → 2.39 → 2.54 |
- All cards cost ~0.1 ms more in `_draw` than now, nothing readable in the frame time. File ready, NOT put in: s411fx/m1/look7.full. Picture of both: r13-fire-now-vs-full.jpg (A = now, B = all).
**NOT checked:** x2 x4 x8 · fire + lightning mixed · attack from the right side · other creature sizes · web export (instance uniforms there too) · phone.

## Round 14 (411n, 26 Dec) — FIRE form 3 = forms 1 + 2 mixed in, moves without jumps, 6 details to compare (r14-fire-details.jpg), shown, owner's pick open
Owner's answers: **A1** mix · detail = "try several" · keep column + burning way + dark scene · **D1** moving at once.
- New look 8 = afx_look8.gd (sample). Body = the flame shader of forms 1 + 2 (noise that climbs), bigger, with thin threads running up inside; over it look 7's strands as cards that slide up and burn out. Every quad is built ONCE per strike, the shader moves it from the time (`instance uniform t`), so seek() works both ways.
- Changed besides: afx_look3.gd (look 8 = default, routes) · one line in afx_fire.gd (runner of form 3) · fx411_demo.gd (keys 7 + 8, second text line). attack_fx.gd, afx_look5.gd, afx_look7.gd not changed. Back-up = s411fx/bak-411m.
- **Demo keys:** 7 = next detail (0 strands only · 1 torn tips · 2 hot core · 3 more sparks · 4 smoke · 5 all) · 8 = old fire (look 7) / new · 3 = form 3 · S = slow. Start = detail 0 (`V8.detail`).
- **The jerk, measured (film411n.gd, picture change per 1/60 s, +0.26 to +0.64 s):** look 7 jumps 2.7 → 11.0 → 5.3 every 2-4 frames; look 8 goes up and down evenly (7.3, 6.8, 6.7, 6.4, 7.3 … 2.9), no spike.
- **Frame time (turn411n.gd, `bash turn_n.sh one|two`, minus look 7 = 411m; +- = 2 standard errors):** plain -0.05 +- 0.38 (one fire), -0.9 +- 1.1 (two) · all details +0.7 +- 1.1 (one), -0.5 +- 1.8 (two) = no readable difference. `_draw` mean 1.27 → 1.04 → 1.11 (one), 2.33 → 1.78 → 1.90 (two).
**Checked:** lightning 144 moments, fire forms 1 + 2 96 moments, 0 different (same411.gd, same411g.gd) · demo page run with keys 7, 8, 6, 3, no script / shader error. See-through: see.sh <out> <detail>.
**NOT checked:** x2 x4 x8 · fire + lightning mixed · attack from the right side · other creature sizes · web export (instance uniforms, custom vertex data) · phone.

## Round 15 (411o, 26 Dec) — FIRE form 3 = strands + smoke + a burnt mark on the ground (r15-fire-ground.jpg), shown, owner's OK open
Owner's answers: **A1** burnt patch, glowing cracks + rim that cool down · **B1** about half a second after the fire · **C1** under the target only · **D2** details ข ค ง ฉ + key 7 removed. E (movement): "เอา ก + ควัน ไง" = use the new fire; movement kept as it is, not said to be OK in words.
- Mark = afx_look8.gd `mark()` + `SH_MARK`: one flat quad on the ground per strike, material "xg8", priority 111 (under lights, flames, dust), stencil line = under the creatures. Soot spreads 0-0.26 s, glow cools from the rim inwards (about 0.80-1.30 s), all gone at `GONE` = 1.42 s; the fire itself is gone at 0.94 s.
- **Own life:** LAST is not changed. A strike ends at 0.95 s as before (`_end`), then goes into the new list `after` in attack_fx.gd (only when LOOK.stays() = fire, form 3, look 8), where only the mark is drawn. clear() empties it. afx_look7.gd Keep.row: a row of a strike in `after` is not free.
- A newer form-3 fire on the same target fades the old mark in 0.16 s, so soot never piles up.
- Changed: afx_look8.gd, afx_look7.gd (1 line), afx_look3.gd (stays), attack_fx.gd (6 places), fx411_demo.gd. Not changed: afx_fire.gd, afx_look5.gd. Patch = patch_411o.py + 4 numbers after it (shape, cooling); back-up = s411fx/bak-411n; 411n as a copy that runs beside = g/out/afx_411n.gd.
- Demo keys now: 3 = form 3 · 8 = old fire (look 7) / new · S = slow. Key 7 does nothing.
- **Frame time (`bash turn_n.sh one|two`, now turn411o.gd, strike followed until the mark is gone; minus look 7, +- = 2 standard errors):** 411n -0.65 +- 0.65, 411o -0.37 +- 0.50 (one fire) · 411n -0.32 +- 0.22, 411o -0.29 +- 0.21 (two) = the mark adds nothing readable. `_draw` mean 0.74 → 0.80 (one), 1.16 → 1.21 (two).
  Trap: a first pair of runs stood at 16.7 ms = held at 60 Hz, thrown away (the vsync-off line was in the test already; another Godot process was open then, cause not proven). Read the median first: about 16.7 = the numbers hide the cost, run again.
**Checked:** lightning 144 moments, fire forms 1 + 2 96 moments, 0 different · flames, strands, smoke, way, runner = 411n with smoke, 37 080 cards over 200 seeds, 0 different (same411o.gd) · life411o.gd: ends at 1.42, same target twice, two targets = two marks, clear() in the middle, seek back and forth = same picture, no mark from lightning or forms 1 + 2, ends by itself in real time · demo page with keys 8, 6, 3, no script / shader error. See-through: see.sh <out>.
**NOT checked:** x2 x4 x8 · fire + lightning mixed · attack from the right side · other creature sizes · web export (instance uniforms, custom vertex data) · phone.

## Round 16 (411p, 26 Dec) — FIRE form 3 has low flames in FRONT of the target (r16-fire-front.jpg = near target, r16-fire-front-2.jpg = far target; top 411o, below 411p), **OK (owner 26 Dec)**
Owner's answers: **A1** about a third of the body · **B1** the target only · **C1** as long as the fire burns, getting lower · **D1** the mark on the ground is OK · **E1** the movement is OK.
- This ends the 411e/f rule "the fire goes behind the creatures after ~0.15 s" for form 3; "neighbours are not covered" stays.
- Only afx_look8.gd changed: list `MID` (4 flames across -0.40 … 0.42, uneven heights) + `_mid()` (also 9 thin strands), added behind the older cards of the list `front` ("xf8"), own seed + 811. On the attacker's side they start at 0.24-0.26 s, so nothing covers the attacker. Damage number, tags and health bar lie over the fire.
- Cause was as noted (nothing in front of the middle). Trap: heights 0.44-0.74 of the body covered only about 15 %, because a flame shows well below its card height and starts under the feet; now 0.80-1.22. Life about 1.0 s, else they are gone by 0.68 s (the shader starts to burn a flame out at 45 % of its life).
- `V8.mid = false` gives 411o back (tests only). Patch = patch_411p.py (on bak-411o); back-up of 411p = s411fx/bak-411p.
- **Frame time (`bash turn_p.sh one|two`, 411o against 411p in one run, +- = 2 standard errors):** -0.06 +- 0.17 ms (one fire), -0.01 +- 0.19 (two) = nothing readable. Median 12.4 / 13.1, not held at 60 Hz.
**Checked:** lightning 144 moments, fire forms 1 + 2 96 moments, 0 different · same411p.gd: 37 080 older cards 0 different, only new ones added in front · life411o.gd as before · demo page keys, no script / shader error · near + far target (`bash mid.sh <out> [near|far]` = zoom without / with).
**NOT checked:** x2 x4 x8 · fire + lightning mixed · attack from the right side · very small / very big creatures · web export · phone.

## Round 17 (411q, 26 Dec) — FIRE form 3: the checks (r17-fire-checks.jpg), 3 faults found, NOTHING of the fire changed, owner's yes open
Owner's answers: **A1** PC only · **B1** the old fire (look 7, key 8) goes out.
- **B1 done:** patch_411q.py: afx_look7.gd moved to s411fx/old-look7, its mesh keeper (class Keep, node name still "Look7") now lives in afx_look8.gd word for word; key 8 and its text line are gone from fx411_demo.gd. Afterwards: lightning 144 moments, fire forms 1 + 2 96 moments, 0 different · 37 080 cards of look 8 0 different. Back-up = bak-411p.
- **x2 x4 x8** (real fights to the end): x2 = forms 1/2/3 · x4 = form 1 for all · x8 = no effects (both = the limits kept since 411d). Nobody away from home, no night / colour left. Also mixed team x2 x4, six fire creatures x2, and speed x1 → x2 / x4 / x8 / pause / skip in the middle of a strike (spd411q.gd): everything ends.
- **From the right** (chk411q.gd, same teams mirrored): target covered 23-41 % while it burns, from the left 22-32 %; the picture after the strike = the one before, 0 px, in all 17 cases.
- **Sizes** (share of the body covered 0.3-0.68 s): smallest PT-3 23-32 %, lowest PT-7 17-23 %, widest HL-1 30-34 %, tallest PL-5 form 3 45-49 %, boss B5 42-49 %.
- **Fire + lightning:** same target, two targets, against each other, 0.3 s apart: all drawn, all end.
- **Frame time**, six fire creatures at form 3, x2, run alone: median 9.6 ms without / 12.0 with a strike, p95 13.2 / 16.9. (The other fights ran side by side: their times mean nothing.)
- **Fault 1, boss sparks far too big:** sparks are 1-4 picture pixels of the target (`px` = pixel_size, afx_fire.gd). A boss has no picture in the sample, so it is the 16x16 placeholder block: px 0.1875 against 0.029-0.048 for creatures, sparks up to 31 % of the body height. Lightning (attack_fx.gd line 555) and fire forms 1 + 2 read the same number: same cause, not looked at.
- **Fault 2, neighbours covered** (up to 29 % of a neighbour, PL-1 beside SF-7 form 3): the side flames (FRONT, +-0.98) and side strands (0.55-1.08) hang on `_half()` = 0.98 x body width, up to 1.7, so beside a wide target they reach the next creature 0.6-0.8 away: 1 flame + 3-4 strands lie over it. Older than 411p (its own flames: 0 cards). Narrow targets (PT-2): 0.
- **Fault 3, strike on an empty spot:** a target that is running itself when it is hit; the strike is drawn at its home. 0-5 of 12-25 strikes per fight by the event times (+-0.33 s, x1; an upper bound). Shared with the lightning since 411c.
- **Seen:** the meta "foe407" in fx411_demo.gd and the older tests is read by nothing in this sample: the enemy is always the bot team. chk411q.gd sets its own.
**NOT checked:** web export · phone · bosses with a real picture.
Tools: `bash chk.sh <case> …` (up to 4 at once, ~55 s; cases = CASES in g/out/chk411q.gd) · g/out/why411q.gd (causes) · g/out/spd411q.gd · g/out/live411q.gd = live411.gd with a 40 s limit.

## Round 18 (411r, 26 Dec) — FIRE form 3: faults 1 + 2 fixed (r18-fire-boss.jpg, r18-fire-wide.jpg), shown, owner's OK open
- **Fault 1:** afx_fire.gd embers: form 3 uses `minf(px, 0.05)` (ค่าเสนอ); `f["px"]` itself untouched. All 48 creatures at levels 1-3 built by the stage: biggest 0.04795 (HL-1), none above 0.05 = no creature changes (g/out/px411r.gd).
- **Fault 2:** afx_look8.gd: `_near()` (once at the hit, kept in `f["near"]`: standing bodies in the target's lane, not attacker / target, turned into world x at the depth of the fire through stage.on_screen) + `_over()` (does the flame lean / the strand slide or sway over one). Such a FRONT flame or side strand goes to `back`; one on the attacker's side already burns there, so its front copy is just left out. Random numbers drawn as before, MID untouched.
- **Neighbour covered at 0.30 s, before -> after:** l_wide PT-3 18 -> 4 % · m_same PT-4 11 -> 3 · l_tall PT-3 21 -> 4 · m_cross PL-1 29 -> 0 · r_back WN-2 8 -> 3. What is left is the neighbour's SHADOW on the ground (the mask of chk411q.gd counts it): looked at in l_wide, m_same, r_back, l_tall, 0 px on a body. Targets: same share as in Round 17 in every case; l_near (no neighbour reached) = same numbers.
- **Seen, not changed:** single sparks (1-4 picture pixels) still fly over neighbours, as before 411r.
**Checked:** lightning 144 moments, fire forms 1 + 2 96 moments, 0 different · same411p.gd 37 080 cards 0 different · one real mixed fight at x2 to the end (nobody away, no colour left, busy median 10.1 ms) · demo page keys, no script error in the effects. chk411q.gd itself prints "Invalid access … '1 boss'" once in l_boss (test script only; also with the old code).
**NOT checked:** web export · phone · bosses with a real picture · x4 x8 again after this change.
Patch = files/patch_411r.py (on bak-411q); before pictures = s411fx/qb.

## Round 19 (411s, 26 Dec) — web test of the sample, stopped by the owner before the PC timing was done; NOTHING of the sample changed (g = same checksums)
Owner's answers: **A1 = fire form 3 OK after 411r** · **B1 = this PC's browser only**. Mid-test the owner said they only wanted to SEE fire and lightning together, the easiest + fastest way → r19-fire-bolt.jpg (from the PC pictures already taken). Lesson: show the pair first, measure only what is asked.
- **Same on web and PC (pictures at fixed moments, 1366x768, 8 cases):** lightning form 3, fire forms 1 + 2, stencil (creatures cover the fire; covered share PC -> web l_wide PT-3 4 -> 4 %, l_tall 3 -> 3, m_cross 35 -> 35), boss sparks of the FIRE small. Everything ends (left over 0). A mixed x2 fight to the end: nobody away, no colour left.
- **Fault 1, form-3 fire wrong on the web:** the flame wisps are smooth ovals (r19-web-wisp.jpg: PC | web now | web with the picture). Cause: afx_look5.gd `mats()` reads wisp.png with Image.load_from_file(globalize_path(...)); an export only holds the imported .ctex. Proven: the picture handed in from the test scene (load() -> get_image()) = same as the PC, fire code untouched. Plan: load() + get_image() (+ decompress if needed) in that one spot.
- **Fault 2, Thai boxes:** the "rotate" hint and the demo help line sit on a CanvasLayer (sample app.gd ~193, since 403b B5), so the app theme's Thai font does not reach them; the PC falls back to a system font, the web has none. All other Thai seen = fine. Real game: the box is a child of app = not hit, but would be after the port. Plan: give those labels the body font.
- **First strike freezes:** web form-3 fire 3.3 s on the very first load, 0.58 s on the next load; lightning form 3 0.30 s; later strikes none. PC (cold shader folder) 0.88 s. Probably shaders compiling (not proven). Plan: draw each effect once hidden before the fight.
- **Smoothness, NOT a finished comparison:** web idle 27-36 ms a frame, a mixed x2 fight 18 / 22 ms (idle / strike). The PC run was stopped; its only idle number is 45 ms, against 9.6 in Round 17, unexplained: do not use it. Web probe: 24 of 40 SubViewports (3 hidden 3D cards x 8) are redrawn every frame in the fight; all SubViewports off = 36.9 -> 23.5 ms. Which 3 cards = not traced.
- **Seen on both:** LIGHTNING sparks on the placeholder boss are huge (same cause as Round 17 fault 1; the owner said do not touch the lightning; gone when bosses have pictures).
**NOT checked:** PC timing · phone / tablet · x4 x8 on the web.
Files in s411fx: gweb (copy + webt/ test scene) · web (sample as is) · webtest2 (tests: ?m=fight&x=1&t=mix&wisp=1 = watch both kinds) · webserve.py (127.0.0.1:8411, `python -I webserve.py D:/GitHub/automon-scratch/s411fx 8411`, still running at close-out: stop it when the owner is done).

## Round 20 (411t, 26 Dec) — view page: only the moving effects, fire beside lightning, forms 1-3, shown; fire, lightning, g and values NOT changed
Owner's answers: A1 plain dark background · B2 forms 1 to 3 · D1 page that loops both side by side with slow motion.
- **Page:** http://127.0.0.1:8411/webpair/index.html (s411fx/webpair, server webserve.py as in Round 19). Form 1-3, speed 1 / 0.5 / 0.25 / 0.1, pause, frame by frame, time slider.
- **How:** frames recorded at 60 a second from the real effect on the PC (not the web export, so web faults 1 + 2 do not show): gweb/webt/pair.gd + `bash pair.sh webpair/f 110 1 fire` and the same with `bolt` (about 20 s each, can run together). Same attacker spot (PL-7), target spot (HL-1) and start for both. Creatures, arena and screen parts are off (render layer 0), the screen filter's dark corners are off, everything else of the filter is on.
- **Different from a fight:** the parts of the fire normally hidden behind the body are seen; the background goes dark / flashes because that is part of the effects (forms 2 + 3).

## Round 21 (411u, 26 Dec) — no fire on the runner, fire forms 1 + 2 = form 3 smaller, ground mark for lightning 3 (r21-fire-forms-bolt-mark.jpg + the view page), **OK (owner 26 Dec)**
Owner's answers: A2 · B1 · C1 · D1 (see the 411u order in "Next") · **E2 = the line of fire on the ground only in form 3** (forms 1 + 2: only the dust while running).
- **Runner:** its flames and their glow are gone in forms 2 + 3 (form 1 never had any); `V8.runner` removed.
- **Fire forms 1 + 2** go through form 3's own code (`_mass3` -> `V8.fire`), afx_look8.gd (ค่าเสนอ): TALL 0.46 / 0.70, WIDE 0.66 / 0.82, MANY (number of shapes) 0.45 / 0.70, PACE 1.9 / 1.32 = same shapes, run faster so they end with LAST 0.50 / 0.72 s (LAST unchanged); the noise in the flames keeps its own speed (shader `pace`). Form 2's ring off. The target glows gold as long as it burns, 0.5 / 0.75 of form 3. Sparks on a boss: small in all forms now (minf 0.05).
- **Mark:** one table `MARKS` in afx_look8.gd: fire2 0.60 size, gone at 0.92 s · fire3 as before · bolt3 same size + time (1.42 s), colours by the shader switch `cold`. A newer mark at least as big on the same target replaces the old one, across both kinds.
**Checked:** form 3 36 280 cards 0 different (same411u.gd) · recorded frames against 411t: lightning 1 + 2 0 of 110 different, lightning 3 only from 0.09 s on (the mark), fire 3 only up to 0.07 s (the runner) · 4 cases with creatures, 0 px left afterwards · real mixed fights x2 and x4 to the end: nobody away, no colour left, no script / shader error, busy median 9.5 / 10.5 ms (both ran at once, not a timing test).
**Cooldown (owner's question with the OK):** the effects do not touch it. The fight is worked out before it is shown; battle_view.gd `_fx_ahead()` only reads the finished event list and starts the drawing 0.36 s early, `advance()` never waits for it; 411u changed no time (LEAD, LAST, GO, BACK) and only the 4 effect scripts. The attacker is away from home 0.66 s (-0.33 to 0.33) of the fight's time, shortest base cooldown of fire / lightning 5.0 s (SF-1 form 3). In the x2 and x4 runs fight 61.000 s = clock 61.005 / 61.003. Not measured: the shortest gap with cooldown runes.
**NOT checked:** forms 1 + 2 on the smallest / biggest creature, on a boss, from the right · web export · phone.
Files: patch_411u.py (on bak-411t) · `bash chku.sh f1 f2 f3 b3` (cases in g/out/chk411u.gd) · frames webpair/f2 (411t = webpair/f) · gweb has the same 4 scripts.

## 411v ORDER (owner 26 Dec, after 411u) — what every fight event looks like
Owner's words: big fire / lightning = the moment the status is PUT ON the enemy; its damage comes later at another beat. Shock works together with a plain hit: two numbers in two colours + a tiny lightning flash (reuse what exists). Fire works on its own: a tiny flame flash at the beat it hurts, red number. Also wanted: plain hit, several hits, shield, buffs (more burn, more shock …) = one shape, only the colour changes.
**Answers (buttons):** A1 the plain hit that comes with a big strike keeps its WHITE number (every fire / lightning creature has attack > 0); putting the status on has no number · B1 the big strike plays ONLY when that attack really puts burn / shock on, whatever the attacker's tribe; else the plain hit · C all four extras: heal (green, with a number) · down / revive · reflect · cooldown + cleanse / steal · D1 build first: numbers + tiny flashes; plain hit, shield, buffs = next round.
**Changes an earlier pick:** 411c C1 "numbers only when an attack lands" → shock (yellow) and burn (red) numbers are back, smaller than the hit's.
| Event (log k / why) | Picture | Number | per fight* |
|---|---|---|---|
| dmg hit | plain hit, one shape, colour by attacker (next round); several hits = one after another | white | 148 |
| set that logs burn / shock on its target | big fire / lightning forms 1-3 (locked) | - | 17 / 16 |
| dmg shock (same beat as the hit, ignores shield) | tiny lightning | yellow | 39 |
| dmg burn (every 1 s, shield takes it first) | tiny flame | red | 49 |
| armor · buff armorHitUp | buff shape, shield colour | ask | 38 · 16 |
| buff burnHitUp / shockHitUp · atkUp · hpUp · healHitUp · multiUp | buff shape, own colour | ask | 2 / 2 · 11 · 10 · 6 · 1 |
| heal | buff shape, green | green | 16 |
| down · revive | own picture | - | 9 · 1 |
| dmg reflect | plain hit, other colour | ask | 10 |
| cdPct / cdSlowPct · cleanse · steal | buff shape, own colour | - | 3 / 1 · 4 · 2 |
*200 random fights, all form 2, mean 93 s: a count of events, not a balance measurement. Up to 34 damage events in one beat.
Read as "more burn put on per hit" (burnHitUp): the owner wrote "เพิ่มไฟติดตัว" twice; told, not answered.

## Round 22 (411v, 26 Dec) — numbers in 3 colours + tiny flashes when shock / burn hurts + big strike only when the status is put on (r22-ticks.jpg), **OK (owner 26 Dec)**
Sample only (s411fx/g), rules + values same. Files: patch_411v.py on bak-411u, `bash ap_v.sh` = back to 411u + patch. New: afx_tick.gd; changed: attack_fx.gd (tick(), list `ticks`), afx_look8.gd (Keep knows the ticks), dmg_num.gd, battle_view.gd, fx411_demo.gd (keys 7 = shock hurts, 8 = burn hurts).
- **Numbers:** hit white, shock yellow, burn red (255 92 70), all 3-px dots (2 px was too small to read; the big strike's hit stays 4 px). Rows: hit from the middle up, shock / burn the row under it; that row taken = next free row on top (one row lower is hidden by the stat tags). At most 4 per creature.
- **Several shocks in one beat = one yellow number, their sum** (Claude's call, tell the owner). Reflect, counter, storm, skill damage: still no number.
- **Shock flash** 0.28 s: one short bolt over the body, one arc, 7 squares, light blue tint. **Burn flash** 0.46 s: 3 low flames + 5 strands at the feet, warm tint. No night, no run, no shake, no ground mark. Left out while a big strike of the same kind is on that creature. x8 up none. All sizes / times (ค่าเสนอ).
- **B1:** big strike only when the same beat logs burn / shock from the attacker on that target, any tribe; the rest = the old short step until the plain hit is built. 200 random fights: big strikes 27 → 16 per fight.
**Checked:** real fights x2 + x4 to the end: strikes expected 26 / 50 = shown 26 / 50 · nobody away, no colour left, no script / shader error · after the flashes 0 px left · big fire 3 + lightning 3 against 411u on pixels with the same background: differs less than the same code against itself (the background is random per start).
**Seen:** most numbers at once 11-13 at x2, 19-21 at x4 (team of six form 3 fire / lightning; it was 11 at x4 in 411c).
**NOT checked:** boss, web export (gweb still has 411u), phone, frame time (runs were side by side), shock flash inside a real fight by eye (fixed-moment shots only).
**411w ORDERED (owner 26 Dec, right after r22; nothing started, chat at 250k tokens):** "เวลาโดนดาเมทให้ตัวละครกะตุกด้วยนะ" = the creature jerks when it takes damage. The owner did not say whether 411v is OK: ask that too.
- **Now:** only a big strike shakes its target, by whole picture pixels through `Sprite3D.offset`: attack_fx.gd ~608-612 (form 1 0.10 s ±1 px, form 2 0.24 s ±1, form 3 ±2), afx_fire.gd ~451 the same for fire. A plain hit, a shock and a burn flash move nothing.
- **Ask first:** (a) on which damage: hit + shock, and a weaker one for burn (proposed; burn hurts every second, so a full jerk each time never rests) / every damage the same / hit only · (b) shape: pushed back away from the attacker and home again (proposed, reads as being hit) / left-right shake like the big strikes · (c) when the shield takes all of it: smaller (proposed) / the same / none. x8 up none, as all effects.
- **Traps:** two owners of `offset`: a strike keeps the rest value in f["off"] and writes it back in _end(), so a second jerk must not take a moved offset as its rest value · a running attacker is moved by `position` (_place), stage.lunge() too: do not touch `position` · several damages in one beat = one jerk · a creature that goes down in that beat · the end of the fight: offset back to rest, check it like "away from home".
- Fits together with the plain hit below: same moment, same function (attack_fx.gd tick() is called from battle_view.gd "dmg").
**Next after the jerk:** plain hit (one shape, colour by attacker; several hits one after another) · then the buff shape (shield, more burn, more shock, attack, HP, heal green + number, cooldown, cleanse / steal) · reflect · down / revive. Table = 411v ORDER. Ask first: colour per buff, numbers on shield / buffs or not.

## Round 23 (411w, 26 Dec) — a creature jerks back when it loses life (r23-jerk.jpg), shown, NOT OK (owner: make it like FF = 411x)
**Answers (owner, buttons):** A1 411v = OK · B2 every damage jerks the same (hit, shock, burn, reflect, skill, storm …) · C1 pushed back and home again · D3 no jerk when the shield takes all of it.
Sample only (s411fx/g), rules + values same. files/patch_411w.py on bak-411v, `bash ap_w.sh` = back to 411v + patch. Changed: attack_fx.gd (jerk(), list `jerks`, _rest() = the one rest offset, also used by the strikes), battle_view.gd "dmg" (amount - absorbed > 0), fx411_demo.gd (key 9 = plain hit; 7 and 8 jerk too).
- **Jerk:** 0.22 s, peak from 0.03 to 0.06 s, 0.17 world units rounded to whole picture pixels = 4-6 px, boss block 1 px, away from the other team (left team to the left). Shadow, bars and numbers stay. All (ค่าเสนอ).
- One jerk per beat; hurt again later = starts anew. x8 up none. A fallen creature goes home at once.
- **A big strike's own target keeps its locked shake, no jerk on top** (0.30 s around the strike). So a form 1 strike (+-1 px, 0.10 s) moves its target LESS than a plain hit; told the owner, changing it needs their yes (locked look).
**Checked:** real fights to the end, team of form 3 fire + lightning: x2 155 jerks, 41 left to the strike's shake, 13 already down, 0 without a reason · x4 154 / 40 / 13 / 0 · x8 none, as planned · nobody moved without a reason, offsets left at the end 0, away from home 0 · full shield: 11 of 12 jerk, the shielded one does not · traps: strike started during a jerk, jerk in a strike's tail, hurt again half way, fallen, clear() = all back to 0 · keys 7 8 9 · afx_fire.gd + afx_look8.gd same checksum as 411v, no drawing line of the lightning changed.
**NOT checked:** full shield inside a real fight (no such event in these fights, fixed case only) · web export (gweb still 411u) · phone · how it feels in motion (the owner's eye) · strikes against 411v pixel by pixel (code compared instead).
**Next:** 411x below → plain hit (one shape, colour by attacker; several hits one after another, each with its own jerk?) → shield + buffs. Ask first: colour per buff, numbers on shield / buffs or not. Table = 411v ORDER.

## Round 24 (411x, 26 Dec) — hurt shake as FF Re does it (r24-shake.jpg; beside FF = s411fx/r24-ff-vs-ours.jpg, stays OUTSIDE the repo), shown, waits for the owner's eye
**Order:** "เอากะตุก แบบ FF". **Answers (owner, buttons):** A1 0.5 s at x1 · B1 the big strikes' own target shakes the same way (replaces their +-1 / +-2 px; opens the lock on fire + lightning for this movement only). B2 (every damage the same) and D3 (shield takes all = none) of 411w stay.
**Measured, demo data (numbers only):** DT_BtlUnitShakeData = id, amplitude, frequencyScale, seconds. The hit table (DT_BtlHitEffectData.PlayShakeID, 595 rows) uses id 1 "medium" = 20 / 100 / 1.0 in 299 rows: most plain hits, all fire / lightning steps. id 0 "small" = 10 / 100 / 0.5 in 78, none in 215. 20 uu = 0.20 m = 5.7 own pixels (3.5 uu per pixel), about 11 % of a hero's height. The hurt picture is one still (no movement of its own); we have none.
**Measured, owner's clips (the target's head / belly against its HP bar, or with the camera's glide fitted):** only sideways, dies out evenly to 0. sin(100 t) = 16 times there and back per second. Fit left over: lightning clip (14 Nov) 1.4 px of 6.1 at game speed x2, fire clip (25 Dec) 1.1 px of 7.4 at x1; frequencies outside about 90-100 fit clearly worse in both. The clips have 30 pictures/s, too few to see each swing, and cannot tell which side it starts on.
**Built (s411fx/g, sample only, rules + values same):** files/patch_411x.py on bak-411w. attack_fx.gd: JERK 0.50 s of fight time, JERK_FAR 0.20 world units (5-7 px, boss block 1 px), JERK_W 100 per REAL second (at x2 x4 the time is shorter, the swing is not faster: the screen could not show it), first swing away from the other team (Claude's own choice). The strikes' own shake is gone in attack_fx.gd + afx_fire.gd (one line each), jerk() no longer skips a strike's target. battle_view.gd: comment only. fx411_demo.gd: keys 1 2 3 shake too.
**Checked:** real fights to the end, fire + lightning form 3: x2 196 shakes + 13 already down, x4 192 + 13, 0 without a reason, 0 moved without a reason, offsets at the end 0, away from home 0 · 11 of 12 shake, the fully shielded one does not · small + boss: strike during a shake, shake in a strike's tail, hurt again half way, fallen, clear() = back to 0 · keys 9 7 8 1 2 3 · no script / shader error.
**NOT checked:** x8 in a run (the condition speed < 8 was not touched) · web export (gweb still 411u) · phone · the strikes' cards pixel by pixel (only the shake lines were changed) · how it feels in motion (the owner's eye).
**Not taken over:** FF also has a colour + time for a hurt unit (white, 0.2 s foes / 0.5 s own); the effects cover it in the clips, so what it looks like is unknown. Told the owner.
**Next:** owner's OK or fixes → plain hit (one shape, colour by attacker) → shield + buffs (one picture, colour changes). Ask first: colour per buff, numbers on shield / buffs or not. Table = 411v ORDER.

## Round 25 (411y, 26 Dec) — the flashes when shock / burn hurts last longer (r25-longer.jpg: old / new at the same moments, x1 and x4), shown, waits for the owner's eye
**Answers (owner, buttons):** A1 shock 0.50 s, burn 0.80 s at x1 · B1 only longer, same size and brightness · C1 a least time on screen at x2 x4 · **D1 the 411x shake = OK, locked.**
Sample only (s411fx/g), rules + values same. patch_411y.py on bak-411x; changed: afx_tick.gd, attack_fx.gd (tick(), _cut_ticks(), _step()). Fire forms 1-3, lightning forms 1-3, numbers, shake, demo: files not changed, or not those lines.
- **Least time (proposed values):** LEAST = shock 0.35 s, burn 0.50 s of real time: x2 as at x4. The flash runs through its own time slower than the fight (TICK.speed()).
- **Not slow motion:** the flames rise as fast as before, stand at full height (_held()), the noise inside climbs at normal speed, thin strands come one after another (tick2). Bolt: a new shape every 0.034 s for the first 0.1 s, then every 0.068 s.
- **Hurt again = the older flash of that kind fades in 0.10 s**, so never two full ones. A big strike of the same kind that lands does the same. At x4 burn hurts every 0.25 s: the flames at the feet burn on without a gap (told the owner).
**Checked:** small + boss: 0 px left after it, no colour left, clear() · again and again at x1 x4: one full flash per kind · big fire / lightning landing on a flash: gone 0.16 s later · real fights x2 + x4 to the end, fire + lightning form 3: nobody away, offsets 0, not coloured, no script / shader error · keys 7 8 9 1 2 3 · frame time x4 with six fire form 3, run alone: median 7.6 → 8.0 ms, p95 12.2 → 17.0 (idle p95 went up too, 12.1 → 14.1: one run each, so partly noise).
**NOT checked:** web export (gweb still 411u) · phone · x8 in a run · how it feels in motion (the owner's eye).
**Seen:** at x4 the numbers are gone after 0.2 s, before the flash; numbers are locked, told the owner.
**Next:** plain hit (one shape, colour by attacker) → shield + buffs (one picture, colour changes).

## Round 26 (411z, 26 Dec) — square sparks in the burn flash, fire forms 1 + 2 with their own shapes, real forms at x4 (r26-fire-forms.jpg: old / new), shown, waits for the owner's eye
**Order (owner's answers after r25):** "ให้ไฟ มีเม็ด สี่เหลี่ยมด้วย" · "กลับไปแก้ไฟ ร่าง 1 2 หน่อย มันไม่ค่อยต่างกันเลย" (opens the lock on fire forms 1 + 2 only). **Buttons:** I1 differ in SHAPE · J2 x4 shows the real forms (undoes the 411d limit "x4 = form 1 for all"). The owner did not say in words that the 411y times are OK, only asked for the sparks on top.
Sample only (s411fx/g), rules + values same. patch_411z.py on bak-411y; changed: afx_tick.gd (_sparks), afx_look8.gd (_low, _pillar, LOW_* PILLAR_*), afx_fire.gd (smoke + sparks per form), battle_view.gd (form at x4). All sizes proposed.
- **Form 1** = low fire round the feet, no smoke · **form 2** = one narrow pillar about 2.5-3 bodies high out of the body, sparks and smoke out of its top, small burnt mark as before · **form 3** = not touched.
- **x4:** forms 1 / 2 / 3 as at x2, still no run there, still at most 2 big ones at once; other targets of a multi-hit = form 1; x8 none.
**Checked:** form 3 27 468 cards, 200 strikes, 0 different · forms 1 + 2 on a small target, a boss, from the right, form 1 on the usual target: 0 px left, live 0 · burn flash 0 px left · real fights x2 + x4 to the end: 16 / 14 / 20 strikes at both, nobody away, no colour left, no script / shader error · frame time x4 busy median 11.8 ms, p95 40 (four runs side by side, so not a timing test).
**Seen, told the owner:** at x4 the scene now goes dark 24 times in 16 s, up to 4 times in one second (x2: 3) with a team of form 3 fire + lightning. Way out: real forms at x4 but no dark scene there (waits for the owner's pick).
**NOT checked:** web export (gweb still 411u) · phone · frame time alone · in motion by eye · keys after 411z.

## Round 27 (411z, 26 Dec) — plain hit, stills of two looks (r27-hit-looks.jpg), NOT in the sample, owner's pick open
**Answers:** K3 show both first · L1 WHITE for everybody (**replaces "colour by attacker"** of the 411v order) · H2 the attacker RUNS to the target (replaces the short step). Several hits = one mark after another (411v order).
- K1 = a white crescent through the body · K2 = a white burst with 9 rays. Both gone after 0.24 s, + 8 white squares thrown the way of the blow. Code: g/out/tick_k3.gd `_hit()` + g/out/fx_k3.gd (copies for the stills only), g/out/k3.gd; shots y1/slash, y1/burst.
- Claude's advice: K2 at about 70 % size: it fits running into the target (H2) and reads on white creatures; K1 covers less but is weak on them.
**Next:** owner's picks (M: Round 26 OK? · N: dark scene at x4 · K1 / K2) → build the plain hit: afx_hit.gd, drawn from battle_view.gd "dmg" why = hit (not when a big strike of the attacker lands there); the run = _plan_run() / GO / BACK of the big strikes. Up to ~150 hits per fight, so ask first: run at x4 too, or the short step there (the big strikes do not run at x4) · then shield + buffs (one picture, colour changes; ask: colour per buff, numbers or not; table = 411v ORDER).

## Round 28 (411za, 26 Dec) — plain hit in the sample: run + white slash with a black edge + climbing number (r28-plain-hit.jpg), shown, owner's OK open
**Answers (buttons):** M1 fire forms 1 + 2 and the longer flashes OK, locked · N2 the dark scene at x4 stays ("form 3 is hard to reach") · R2 plain hit runs at x4 too · K = K1 slash, WITH a black edge · T2 several hits = one number that climbs (opens the number lock for white multi-hits only; till now every hit had its own number, 4 at most).
Sample only (s411fx/g), rules + values same. patch_411za.py on bak-411z (attack_fx.gd, battle_view.gd, dmg_num.gd, fx411_demo.gd) + new afx_hit.gd (written by hand, not in the patch). All sizes proposed.
- **When:** an attack that puts no burn / shock on = plain; else the big strike as before. Runs to the main target only; others hit by it get the slash only. x8 none.
- **Several hits:** a slash every 0.12 s (x4: 0.06 real s), other direction each time, at most 5 however many hits; the attacker stays there, then goes home. The number climbs in the same steps to the true sum (100 hits checked).
- **Several attackers on one target:** each has its own spot beside it, slashes 0.07 s apart. White flash of the body once per attack.
- **Keys:** 9 = plain hit · 0 = 2 / 5 / 100 hits in turn.
**Checked:** real fights x1 x2 x4: plain hits expected = shown (10 / 10, 5 / 5; mixed team 9 / 9), climbing numbers 4 / 4, 5 / 5, nobody away, no colour left, no script error · x4 alone median 10 ms, p95 17 · boss, small, white target, from the right · afx_fire / look3 / look8 / tick files byte-same.
**Open, told the owner:** at x4 the plain hit runs but the big strikes do not (411d rule).
**NOT checked:** web export · phone · by the owner's eye in motion.

## Round 29 (411za, 26 Dec) — shield + buffs, stills of two looks (r29-buff-looks.jpg), NOT in the sample, owner's pick open
**Answers:** P1 two looks first · Q1 colour = the tag under the creature (TAG_COL3 in battle_team.gd, stronger: armhit blue, heal green, atk red, burn orange, shock yellow, multi purple) · U2 everything has a number.
- V1 = coloured rings with a black edge rising round the body (back half behind it) · V2 = a glass shell round the body. About 0.65 s. Code: g/out/fx_buf.gd + g/out/buf411za.gd (stills only).
- Claude's advice: V1 for buffs + heal (body stays free, black edge fits the slash); V2 for the shield only is a way to mix, but the order says one picture.
- Seen: the digits have no "+" yet: draw one, else an orange +8 burn looks like red burn damage.
**Next:** owner's OK on Round 28 + pick V1 / V2 → build (events: 411v ORDER table) · ask then: hpUp colour, cooldown / cleanse / steal colour, reflect = the slash in another colour, number or not.

(done = Round 30) **411zb ORDERED (owner 26 Dec, right after r29), nothing started (chat at 259k tokens):** "ไปดูของ FF มาก่อน" = look at how FF Re shows shield + buffs BEFORE a look is picked. V1 / V2 are not picked and not refused. The owner said nothing yet about Round 28 (plain hit) or about the big strikes running at x4: ask both.
- **Ask first:** where to look: demo files (tables + effect names, timing) · the owner's own clips (s411fx/ff, ff2, ff3; not known if any shows a shield / buff) · a web clip watched in the pane (no download) · a new recording by the owner.
- **Way:** art-look §4 step 5 recipe ①②: picture by picture (cast = 0): shape, colour, how long, what stays on the creature afterwards, number or word, one look for all buffs or one each, shield apart from buffs, heal. Tools: s411fx/ffx/an (table readers), skill hd-2d-ref. Then a table FF against V1 / V2 → 2 new stills (r30) → the owner's pick.
- **Limits:** method + timing only; no FF picture in the repo, the game or a prompt; comparison sheets stay in s411fx.
- **Claude's own calls in Round 28 to confirm:** slash size (does not go below the feet) · 0.12 s between slashes, at most 5 · 0.07 s apart with several attackers + their spots beside the target · six small white squares · targets other than the main one get no run.

**411y ORDERED = done, Round 25 (owner 26 Dec, right after r24):** "เพิ่มช็อต กับเผาหน่อย มันเร็วไปมองไม่ทันเลย" = the tiny flashes when shock / burn hurts (411v, keys 7 + 8) go by too fast to see: more of them / longer. This opens the 411v lock for these two flashes only; big fire, big lightning and the numbers stay. The owner did NOT say whether the 411x shake is OK: ask that too.
- **Now (g/scripts/ui/afx_tick.gd, 60 lines):** LAST bolt 0.28 s, fire 0.46 s of fight time, so half of that at x2, a quarter at x4. Really bright for less: the bolt is drawn while h < 0.18, its glow is gone at 0.16; the burn glow falls from 0.16 to 0.42.
- **Ask first:** (a) how long at x1, proposed: shock 0.28 → 0.50 s (the length of the new shake), burn 0.46 → 0.80 s (burn hurts every 1 s, so a short rest stays) · (b) only longer (proposed), or bigger / brighter too ("เพิ่ม" can mean both) · (c) at x2 x4: shorter with the speed as now, or a least time on screen in real seconds (proposed; else x4 stays invisible) and which speed the owner was watching · (d) 411x shake OK? Is it also too fast? Claude's own calls in it to confirm: first swing away from the enemy, boss block moves only 1 px, x2 x4 = shorter but not faster swings.
- **How:** hold the bright part longer, do not play the same thing in slow motion. The numbers inside _bolt(), _flames() and the glow line are fixed seconds, not shares of LAST: change them together. PACE 1.7 is tied to the fire's LAST (the flames' shapes must end with it). tick() leaves a flash out while a big strike of the same kind is on that creature: keep. Longer flashes = more at once: look at x4 with six form 3 creatures (frame time, most ticks at once; live411w.gd prints both).
- **Way:** cp g/scripts/ui to bak-411x + fx411_demo.gd → patch_411y.py → chk411x.gd (small + boss) + keys411x.gd + live411w.gd x2 x4 side by side (~40 s) → one sheet old / new at the same moments (r25).
- **Measuring FF again:** scripts in s411fx/ffx (trk.py = follow a body part, fit.py = fit a swing, an/ = demo table readers; the reader tools live in the skill hd-2d-ref). Useful tables: DT_BtlHitEffectData, DT_BtlUnitShakeData, DT_BtlGeneralData.
- **After it:** plain hit, then shield + buffs, as ordered above.

## Round 30 (411zb, 26 Dec) — how FF Re does shield / buffs / heal, 2 new stills S1 / S2 (r30-shield-buff.jpg, beside V1 / V2: r30-old-new.jpg), plain hit proposal (r30-hit-proposal.jpg); NOT in the sample, owner's pick open
**Answers (buttons):** A1 demo files first · B plain hit NOT OK: "มันดูไม่ค่อยเข้ากับเอฟเฟคไฟสายฟ้าเลย" · C2 big strikes run at x4 too (changes the 411d rule) · D3 the shield has its own shape in both stills, buffs + heal share one (changes the 411v "one shape for all" for the shield only).
**The reference, read from the demo files** (which spell uses which effect: sound + effect names of its sequence; layers, colours over life: the effect files). Files give no seconds, only shares of the life:
| | Layers | Colour over its life | Stays afterwards |
|---|---|---|---|
| Protect / Shell (shield) | sphere of hexagons + lines that run round it + flash + glow | white, then blue (Shell: purple), then deeper, gone | no lasting effect found |
| Bravery / Faith (buff) | light drawn in, column up + light spreading out, squares, spikes, glare, light | white, then orange (Faith: pink to blue) | no lasting effect found |
| Cure (heal) | ring on the ground, column, small twinkles, light | pale cyan, green, blue-green | none |
| Slash hit | bright blade that gets longer + thinner, a DARK copy of it, squares | white, orange, red | none |
| Normal hit | glow, thin spikes, squares | white, light blue, blue | none |
- One buff shape, other colour: Bravery and Faith have the same layers. Protect and Shell too. The shield is another shape than the buffs. Only BAD states have looping effects in the status table (+ last battle).
- Seen in a web clip (YouTube UoRVrrNJ8Y8 at 5:42, watched only): columns of light from the feet on several members; a heal = cyan-green column + GREEN number without a plus. No Protect / Bravery cast seen in motion.
- Against ours: V1 rings = no such shape there, black edge = nowhere in it; V2 = right idea for the shield (sphere), but one flat colour without inner structure.
**Stills (g/out/fx_zb.gd + buf411zb.gd, `bash zb.sh <dir> l_small <A|B> <ms,..> [hit]`):** S1 (look A) = thin upright beams + honeycomb shell · S2 (look B) = needles + small stars + a shield-shaped plate on the enemy's side. Both: torn ring on the ground, squares in the creature's pixel size, white then colour then deeper, no black edge, 0.65 s. Claude's advice: S1 (clear at small size, body stays free, nearest to the reference).
**Plain hit, cause:** the slash is one flat white with a hard smooth black edge (sticker look); fire / lightning = light of several tones, torn edges, thin lines, no edge line. Proposal: blade of light torn at the tail, soft dark copy behind it in place of the black edge (else white is lost on the light ground), thin spikes at the hit point. Run, 0.12 s steps, climbing number stay. Takes back K1's black edge = needs the owner's yes.
**In the sample (C2):** battle_view.gd line 650 only: run = true at x4 (backup bak-411za). Real fights: x4 three teams + x2: nobody away from home, no colour left, no script error; x4 mixed alone median 10 ms, p95 19. Fire, lightning, tick, hit, number files byte-same.
**NOT checked:** S1 / S2 in motion, their frame time, phone size, boss · 12 at once is the test case, not a normal fight.
**Next:** pick S1 / S2 + yes / no on the slash → build both into the sample. Ask then: number with "+"? (digits have none; the reference shows none) · hpUp, cooldown, cleanse, steal colours · reflect. Tools: s411fx/ffx/an lut411zb.py (colours), lay411zb.py (layers), dep.pkl (which file uses which), map411zb.txt (spell → effect).

(done = Round 31) **411zc ORDERED (owner 26 Dec, right after r30), nothing started (chat at 293k tokens):** "S1 + รอยฟันใหม่ · ใส่ลำแสง โล่รังผึ้ง และรอยฟันแบบเสนอ แทนรอยฟันขอบดำ" = build into the SAMPLE: buffs + heal = S1's beams, shield = honeycomb shell, plain hit = the proposed blade of light. K1's black edge is taken back. Fire, lightning, flashes, shake, run, numbers, dark scene: do not touch.
- **Ask first (one round):** (a) number: "8" as now (proposed; the reference shows a heal number without a plus, but an orange buff 8 can be read as burn damage) or draw a "+" into the digits · (b) colours with no tag colour: hpUp (proposed = heal green), cooldown / cleanse / steal · (c) those three + reflect (= the blade in another colour) in this round or later · (d) how long at x2 x4 (proposed: at least 0.40 s real, like the flashes of 411y) · (e) many buffs on one creature in one beat (proposed: one picture per colour, at most 2 at once, numbers all).
- **Source of the look:** g/out/fx_zb.gd: kinds 0 (beams), 1 (ground ring), 3 (honeycomb), 6 (blade), 7 (spikes at the hit), _squares(); colours + "deep" colour in g/out/buf411zb.gd. Do not redraw, copy.
- **Where:** new afx_buf.gd beside afx_tick.gd (same way: a list in attack_fx.gd, _step, clear, _process condition line 331, _put) · afx_hit.gd _slash() lines only (off(), gap, late, life stay) · battle_view.gd events: "armor" 444, "heal" 462, "buff" 508 (line 509 = hpUp); also none at x8. Backup g/scripts/ui to bak-411zb first (bak-411za = before the x4 run).
- **Traps:** the still makes a new Shader per layer and creature = compile hitch: ONE Shader per stencil kind, shared materials or one mesh pool · every second slash goes upwards and each lies another way (TURN), the still shows only the first: mirror + turn the quad · the blade's quad is 2.5 x the body and runs over the HP bar at the feet: the old slash was lifted to end at the feet · blade way = the way the blow goes · the still froze the fight, so check with creatures that move, jerk, die (hide it when down) · fight start gives shields to many at once: up to 12 shells in one beat, measure that.
- **Check (short):** real fights x1 x2 x4 (live411za.gd as base: events expected = shown) · x4 alone frame time against median 10 / p95 19 ms (mix) · boss + small creature · one shot set r31 · fire / lightning / tick files byte-same.
- **Demo key for the owner:** next free key in fx411_demo.gd = buffs, heal and shield in turn.
- **Skill question open:** the way to read the reference's effect files (spell → effect → layers → colours) was needed twice (411x, 411zb): add it to art-look §4 step 5 ①? Ask A1 yes / A2 no.

## Round 31 (411zc, 26 Dec) — S1 in the sample: beams for buffs + heal, honeycomb shield; plain hit = blade of light without a black edge (r31-beams-shield-slash.jpg), shown, waits for the owner's eye
**Answers:** all recommended ones: A1 number "8" without a plus · B1 hpUp = heal green · C1 cooldown / cleanse / steal / reflect next round · D1 at least 0.40 real s at any speed · E1 one picture per colour, at most 2 on one creature, numbers all · F1 reader recipe into art-look.
Sample only (s411fx/g), rules + values same. `python patch_411zc.py` = bak-411zb (+ bak-411zb-demo.gd) + afx_buf.src.gd + slash.src.gd + the shader out of g/out/fx_zb.gd. New afx_buf.gd; changed afx_hit.gd (_slash(), TURN, EDGE/WHITE/BLACK out), attack_fx.gd (list `bufs`, hooks), dmg_num.gd, battle_view.gd (_good()), fx411_demo.gd (**key B** = shield, heal, attack, burn, shock, multi in turn).
- **What shows:** armor = shell · heal, hpUp, healHitUp green · atkUp red · burnHitUp orange · shockHitUp yellow · multiUp purple · armorHitUp = blue BEAMS (it is a buff, not a shield; Claude's call). Same colour again within 0.30 s = same picture; a third colour while two are bright = its number only. x8 none. Pictures + their numbers follow a creature that is running.
- **Numbers:** in the colour, same kind in one beat = one sum; at most 4 of these + the 4 damage numbers as before.
- **Blade:** on a low creature smaller (down to 0.72) + lifted, so it ends at the feet and still goes through the body; turns of slash 3-5 smaller than before (0.20 / 0.35 / 0.10), else slash 3 flew over a low creature's head.
**Checked:** real fights x1 x2 x4, two or three teams: every shield / buff / heal event has its number, and its picture (30 / 30, 29 / 29, 22 / 22 with a shield team), never more than 2 on one creature, nothing left, nobody away, plain hits expected = shown (15 / 15), no script error · on screen 0.66 s at x1, 0.39-0.42 s at x2 x4 · x4 alone median 8.6 ms, p95 14 (before: 10 / 19) · 12 shields at once +2 ms a frame, 12 shields + 12 beams +4 ms · boss block OK · afx_fire, look3-8, tick byte-same.
**Found:** (1) first use of the square sparks cost one frame of 0.2-0.35 s on a machine with an empty shader cache: now prepared at the start of the scene. The same stays for the FIRE (0.32 s, first fire ever on a machine; file locked, not touched) → propose the same preparing. Measure such things with a NEW run.sh tag: each tag has its own shader cache, a used tag hides the hitch. (2) at x8 a multi-hit climbed on a left-over shield number: fixed. (3) "Tween started with no Tweeners" in the logs is older than this round (_lunge() makes the tween before its early return).
**Claude's own calls to confirm:** armorHitUp blue beams · blade smaller on low creatures · numbers of one kind summed.
**NOT checked:** the owner's eye in motion · web export (gweb is older) · phone.
**Next:** owner's OK → cooldown / cleanse / steal (which colours?) · reflect (= the blade in another colour) · down / revive · prepare the fire's shaders.

## Round 32 (411zd, 26 Dec) — shield = 3 shields of light that rise and go round the body; buffs + heal = 3 ribbons of light that spiral up round it (r32-orbit-shield-spiral.jpg), shown, waits for the owner's eye
**Order (owner):** "โล่ ลองเปลี่ยนเป็น มีโล่ลอยขึ้นมาแล้วหมุนรอบตัว · บัฟมันแบนไป ให้รู้สึกเหมือนแสงหมุนรอบตัว". **Answers:** A1 three shields · B1 light-blue see-through · C1 spiral ribbons · D1 1.0 s at x1, at least 0.55 real s at x2 x4. Replaces the honeycomb shell + upright beams of Round 31 (backup bak-411zc + bak-411zc-demo.gd). The owner said nothing about the blade of light: ask.
Sample only (s411fx/g), rules + values same. `python patch_411zd.py` = bak-411zc/afx_buf.gd -> g; only afx_buf.gd changed (all other ui files byte-same).
- **Why it was flat:** one quad facing the camera. Now shader kind 0 / 8 = a tube round the body worked out per pixel (angle = asin(x / R), height + TILT * R * cos): one quad for the back half (stencil: hidden by creatures) + one for the front half. Kind 3 = one shield, its width = |cos| of its angle, three of them placed by _shields(), kind 8 = the light trailing behind them. Squares go round too.
- card() sends only changed values (12 shields = 72 quads; the blade uses card() too).
**Checked:** real fights x1 x2 x4: shield / buff / heal events = picture + number 30 / 30, 10 / 10, 22 / 22 (x4 after the last change), at most 2 on one creature, plain hits 15 / 15, nobody away, no script error · keys B 9 0 · two at once, running creature, boss block. Real time on screen 1.03 s x1, 0.56 s x2 x4.
**Frame time (alone, median ms, PC slower today: nothing = 16.6):** 12 shields 22.4 · 12 spirals 20.7 · both 24.2, so about +6 / +4 / +8 (Round 31: +2 / +2 / +4). Phone NOT measured; if too slow: drop the trail (kind 8) first.
**NOT checked:** the owner's eye in motion · web export · phone.
**Next:** owner's OK (shield, spiral, blade of light) -> cooldown / cleanse / steal (which colours?) · reflect · down / revive · prepare the fire's shaders.

## Round 33 (411ze, 26 Dec) — shield with thickness; buffs = burst + crown of pointed flames (owner's clip); heal = 3 new looks to compare (r33-shield-flames-heals.jpg), shown, waits for the owner's eye + heal pick
**Order (owner, with a clip of FF Re, 5.2-6.7 s of it):** "โล่มันดูแบนๆ ไปหน่อยอะ ส่วนบัปให้เป็นแบบนี้". **Answers:** A1 curved shield with thickness, 3 still go round · B1 the clip's buff complete but WITHOUT the dome · C heal = a new design that builds on the buff; asked for the idea: "ขอดูทุกแบบ" = all three · D1 1.0 s as before (0.55 real s at least). The owner said nothing about the blade of light. Replaces the spiral of Round 32 (backup bak-411zd + bak-411zd-demo.gd).
Sample only (s411fx/g), rules + values same. `python patch_411ze.py` = bak-411zd/afx_buf.gd -> g; of the ui files only afx_buf.gd changed; demo: scripts/fx411_demo.gd.
- **The clip:** white pieces burst from the body + thin dome (0.2 s) → squares fly out → pointed flames from the ground round the legs, waist high, ground white in the middle, deep at the edge (1 s) → squares drift up.
- **Shield (kind 3), why it was flat:** one plate squeezed by |cos|, same front and back, light did not change. Now worked out per pixel: a curved plate cut by the ray (2 surfaces, no loop of steps); inside darker, edge = thickness, raised frame, ridge, light follows the angle.
- **Kinds:** 2 = ground (turn 0 splash / 1 flower / 2 rings closing in / 3 ripples) · 4 = burst · 5 = round the body (0 flames / 1 petals / 2 ring that climbs / 3 jets) · 9 = on the creature only (third stencil rule: equal 7). The spiral (kind 0) is gone.
- **Heal looks:** `BUF.heal_look` 1 flower of light + plus signs · 2 light flows in, a ring climbs from the feet · 3 fountain. Keys: H = all three on three creatures, J = which one the fight uses (1 at the start), B as before.
- **Claude's call, told:** hpUp + healHitUp are buffs, not a heal = green FLAMES (new key "hpbuf"); only a real heal gets the heal look.
**Checked:** real fights x1 x2 x4: shield / buff / heal events = picture + number 9 / 9, 7 / 7, 6 / 6; plain hits 5 / 5, nobody away, nothing left, no script error; real time on screen 0.99 / 0.55 / 0.53 s. Keys H J B 9, boss block, three at once. **Frame time (alone, median ms, nothing = 14.2):** 12 buffs 16.9 · heal 17.7 / 16.1 / 16.9 · shields 17.8 · shield + buff 22.6 = about +3 / +2-3.5 / +4 / +8; no slow first frame.
**NOT checked:** the owner's eye in motion · phone · web export. Slow frames of 0.3-0.7 s at the first big fire strike and at the fight's end are still there; the three fights ran side by side, so their frame times are not a measurement.
**Asked, NOT answered (the owner sent the clip instead; ask again only once these looks are OK):** colours of cooldown / cleanse (free: magenta, white; blue-green is near shield + heal) · steal: the game has NO buff steal, only SF-8 takes SHOCK from its target into its own shock (it already gets the yellow buff) → light flowing from the target to SF-8 proposed · reflect (only HL-8): blue blade on the attacker + number proposed. Also in use: cdPct PT-3 PT-7, cleansePct PT-5.
**Next:** owner's OK (shield, buff) + heal pick 1 / 2 / 3 → remove the other two → the questions above → down / revive · prepare the fire's shaders.

## Next
00000000000000000000000. (done = Round 21, E2) **411u ORDERED (owner 26 Dec, after the view page of 411t):** "ไฟตอนที่วิ่งมาเอาออกไป เหลือแค่ไฟบนพื้นพอ และแก้ไฟ 1 ไฟ 2 ให้เป็นลักษณะเดียวกัน / สายฟ้า 3 เพิ่มรอยบนพื้นด้วย". This opens the "do not touch" lock on fire + lightning for exactly these points; everything else of both stays.
   **Answers (owner, buttons):** A2 the flames ON the runner go, the line of fire on the ground along its way stays · B1 forms 1 + 2 = the look of form 3 at smaller sizes (1 smallest, 2 middle, 3 as now); the spinning fire ring of form 2 goes · C1 burnt mark: form 1 none, form 2 a small one that fades fast, form 3 as now · D1 lightning form 3 gets the same kind of mark: burnt dark ground, cracks glowing blue that die down, same time as the fire's mark. Lightning forms 1 + 2: no mark (not ordered).
   **Ask first (one open point, E):** the line of fire on the ground in forms 1 + 2 too, smaller (E1, proposed, follows from "same look") or only in form 3 (E2).
   **Where (s411fx/g/scripts/ui, read only so far):** afx_fire.gd charge() ~322-355: line 333 calls V8.runner (form 3 = off), line 336 = the 2 flames on the runner of form 2 (off), line 348 LOOK.way = the line on the ground (stays); ring() ~356 = form 2's ring (form 3 already returns there); strike() ~372-464 branches on lv < 3 / lv == 3, form 3 goes to _mass3() ~471 -> LOOK.fire. afx_look8.gd: _fire() 370, _mid() 427, _way() 445, mark() 306 / _mark() 314, stays() is in afx_look3.gd. attack_fx.gd: LAST = [0.50, 0.72, 0.95] s per form, line 250 keeps ended strikes in "after" while LOOK.stays, line 425 draws their mark (today only fire form 3: check stays() before adding the lightning).
   **Traps:** _fire() draws its random numbers in a fixed order, form 3 must stay card for card (same411p.gd checks it) · one mesh per strike and part, built once · the size of forms 1 + 2 has no number from the owner: propose, show · sizes on the smallest / biggest creature and the boss block (0.1875 px, 411r).
   **Way:** back-up g/scripts/ui to s411fx/bak-411t first (bak-411r does not exist) → change g → copy the changed scripts to gweb/scripts/ui → record (Round 20 commands, ~20 s each) into a NEW folder webpair/f2 so the old one stays to compare → the page webpair/index.html on the new frames. Show the page + one sheet (`python pair_sheet.py webpair/f2 0,12,20,24,30,40,60,85,109 0,0,830,768`), one picture with creatures. Then the owner's OK, then C1 / C2 / C3 below.
   Tool notes: main.gd quits by itself only for m=pair; a script error there otherwise leaves the window open until the limit, so keep LIMIT <= 60. webserve.py refuses many requests at once (the page loads 4 at a time).
0000000000000000000000. (done = Round 20) **411t ORDERED (owner 26 Dec, after r19-fire-bolt.jpg), nothing started (chat at 221k tokens):** "อยากเห็นแบบการทำงานอย่างเดียวไม่มีตัวละคร จะดูเทียบกัน" = show only how the effects WORK (moving), no creatures, fire beside lightning to compare. To look at only: no change to fire, lightning, game or values.
   **Ask first:** background = plain dark (proposed) or the empty arena · form 3 only (proposed) or forms 1-3 · what to look at = a page that loops both side by side with slow motion (proposed) or a clip.
   **Way (not tried):** only in the copy s411fx/gweb (test scene webt/), never in g. Same target spot + same moment for both; hide the creature sprites, their shadows, number tags and bars after the fight is set up. Traps: the effect reads the target's body (`AFX.body()`, tall / wide) and the runner, so hide, do not remove; the creatures also write the stencil 7 the "xu" cards test, so with hidden sprites the fire fills the place of the body (right for this view, say so to the owner). Quickest: record both kinds once at fixed steps with fx.hold + fx.seek (as cases.gd does) and show the frames side by side.
   Keep it short: show first, measure nothing.
000000000000000000000. **411u OK; choice still open, ask first:** C1 (recommended) end the effects, back to the screens left before the port · C2 effects of the next tribe · C3 fix the web faults 1 + 2 in the sample first (needs the owner's yes; fault 1 touches the fire's loading, not its look).
00000000000000000000. (done = Round 19) **411s ORDERED (owner 26 Dec, after 411r was shown):** "A2 ลองบนเว็บ · ทดสอบไฟกับสายฟ้าบนเว็บ ยังไม่แตะเกมจริง" = test fire + lightning in a web export of the SAMPLE. Real game, values and effects untouched; checks only: a fault = cause + plan, then wait for the yes.
   **Ask first (not said by the owner):** is fire form 3 OK after 411r (they picked A2, never said "OK") · this PC's browser only, nothing uploaded (proposed), or the phone / tablet too, which needs a way to reach it.
   **Known:** s411fx/g has its own export_presets.cfg: Web, no threads, export_path ../build/web, and out/ is NOT in exclude_filter (829 KB of test scripts; local test, harmless). Export templates 4.7.2.stable are installed. The project renders with gl_compatibility already, so the web uses the same renderer. Main scene = fx411.tscn (keys 1-3 form, 6 mixed fight, S swaps lightning / fire). Export into its own folder (s411fx/web), not ../build/web. publish.md §10 step 2 has web_check.py, made for the real game: read before using it.
   **Look at:** shader errors in the browser console · stencil ("xu8" behind the creatures: does it work in WebGL2?) · neighbours free, boss sparks small (as r18-*.jpg) · frame time against the PC numbers (Round 17 / 18) · first-strike hitch while shaders compile · Thai text. Browser = the app's own pane, never Start-Process on a link.
   Back-up before anything changes: s411fx/bak-411r does not exist yet (bak-411q = before 411r).
0000000000000000000. (answered = 411s above; its A1 and A3 stay open) **411r shown:** owner's OK, then the owner's choice: A1 (recommended) end the fire effects, back to the screens left before the port · A2 fire + lightning on the web · A3 effects of the next tribe.
000000000000000000. (done = Round 18) **411r ORDERED (owner 26 Dec, after 411q was shown), nothing started (chat at 246k tokens):** "แก้จุด 1 กับ 2 แก้สะเก็ดไฟบนบอสและไฟที่บังตัวข้างๆ ไม่แตะสายฟ้า" = fix fault 1 + 2 of Round 17 the way that was proposed. Fault 3 stays as it is.
   **Fault 1:** afx_fire.gd, embers block (`var px: float = f["px"]`, ~line 446): for lv == 3 only `minf(px, 0.05)` (ค่าเสนอ; the biggest creature is HL-1 with 0.048, so every creature stays the same; the placeholder boss has 0.1875). Do not change `f["px"]` itself: attack_fx.gd (lightning) reads it too.
   **Fault 2:** afx_look8.gd `_fire()`: a FRONT flame or a side strand (the 16 of the "front" list) whose width reaches the body of a neighbour goes to `back` ("xu8", never drawn over a creature) instead of `front`. Neighbour = another standing creature of the target's group in the same lane (g/out/why411q.gd ① has the test: `AFX.body()` + home, not the attacker, not the target). Work the neighbours out once at the hit and keep them in `f`, because the mesh is built once per strike. Draw every random number as before, or all other shapes change; the attacker's side starts in front only at 0.24 s, keep that. MID (411p) stays: 0 of its cards reach a neighbour.
   **Traps:** same411p.gd calls `_fire()` with an `f` without neighbours: must give the same cards. No neighbour reached = same lists as now.
   **Check:** back-up first (s411fx/bak-411q) · same411.gd + same411g.gd + same411p.gd = 0 different, side by side (~15 s) · `bash chk.sh l_boss l_wide l_tall m_cross`, then `r_back m_same l_near` (neighbours should be ~0 %, target share about as in Round 17) · keys411q.gd · before / after sheet for the owner · Godot on s411fx/g open for F5 (an old game window must be closed first).
00000000000000000. (answered = 411r above) **411q shown, open:** which faults to fix. Proposed: **1** cap the spark pixel at 0.05 for form-3 fire only (creatures stay the same) / leave it until bosses have pictures · **2** side flames and strands that would reach a neighbour go to the list BEHIND the creatures ("xu8") / narrower fire / leave · **3** leave (recommended: any fix changes the lightning's run too) / a target about to be hit does not run. No fix before the owner's yes.
0000000000000000. (done = Round 17) **411q ORDERED (owner 26 Dec), nothing started (chat at 184k tokens):** "ผ่านแล้ว เก็บแบบนี้ แล้วเช็กที่เหลือ เช่น ความเร็ว x2 x4 x8 และตีจากฝั่งขวา" = 411p is OK, keep it as it is; now do the NOT checked list of Round 16. Checks only: a fault found = report cause + plan, wait for the yes.
   List: x2 x4 x8 (real fight played to the end; live411.gd takes the speed as 2nd argument) · attack from the right side (runner, way, `guest` side of the flames, mark) · fire + lightning mixed · very small / very big creature (share of the body that is covered) · frame time (turn_p.sh only knows x1 strikes). Web export + phone: only if the owner picks it.
   Tools: mid.sh / t411p.gd choose a left attacker + a right target only (`from` side 0, `to` side 1): needs a side argument. Ask also: may look 7 (key 8, "old" side) go?
000000000000000. (done: 411p OK, owner 26 Dec)
00000000000000. (done = Round 16) **411p ORDERED (owner 26 Dec, after 411o was shown), nothing started (chat at 203k tokens):** "ปรับหน่อย ทำไมไฟไปอยู่หลังตัวละครหมดอะ ให้มีบางส่วนมาบังบ้างสิ" = the fire of form 3 lies wholly behind the creatures; some of it should come in FRONT and cover parts of them. Nothing said about the mark on the ground or the movement: not OK yet, ask.
   **Cause (read in afx_look8.gd, not measured):** material "xu8" has the stencil line V5.BELOW = never drawn over a creature; "xf8" is drawn over them. In xu8: all 5 BACK flames, the column, the 62 sliding strands, the smoke, the WHOLE way (`_way`) and the runner (`_runner`). In xf8 only: 4 FRONT flames beside the feet (across +-0.98 and +-0.52 of the half width, 1.0-1.1 and 0.52-0.56 body heights), 16 strands at the sides (0.55-1.08), 6 short cards over the body that are gone after 0.08-0.12 s. The attacker's side starts in front only at 0.24 s. So nothing stands in front of the middle of the target after 0.12 s.
   **Clash with earlier picks, tell the owner:** 411e/411f kept "the fire goes behind the creatures after ~0.15 s so target and number stay readable" and "neighbours not covered". The new order loosens the first one; keep the second unless the owner says so.
   Ask first (no edit before the answers): (a) how much of the target is covered: low flames over feet + lower body, up to about a third (Claude recommends: head and number stay readable) / up to about half / whole body for a short moment at the hit, then low · (b) which creatures: the target only (recommended) / the runner too, flames licking over its feet and tail / neighbours as well · (c) how long: as long as the fire burns, getting lower (recommended) / only at the peak · (d) mark on the ground OK? · (e) movement OK (key 8)?
   Way: new `front` flames + strands in `_fire()` (list `front` = xf8) at across -0.6 … 0.6, uneven heights and gaps so the body shows through; for the runner a second list on "xf8" in `_runner()`. Use own RandomNumberGenerator seeds (seed + n), or every shape that is there now changes. The damage number must stay on top: check. same411o.gd compares with 411n = will differ now, on purpose: make it compare that all OLD cards are still there.
   Then: same411.gd + same411g.gd = 0 different, at the same time · `bash see.sh <out>` · life411o.gd · `bash turn_n.sh one`, then `two`, one at a time (~65 s each; median about 16.7 = held at 60 Hz, run again) · Godot on s411fx/g open for F5. Back-up of 411o = s411fx/bak-411o (made).
0000000000000. (answered: mark OK, movement OK) **411o shown, open:** is the mark OK (shape, strength, how long), and is the movement OK (key 8 = old / new). Then: remove look 7 as the "old" side when the owner says so, and do the NOT checked list of Round 15.
000000000000. (done = Round 15) **411o ORDERED (owner 26 Dec, after 411n was shown), nothing started (chat at 235k tokens):** "ก + ควัน แต่เพิ่มแบบเอฟเฟคบนพื้นหลังจากไฟหายไปนิด แบบพื้นโดนไปด้วยแล้วค่อยหายไป" = detail ก (strands) + smoke = the demo's "จ" (`V8.detail` 4), and new: a mark on the GROUND that is left after the fire is gone, as if the ground was hit too, then it fades away. The owner said nothing about the movement: do not read it as OK, ask.
   Ask first (no edit before the answers): (a) what the mark is: burnt dark patch with glowing cracks / edge that cools down (Claude recommends) / burnt patch only / small embers and thin smoke from the ground without a patch · (b) how long after the fire (fire is gone at about 0.90 s): 0.4-0.6 s (Claude recommends: fights are fast, marks would pile up) / about 1 s / longer · (c) where: only under the target (recommended) / also along the runner's way · (d) remove details ข ค ง ฉ and key 7 now, or keep them until the ground is OK · (e) is the movement OK (key 8 = old / new).
   Seen in the code (read only): a burnt mark exists already, afx_fire.gd SH kind 4 ("u4", dark patch + orange edge that cools), drawn for form 3 only when LOOK.look == 0 (411e), gone before `last`. "u4" is in the ground list and has the stencil line, so it lies under the creatures.
   Trap: attack_fx.gd ends a strike at LAST = [0.50, 0.72, 0.95] s (lines 18 + 241). A mark that outlives the fire needs more time. LAST is shared with the lightning and forms 1 + 2 = do not change the number for them; either form-3 fire alone lives longer (check what else hangs on `last` in afx_fire.gd strike(): smoke, sparks, the light, night; they must stay the same) or the mark gets a life of its own in afx_look8.gd. Also check: fight end, fx.clear(), seek() backwards, a second fire on the same spot.
   Smoke today is timed inside the 0.95 s too (births 0.08-0.42 s, life up to 0.52 s).
   Then: same411.gd + same411g.gd = 0 different (three runs side by side, ~13 s) · `bash see.sh <out> 4` for stills, add moments after 900 ms · `bash turn_n.sh one`, then `two` (one at a time) · Godot on s411fx/g open for F5 · back-up first: s411fx/bak-411n.
00000000000. (detail picked = 411o above) **411n shown, open:** which detail(s) the owner wants (key 7 in the demo) and whether the movement is OK (key 8 = old / new). Then: set the pick as the only one, remove the other details, and do the NOT checked list of Round 14. The torn tips cut the flames, so they start 22 % higher there.
0000000000. (DONE = Round 14, kept for the record) **411n ORDERED (owner 26 Dec, after F5 on 411m), nothing started (chat at 203k tokens):** "ไฟมันกะตุกๆ อะ ผมกลับชอบแบบที่ร่าง 1 ร่าง 2 เป็นอยู่ตอนนี้มากกว่า เอามาผสมกับร่าง 3 ได้มั้ย เพิ่มพวกดีเทลไรงี้เข้าไปหน่อย" = the fire is jerky; the owner likes forms 1 + 2 as they are now better; mix that into form 3 and add some detail. So the movement of look 7 = NOT OK, and the question "all cards back" (r13 B) is dropped until the new mix is picked.
   Cause of the jerk (read in the code, not checked on film): not the frame time. Look 7 holds one shape 0.034 s, after 0.24 s even 0.067 s, then a NEW random shape (taken from the lightning in 411k): only about 15 shapes a second, nothing slides. Forms 1 + 2 = a few big cards ("u0" / "f0", afx_fire.gd `_flame`) whose noise climbs in the shader with the time, every frame = smooth. Making look 7 faster does not cure it.
   Tell the owner first: forms 1 + 2 still run the 411e code, and on 25 Dec the owner said of 411e "looks like lumps" (item 0a), the reason form 3 was redrawn. r5-fire-forms.jpg shows form 3 in that way.
   Ways (Claude recommends A1): **A1** body of the fire = the smooth flames of forms 1 + 2, bigger; over it a thin layer of look 7's fine strands that SLIDE up and burn out every frame (no jump), hot core, square sparks · **A2** forms 1 + 2 way only, form 3 = bigger + more flames + shreds torn off at the tips, no strands · **A3** look 7 stays, its cards slide and age every frame in place of jumping.
   Ask up front: (a) A1 / A2 / A3 · (b) which detail: strands / torn tips / hot core / more sparks / smoke · (c) what stays from form 3: the column out of the body at the hit, the burning way, the dark scene · (d) stills of 3-4 moments first or straight to moving (the complaint is about movement, so Claude recommends moving + F5 at once).
   Limits: forms 1 + 2 and the lightning stay 0 different (same411.gd, same411g.gd) · sample only · frame time with `bash turn.sh one` / `two` (turns in one run), not perf411.gd · per-frame moving cards cannot use the kept meshes as they are: let the shader move them (time as a number per mesh, as `fade`), so the mesh is still built once.
   Back-up first: s411fx/bak-411m.
000000000. (answered = 411n above) **411m shown, two things open:** (a) all cards back in (B on r13)? yes → copy s411fx/m1/look7.full over g/scripts/ui/afx_look7.gd, look through it with move.sh · (b) the owner's OK on the movement (F5; the line for it in the 411m order was left empty). After both: the NOT checked list of Round 13, then ask about forms 1 + 2.
00000000. (DONE = Round 13, kept for the record) **411m ORDERED (owner 26 Dec, button): "จำรูปไฟไว้ใช้ซ้ำ - ไม่สร้างไฟใหม่ทุกเฟรม ภาพเหมือนเดิม แล้ววัดใหม่" = keep a built shape while it stands still, same picture, measure again.** Nothing started (411l chat was at 182k tokens). Clear, no question left. The owner has NOT said yet whether the movement itself is OK.
   Seen in the code (not measured apart): every frame costs twice, ① afx_look7.gd builds and sorts all cards (fire, way, runner) ② attack_fx.gd `_put` (line 673) sends every quad again, 6 points each, into an ImmediateMesh that is cleared each frame. First measure ① and ② apart, then fix the bigger one first.
   Way for ①: keep the finished quads per strike and step (`_step(h)`; before the hit floor((h+1)/STEP)) in the strike's own dictionary `f`, so they go away with it. Traps: `guest` in fire() changes at h = 0.24 (also a step border) · `fade` 0.62-0.92 changes every frame, so keep the quads WITHOUT it and put the alpha on after · the runner moves every frame, so keep its cards relative to `low` · check that `foot` does not shake with the body.
   Way for ②: an own mesh node for look 7 in afx_look7.gd, rebuilt only on a new step. attack_fx.gd `_put` is shared with the lightning = do not change it. Two fires share one material, so fade cannot simply be a material value.
   Checks: quads new against now (s411fx/bak-411l = back-up to make first) in ONE run at the move.sh moments = 0 different (as same411g.gd does) · same411.gd + same411g.gd 0 different · seek() backwards still right · perf411.gd x1 alone, then all3, against the Round 12 table (411g: 12.0 / 8.9 ms). Room left → offer the full card count of r11 (bak-411k/afx_look7-411l-full.gd), ask first. Then open Godot on s411fx/g.
0000000. (b answered = 411m above) **411l shown, two things open:** (a) the owner's OK on the movement (F5) · (b) frame time, asked: build a shape once and keep it while it stands still (same picture, not built or measured yet; with that the full card count of r11 may fit again) / fewer cards still / leave it. No edit before the answer. After the OK: the NOT checked list of Round 12, then ask about forms 1 + 2.
000000. (DONE in 411l, kept for the record) **411k = PASSED (owner 26 Dec on r11: "ผ่าน ทำให้ขยับเลย"). 411l ordered, nothing started (411k chat was at 194k tokens).** The order, clear, no question left: make look 7 move in the SAMPLE, then measure how smooth it is. NOT forms 1 + 2. Lightning, the real game and values stay untouched.
   Steps: ① `static var look := 0` → 7 in s411fx/g/scripts/ui/afx_look3.gd (the harnesses t411h / t411k set it back to 0 only at their own end) ② V5.tex (wisp.png) is loaded ONLY by out/t411h.gd + t411k.gd: the demo and perf411.gd need it too, or the fire has no picture → copy files/wisp.png into g and load it in one place (afx_look7.gd mats) ③ look 7 already runs from seed + time, so F5 (fx411.tscn) plays it; look through -0.36 … +0.95 s in steps (beat.sh, two runs side by side), mainly the run, 0.17-0.33 (attacker runs home, side flames go from behind to in front at 0.24) and the end 0.62-0.92
   ④ same411.gd = lightning still 0 different ⑤ out/perf411.gd alone, x1, then all3 (six fire at form 3); before: 411e p95 13.9 ms, 411g p95 15.8. Slower → fewer cards first, then ask ⑥ open the Godot editor on s411fx/g for the owner (none open → open; F5 = the demo).
   Small spot the owner was told about, no answer: red tip between the back bird's legs at +0.40.
00000. **411k: owner on r10 (26 Dec): "เอาตามสายฟ้า สายฟ้าเราทำงานยังไง" = take it after the lightning + how does our lightning work.** No edit made, the chat was over 200k. Claude reads it as: skin 5A (the lightning is smooth, only its sparks are squares) + the lightning's way of working. NOT confirmed → ask first (questions below), then edit.
   How the lightning works (attack_fx.gd, explained to the owner): attacker runs in -0.33 s · scene to night, full at form 3 · 0 s: 4 thin ribbons from the sky into the MIDDLE of the body, then round it to the ground · 0.03-0.13 s: 1 thick bolt · one shape is held 0.034 s, then a NEW one (jumps, never slides) · white core + coloured halo · star of rays, disc on the ground, square sparks in the creature's pixel size · body shakes by whole pixels · small arcs + spikes at the feet, all gone at 0.95 s.
   Fire look 5 against it: same = timing, run, dark scene, seed + time. Missing = a clear beat (strike → peak → leftovers), a start point on the body, new shape per 0.034 s, bright core, square sparks at full size (411j halved them).
   Ask: (a) 5A or 5B · (b) which part to take: beats and jumping shape only, look stays 5 (Claude recommends) / also fire coming down from the sky like a bolt / flames drawn as ribbons. **Ribbons = 411f already did that (r6-fire-form3.jpg), the owner never judged it: show it before building again.** · (c) stills of 4 moments first (0, +0.07, +0.13, +0.40) or straight to moving.
   After the answer: only the picked skin, same timing, then perf411.gd; too slow → fewer cards first. Items 0000 and 000 below are answered / replaced by this.
0000. **411j: first ask which look is lumpy (only 4, or 1-3 too); no edit before the answer.** Ways: B1 only look 4 → drop it, pick from 1 / 2 / 3 · B2 keep look 4, fewer and taller particles, open gaps, pointed tips: one more still · B3 all of them → a new still with long thin separate tongues in our own code, no filled body. Still pictures only, no animation before a pick. After the pick: item 000. Look 4 picked → first the owner decides: repo Private, or the files kept outside it and copied in at build time.
000. **After that the owner picks look 1 / 2 / 3 / 4 (or a mix) → animate only that one** (rise, burn, tear off, runner's way), same timing as 411g, 1 quad per layer, then perf411.gd. Forms 1 + 2 after form 3 is OK.
00. **411h: fire form 3 = NOT OK (owner 25 Dec, on 411g: "ไม่สวยเลย" = not pretty at all, no reason given).** Third fire look shown (411e lumps · 411f never judged · 411g). Forms 1 + 2 keep waiting. Lightning stays closed.
   Claude's own guess from the pictures, NOT confirmed by the owner, ask first: (1) the clip's target is a huge boss, ours is a small creature: a mass that is mostly white becomes an empty white box, the detail sits only in a thin rim (2) the creature vanishes for about 0.35 s, so there is nothing to look at (3) smooth HD fire beside square pixel art (4) our scene is brighter, white stands out less (5) the runner's way reads as a tube.
   Way = the owner's pick in the paste-message. Do NOT build a 4th full animation first: show still pictures of the peak moment (+0.13 s, same shot, x1 and x3 zoom) for each look, the owner picks, then animate that one.
   Looks to draw: **L1** 411f's flame outline + the torn edge of SH_M, yellow-orange body, little white, creature visible inside, 2 bodies wide · **L2** pixel fire: 3-4 flat colours in the creatures' own pixel size, no blur inside · **L3** painted flame pictures (flipbook, Gemini via agy, needs the owner's OK for the pictures).
   Keep whatever the look: SH_M's 1 quad per layer (smooth, p95 15.8 ms; never tongues in GDScript every frame), neighbours not covered, timing, dark as before (B1), 2 bodies (C1). Back-ups: 411e = s411fx/bak-411e, 411f = s411fx/bak-411f, 411g = files/ here.
0a. (done in 411f, way A1) **Fire = NOT OK yet (owner 25 Dec, first look at 411e): "same drawing method as lightning? why does it look like lumps".** Next = 411f, fix the lumps; the way = the owner's pick in the paste-message.
   Cause, read from the code + the x3 zooms (s411fx/k5/z.jpg), NOT proved by a test yet:
   (1) other method than lightning: lightning = thin ribbons with a sharp white core, a new jagged shape every 0.034 s; fire = a few wide quads (1.7-3.0 units) whose shape comes from noise in the shader
   (2) that noise (`vn`, value noise) is smooth and round by nature, its strongest part has cells of about 0.4 unit = blobs
   (3) hard outline (`a = smoothstep(0.0, 0.06, v)`) + a large flat white-yellow inside = lava lamp, no strands
   (4) the shape slides and melts instead of jumping to a new one like the bolts.
   Ways: **A1** draw the flames like the bolts: many thin pointed tongues (ribbons), new shape every ~0.034-0.05 s, only a soft glow behind · **A2** keep the shader, sharper noise (stretched, warped, thin strands), less white, soft edge · **A3** flames in the creatures' own square pixels, 3-4 flat colours.
   Try the chosen way on form 3 first, next to 411e in one sheet, before doing the other forms. Kept from 411e: timing, deep red scene, run, ring, burnt mark, embers, wall behind the creatures after 0.15 s.
   After the OK: next kind = steel / wind / spirit / fiend, the owner picks; add `afx_<kind>.gd` + one line in battle_view.gd AFX_KIND + the branches marked `fire` in attack_fx.gd `_draw`. Recipe = skill art-look §4 step 5.
0. **Lightning = OK (owner 25 Dec, round 411d): CLOSED.** Next = the owner picks the next kind (A fire / steel / wind / spirit / fiend, one at a time) in the paste-message; nothing built yet.
   **Recipe that worked (for the next kind):** ① cut the reference clip picture by picture, hit = 0, list what is on screen per moment + mean brightness (files/means.py) ② table of gaps, reference against ours ③ owner picks ④ build in attack_fx.gd from seed + time only,
   3 strengths by form (tables LAST / SIZE / DARK), light centre on the MIDDLE of the body, run-back dust thin ⑤ shots of forms 1-3 at the same moments (files/t411.gd, 3 runs side by side; sheet files/lv.py) + x3 zoom ⑥ real fight: x1 alone for frame time, x2 x4 x8 side by side (files/live411.gd), and once with six of the kind at form 3 (arg all3; its team list is in the script).
   Hook: battle_view.gd AFX_KIND = main tribe → kind (411e: lightning + fire). In the sample fight 5 of 6 foes are fire (PL), so fire shows there at once.
   Written into skill art-look §4 step 5 (owner D1, 411e).
1. **B1 docs: DONE 25 Dec** (CLAUDE.md "Ideas" row, chatgpt.md marked retired, gemini.md, workflow.md, instructions.md V7.2, skills rule-change + ui-patterns). Kept as history: ui-patterns.md H9 + shipped pieces,
   security.md:14. **Waiting job:** hub button "ร่างด้วย GPT" (tools/asset-hub: app.js, server.mjs, sketch_prep.py, README, tests) = code → own branch + gate; security.md:18 and the note in chatgpt.md change with it.
1b. **F6 bird (25 Dec), cause found, not fixed:** in the GAME's shop F6 is an old test key (prep.gd:1631, set 342zj: puts PL-7 on board + bench). The editor reopened on fx411 runs the right page. Proposed, no yes yet:
   main_scene of s411fx/g = fx411 + that key off, this sample only.
2. **Owner saw fx411 (25 Dec):** code and Gemini "hardly differ"; "still not much like FF, look at every beat, something is still missing". So the pictures are not the gap → Claude recommends A3 (code for both). B1 numbers on hits only = Claude's assumption.
   **Gaps, FF clip picture by picture (hit = 3.10 s in the clip) against r2_code/big_near_*:**
   | # | FF Re | Ours |
   |---|---|---|
   | G1 | attacker runs up to the target (-0.27 s), dust behind it, hits, is back by about +0.3 s, dust again | stands still, 0.45 unit step |
   | G2 | the hit makes the WHOLE screen brighter: mean 71 → 105 (+48 %), then falls to 59 at +0.30 | the hit makes it darker: 139 → 119, lowest 89 |
   | G3 | scene is dark blue before the hit (71) | bright daylight (139): white light has little to stand out from |
   | G4 | TWO light centres: star of thin cyan rays at the chest + white cloud at the feet; about 1/3 of the screen wide | one centre at the feet, rays point down, about 1/4 wide |
   | G5 | first picture: 4-5 jagged bolts bend round the body to the ground on both sides | smooth ribbons from the top |
   | G6 | squares fly over the whole body and above its head, several sizes, from +0.10 | small, few, low round the feet |
   | G7 | ring = filled see-through disc, ~4 bodies wide at +0.13, gone at +0.17 | slow outline, still there at +0.32 |
   Correction to the table on top: the blue flames + splash at the boss's feet are there BEFORE the hit (-0.33 s) = its own effect, not part of the lightning. Its boss is large, our creatures are small: copy the proportions to the body, not pixels.
   **Build order proposed (411c), waits for the owner's pick:** A1 = all 7 · A2 = light only (G2-G7, attacker stays) · limits x1 x2 big + small, x4 small, x8 none, max 2 big stay. G2 full-screen flash: one short pulse per big hit, never a repeated strobe.
3. After the look is OK: next kind (fire / steel / wind / spirit / fiend), one at a time, same parts in other colours + timing.
Security: no outside asset, no secret; clip frames of the reference are NOT in the repo.
