# set 339z (21 Dec 2026, PC) — shop, one spot at a time, outside samples only (no port, s342h/g files untouched)
Continues ../s339y/notes.md (spot 1 odds strip = A, spot 2 shield on the cards = A).

## Spot 2b — left tribe column with shield A
Recipe found: the game's tribe_emb_steel_0..3 = `emblem()` of ../s339k_emb_border.py with line 0.55 and the OLD glyphs of gui327 (data/ui_shop/glyphol_*.png) → 0 difference on all 4 tiers (fire checked too: 0). With the game's newer glyphs (rounded redraw, set 339s) it does not match: the column was never re-baked after 339s, for all 6 tribes (tiny difference: softer corners).
Bake: `python s339z_emb.py <gui327> <s342h/g> ../s339y/shield/glyphol_A.png emb` → emb/tribe_emb_steel_{0..3}_A.png (90 px, same plate, only the glyph changes).
Shots: `s339z_tribes.gd.txt` (rename to .gd outside the repo) swaps the texture at run time, all 4 tiers, column closed + open, 1920 + 1600; tribe counts are fed by hand. Sheet: `s339z_sheet.py`.
Seen: position and size unchanged (RECT same) · white band reads on off / bronze / gold; on silver the white sits on light grey, only the dark outline separates it (same for the fire icon there).
critique ✓ (inline) · tell count unchanged.
Owner pick: **A** (21 Dec).

## Spot 3 — Fight button + warning (sample shown, waiting)
Cause of the clash: Swords box is fixed at x 40.18–69.94 u, FightTitle is centred on its own point (x 97.4 u), so a longer text grows left into the swords. Gap box to text (u): เริ่มสู้ 8.8 · สู้บอส 5.8 · ยืนยันสู้ 0.3 · EN Fight 6.8 · Confirm −5.2 · Fight boss −14.7.
A = swords + 8.8 u gap + title centred as ONE group in the 154 u button (gap = today's gap of เริ่มสู้; that text moves 2 u left). B = swords fixed per language where "confirm" puts them; short texts then sit left of the middle, and EN "Fight boss" touches the frame.
Warning: _place_fight_warn divides by the button's modulate, but a top_level label does not inherit it → overflow label x1.8 brighter. Sample: both labels Color(1,1,1,1/0.7) = the empty-board label exactly as today (max diff 0 at 1920 + 1600; overflow plate now (28,42,51) = the same, was (56,80,93)).
EN: ui_en.json has only fight_warn_empty; fight / fight_boss / fight_confirm fall back to Thai, FIGHT_WARN_XS is a Thai constant in prep.gd → at the build make it a ui_text key. EN texts in the sample (proposed): Fight · Fight boss · Confirm · "Move the extra unit first". "Boss" state = text only, no real boss round played.
Files: `s339z_fight.gd.txt` (runs both sizes at once with `run_fight.sh <work dir>`, ~16 s), sheet `s339z_fight_sheet.py`.
critique ✓ (inline) · only move + colour, tell count unchanged.
Owner pick (21 Dec): **A1** group centred · **B1** EN texts as proposed. NEW order: empty board = no standing label, button keeps full colour (replaces s339x F1 + the 0.7 fade); the warning shows only when Fight is pressed on an empty board.

## Spot 3b — empty board, new order (before-press part = owner order; D1 / D2 on hold, see Next)
Before the press: no label, button full colour, "เริ่มสู้". First press today (app.gd _on_fight): red bar m_empty over the whole width + "ยืนยันสู้"; second press fights. Two presses stay.
D1 = that red bar, nothing new · D2 = the small label above the button, shown only after the press, no red bar (PIL paste). Sheet s339z-3-empty-sheet.png (`mk_empty.py _on_fight` → s339z_empty.gd.txt, `s339z_empty_sheet.py`).
m_empty has no EN text (falls back to Thai); needed for D1. The overflow label (grey button) stays as picked: same dark look as the old empty-board label.
At the port: remove empty_on + the 0.7 modulate in prep.gd (s339x F1), warning = the new popup.

## Next (round 339za, new chat): ONE popup design for the whole game
Owner (21 Dec), instead of picking D1 / D2: "ออกแบบ popup ใหม่หน่อย เรามีหลากหลายมาก จะได้เลือกใช้แค่อย่างเดียว". NOT started. D1 / D2 on hold: the empty-board warning uses the new popup (order 3b stays: warn only on press, button full colour).
1. Inventory first (s342h/g, read only): list every kind on one sheet from real shots. Known: red bar push_msgs / say_err (app.gd, full width under the shop, errors + maybe ok messages) · small dark label over Fight (fight_warn, overflow) + "ช่องพัก" · rest not listed yet (hover tips, tribe popup, menu / give-up dialog, buy / sell notes…).
2. Ask before drawing (set 299): which kinds count as "popup" — short messages only (recommended), or also tips and confirm dialogs · where it appears (one fixed place / near what was pressed) · does the overflow label over the grey button follow too.
3. ui-patterns "Before drawing" → 2–3 PIL variants on a fresh shot, main shape = 2 cut corners, painted plate, TH + EN, 1920 + 1600.
Later shop spots: lives number near the first bench card · battle result button corners (../s339x/notes.md).
