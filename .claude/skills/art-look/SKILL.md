---
name: art-look
description: 'Battle-scene look in the Godot port (ฉากสู้ / ภาพ HD-2D / แสง เงา เบลอ / เอฟเฟกต์สกิล / sprite ในฉาก / ปรับลาน / ตัวอย่างฉาก): pixel sprites in a lit 3D set — arena, camera, light, fog, post, VFX, look samples. Not screens (ui-work/ui-preview), props (asset-3d), values (balance-import).'
---
# Art look (set 201 — research 11 Nov 2026; owner picks A1 · B1 · C1 · D2)

> Rules: claude/art-style.md, claude/plan-godot-migration.md P5, claude/workflow/security.md — they win if anything differs (description trimmed set 219 A1).

> **Art direction (owner set 249):** while the look is still being explored, a direction the owner tries or picks is NOT written into claude/art-style.md by itself — ask "บันทึกลง art-style.md ไหม?" and edit only after the owner says OK; until then record it in the set's Relay line (never memory-only).

Claude does the work; the owner decides. Every **Gate** below = stop, show stills next to the target, offer A1/A2 (+ a recommended one), wait.

## 0. Fixed facts — do not re-decide
- **When:** real art work = plan step 8 (P5, owner pick C1, 11 Nov). The P4 screens are done (step 7, set 202), so P5 is open; dates (owner set 304 X1, plan-godot-migration steps 8–9): shop screen ทำจริง ✓ merged 30 Nov (set 323) · r38 arena port: no date, only on the owner's order (set 339n) (branch `claude/r38-port-325`, claude/plan-set325.md) · itch.io Draft: no date (set 413). A look task that serves none of these needs the owner's explicit OK (it delays the port, claude/plan-set413.md).
- **Renderer stays `gl_compatibility`** (owner pick A1; the only one that runs in the browser = plan G2b). So: **no built-in depth of field, no volumetric fog, no SSR/SSIL/SDFGI.** Glow, tonemap, adjustments, depth fog and custom full-screen shaders work. Godot 4.7 docs list SSAO as supported in Compatibility — check it in the web export before relying on it. Never switch renderer or add a second look without a rule-change.
- **Sprites:** claude/art-style.md §2 is the spec (canvas form 1 = 48 px · form 3 = 56 px as the hub uses, ค่าเสนอ set 318; the old 64×64 / ≤ 16 colours pixel spec is void; set 309 F1: 1 px black outer outline, inner lines = the part's darkest shade, light from the top · shading rules art-style §9). Read it with its V2.5–V2.9 header notes: tool chain = PixelLab (V2.5; idle = PixMiniMax, V2.7) → skill `char-idle`; the old Gemini → Pixelorama/Aseprite route (§4–7, owner pick D2) is history. Units placed in a scene come from the hub with all their settings (CLAUDE.md Decisions, set 268). Claude does not redraw sprites in another tool unless the owner asks.
- **Arena:** art-style §8 — rune plaza, built in 3D with Blender (`art/blender/`), the arena = r38 (art-style V2.4 + §8 set 318 line: 3 depth bands F1/S2/S3, F1 sharp, no tilt-shift on the plaza; camera from the r36/r38 work, pitch 8.5° at (0, 6.8, 29.4) until the r38 port sets it), board 2 sides × 3 columns × 2 rows, player left. Board layout and rules are not art decisions.
- **Reference:** the owner's target is the battle look of a 2026 pixel-sprite-on-3D RPG (boss-fight video, studied 11 Nov). Take the LOOK only (light, depth, sprite grounding, VFX). Never copy its characters, monsters, UI, layout or symbols, and never the look of the game named in CLAUDE.md line 1. "FF Re" in notes and plans = Final Fantasy Resonance, the look reference in claude/ui-patterns.md §1 — internal shorthand only (Words below).
- **Words:** no game names, artist names or "HD-2D" in any AI prompt (art-style §4). "HD-2D" is a Square Enix trademark for the name, not the style — never use it in player-facing text or store pages.
- **Engine in the cloud:** Godot 4.7.2 via `godot/tools/get_godot.sh`; stills under Xvfb with `--rendering-driver opengl3` (ui-work step 4e). Judge the look on what the web export shows, not on a Forward+ render.
- **Owner's PC** (for local checks): Radeon RX 580 4 GB, driver from 2023 (update before first run), ~8 GB usable RAM. No local AI image/3D generation.

## 1. What the target look is made of (checklist for every comparison)
1. Sprites read as standing IN the scene: contact shadow under the feet, scene-coloured tint, same light direction as the arena.
2. Sharp focus band where units stand; foreground and far background soft.
3. One clear key light on the play area, darker edges (vignette), a few bright accents (runes, crystals).
4. Air: light motes or dust, slight depth fog toward the back.
5. Skill effects are bright, higher-resolution than the sprites, and throw coloured light on floor and neighbours.
6. Selected or acting unit has a clean glowing outline.
7. UI stays flat and sharp above everything (it is ui-work's job; never blurred by post effects).

## 2. Design rules from the original developers (sources in §7)
- Putting pixel sprites on a 3D set is not the look. The work is cohesion: tune light, blur and bloom together per scene, with sprites present.
- Pixel art already has painted light. Full real-time lighting on top doubles it and looks wrong: keep lighting on sprites restrained, use one fixed "stage" light.
- Object tiering: smaller than a unit = 2D sprite · bigger = full 3D · about unit-sized = 2.5D (front faces only). Organic props (grass, rocks, trees) mostly 2.5D.
- Crisp pixels in the focus area, deliberately soft elsewhere; less detail at the edges makes the whole image read richer.
- Every combat effect gets a point light flashed with it, so units cast shadows on the set.
- Sprites do not turn with the camera: a camera change can make them float or sink. Fix placement per camera angle; a big angle change needs redrawn sprites. Keep the battle camera fixed (the r38 camera) unless the owner asks for moves.
- Order of work: target image → rough 3D mock-up → camera → revisions → real assets → lighting pass last.
- Aim at late-16-bit pixel art carried forward, not early-3D-console looks (those read as old, not nostalgic).
- It costs more than it looks. Budget most time for tuning, not asset production.

## 3. Before any edit
1. `chat-start` (Relay, 🔒 lock line naming `godot/` art files, branch `claude/<topic>`). Another lock on the same files → ask first.
2. Conflict check against art-style.md, plan-godot-migration.md step 8 and §0 above. A request that changes any of them → `rule-change` first.
3. Ask everything up front in one round: which scene, which units, which effects, phone sizes to judge on, whether anything may be published.
4. Plan file `claude/plan-setN.md` with a Security line per step (HARD RULE 9 ⑥).
5. Start from the newest work, not from zero: the sample folder the Relay names (claude/handoff.md); the 3D scene in godot/ (set 206, scripts/ui/stage3d.gd) shows the OLD look until the port. The set 135 prototype (branch `claude/bold-fermi-jaq4an` → `art/godot-test/`: post.gdshader tilt-shift + vignette + warm grade, sprite normal/glow masks) is a parts source only — built on **Forward+**, §4 step 2 lists what must be replaced.

## 4. Steps
1. **Target sheet.** One page: the owner's target still(s), the §1 checklist, the current Godot still at 844×390 and 1366×768. **Gate 1:** owner confirms what "close enough" means (which checklist items matter most).
2. **Port the prototype to Compatibility** — done (set 206 3D scene + r38 arena run on `gl_compatibility`); the Forward+ → Compatibility replacement table → `claude/workflow/art-look-ref.md` "§4.2 Prototype → Compatibility" (set 340 F), for any feature taken from the set 135 prototype.
3. **Sprites in the scene.** Sprite3D / AnimatedSprite3D: `texture_filter` Nearest · one `pixel_size` for every unit (no per-unit scaling; bigger rarity = bigger canvas content, art-style §2) · `alpha_cut` Discard (hard edge, writes depth, no sorting bugs; Opaque Pre-Pass only when a sprite needs soft alpha) · `shaded` off first, tint with `modulate`; try the prototype's normal-map lighting only as an A/B for the owner · billboard off, quad turned to face camera A by hand · blob or real shadow under row 58. `render_priority` only works with alpha cut Disabled.
4. **Light and post, together, with sprites in place.** One fixed key light (top-left, matching the painted light), dim cool ambient, accent OmniLights on runes, glow, tilt-shift band centred on the board, vignette, warm grade. **Gate 2:** side-by-side stills, owner picks blur strength, darkness, colour.
5. **Skill VFX** (glow / blink / pulse = the standard glow recipe in claude/workflow/ui.md, set 344 A1). Each effect = moving image + particles + light flash + timing, driven by the existing battle replay events (never change battle results). Cheapest first:
   | Way | Cost | Result |
   |---|---|---|
   | Code/shader only (recommended start) | free | least realistic; good for light, sparks, lightning |
   | Hand-drawn flipbook | free, slow | fits the sprites best |
   | AI-drawn flipbook sheet | owner's subscription | close to video quality; needs cleanup + provenance |
   | AI video cut into a flipbook | ~$3 per skill | most realistic; paid — ask first |
   CPUParticles3D if GPU particles misbehave in the web export. **Gate 3:** owner picks the way per effect family.
   **Attack-kind recipe (owner D1 set 411e; worked for lightning 411d + fire 411e; details claude/preview-set411/notes.md):** one kind at a time, sample folder only.
   ① Reference first: cut the clip picture by picture, hit = 0, list what is on screen + mean brightness per moment. The clip has no such kind → ask the owner (own recording / web clip watched in the pane, no download). Reference pictures never enter the repo or the game. A clip is too fast or shows no such spell → read the demo's own effect files (layers + colours over life): art-look-ref.md "§4.5 Effect files" (set 411zc F1).
   ② Table reference against ours → the owner picks shape + scene colour. ③ Build by code from seed + time only: drawing in its own `afx_<kind>.gd`, shared time / run / dark / limits stay in attack_fx.gd. Fixed by the owner: strength = the attacker's form (1 / 2 / 3) for every attack · light centre on the MIDDLE of the body · dark scene by form (none / half / full) in the tribe's colour · attacker runs in, thin dust on the way back · numbers only on a hit · x4 = form 1 for all, x8 up none, at most 2 big at once.
   ④ Shots of the 3 forms at the same moments + a zoom sheet; look for cut-off tops, flat feet, rows of equal shapes, blobs without inner structure, rings in the middle of a burst. ⑤ An approved kind must stay the same: compare its quads + colours old against new in ONE run (files/same411.gd), not pixels. ⑥ Real fight: x1 alone for frame time; x2 x4 x8, six of the kind at form 3, two kinds mixed = side by side; note the share of time the scene is dark. ⑦ **The whole kind, not only the ordered form (owner set 411zzd: "คุณดูไม่ละเอียดเลย"):** a new look for one part leaves its neighbours old. Before a round is shown, go through caster · way · hit 1 / 2 / 3 · the moment the status hurts · ground mark · number · hub clip, for fire AND lightning, and tell the owner which still have the old look or differ from the sister kind.
   ⑧ **Small moments stay small (owner set 411zzd: "มันดูเวอรไปทุกอันเลย"):** a status hurt, a tick or a buff comes many times in a fight: start clearly weaker than the hit of form 1 (the creature stays readable, no star or flash over its middle, few and small squares), show it at true game size too, and offer weaker steps, not more elements.
   **Budget per effect (set 368b 4b — idea from Donchitos CCGS technical-artist + perf-profile, MIT):** each effect family gets a budget before it is built — particles alive, extra lights (OmniLights during the flash), screen area covered by see-through layers (overdraw), texture size, and its share of frame time on the phone-class target. The numbers are proposed in the plan and stay (ค่าเสนอ) until the owner OKs them and step 6 measures them (Godot `Performance` monitors: frame time, draw calls, objects). An effect with no budget set is `ไม่ได้ตรวจ` at step 6, never "fine" (claude/workflow/replies.md "Check results"). Over budget → name the cut and the budget it serves: fewer particles / lower emit rate when many units act or the camera is far · lower particle cap · smaller or shared (atlas) texture · less screen-filling transparency · shorter or fewer light flashes. Say when a cut helps one budget and hurts another (one big texture = fewer draw calls but more memory).
6. **Check on real targets.** Stills at 1366×768 · 844×390 · 667×375 (ui-work 4e) + the web export in Chromium + frame time on a phone-class device. Report per §1 item: pass / gap / next fix. Below 30 fps on the phone → cut effects in this order: SSAO, shadow size, glow, blur quality.
7. **Record + merge.** Assets added → `art/PROVENANCE.csv` row (id · tool · prompt · date · model · human-edit · licence) and credits where the licence asks. Then `merge-code` (setup → gate; Godot tests must still pass). Relay line says `art: stills 3 sizes ✓ · web export ✓ · provenance ✓`.

## 5. Do / Don't
Do: mock-up and camera before assets · one finished sample (1 unit + arena + light + post) before scaling up · one texel density and one palette file · a light flash with every effect · CC0 or own-made assets first · measure frame time after each added effect.
Don't: change renderer · use DOF/volumetric nodes (silently ignored in Compatibility) · linear filter or mipmaps on pixel art · alpha-blend many overlapping sprites · bake glow or shadows into sprites (code does it, art-style §1) · blur so hard that unit pixels stop reading on a phone · add any outside asset, addon, shader or font without source + licence + the owner's OK (HARD RULE 9 ②) · ship raw AI output · let art code touch core scripts or battle results.

## 6. Trade-offs to tell the owner when asked
→ claude/workflow/art-look-ref.md (moved set 220 E1).

## 7. Sources (read 11 Nov 2026)
→ claude/workflow/art-look-ref.md (moved set 220 E1).

## 8. Look samples (set 219 E1 — set 217 ran 20+ arena rounds under ui-preview and never opened this skill)
- Arena / battle-scene look samples start HERE: conflict check against art-style.md (§8 camera angle) at the first round, not at ทำจริง.
- Mechanics = skill ui-preview steps 1–6c (scratch copy or sample branch mode, patch scripts, notes.md, Rebuild line); 3D props = skill asset-3d.
- **Before a picture or clip goes to the owner: the four points + their one line, skill ui-preview 5d (owner set 419 E1)**; "ครบ" = the list in §4 step 5 ⑦, "อ่านออก" also at x4.
- No per-round design-critique / tell count (those are for screen UI); instead run the §1 checklist once per phase and record it in notes.md.
- **New effect shape = references + timing first (owner set 411zzb):** before drawing, study MOVING references picture by picture, write a table (length of each beat, how long one shape stays, thickness, how it dies), show it beside ours; then draw, and judge a strip of every picture, not picked stills.
- **Spike note (set 368b 3d — idea from Donchitos CCGS prototype spike mode + prototyper, MIT; the full statement, ui-preview points here):** when a sample series tests a QUESTION rather than the owner's layout ("can god rays run on the web Compatibility renderer?", "does a flipbook read at 667×375?"), write before the first round in the sample's notes.md: ① the question in one sentence (`Can we <X> using <Y>?`) · ② scope ≤ 3 bullets · ③ a cap the owner OKs (rounds or one chat). It ends with one answer to the question: **PROCEED** (it works — usable when the owner orders the real build) · **PIVOT** (try another way, name it) · **KILL** (drop it, say why) · **ไม่ได้ตรวจ** (nobody judged it yet, e.g. the owner has not looked). The answer is a note, never a ทำจริง / port offer (owner rules: no ทำจริง prompt in samples, no port-carry offer). Cap reached without an answer → stop and say so; the question was too big or wrong. The answer goes in notes.md + the set's Relay line.

- **Outside references (set 221):** blur/bloom/fog/grade/shadow/web ideas from other HD-style projects + player complaints → claude/workflow/art-look-ref.md §9; read it at the start of each gaps phase.

### 8b. Camera / formation / far-layer lessons (set 217 R5–R14 + P1, moved from ui-preview §8 set 219 E1)
→ claude/workflow/art-look-ref.md (moved set 220 E1).

### 8c. Arena sample shots on the owner's PC (set 226, owner A2 — 7 rounds, 2 traps) — old s226 harness, superseded by the v47 copy / r38 port
→ Moved to `claude/workflow/art-look-ref.md` (same heading; set 340 F — read it only when this route/step is used).

### 8d. Drop any picture into the arena + set fixes (set 229, owner A2 — 15+ shots in one chat) — old s226 harness, superseded by the v47 copy / r38 port
→ Moved to `claude/workflow/art-look-ref.md` (same heading; set 340 F — read it only when this route/step is used).

### 8e. Grass + flower patches from owner Gemini sheets (set 231, owner A2 — FF Re-style flat patches)
→ Moved to `claude/workflow/art-look-ref.md` (same heading; set 250 K1 — read it only when this route/step is used).

### 8f. Terrain, sea, waterfall rounds (set 233, owner A2 — 8 rounds, 3 lessons)
→ Moved to `claude/workflow/art-look-ref.md` (same heading; set 250 K1 — read it only when this route/step is used).

### 8g. Bake an arena into the editable scene + view check (sets 236–237, owner A2 — done 4×)
→ Moved to `claude/workflow/art-look-ref.md` (same heading; set 250 K1 — read it only when this route/step is used).

### 8h. Background sample loop: switches → clip → WebP → live Godot window (set 239, owner A2 — 13 rounds in one chat)
→ Moved to `claude/workflow/art-look-ref.md` (same heading; set 250 K1 — read it only when this route/step is used).
