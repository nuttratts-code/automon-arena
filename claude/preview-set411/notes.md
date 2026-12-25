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

## Next
1. Owner looks at round 1 → edits (none given yet).
   Claude's own calls the owner has not judged: the speed limits above, max 2 big, small strike on the other targets, colours, dark layer 48 %.
2. D3 second half = one **Gemini** picture call through `agy` (claude/workflow/gemini.md "Making a picture"). **Owner 25 Dec: GPT is cancelled,
   only Gemini is left** — no ChatGPT / Codex call. The owner has seen the brief in chat, no edits to it yet. Brief: own original game, flat black background, no text, no
   creature; ① burst 8 steps (white core, blue rim, spikes) ② ground splash 6 steps ③ 4 bolt shapes top to bottom. Attach round 1 crop. Code keeps:
   dark layer, ring, squares, arcs, shake, timing. Then both versions side by side on the same moments.
3. After the look is OK: next kind (fire / steel / wind / spirit / fiend), one at a time, same parts in other colours + timing.
Security: no outside asset, no secret; clip frames of the reference are NOT in the repo.
