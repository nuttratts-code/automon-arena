# Idle timing + body size reference (set 259, 20 Nov) — REFERENCE ONLY

Source: measured from the PMD Sprite Collab idle sheets in `automon-scratch/pmd-ref` (PC-local, CC BY-NC + another company's IP).
Only numbers are kept here; no frame, picture or name from that set is copied (REFERENCE-ONLY.txt). Not a rule, not (ค่าเสนอ) values — a yardstick for owner decisions (art-style V2.5 "ท่ายืน", chibi tone vs V2.5).

Method (script in the chat scratchpad, re-runnable): 978 top-level species folders, `Idle` anim of AnimData.xml; durations are 60 fps ticks (1 tick = 16.7 ms); body box = union of opaque pixels over all idle frames of the side-facing row (row 2). Size class = the set's own `ShadowSize` (0 small · 1 medium · 2 large). Shape = body box height/width: tall ≥ 1.25 · wide ≤ 0.8 · round between. Values = median (p25–p75).
Limits: no species data in the clone → flyers / four-legged / two-legged cannot be told apart; "feet lift" counts hops and floaters together.

## 1. Idle timing by shape and size

| group | n | frames | most common frame counts | loop ms | ms per frame | long first hold | feet lift ≥ 3 px | bob px |
|---|---|---|---|---|---|---|---|---|
| all | 978 | 6 (4–8) | 4 ×270 · 6 ×138 · 8 ×125 | 1067 (833–1333) | 178 (133–272) | 59% | 38% | 2 (1–4) |
| round | 492 | 5 (4–8) | 4 · 6 · 2 | 1067 (833–1333) | 187 (136–300) | 60% | 31% | 2 (1–4) |
| tall | 365 | 6 (4–8) | 4 · 6 · 8 | 1000 (800–1233) | 164 (129–225) | 58% | 55% | 3 (1–4) |
| wide | 121 | 4 (3–8) | 4 · 2 · 14 | 1233 (933–1500) | 217 (137–317) | 57% | 16% | 1 (1–3) |
| small | 84 | 6.5 (4–8) | 8 · 4 · 6 | 933 (800–1200) | 153 (129–200) | 40% | 59% | 3 (2–4) |
| medium | 700 | 5 (4–8) | 4 · 6 · 8 | 1017 (817–1333) | 175 (133–278) | 61% | 39% | 2 (1–4) |
| large | 194 | 6 (4–8) | 4 · 6 · 2 | 1216 (950–1667) | 200 (136–329) | 61% | 28% | 2 (1–4) |

- "Long first hold" = one frame lasts ≥ 2.5× the others (rest pose held, then a quick breath/blink). Most common tick values: 2, 8, 4, 6, 10, 12, 40 → frames are uneven, not one fixed ms.
- Trend: small = more frames, faster loop (~0.9 s), bigger bob; large/wide = fewer frames, slower loop (~1.2 s), body barely moves (1–2 px).
- Ours today (set 258 idle preview): 8 frames × 150 ms = 1200 ms loop, even timing → inside the range (frames upper quartile, loop median-to-large); the set uses uneven holds where ours is even.

## 2. Body size small / medium / large (side view, art pixels)

| size | n | body height | body width | at ×5 on screen (height) |
|---|---|---|---|---|
| small | 84 | 22 (20–25) | 17 (14–21) | ~110 px |
| medium | 700 | 26 (23–30) | 22 (19–27) | ~130 px |
| large | 194 | 33 (29–41) | 32 (27–44) | ~165 px (tallest 69 → ~345) |

- Steps are small: large is only ~1.3× medium in height, ~1.5× in width; size reads more from width/bulk than height.
- ×5 = the scale the owner liked in the set 259 chibi look test.

## 3. Battle motion timing (set 298, owner D1 — numbers for the r38 port, not applied yet)

Same source, `AnimData.xml` of every species (all animations are listed there even though only Idle sheets were cloned; 60 fps ticks). Median (p25–p75), n ≈ 970 unless noted.

| anim | frames | whole move ms | beats (ms from start) |
|---|---|---|---|
| Attack (melee) | 11 (10–14) | 400 (350–467) | rush 33 · hit 133 (117–183) · return 233 (200–267) |
| Strike (n 149) | 11 | 433 | rush 50 · hit 150 · return 233 |
| Shoot | 12 | 450 | release 67 (33–133) · return 217 |
| Charge | 10 | 333 | hit 167 · return 300 |
| Hurt | 2 | 167 | — |
| Faint (n 206) | 4 | 567 | — |
| Walk | 4 (4–6) | 600 | — |
| Hop | 10 | 400 | land 367 |

- Shape of a hit: a very short wind-up (~33 ms), the strike lands at ~1/3 of the move, a short hold at the target, then a slower way back. The target's hurt reaction (167 ms) starts on the hit beat.
- Port use (owner D1): `_lunge` / stage lunge timing and the hurt flash take these beats when the battle scene is ported (r38). Sample GIFs: `claude/preview-set298/pmd/` (local).
- Idle hold (owner C2, art-style V2.9): the first idle frame lasted 3× the frame ms — **dropped in set 371b (art-style V3.8): every idle frame lasts the same ms.**

## 4. Pixel checker calibration (set 298, owner A + B)

tools/asset-hub/check.js run on frame 1 (side row) of 298 random reference idles vs our 64 starred stills: stray single pixels per 100 body px 4.0 (p90 7.3) vs ours 2.0 · L corners per 100 body px 0.7 (p75 1.3) vs 0.7 · one pure-black outline 99.7 % vs 69 % · edge warn/bad 9 % vs 44 % · colours 11 vs 11 · darkest body shade − outline luminance 0.22 (0.14–0.30) · hue shift between shades 10° (6–14) · hue families 2 (2–3).
→ check.js now warns on strays only above 7.3 / 100 body px, on L corners above 1.3 / 100, and adds `olblack` when the outline is not pure #000000. Single pixels are texture, not a defect.

## 4b. Step check calibration (set 310, owner B2)

`PXC.metrics` (tools/asset-hub/check.js — removed with the set 310 step check in set 312; numbers kept for reference) on frame 1 (side row) of 978 reference idles (one per species folder) vs our 96 starred stills (form 1 + 3). p10 / p50 / p90:
thin1 (1-px strand px per 100 body px) 0 / 0 / 0, p99 1.2 vs ours p90 0.7 · legs (share of bottom-30 % rows with a gap) 0 / 0.2 / 0.75 vs 0.14 / 0.58 / 0.93 · jaggy (run bumps per 100 edge px) 0 / 1.2 / 4.0 vs 0 / 0.9 / 1.8 · merge (smallest middle-L* gap of touching colour families) 3.2 / 17.1 / 41.8 vs 3.8 / 20.0 / 43.8 · pillow (ring vs middle, darkest side) −0.21 / −0.06 / 0.035 vs −0.32 / −0.11 / 0.04 · band (% of ring 2) 0 / 0 / 6.5 vs 0 / 0 / 8.1 · black inside the body (%) 4.3 / 10.5 / 17.4 vs 3.0 / 9.7 / 18.1 · idle volume change over the frames 0.03 (p50) / 0.12 (p90).
→ warn above PMD p90 (thin1 above p99 1.2, since p90 = 0) · merge below p10 3.2 (the fix helper aims for ≥ 8) · volume above 0.12 · legs = info only (a quarter of the reference has no gap). Each new check flags about 10 % of the reference, as set 298. Inner black is normal texture in the reference (median 10 %); HL-1 at 19–23 % is above p90.

