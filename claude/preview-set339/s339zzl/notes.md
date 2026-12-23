# set 339zzl (23 Dec 2026, PC): a held card leaves its place empty · let go = slide / fly back · merge order · sample only · COMPLETE WITH NOTES (waits for the owner's play)
Order: "a card pulled off the bench still stays on the bench; look how card games do it: lifting, moving, merging".
Pictures: s339zzl-1-hold.jpg (before / after, held from bench, shop, board) · s339zzl-2-release.jpg (cancel, bench swap, bench ↔ board swap, merge, frame by frame).
Picks: **A1** held bench card → its place is empty, the other cards do not move · **B1** shop card and board unit the same · **C1** let go → cards slide to their place (0.12 s), a refused drop flies back (0.15 s) · **D1** merge → the bench closes up only after the copies have left. A1 + B1 replace the set 342r pick "the old place stays faint" (owner told).
Sample: D:/GitHub/automon-scratch/s339zzf/g. No repo game code, no values, no gate, no publish. Rebuild: s339zzg p1–p6 → s339zzh p7 → s339zzi p8 → s339zzj p9 → s339zzk p10 → `p11.py` here (a second run starts from the *.bak-s339zzl files; `p11.py tests` = only the new checks). Undo = put the *.bak-s339zzl files back and delete scripts/ui/card_fly.gd.

## Cause (measured in the running sample)
`drag_started` faded the cell to 0.35, but the pointer is still over that same cell: `_can_drop_data` → `restyle()` → `slot_cell.look()` sets modulate back to white in the first drag frame. With that redraw skipped the 0.35 stayed. Shop cards kept their fade (restyle does not call look for them).

## How card games do it (sources)
- mixandjam/balatro-feel, HorizontalCardHolder.cs: the card leaves with the hand, its slot stays; let go = about 0.15 s back to the slot.
- NN/g "Drag and drop": the other items move in about 100 ms, not at once.
- TFT (own knowledge, no source found): the held unit leaves its bench place empty.

## Built
| When | Now |
|---|---|
| lifted from the bench | place empty, the others stay |
| lifted from the shop | the slot looks like a bought one (dark floor + paw) |
| lifted from the board | creature, shadow and value bar gone; the tile rings stay |
| let go on a wrong spot / its own place | flies back to where it came from |
| swap on the bench | the other card slides into the empty place |
| swap bench ↔ board | the board creature flies down and becomes a card |
| sold / bought / moved | the rest of the bench slides together |
| merge | copies leave first, then the bench closes up |

- The tap boxes and the merge aim move at once; only the card picture slides, so a fast second grab still hits.
- Cards are followed by unit uid, not by slot number.
- New file `scripts/ui/card_fly.gd` = the creature in the air.
- Fixed on the way: all copies vanished for 1–2 frames at the start of a merge (`_fly_go` waited for the aim).
- Small trap: a running summon light sets `visible` on a board unit → a held unit is hidden with `layers = 0`.

## Checked
- The new checks fail on the old code and pass now.
- click test: TH 1920x1061 224/224 · EN 1366x768 224/224 · TH headless 216/216 · no script error.
- Suites ui + project + credits 46/46, the same 6 script errors in the log as in 339zzk (detail_panel.gd:119).
- Sell from bench and board, 6 fast let-go / grab-again rounds: nothing left hidden, shifted or in the air.
- Frames looked at one by one: pick-up from bench and shop, cancel, own place, swap, empty tile, merge, bench ↔ board, buy, shop back, board back.

## Not checked
- A hand on a real mouse, and how the speed feels at full frame rate (frame capture slows the game) · phone (owner: skip).

## Left as it was, told to the owner
- A creature landing on the board still comes in with the old summon light: the value bar shows first, the creature a moment later.

## Port
Carry: slot_cell.gd · drag_card.gd · merge_fly_fx.gd · shop_card3d.gd · bench_hand.gd · prep.gd · card_fly.gd (new) · click.gd `_held()` + the 3 changed checks in test_ui.gd. `_stage_dim_drag` and the `pre_drag` meta are gone. This replaces the drag fade of set 342r; the port lists of 339zzg–zzk stay valid.
