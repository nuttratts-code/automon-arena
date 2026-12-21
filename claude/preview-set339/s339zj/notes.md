# set 339zj (21 Dec 2026, PC) — F1 batch round 1: battle-screen frames with the 339zi plate recipe (samples only, s342h/g untouched)
Owner's paste-message: A1 (lone ✕ = something to press → gold) · B1 (tribe strip gold) · C1 (detail panel keeps rarity colour like a card) · D1 (battle frames first: result chips, clock, tap box; then old popups). Rule R: something to press = gold, nothing = silver.
Questions this chat: E result card in the new gold recipe? · F soft shadow under the battle plates? · G battle buttons (team cards, enemy-food plate, replay/details) in the new gold recipe? · H tribe strip this round? → owner answered all four "ลองทำมาดูหน่อย" (show me) → E, F, G drawn as variants; H moved to round 2 (prep screen, other drawing code; chat size).
## How it is made (runtime only, no game file touched)
- s339zj_shot.gd: the battle plates come from plate_bake.gd's cache (key = parts|tw|th|margin|cs, tw/th = UI size × 4.5). Pass 1 prints every key with a class (clock + result chips by node size = silver · ResCard = gold card · other m338_info = tap console, silver · other m338_lock = gold button: team cards 76×26 UI, enemy-food plate, replay/details · fight_btn kept). Pass 2 swaps the cached textures: key (solid magenta/cyan, for the shadow masks) · a · b.
- s339zj_sheet.py bake: plate() from s339zb/s339zc at 4.5 texture px per UI (= 2.04 × the 1920 size, mipmaps), silver = DS['tip'] (lives popup, line 1.6), gold = DS['win'] (give-up window, line 2.2). Cut by plate height at 1920: > 300 px → 24 · > 100 → 17 · else 15 (window / lives / message). Inner shade width ≤ 20 % of the height. Result chips: every layout size of them (th 140) baked silver.
- Shadow (B + เงานุ่ม): PIL, from the key shot: each plate's own alpha, shadow lives popup (3,8,20,.62) for silver, window (0,16,38,.75) for the result card, message (0,5,14,.6) for gold buttons; never drawn on a plate. Plates inside the result card get none (they sit on the card).
## Sheets (1920 unless named; rows: now · A = only the 3 silver pieces, card/buttons old gold (E2 G1) · B = all new (E1 G2) · B + shadow (F1))
s339zj-1-result (TH) · -2-top clock + enemy food ×1.6 TH/EN · -3-tap console + team cards · -4-result-en · -5-1600 · -6-1600-zoom (B, ×1.5) · zoom / zoom-btn / zoom-tap ×3 (now vs B).
## Checks
4 runs (1920 + 1600, TH + EN) DONE, 0 SCRIPT ERROR · ×3 zoom at 1920: lines even, cuts clean, text sharp ✓ · **1600: the silver line on the chips and the gold line on small buttons almost vanish** (1.6 px at 1920 → 1.3 px, lit only at the top-left by the fade recipe) — told to the owner, not fixed (agreed recipe). · tells 1 (thin line too faint on small plates) · design-critique ไม่ได้ตรวจ · phone sizes ไม่ได้ตรวจ · EN result texts partly Thai (sample EN partial since set 347).
## Rebuild
Godot console exe, `--path s342h/g --resolution <WxH> -s s339zj_shot.gd -- <root>/<WxH> <th|en>` (pass 1 at 1920, log → <root>/r-1920-<lang>.log) → `PS339=<preview-set339> python s339zj_sheet.py <root> <s342h/g> <out> bake` → pass 2 for 1920 + 1600 × th + en → same with `sheet`.
## Owner's picks after r1 (21 Dec)
E + G = **B** (result card + every battle button in the new gold recipe) · F = **shadow on** · L = **L1** small plates lit all the way round.
## r1b: L1 drawn
- Small plates (height ≤ 100 px at 1920: chips, clock, enemy-food plate, team cards, replay/details) get dim = dim + (lit − dim) × 0.8 (env EVEN=0.8 in s339zj_sheet.py bake); line width unchanged; console + result card keep the fade recipe.
- Sheets (rows: r1 B + shadow · L1 + shadow): s339zj-r2-result-1600 (TH) · -r2-result-1920 (EN) · -r2-top (1600 TH/EN ×1.6) · -r2-tap-1600 · -r2-zoom-1600 ×2. Round-1 B shots kept as *-b0.png in the scratch root for the compare.
- Checks: 4 runs DONE, 0 SCRIPT ERROR · ×2 at 1600: silver ring on chips + clock and gold ring on buttons now read all round, cuts clean, text sharp ✓ · phone sizes ไม่ได้ตรวจ · design-critique ไม่ได้ตรวจ.
- Rebuild r1b: as r1, then bake with `EVEN=0.8`, pass 2 again, `L1=1 … sheet`.
## Next (339zj round 2, next chat)
Owner looks at L1 (OK or fix) → tribe strip (B1 gold, prep screen: find how it is drawn first) + old popups (A1: lone ✕ = gold) in the same recipe, L1 for small plates. Rule R + L1 → claude/ui-patterns.md at the port; no port until the owner orders it.
