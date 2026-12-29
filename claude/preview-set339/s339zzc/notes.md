# set 339zzc (23 Dec 2026, PC) — ★★★ card = form 3 + dark shape until unlocked · BUILT in the sample game, waits for the owner's look
Builds the plan of ../s339zzb/notes.md (owner B2 · C1 · D1). Pictures: s339zzc-1-built.jpg (zoom: panel | other tribes | bench | drag) · s339zzc-2-full-locked.jpg (whole screen 1920).

## Built (s339zp/g first, then s342h/g; same files) — make_pics.py <game> → headless --import → apply.py <game> test, then fix
- Pictures: data/units/<ID>_f3.png + <ID>_f3_sil.png, 48 each, from the hub's starred form 3 (hub rev 5231). Form-1 files untouched.
- shop_card.gd: `form_of(id, lv)` (★★★ = 3; no form-3 picture = 1, so a boss / new creature is safe) · unit_pic / mirror_of / card_of take the form (units_f3 + card_f3 of unit_shadows.json, no card_f3 = auto fit) · `fill` uses the level only when `stars` is true (gold UPGRADE shop card stays form 1) · new last argument `sil`.
- pic_box.gd `pad` = 1 for the shape: it stands exactly where the picture will.
- card3d.gd + shop_card3d.gd pass `sil` on · detail_panel.gd `_sil()` (6 fill calls) + `_kb()` (unlocked or not is part of the redraw key) · drag_card.gd + prep.gd `_fill_socket` use the level.
- app.gd: `forms_file` user://forms.json = {"v":1,"f3":[ids]}; read with size limit, ids of the character list only, anything broken = empty. `_note_forms()` runs at the top of `render()`, not after `_done` as planned: every path (buy, merge, loaded run, new round) ends there, one place instead of three.
- merge_fly_fx.gd NOT changed (plan named it): the copies that fly in are always ★ or ★★.
- 79 old shot scripts per game + tests/shots.gd + test_ui.gd point forms_file at their own file (user:// is shared with the owner's game). NEW shot scripts: add "forms_file" to the list.
Undo = *.bak-s339zzc (game + test scripts) and delete data/units/*_f3*.

## Checked
- New test test_ui.gd `test_form3_cards`: FAIL on the old code (no pictures), FAIL with pictures but old scripts (bench shows WY-8.png), PASS after. 5 deliberate breaks (UPGRADE card, shape size, redraw key, drag, file check) each made it FAIL.
- ui + project + credits PASS 44/44 in both games, 7 SCRIPT ERROR lines as before.
- test_save `test_golden_save_exact` FAILS in this sample, also in s342h/g before this change (log names the creature without its id) — not from this set.
- Running game, 32 picture checks, 0 wrong, 0 SCRIPT ERROR: s339zp/g 1920x1061 dark + 1600x900 light, s342h/g 1920x1061 dark. Real merge ★★ x3 with the panel open: shape → picture at once. Edge at zoom x3: clean, 1 art px.
- ไม่ได้ตรวจ: English · 1366x768 · phone (owner: skip) · real mouse (drag picture was made by the game's own call, held by the script) · the other 41 creatures by eye (files checked by the test) · full gate (sample folder).

## Claude's own calls (ask)
- The small light marks inside a few shapes (Bhameleon, Elemoth) = see-through gaps in the creature picture, same as in the mock the owner picked. Kept.
- Only 5 creatures have a hub card placement for form 3 (SF-6 WY-6 WY-8 WN-2 WN-7); the other 43 use the auto fit, so the chips cover some feet (Crabomb's claws).

## Port note
export_pics.py main() writes form 3 + shapes for good (repo tool = branch + gate) · cards.js cardPicRect needs no `pad` (the hub never shows the shape) · unit_view.gd (windows) still shows form 1 for ★★★ → windows page.

## Verdict: COMPLETE WITH NOTES — waits for the owner's look

## Next (339zzd)
Owner's look → the 3 questions still open from 339zza (12 windows: all / 2 rounds / one by one · the word รูน → อาหาร in the windows · English for the other 11 windows) → windows page (../s339zw/notes.md "Next (339zx)" 2 + 3).
