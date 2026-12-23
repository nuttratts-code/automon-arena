# set 339zzj (23 Dec 2026, PC): floor words off, card rings off or on the card's own frame · sample only · COMPLETE WITH NOTES (waits for the owner's play)
Owner's order (two shots): "หน้า กลาง เอาออก" · "วงสีฟ้า เหลือง มันคืออะไร มันล้นการ์ดด้วย". Pictures: s339zzj-1-rings.png (before / after, 4 states) · s339zzj-2-floor.png.
Picks: **A1** all three floor words off (หลัง / กลาง / หน้า →) · **B1** no blue ring on the tapped bench card (it pops up) · **C2** no gold "can merge" ring · **D1** the shop cards too.
Sample: D:/GitHub/automon-scratch/s339zzf/g. No repo code, no values, no gate, no publish. Rebuild: s339zzg p1–p6, s339zzh p7, s339zzi p8, then here `make_ring.py` → `godot --headless --import` → `p9.py` (a second run starts from the *.bak-s339zzj files). Undo = put the *.bak-s339zzj files back.

## Which ring is left on a card
| State | Before | Now |
|---|---|---|
| tapped (bench) | light blue | none, the card pops up |
| can merge with the tapped / held one (bench, shop) | gold | none · the gold glow around the creature (3 copies owned) and "อัปดาว" on a shop card stay |
| letting go here merges | gold | none |
| letting go here swaps (bench card onto bench card any time · board unit onto a full bench) | light blue, whole cell | light blue, on the card frame |
| tribe look-up (tribe window → button "ไฮไลต์บนบอร์ด") | light blue, whole cell | light blue, on the card frame |
Told to the owner before the picks: the last two use the same ring and stay. Board tiles are not cards: the gold / blue light of the round floor rings is as before.

## Built
- data/ui_shop/s339zzj_ring.png (new, 460 x 400): white outline made from the outer shape of card_frame_*.png (the same in all 5 rarities; cut corners 30 px top left, 27 px bottom right). s339zzg_slot.png had bigger cuts → the card's own corner showed beside the ring.
- card3d.gd `set_ring(colour)`: the ring is a part of the card picture, right over the painted frame and under the level stars → it lifts and tilts with the card and cannot be wider. slot_cell.look() writes the colour in the cell's meta "ring", shop_card3d.gd passes it on. The old ring node (`_ring_show`, whole cell) is gone.
- On a full bench the next card covers the ring's right side, as it covers the card's own frame (before: the ring ran across the next card).
- prep.gd: `col_labels` + `_show_col_labels` removed; text key g_col_front removed (th + en). "ช่องพัก" under the overflow slot stays, its look still comes from the scene's hidden ColFront label.

## Checked
- Same 7 states before and after with mouse events, TH 1920x1061: rings match the card frame on all sides and in all corners at ×8 zoom, also on a lifted + tilted card.
- click.sh (s339zzh): 196/196 PASS (10 new checks: rings + floor words) · TH headless · TH 1920x1061 · EN 1366x768 · no script error.
- Suites ui + project + credits 46/46, the same 6 script errors in the log as before.

## Not checked
- A hand on a real mouse · phone (owner: skip).

## Found after the round (read in the code, not tried, nothing edited)
Owner asked 23 Dec what the blue ring is for. While answering: a SHOP card held over a full bench gets the blue ring too (slot_cell._can_drop_data: can_drop = true for shop → any cell, bench_add = false when full), but letting go is refused with "buy_occupied" (prep.drop_on). The ring says yes, the game says no. Fix idea: no ring for a shop card over a card it cannot merge with. Ask first: A1 keep the ring for real swaps only · A2 take the blue swap ring off too · B the look-up ring stays / goes (the other tribes already fade to 35 %).
Claude's own calls, not asked: 7 px line · the next card covers the ring's right side on a full bench.

## Port
Carry: s339zzj_ring.png · slot_cell.gd look() · card3d.gd set_ring · shop_card3d.gd (5 lines) · prep.gd label cut · click.gd part. Delete ColBack + ColMid from prep_layout.tscn then (left in the sample: the owner has the scene open). Not needed any more: s339zzg_slot.png. unit_card.gd "merge_hint" ("…ที่มีกรอบสีทอง") is the old card, never shown here; check it at the port.
