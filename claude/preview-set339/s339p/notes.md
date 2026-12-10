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

## Owner: press look OK. Next topic = Lock button (owner: "wrong in many places" + how to show locked cards)
- Probe s342h/g/tools/card3d_test/s339p_lock.gd <out> (1600×900, seed 4242, gold 30, free 0): start → lock all → reroll → buy locked slot 0 → press lock again → lock slot 1 only. Sheet s339p-lock-states.png (start · all locked · one locked).
- **L1** locked cards look exactly like unlocked ones (the slot_cell gold ring is hidden under the 3D card) — only the button text changes (ล็อก → ปลดล็อก).
- **L2** all locked + reroll: pays 1 gold, shop unchanged; reroll button stays on → owner **R1**: switch it off (frame dims like gold-short).
- **L3** some cards locked (from the card info) → button still reads ล็อก, nothing tells a lock is on; pressing locks the rest.
- **L4 (owner saw, NOT reproduced):** "after locking, reroll unlocks by itself". Probe (app.do_reroll after _lock_all) kept every lock (state + button text). Cause unknown → find-cause next chat: real mouse play / free reroll path / new round / 3D deal swing making kept cards look new.
- Locked-card look: owner wants research on other games first (G1 padlock + gold rim · G2 chains · G3 lifted + gold band were offered, none picked) → research pass + 2–3 options + PIL mock (ui-preview), then one Gemini/ChatGPT second opinion per CLAUDE.md "Ideas".
