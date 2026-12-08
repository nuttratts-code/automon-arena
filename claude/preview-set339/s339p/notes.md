# s339p (8 Dec, PC) — button press look + reroll price red when gold is short (sample s342h/g only · r38port untouched · values same · no gate/publish)

## Before (read in code)
- Reroll / Lock / Fight: Button with empty theme styles; the painted frames (nine_frame.gd) only brighten on hover (hover_gain 1.12) and tint 0.62 when disabled → no look at all while held.
- Gold short: reroll button `disabled` (frame tint only); price label stayed gold.

## Owner picks
- **C1** held = sinks 1 UI unit (1.87 px @1600 · 2.25 px @1920, whole unit → stays crisp) + darker (×0.85), release = back · **D1** only Reroll · Lock · Fight · **E1** price red = GF_RED (255,128,112, same as the −gold float) · **F2** button stays off when short (no shake).

## Change (s342h/g/scripts/ui/prep.gd, backup prep.gd.bak-s339p)
- `PRESS_DY`, `PRESS_DIM` consts · `_press_look(b)`: button_down → every child Control (not fight_warn) y += PRESS_DY, modulate ×PRESS_DIM; button_up → back (stored modulate).
- render: `free <= 0 and gold < rerollCost` → RerollCost font_color = GF_RED, else override removed.

## Check (probe s342h/g/tools/card3d_test/s339p_press.gd <out> <tag>, 1600×900 + 1920×1061)
- Sheet s339p-press-sheet.png (×2): normal · held · released · gold 0.
- Held vs normal: 24k / 34k px changed (whole button); released vs normal: max diff 11–12 (6 / 19 px > 8 = arena shimmer) → returns exactly.
- Gold 0: reroll disabled = true, price colour (1.0, 0.502, 0.439).
- Not checked: real mouse press in a live window (signals emitted by the probe).
