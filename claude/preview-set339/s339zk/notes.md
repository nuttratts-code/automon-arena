# set 339zk (21 Dec 2026, PC) — F1 batch round 2: tribe strip + old popups with the 339zi plate recipe (samples only, s342h/g untouched)
Owner's paste-message: L1 = **OK (A1)** · X1 strip + old popups in one go · B1 = 4 sample popups (scout/diff, runes, log, legend — every old popup shares pop.gd's one frame) · **C2: buttons inside the popups get the new gold too** · D1 soft shadow under popups + strip · E1 strip closed + open. Rule R: something to press = gold (tribe strip B1, popups A1).
## How it is made (runtime only, no game file touched)
- s339zk_shot.gd (copy in s342h/g, file here as .gd.txt): prep screen, same team as 339zj, 3 runes in the bag. States: strip · strip-open · pop-diff · pop-runes · pop-log · pop-legend. Pass 1 prints T lines (kind, UI size, px rect); pass 2 (plates/<lang>/ exists) swaps and shoots `b` (+ `bL` for the strip states).
- Targets: strip = Field/TribeRow/Strip NineFrame → texture = baked plate, mode WHOLE, grow +16 UI each side (baked shadow), StripFill hidden · popup frame = pop._panel → StyleBoxTexture (content margins copied, old StyleBoxFlat shadow gone) · buttons = every visible non-flat Button in the panel (ปิด/Close, rune rows, copy-all) → StyleBoxTexture for normal/hover ×1.12/pressed ×0.9/disabled ×0.6, focus empty.
- s339zk_sheet.py bake: plate() from s339zc/s339zb, all gold = DS['win'] (give-up window line). Cut by height at 1920 as 339zj (> 300 → 24 · > 100 → 17 · else 15). Buttons = L1 (EVEN 0.8) whatever their height (rune rows are 102 px, just over the 100 px line) · frames keep the fade recipe (as the result card) · strip in two variants: ก fade · ข L1.
- Shadow: frame = PIL from the run's px rect, window shadow SH['win'], never on the plate · buttons none (they sit on the frame, as 339zj) · strip = baked INTO its texture with SH['msg'] (pad 16 UI), so it lies under the tribe emblems — a PIL shadow on the shot darkened the emblems' right half (found at ×3, fixed before showing).
## Sheets (1920 unless named; rows now · new)
s339zk-1-strip (closed TH · open TH · open EN; rows now / ก fade + shadow / ข L1 + shadow) · -2-pop-diff · -3-pop-runes · -4-pop-log · -5-pop-legend (TH | EN) · -6-pop-1600 (runes) · -7-zoom ×3 (frame corner, rune row, ปิด) · -8-zoom-1600 ×3 · -9-zoom-strip ×3.
## Checks
4 runs (1920 + 1600, TH + EN) DONE, 0 SCRIPT ERROR, 0 missing plates · ×3 zoom: gold lines even, cuts clean, text sharp ✓ · strip emblems unchanged after the shadow move ✓ · design-critique ไม่ได้ตรวจ · phone sizes ไม่ได้ตรวจ.
## Found, not this round's job (not fixed)
- **The shop card row draws ABOVE the popups** in s342h/g (now and new alike): runes / legend popups lose their top edge + title ("สัญลักษณ์ในเก…"). Not checked in r38port or main.
- EN shots: popup texts and tribe names stay Thai in the sample (sample EN partial since set 347, as 339zj).
- Tribe rows (open strip) keep their own row plates; the open state's rows were not part of B1.
## Rebuild
s339zk_run.sh.txt (paths = this session's scratch): copy s339zk_shot.gd.txt → s342h/g/s339zk_shot.gd · `bash run.sh "" 1920x1080` (pass 1) → `PS339=<preview-set339> python s339zk_sheet.py <root> <s342h/g> <out> bake` → `bash run.sh -2 1920x1080 1600x900` → same python with `sheet`. Note: godot-run.sh appends to an existing log; delete old r-*.log first for a clean rebuild.
## Owner's pick after r1 (21 Dec)
Strip = **ข (L1, lit all round)**. Popups + inner buttons: no remark (chat closed at 204k right after the pick).
Claude's own calls (owner never stated, not asked yet): buttons get L1 whatever their height (rune rows 102 px) · hover ×1.12 / pressed ×0.9 / disabled ×0.6 (not shown in any sheet) · popup frames keep the fade recipe like the result card.
## Next (339zl, next chat)
Owner's word on the popups + inner buttons and the calls above. Open item: shop card row draws above the popups (find-cause on s342h/g first). Rule R + L1 → claude/ui-patterns.md at the port; no port until the owner orders it.
