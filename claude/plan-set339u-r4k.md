# Plan set 339u-detail r4k — the r4i detail panel becomes the real panel of the s342h SAMPLE game (9 Dec, PC)
Owner 9 Dec: "เอาเข้าไปเลย มันผ่านแล้ว" → picks **H1** = s342h sample game code (editor Play shows it; NOT r38port — port only on owner order) · **I1** = real values where the game has them, hide what Godot lacks (tell the owner which) · **J** = no buy / sell button and no คำศัพท์ link in the panel ("ปุ่มให้เอาออกไปแล้ว ไม่ต้องมี").
Why the owner saw the old panel: editor Play runs `scenes/main.tscn`; the r4i panel only runs via `-s res://tools/card3d_test/s339u4i_panel.gd -- <out> <tag> live` (r4j live mode, built 9 Dec 14:31 by an unrecorded chat; backup automon-scratch/bak339u4j_s339u4i_panel.gd).
Where: automon-scratch/s342h/g only (untracked sample). Repo untouched → no gate. Security: no new asset/package; no player files loaded.

## Facts found (r4k chat)
- Panel code = SceneTree chain s339u2 → s339u3_panel.gd (500 lines: _plate, _lb, _in_plate, _skill_bb, _n, K2 _panel_rect, colours INK/DIM/MUTE/OUTL/P6_FILL, NINE) → s339u4_panel.gd (242: _card_size, _hud_off) → s339u4i_panel.gd (388: _card_i K3 CD chip, _stats, _build_i, _live). Uses SceneTree members (root, process_frame, app, ctl) → must become a Node.
- Game hook: scripts/ui/prep.gd `_refresh_card()` (~line 1040) builds ctx {c, level, perm, paid, shop, gold, …, "rb": app.rune_bonus_at(ref)} → `card.fill(ctx, app.cm)`; `card.visible` drives open/close (lines 716, 1017, 1043, 1088, 1131–1137, 2112, 2149).
- Real values: base = PREP.card_vals(c, level) + T.unit_of(...cdMs); bonus = ctx["rb"] (board units only; shop/bench = none) + perm; runes worn = app.runes_on(u) (names, " (คู่)" for pair).

## Steps (tick when done + notes pushed)
1. [ ] Backup prep.gd → prep.gd.bak-s339u4k. New `scripts/ui/detail_panel.gd` (extends Control): copy the drawing helpers needed from s339u3/s339u4/s339u4i (only those used by `_build_i`), px_s = viewport height / 480. Check: Godot parse OK (script_check / editor console).
2. [ ] `_stats` with real values: base + bonus from ctx rb/perm ("+n" green only when ≠ 0) · rune box = app.runes_on(u) (box hidden or "ไม่มีรูน" when none / shop / bench — ask owner if unsure) · no FAKE_BONUS / RUNES / LONG in game code.
3. [ ] prep.gd `_refresh_card()`: fill + show the detail panel instead of the old `card` (keep `card` hidden; every `card.visible = false` also hides the panel); no buy/sell/คำศัพท์ (J). Taps on empty space close it as before. HUD buttons under it hidden (F1).
4. [ ] Editor Play (MCP game_start, 1920×1061 window) → tap shop PL-1, bench, board unit with runes, WN-8 Lv2, no-skill unit → runtime_screenshot each; compare with r4i sheet; console without errors.
5. [ ] Notes r4/notes.md r4k + shots → main; Relay line; tell owner which values are hidden (I1).
