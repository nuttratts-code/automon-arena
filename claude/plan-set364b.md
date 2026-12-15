# Plan set 364b — hub cut-out animation (parts across frames) on top of set 364 "ย้ายส่วน"

Owner picks (16 Dec, chat of set 365 → merged into 364b): A1 full cut-out set · B2 Claude guesses the parts first, owner fixes · C fill = automatic first, can be switched off / on AFTER the move + a switch that highlights filled pixels (B1) · C1 only frame 1 = ★ exactly (not the last frame; cut-out loops would stutter) · D1 a clickable sample page first, owner OK, then the real hub.
Branch: `claude/hub-move-part` (worktree `D:/GitHub/automon-scratch/hub364`, set 364 commit 2fa840b7, not merged, gate not recorded). Study sources: chat answer set 365 (Aseprite linked cels lack per-frame offsets; Spine needs RotSprite; cut-out = parts on layers + 1 px nudges + overlap under joints).

## What set 364 already has
Move a selection as its own layer above / below the main layer, trail fill ("ทิ้งสีตามทางที่ย้าย", chosen before the move), flip / turn (RotSprite) of the floating piece, this frame only.

## Missing (this plan)
1. Parts kept across frames: named parts (หัว ตัว หาง ขา N), each a pixel mask on the ★ / clone base, saved in hub.json (rig) so the owner can come back.
2. Table frame × part: dx, dy, angle per cell; frame 1 locked at 0 (C1); every frame redraws at once.
3. Pivot per part (turn around the tail root, not the piece centre); turns use the existing RotSprite.
4. Wave helper: amplitude (px or °), cycle (frames), lag (frames) per part → fills the table (e.g. head + body ±1 px, tail lags 1–2 frames).
5. Claude guesses parts (B2): `claude/preview-set364b/guess.py` = first try; on HL-1 form 3 it found NO legs (leg band rule: bottom rows with ≥ 2 runs — the lowest row is one run) → fix the rule first (e.g. split by the belly line / allow 1 px merges), then brush "ระบายใส่ชิ้น" for the owner's fixes.
6. Fill: automatic hole fill (364 trail or edge colour), switch on / off any time for all frames + switch that marks filled pixels (B1).
7. Bake: one button → a new frames round (same meta pad / ms / pingpong / hold), ★ rules as every pixel edit.
8. Editing a part's pixels updates every frame (frames are rebuilt from parts + table, not stored flat).

## Steps (tick when done + pushed)
- [ ] 1 Sample page (D1): standalone HTML in `claude/preview-set364b/` using HL-1 form-3 ★ (`art/hub/files/HL-1/still_f3_2026-12-15_a071b51c.png`, 56×56, 8 colours, faces right): guessed parts tinted, table, wave helper, fill switch + highlight, player (ping-pong + hold). Owner rounds until OK (ui-preview 5c rules; no ทำจริง question).
- [ ] 2 Data format for the rig in hub.json (+ validateHub) — security: validate all fields (HARD RULE 7).
- [ ] 3 Build in app.js on the 364 branch (parts panel, table, pivot, wave, fill switches, bake).
- [ ] 4 Tests: new e2e on a test copy (README "Testing on a test copy") + all existing hub suites.
- [ ] 5 Gate → merge (merge-code, ripple line: README, art-style V3.6, char-idle SKILL).
- Security line: hub stays local (127.0.0.1); no new packages; rig data validated before use.
