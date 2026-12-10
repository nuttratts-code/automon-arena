# s342zp — B3b chip-row samples + D1a cause (SAMPLE automon-scratch/s342h/g · no gate · values unchanged · no game code changed)

Owner picks at the start (8 Dec): **B3b** (shrink the 4-chip row, sample first) · **C1** (centre) · **D1a** (find cause, propose) · **E1** (next = 339l in a new chat).

## How (new sample files only)
- g/tools/card3d_test/s342zp_chips.gd: same setup as s342zo (PL-7 in shop slot 0, then bench 0, + chip_test 7 chips). Per variant it
  rebuilds the chips of BOTH card copies (card in vp, card_lo in vp_lo) with its own geometry + a px_snap copy (row bottom kept,
  rows centred on the Chips anchor), re-copies the lit plates (`card3d._copy_chips`) and sets meta `wake` 8.
  **Gotcha:** a settled 3D card is not live (shop_card3d sets every viewport UPDATE_DISABLED) → changes do not show until it is
  woken (`c3.set_meta("wake", n)`); the first two runs captured frozen V0 pictures for every variant.
- s342h/zp_sheet.py (measure + ×3 sheet) · s342h/zp_zoom.py (×6 row zoom). V0 = today's chips: 0 px differ from the s342zo card at 1600 + 1920.
- g/tools/card3d_test/s342zp_d1.gd: D1 diagnostics on the s_0 card (runtime shader-input swaps only).
- Run: `Godot_v4.7.2…_console.exe --path . --resolution WxH -s res://tools/card3d_test/<probe>.gd -- <out> <tag>` → out_zp, out_zp_d1.

## Measured
- **C:** against the VISIBLE frame line the row is already centred: today it overhangs the frame 5 / 5 px (1600) and 4 / 4 px (1920),
  shop + bench. The 342zo "~1 px left" was measured against the ClipMask (invisible mask, ≠ frame). Variants stay centred, ±1 px
  when the leftover is odd.
- **B3b variants** (lp / ig / rp = plate left → icon / icon → digits / digits → plate right, card units; dot = digit + icon art px):
  V0 1.808 / 0.525 / 0.989 / 0.735 · V1 0.904 / 0 / 0.537 / 0.735 · V2 1.356 / 0.262 / 0.763 / 0.69 · V3 1.6 / 0.464 / 0.874 / 0.65
  (icon = 13 dots, plate height = icon). Gap row ↔ frame interior L / R px, chip gaps 2 px everywhere:

  | | shop 1600 | bench 1600 | shop 1920 | bench 1920 |
  |---|---|---|---|---|
  | V0 | −5 / −5 | −5 / −5 | −4 / −4 | −4 / −4 |
  | V1 | 3 / 2 | 2 / 1 | 5 / 4 | 4 / 4 |
  | V2 | 4 / 4 | 3 / 3 | 6 / 6 | 4 / 5 |
  | V3 | 6 / 6 | 6 / 5 | 9 / 8 | 7 / 7 |
  Sheets: s342zp_r1600x900_B3b_variants.png · s342zp_r*_B3b_rowzoom_x6.png.
- **D1 right-edge column** (screen x 702 at 1600 = vp_lo col 206 = the frame's inner outline, alpha 174/255): with the frame hidden,
  the window body covers that column ~25 % in 3D vs ~65 % in the still card; cols 698–701 + the left edge match. Swapping win_tex
  (body-alpha cut) to white: 78 → 62 differing rows; mask_tex white: no change → the cut is not the cause; the far layer itself
  (bg_vp, drawn at o = 2 × screen scale, read back with linear filtering) lands the soft body edge with less coverage than the
  still card's body drawn at the screen scale. Not yet tested: bg_vp at exactly the screen scale while flat (as 342zn did for vp_lo).
- **D1 name / price text:** same px origin (Name 530.211, 166.875 · Price 668.852, 172.500), same scale (1.87354, 1.875), same
  font size in both. vp_lo oversampling_override = 1.87354 but the window's `root.get_oversampling()` = 1.875 → E4 (vp_lo at
  1.875): differing px name 160 → 128, price 122 → 110. The rest is unexplained (no LCD fringe difference: 81 / 81 / 80 px);
  ×8 crops look identical by eye (s342zp_r1600x900_D1_name_3d_E4_still_x8.png: 3D · E4 · still).

## Owner decisions (8 Dec, end of 342zp)
- **B3 = V3** (chips ~12 % smaller) — **must test long numbers** when it goes in (e.g. hp 999 / 1.2K / 12K, atk 999, x10, burn 99;
  4 chips on one row, shop + bench + board, 1600 + 1920; gaps to the frame ≥ 0 and chip gaps 2 px).
- **Board chips follow** (one chip size everywhere, s342zl rule).
- **D1 text:** fix the found part — vp_lo oversampling = the window's own (`get_viewport().get_oversampling()` / root), at the port.
- **D1 column:** try later in the sample (queued after 339l): bg_vp at the screen scale while flat, then measure the column.
- Next: set 339l (r38port) in a new chat; the 342 sample results go into r38port at its port step.
