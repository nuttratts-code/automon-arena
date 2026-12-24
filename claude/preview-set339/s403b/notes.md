# set 403b (24 Dec 2026, PC): 8 bugs of the sample code review fixed · sample only · COMPLETE WITH NOTES (waits for the owner's play)
Order: fix the bugs of claude/review-2026-12-23-sample-code.md in the sample; see each symptom first (find-cause).
Picks: **A1** = B1 B3 B4 B5 B6 B7 B9 B12 · **B4 A1** = small plate under the tapped button · **B6 A1** = Esc calls the drag off. Cheat / test keys (B2, B8) stay for the owner's tests.
Picture: s403b-before-after.jpg. Sample: D:/GitHub/automon-scratch/s339zzf/g. No repo game code, no values, no gate, no publish.
Rebuild: … s339zzl p11 → `p12.py <game root>` here (each file is patched from its *.bak-s403b copy). Undo = put those copies back. State before: branch claude/sample-339zz 40d43706.

| Bug | Symptom seen on the old code | Fix |
|---|---|---|
| B1 | exported pack: "Error opening file px12s_cd_k3.png / frame_noband_* / badge_*", no frame, badge, hourglass | detail_panel.gd: `load()` the imported picture (3 places) |
| B3 | merge on a full board → result on the overflow slot, rune list empty; same after selling another unit | runrunes.gd `rn_unit_of` also looks at `st["xs"]` |
| B4 | app.gd:974 "Invalid access to property 'tick'", nothing shown | battle.gd `RunePlate` (tip_plate.gd): names only, under the button, left / right edge of the button; tap again or anywhere = closed; closed at match start and result |
| B5 | upright: 74–98 % of the notice covered by name, continue, rune offer, popup, pause, credits; taps reached pause and credits | the notice sits in its own CanvasLayer 128 (drawn and tapped first) |
| B6 | held + R / F / Space: shop, gold or lock changed, fight started; red unit + Esc: pause opened, let go = sold; rune offer + R / F worked | sys_menu.gd: while dragging every key is taken, Esc → `prep.cancel_drag()` (flies back); R / F / Space off while the offer is open |
| B7 | from fight 2: zones 853 units off, a tap picked another unit or none (only with the camera move on, `zoom_s` 0.6) | battle_view.gd: `remove_child` before `queue_free` |
| B9 | match 2: 60 / 60 HP drawn as 80 % black | battle_team.gd `new_match()`, called by battle.start (replay too) |
| B12 | tap, drag, let go on bare ground: card stays raised / tile lit; also the merge lights of the open panel stayed while another card was dragged | prep.gd `drag_started` clears picked, pick3d, mergeable on every cell |

Look decision: the plate has no title, the button above already says whose food it is (owner rule: no text that repeats the screen).

## Checked
- `click403.gd` (new, extends click.gd; real mouse + key events): every part failed on the old code, passes now. TH 1366x768 all parts · EN 1920x1061 156/156.
- click.gd TH + EN 1366x768 224/224 each · suites ui + credits 43/43 · project + runrunes pass, with 2 new checks that failed on the old code (`test_no_source_pictures`, `test_overflow_unit_keeps_runes`).
- Pack exported from a copy and run without the project: no load error, all three pictures there; panel compared at x3 with the old look: same.
- Not from this round, the same on the old code: golden save 1441 and golden shop 302 lines differ (owner samples: bench 6, names; review B16) · 6 script errors detail_panel.gd:119 in the headless ui suite.

## Not checked
- The web build in a browser and on a phone (the pack ran on the PC) · a hand on a real mouse.

## Run
`t403.sh <game root> <th|en> <WxH> <log name> [--only B3,B7] [--shots <dir>]` · each log name has its own user:// folder, so parts run side by side (about 1 minute). `pack.sh <project copy> <name>` = B1; use a copy, never the owner's open project.

## Port
Carry: detail_panel.gd · runrunes.gd (with the overflow slot; src/core has none, B16) · app.gd · sys_menu.gd · prep.gd · battle_view.gd · battle_team.gd · battle.gd · click403.gd · the 2 new checks. B7 and B9: check whether the shipped code has them too.
Left in the review: B2 B8 (cheat / test keys, before any export) · B10 B11 B13–B27.
