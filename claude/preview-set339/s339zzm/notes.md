# set 339zzm (24 Dec 2026, PC): move / insert cards on the bench · light round everything that will merge · BUILT IN THE SAMPLE (24 Dec), waits for the owner's play
Owner's order: "ย้ายตำแหน่งการ์ดบนม้านั่ง จากซ้ายไปขวา หรือแทรกกลาง … เทคนิคอะไรบอกว่าการ์ดที่ถืออยู่กำลังจะวางตรงไหน" + "ตอนจะอัปดาว ให้ทั้งสามตัวมีวงแสง … 2 ดาว = เทา, 3 ดาว = ทอง, ไล่แสงเงา วิ่งช้าๆ".
Pictures (PIL mocks on the 339zzl shots, not the game): s339zzm-1-bench-insert.jpg · s339zzm-2-merge-light.jpg (`mock.py`). Sample to build in: D:/GitHub/automon-scratch/s339zzf/g.
**Before building:** set 403b fixes 8 bugs in the same files → wait until its 🔒 line is gone from the Relay, read what it changed.

## Picks (owner, 24 Dec, buttons)
- **A1 the bench opens a gap:** the other cards slide aside while the card is held, the empty place = where it lands. No frame, no line in the gap.
- **B1 board unit:** the light runs round the creature's own outline (not the floor ring). Bench card: round the card's outline.
- **C1 from the pick-up:** as soon as a unit that can merge is lifted, every copy that would merge is lit weakly; full brightness when the held one is over one of them.
- **D1 insert where it points:** also for a card from the shop and a unit from the board while the bench has a free slot (before: always at the end).

## Told to the owner with the picks (no objection)
- Replaces a part of 339zzj C2 (gold "can merge" ring removed because it ran over the card): the light is back, only during a drag, its line on the card's edge with a small halo outside.
- Replaces the bench ↔ bench swap (339zze / 339zzk A2) with insert. Bench full + a unit from the board → still swaps.
- Over a card it can merge with: the middle of the card = merge, near its edge = insert.
- The held one is lit too. A rune that lowers the merge count to 2 → only 2 are lit.
- Light: bright head, long tail into the dark tone of the same metal, 4 s per lap (ค่าเสนอ, the owner judges it in the game).

