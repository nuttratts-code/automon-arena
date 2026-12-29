# set 339zzb (23 Dec 2026, PC) — card picture stays form 1 at ★★★ + form 3 as a dark shape until unlocked · CAUSE FOUND, owner picked, NOT BUILT
Continues ../s339zza/notes.md. Pictures: s339zzb-1-options.png (now | form 3 | B1 | B2 | B3, mock) · s339zzb-2-proof.png (field | bench | drag, shot in the test copy s339zp/g). Mock: mock.py.txt · proof: proof.gd.txt.
No game file changed. The chat was near 200k tokens, so the build goes to the next chat.

## Owner (23 Dec)
- 339zza shadow + detail panel: OK. Paw slot of 339zz: OK.
- Order: the detail panel shows the form-1 card picture although the unit is form 3; and when this player has never turned that creature into form 3, the picture is a dark shape.
- Picks: **B2** dark shape + light edge · **C1** panel + bench card + drag picture together · **D1** start counting from zero.
- For later (log only, do not start): a page with character information, each form + details, on the SAME unlock record (form 3 hidden until unlocked there too).
- Told to the owner before the picks, no objection: ★ and ★★ = form 1, ★★★ = form 3 · unlocked = had that creature at ★★★ in the own team once, kept for ever across runs · name, numbers, skill text stay visible · an enemy's form 3 does not count.

## Cause (read in code + shot)
- shop_card.gd:113 `unit_pic(id)` + :154 `fill` choose the picture by id only; data/units holds form-1 pictures only (form 3 exists only for the arena: units_stage/<ID>_f3.png).
- Same function on the bench card (prep.gd:1740) and the drag picture (drag_card.gd:133). Proof shot: a ★★★ moved field → bench by app.do_move (allowed) becomes a form-1 card; the picture in the hand over the field is form 1.
- The hub has a starred form-3 picture for all 48 creatures (export_pics.used_pic(it, 3)); unit_shadows.json already carries units_f3 (mirror: WY-6 WY-8 PT-7 WN-4 WN-8) and card_f3 (SF-6 WY-6 WY-8 WN-2 WN-7; absent = auto fit, NOT the form-1 placement). Bhameleon = WN-2.

## Build plan (test copy s339zp/g first, then the same files to s342h/g; *.bak-s339zzb)
1. Pictures: data/units/<ID>_f3.png (48, crop like export_pics.main, no resize) + baked dark shapes <ID>_f3_sil.png: fill (8, 8, 14), 1 art px edge on the 4 sides (214, 222, 236), canvas 1 px bigger each side. Only add files, leave the form-1 ones. Then a headless --import in each game.
2. pic_box.gd: `pad` (art px) so the fit uses the size without the edge → the shape stands exactly where the form-3 picture will.
3. shop_card.gd: unit_pic / mirror_of / card_of take the form. In `fill` the form comes from `stars and up_lv >= 3` — TRAP: a shop card with the gold word UPGRADE also has up_lv 3 but stars = false and must stay form 1. New last argument `sil := false`, in `_fill_key` and `last_fill`; the same argument in card3d.gd `fill_card` and the argument lists in shop_card3d.gd:79 + drag_card.gd:169.
4. detail_panel.gd: 5 fill calls (433, 440, 464, 468, 938, 940) pass sil = viewed ★★★ and not unlocked; the unlock state goes into `kb` in open() so a merge redraws the panel. Boss card unchanged.
5. drag_card.gd `_build_mon`: picture + facing by `_lvl`; also the fallback in merge_fly_fx.gd:54 and prep.gd:1772 `_fill_socket`.
6. app.gd: `forms_file := "user://forms.json"` = {v: 1, f3: [ids]}, read with SV.load_text + js_parse, only ids in `cm` kept (HARD RULE 7), a bad file = empty. After every `_done` and after a run is loaded: any own unit at ★★★ (SH.all_units) is added, written only when the list changed. Save / replay / run-code formats untouched.
   user:// is shared with the owner's own game: every test and shot script must point forms_file at its own file (same places that set runcodes_file).
7. Tests (test_ui.gd): 48 _f3 + 48 _sil pictures load · bench/panel fill at ★★★ = _f3 · gold UPGRADE shop card = form 1 · locked = _sil, after a merge to ★★★ = _f3 · file read back · bad file = empty. See each fail on the old code first.
8. Shots 1920 + 1600: panel ★ / ★★ / ★★★ locked and unlocked, bench ★★★, drag, one creature per tribe, zoom ×3 on the edge (the 3D card draws the picture through its own shader). Then open for the owner.

Not in this round: unit_view.gd (windows: history teams, run end, live) also shows form 1 for ★★★ → windows page.
Port: export_pics.py main() writes form 3 + shapes for good (repo tool = branch + gate).

## Verdict: NOT BUILT (cause + picks done)
ไม่ได้ตรวจ: how the edge looks inside the 3D card (the mock is flat).

## Next (339zzc)
Build the plan above, no open question left → owner's look → the 3 questions still open from 339zza (12 windows: all / 2 rounds / one by one · the word รูน → อาหาร in the windows · English for the other 11 windows) → windows page.
