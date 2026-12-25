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

## Next
1. **B1 docs (decided, not started; docs only → main):** GPT out as a tool, history stays. CLAUDE.md topic row "Ideas" · claude/workflow/chatgpt.md (mark retired; keep the piece recipes, they hold
   for Gemini) · workflow/gemini.md · workflow.md:19 · instructions.md:3,31 · skills rule-change step 4 + ui-patterns:12 · ui-patterns.md H9 = history, stays · security.md:14 (shipped pieces) stays.
   Hub button "ร่างด้วย GPT" (tools/asset-hub) = code → own branch + gate, waiting job; security.md:18 changes with it.
2. Owner picks: code / Gemini / a mix; edits to numbers (which hits get one). Then fix, PROVENANCE row if Gemini.
3. After the look is OK: next kind (fire / steel / wind / spirit / fiend), one at a time, same parts in other colours + timing.
Security: no outside asset, no secret; clip frames of the reference are NOT in the repo.
