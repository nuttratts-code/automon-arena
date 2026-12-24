# set 407 round 16: build plan + code map (407k, 24 Dec) · NO sample file changed yet · read this instead of the three code files

407k used its whole chat on reading (242k tokens): notes, pictures, mock scripts, code. Everything needed is below, so 407l opens only the lines it changes.
Owner's answers so far: **W1** states scroll like the food list · **X1** fix only what the new build causes, report older bugs first · **Y1** more than 4 chips = 4 + "+N" · **A1** Sonnet helper for the code reading (done, map below) · **B1** Claude drafts the English words, the owner gets a Thai / English list at the end. Sample only, no port, no game values, Godot opened for the owner at the end.

Paths: G = D:/GitHub/automon-scratch/s339zzf/g · DP = G/scripts/ui/detail_panel.gd · BT = battle_team.gd · BB = scripts/ui/battle.gd · BV = battle_view.gd. Helpers: s339zzf/run.sh (shots), click.sh (mouse test), patch pattern = s406/p18.py (each file patched from its own *.bak-s407 copy, made on the first run).
Units: 1 UI = px_s = root height / 480 = 2.2104 screen px at 1920x1061. px below = screen px at 1920x1061; in code px / 2.2104 = UI.

## Step 1 · p19a: marks on the field (BT, BV, BB)
1. Off: team cards + console. In `_draw` (BT 262-291) stop after the `_feet_bars` loop (no `_layout4`, `_console4`), `_rects` stays empty, `_con_r = Rect2()` (else it swallows taps, 806). `cards_top()` (945, used by BV 233) → `size.y`. Leave the unused functions in the file (`_sym299`, `_area299` = the owner's look, do NOT delete). `icon_tex` stays (battle_icon.gd uses it).
2. Bars up: `low.y + 4.0` → `low.y - HP_H` in `_bar_rect` (202) and `_feet_bars` (456) · BV 198 `R8J_BAR` 4 + 6 → -3 + 6.
3. Stat tags, `_place_chips` (147-182): rows by `SC.chip_rows` (4 per row, first row at the bar, 5+ above), each row centred, step = CHIP_H + 1.
4. New layer `_mk_layer` (Control, LINEAR_WITH_MIPMAPS) after `_chip_layer`, draws per unit:
   - box = used rect of ALL idle frames together (cache per texture + flip), projected as `_box()` at the end of shot407l.gd does it. Own: back edge = left, foe: mirrored, right.
   - symbol cell 20 px, its near edge 2 px from the box edge, wholly outside (own x = left - 22), digits start at the box edge, mono size 9 UI (mock 19 px = 8.6, whole sizes only: 9 = 19.9 px, told), line centre = y0 + 11 + 24 * k, burn above shock. Colours burn (255,128,96), shock (255,216,74). Foe: number first, symbol at the outer end.
   - chips 20 px, pitch 21, y = y0 + 1 + 24 * number of mark lines, x = own left - 22 + 4 + k * 21 (chip edge = flame edge), foe mirrored from the outer end inwards. Plate cut 3 px, buff (47,109,181), debuff (184,52,58), icon `n_<icon>` + `n_plus`; stun keeps the time veil of `_effect_chip`. More than 4 = 4 chips + "+N".
   - y0 = box top - max(0, end + 1 - top of the UPPER tag row), end = y0 + 24 * lines + 22 with chips · near line (v.lane 1): y0 = max(red line, that), red line = far line's foot line + 19 px (foot line = `stage.on_screen(slot_pos(s,0,0) + (0, _shadow_lift, 0.40)).y`, as BV 231).
   - one outline, 1 px (5,8,10), on symbol, digits, chips, shield, shield number (E1).
5. Shield: replaces the `_arm299` block in `_draw_icons` (712-726). Same shield place; text by character, mono 8: characters 1-3 centred on the visible shield as one group, character 4 goes on to the right, the dot's cell = 5 px. 7 / 70 / 125 / 1.2K / 12K (`short_num` unchanged).
6. RuneMark label out of BB `_place_runes` (617-637), `slot_runes` stays.
7. T1: one ShaderMaterial on BT's layers (`use_parent_material` on every child chip): discard where FRAGCOORD lies inside the open panel's rect. Creatures stay faint under the panel.

## Step 2 · p19b: the panel (DP), shop + fight
1. Everything between fill and frame hangs on one kept Node2D `_up` at -round(8.143 * px_s) / px_s (18 px at 1061). `_keep` (card) becomes its child: `open` / `close` / `_build` loops clean `_up` too, `_at(self, …)` and `add_child` of content go to `_up` (not fill, frame, badge), also `_stat_box` (get_children / move_child), `_switch_vl` (sk parent), `_card_i` / `_card_refill` (`_keep.get_parent() == self`), `_tab_stars`, `_hold`, `_tribe_line`. A smaller `_top` is wrong (numbers 20 px, icons 18).
2. Skill box: worn-food box (620-639) goes, `rtop` always H - 3, `sk_bot` + the lift, so the box is 18 px taller and its bottom stays. `_fit`: 44 px less room when a corner button stands there.
3. Food button: lower left, 8 px from both edges, 32 px high, 72 wide, cut 7 px, fill (26,44,60,245), gold line 2 px, cloche ui_shop/s347/rune.png 26 px + count; open = 34 wide, arrow back. List = window x + 14, y + 10, to 46 px above the box's bottom (189 px), 171 px when it scrolls; row = picture 32 px, name 18 px, text 17 px wrapped (22 px per line), gap 7; scroll bar 4 px gold. Draw it with TextParagraph in one clip_contents Control: wheel + drag. The same list control shows the states.
   Data: `app.runes_on(u)` gives names only → new `app.foods_on(u)` = [[id, name]]; text `TH.labels()["runeDesc"][id]`, picture `TH.art("rune", key)` (D1-6 / F1-6 = first letter; popups.gd 194-197).
4. `_val`: bonus colour by good / bad: cooldown + = red, every other - = red (255,112,112), else BONUS green.
5. Fight mode = a second DP instance made in BB, between `_team` and `result_box`. Its rect: remember the shop's `_panel_rect()` per window size while the shop stands still (`_show_battle`, app.gd 816, before the move), foe = mirrored at the screen's middle; no `_hud_off`; `_card_size` needs visible shop cards → remember it too.
   - `_on_tab` is hard-wired to prep.card (981) → own path in a fight.
   - page 1: HP + shield + cooldown in the place of the tabs (vitals: text 18 px on y + 9, bars 8 px at y + 25, two halves with 20 px between; HP green / orange <= 30 %, shield part white, cooldown blue own / red foe; exact code = `vitals` in mock407c.py 62-70), skill, corner lower right 112 px (flame, bolt, first chip, arrow; no chips = 88 px; dim when nothing is on).
   - page 2: tabs back, states one per line, 32 px apart: "โดนดาเมจ N / วิ", "โดนดาเมจไม่สนเกราะ N", then the full sentences of BUFF_KEYS / DEBUFF_KEYS (BT 548-552); corner = arrow back 34 px. Another star or nothing on the unit = that star's skill.
   - fallen: "HP 0/max" + "ล้มแล้ว", empty bars, card picture x (82,82,92)/255. Foes have no food button.
   - values now = v.stat against `T.unit_of` at the unit's level, bonus = difference; another star = base + perm (own units: snapshot of P.board perm at the start).
   - `_sil` false for the unit's own level in a fight (form 3 not unlocked must not be black).
   - boss: no star tabs → HP + cooldown stay on both pages; needs {b, k} → pass rb from the two `_show_battle` calls (app.gd 788, 974).
   - food ids: `_rn_battle` (app.gd 798-814) drops them → keep a second dictionary "side:row:lane" → [[id, name]].
   - refresh: vitals every frame, cells / list every 150 ms and only when changed (`_kb` has no live values).
   - numbers wider than a cell (LONG = 999 +999): smaller font, then `short_num`, fight only (older in the shop = report).
6. Opening: BB `_process` follows `_team.picked`; `_input` of BT must ignore taps inside the fight panel's rect; `show_result` → `unpick()` (today a tap on the result card still reaches the board, `_over_layer` does not know it).
7. Texts: new keys in ui_th / ui_en: fallen, burn / shock line, the 10 buff / debuff sentences, stun, "/ วิ". `TH.ui_text(key, {…})`, `t_sec` exists.

## Step 3 · test (notes.md "Round 16")
Level A, measured with maxscan407.gd (4 whole bot runs with food, 60 fights, up to round 20; a small sample, NOT the true ceiling; both sides and bosses together, only the max HP is split): own max HP 1,596 (match start) · attack 1,801 · multi 7 · burn on a unit 32 · shock on a unit 13,419 · shock per hit 13,268 · armour per hit 60 · armour gained at once 372 · heal per hit 20 · cooldown 3.42 s, boss 60 s · boss max HP 1,000,000,000 (!) · hitAmp 35 %, burnAmp 30 %, armorAmp 20 % · at most 2 states on one unit. Not seen at all: healAmp, cdAmp, healToAtk, the three "taken" debuffs. Foods per creature: not counted (the script's counter read 0 = broken).
Level B: 999,999 everywhere, 13 states, all 12 units, as in notes.md.
Older things seen on the way (report, do not fix, X1): many foods make the shop's skill box negative in height (goes away with step 2) · `px_s` is wrong on short windows (app.gd 1134-1142 switches to 854x400) · `_sort_units` clears `_mx0` at a summon, so the black "max HP lost" part of the bar vanishes · empty ground clears `_team.picked` but not `view.picked`.