## Built (24 Dec, after 403b)
Patch: `python p13.py D:/GitHub/automon-scratch/s339zzf/g` (from the *.bak-s339zzm copies; new files merge_line.gd, merge_line_3d / _2d.gdshader, tests/click339zzm.gd). Undo = put the copies back. Pictures: s339zzm-3-built-gap.jpg · s339zzm-4-built-line.jpg.
**Later picks (24 Dec):** E1 4+ copies = over one of them only the ones this drop uses stay lit · light = **a sharp line like the white one round a picked unit, not hazy** (owner's words instead of F1–F3) → no halo at all, bench cards too; the shading still runs round it, 4 s.
- Rule: `SH.insert(st, from, k)` (new; `move` / `buy` untouched). k = how many other cards stay left of it; the bench has its free slots at the end afterwards. Run log: new type `in` = [from, k], from = B2 / F10 / X / S0 (shop); replay checked.
- Aim: bench_hand.gd `_aim`: the MIDDLE OF THE HELD CARD counts, not the pointer. A card moves aside when that middle passed its own middle; one it can merge with only after the merge zone (MERGE_ZONE 0.3 of the pitch each way, ค่าเสนอ). The row opens for a shop card / board unit only when it aims at a place, not at a merge.
- Off the bench: a held bench card's gap goes back to its own place (= where a swapped board unit lands).
- Line: board = merge_line_3d (Sprite3D material_override) · card = card_tilt.gdshader `ml_*` (tilts with the card) · creature in the hand = merge_line_2d. Weak = 0.45 of the bright head. Grey 232 238 246 → 118 124 136, gold 255 214 70 → 168 104 14 (tail lighter than in the mock: without the halo the dark tail vanished beside the black outline).
- Tile ring over a merge on the board: grey for 2 stars, gold for 3 (was always gold); tiles that could merge but are not pointed at keep the plain ring while dragging.
- A merge copy flies off from where its card stands now (the gap may have moved it).

### Checked (short check)
click339zzm 44/44 at 1920x1061 TH (GAP 18 · EDGE + FOUR 9 · LINE 17) · the old bench parts of click.gd 37/37 (3 lines changed to the new rule) · ui suite 39/39 (old-rule lines changed, insert + run-log replay added) · golden shop 302 / save 1441 lines differ as before 403b.
### Not checked
EN run (no text changed) · full click.gd (once before the port) · a finger on a phone · a hand on a real mouse · merge with the board AND the overflow slot full: the line shows, the drop is refused with the old message.
### Port
Carry the patched files above + the 3 new ones. src/core has no `insert` and the web run log no `in` type → both + the golden fixtures at the port.

## Claude's own calls before the build (E1 and the line replaced them)
- 4 or more copies owned: before the aim is known every possible copy is lit weakly; over one of them only the ones that will really be used stay lit.
- Silver = neutral grey (232 238 246 → 70 78 92), not the silver-blue of the ★★ stars (the owner had blue rings removed twice). Gold = 255 214 70 → 104 62 8.
- Outer part of the merge zone (how near the edge = insert): not set, measure by trying.

## How others do it (sources)
- NN/g "Drag and drop" (nngroup.com/articles/drag-drop): the other items move out of the way before the release.
- mixandjam/balatro-feel, HorizontalCardHolder.cs `Update()` (read 24 Dec): the held card's x passes a neighbour's x → those two change slots at once. Idea only, no code copied.
- Chrome drag-and-drop guide: keep the list still and draw a marker, because siblings that move with the pointer look jittery → so here a card moves only when the held one passes its middle, never in between.
- TFT, Hearthstone, Super Auto Pets: nothing found about this detail.

## Where in the code (read 24 Dec, before 403b; lines may move)
- scripts/shop.gd `move()`: bench → bench does put(to, a) + put(from, b) = swap; free slots are null entries in P.bench. An insert needs a new operation in the core (take out, shift, put in). `buy` / `buy_merge` / board → bench need the same target index for D1. The 3rd copy used by a merge = the first other one in `all_units` → bench order decides it when 4 are owned.
- scripts/ui/prep.gd: `merge_targets`, `shop_merge_targets` (who can merge, overflow slot excluded for buys) · `can_drop`, `lands`, `drop_on`, `bench_add`, `_free_bench`, `bench_takes`, `bench_adds_now` (the 339zze add rule lives here) · `_drag_at` = pointer from input events.
- scripts/ui/bench_hand.gd `_process`: places the visible cards (pitch, overlap) + `_slide_moved` slides changed cards in 0.12 s → the gap = one empty place in this list. 339zzl A1 (others do not move at pick-up) stays true: the gap starts at the card's own place.
- scripts/ui/bench_light.gd / BenchShadow (339zzi, dark ground + aim spot): check it against the gap, it may be one sign too many.
- scripts/ui/unit_outline.gdshader = the white outline of a picked board unit (reads the sprite alpha, sheet frames safe) → base for the running light on the board · scripts/ui/drag_card.gd = the held picture · data/ui_shop/card_frame_*.png outer alpha = the card's outline.
- Glow recipe: additive core + halo, Gaussian to 0 (memory standard-glow-recipe); no code-drawn border lines.

## Not checked
- Whether the run log / save / replay record a bench move in a way the new insert must follow · what the port needs on the JS side (src/core shop + golden parity: a new operation only Godot has).

## When built
Show TH + EN only if a text changes · short check (ui-preview 5c ⑪) · shop-merge-rules: V12.11 "ลากลงม้านั่งที่ยังมีช่องว่าง = วางเพิ่มเสมอ" becomes insert where it points (+ bench → bench = insert), with "อยู่ในเกมตัวอย่าง".
The old 339zzm plan (English texts by the owner's wording + x3 zoom of clock, credits, message plates) = **339zzn**. Facts for it (24 Dec, counted from the files): ui_th.json 428 keys, 220 without English; 141 of those are found by name in the scripts (upper estimate); the parked windows and the food names stay out. Offered: Claude drafts, the owner corrects → NOT answered.
