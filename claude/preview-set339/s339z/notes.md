# set 339z (21 Dec 2026, PC) — shop, one spot at a time, outside samples only (no port, s342h/g files untouched)
Continues ../s339y/notes.md (spot 1 odds strip = A, spot 2 shield on the cards = A).

## Spot 2b — left tribe column with shield A
Recipe found: the game's tribe_emb_steel_0..3 = `emblem()` of ../s339k_emb_border.py with line 0.55 and the OLD glyphs of gui327 (data/ui_shop/glyphol_*.png) → 0 difference on all 4 tiers (fire checked too: 0). With the game's newer glyphs (rounded redraw, set 339s) it does not match: the column was never re-baked after 339s, for all 6 tribes (tiny difference: softer corners).
Bake: `python s339z_emb.py <gui327> <s342h/g> ../s339y/shield/glyphol_A.png emb` → emb/tribe_emb_steel_{0..3}_A.png (90 px, same plate, only the glyph changes).
Shots: `s339z_tribes.gd.txt` (rename to .gd outside the repo) swaps the texture at run time, all 4 tiers, column closed + open, 1920 + 1600; tribe counts are fed by hand. Sheet: `s339z_sheet.py`.
Seen: position and size unchanged (RECT same) · white band reads on off / bronze / gold; on silver the white sits on light grey, only the dark outline separates it (same for the fire icon there).
critique ✓ (inline) · tell count unchanged.
Owner pick: waiting.

## Next
1. Fight button + warning — facts in ../s339y/notes.md "Next" 2.
2. Then ask which shop part is next (lives number near the first bench card · battle result button corners).
