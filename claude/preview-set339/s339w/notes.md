# set 339w (21 Dec 2026, PC) — shop screen audit against ui-patterns V2.12 + first sample round (outside only, s342h/g not edited)

## Audit (shots of s342h/g, 1600x900 + 1920x1061, states: round 1 · mid run · detail panel · tribes open · 0 gold · EN)
Numbers = s339w-0-audit-marked.png. Tells left 4: Fight glow · off state by fading alone · arrow glued to a label · box in box (detail panel).
1 Fight glow edge (DO 39) · 2 cooldown chip r8l · 3 reroll with no gold: only the frame dims, label + icon stay bright · 4 trophy / heart without numbers (U11; a hover tip exists in round_box.gd) · 5 rarity by colour only (uncommon and legendary look alike in deutan / protan sims) · 6 replay icon off is hard to see · 7 empty board: Fight only fades · 8 drag: no bench target frame, middle of the bench refused, column labels over chips, message bar over the tribe strip (U1 U7 U8, 13 Dec shots) · 9 detail panel lower half empty (U14) · 10 "ติดตัว →", "หน้า →" · 11 open tribe rows: grey names on grass · 12 later: EN texts (port), รูน/อาหาร (set 346), rune stats in the shop (U5), drag stuck (parked).
**Correction to 7:** Fight on an empty board is not disabled: the first press shows m_empty ("บอร์ดว่าง จะแพ้ทันที · กดอีกครั้งเพื่อยืนยัน"), the second press fights.
Not checked: phone sizes · hover / pressed looks · flash rate · real drags. design-critique plugin missing → ui.md + ui-patterns.

## Owner picks (21 Dec)
A1 glow off on both screens (shop + battle result use the same fight_btn.png) · **B1 r8l cooldown chip PASSED** · C1 off-state buttons (3 + 7) · D1 numbers on trophy / heart (keeps the 339p water fill). Not picked = left as is: 5 6 8 9 10 11.

## Round 1 samples (s339w-1-options.png) — waiting for the owner
- E Fight: E1 matte line (#3e7c94), no glow · E2 no inner line. Gold frame untouched, made from the painted piece (fight_plate.py).
- F empty board: F1 fade as now + label above (fight_warn, 8 px gap, words from m_empty) · F2 grey look of 342zf + label. Button stays pressable in both.
- G numbers: G1 on the icon · G2 right of the icon, on the icons' middle line, gap = round_box gap · G3 under the icon with the maximum.
- H reroll without gold: label, coin and icon x0.62 like the frame; the red price stays.
- Claude's picks: E1 F1 G2. Zoom checked x4 at 1920: line even on all sides. critique ✓ (inline) · battle result plate not shot yet.
Rebuild: `python -I fight_plate.py <s342h/g>/data/ui_shop/fight_btn.png <out>` → `<godot console> --path <s342h/g> --resolution 1600x900 -s <abs path>/s339_mock.gd -- <out> <plates dir>` (runtime only, writes no sample file).

## Owner picks round 1 (21 Dec): "แก้ตามที่แนะนำ" = E1 + F1 + G2 + H → build in s342h/g (NOT started: chat at 259k)
Next chat, run straight (the owner already said yes to editing the sample; still ask if something new is unclear):
1. Backup first: copy the files to change into `automon-scratch/s342h/bak339w/` (data/ui_shop/fight_btn.png, scenes/prep_layout.tscn if touched, scripts/ui/prep.gd, scripts/ui/round_box.gd, data/ui_th.json + ui_en.json if a key is added). The owner's editor is open on this folder: tell them to press F5 / reload the scene.
2. E1: replace data/ui_shop/fight_btn.png with fight_F1.png (this folder; same size 653x300, frame untouched) → headless import. Used by prep_layout Tray/Fight/Frame AND battle.gd / plate_bake.gd (owner A1 = both screens) → shoot the battle result plate, it is baked at another size (not seen yet).
3. F1: prep.gd ~1554-1572: board empty (`entries.is_empty()`) and not xs_on → fight_warn visible with the text "บอร์ดว่าง จะแพ้ทันที" (TH + EN key), `_place_fight_warn()`; the xs text wins when both apply; fade 0.7 and the two-press confirm stay as they are.
4. G2: round_box.gd `_layout()`: number labels right of Wins and Lives (Mitr as RoundNum, size 18, x = icon right + 2, vertically on the icons' middle line; Div2 = number right edge + gap; Lives after it with the same offset as now). Text = wins / lives. Keep water fill + hover tip. Check 2 digits and a full bench (5 cards) at 1600 + 1920.
5. H: prep.gd ~1519: whenever btn_reroll is disabled → Row/Name, Row/Coin, RerollIcon modulate x0.62 (= nine_frame disabled_tint), back to white when on; RerollCost keeps the red price rule.
6. Checks: shots 1600 + 1920 (round 1, mid run, 0 gold, all locked, overflow slot, battle result, EN) · x3 zoom of each new part in normal / hover / pressed / off · shop taptest 30/30 + battle btap 60/60 · diff saved here · notes + Relay.
