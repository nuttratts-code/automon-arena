# set 339zzi (23 Dec 2026, PC): bench = one soft dark shadow, no blue slots · sample only · COMPLETE (waits for the owner's play)
Owner's order (with a shot of the empty bench): take the blue frames off, a black shadow with blurred edges over the whole bench strip, and words when there is no card on the bench yet. Picture: s339zzi-1-bench-shadow.png.
Picks: **A1** only while a card is held that the bench can take (as the blue frames did) · **B3** words every time the bench is empty (0/6) · **C2** "วางการ์ดตรงนี้" / "Place a card here" · **D1** darker while letting go would put the card there.
Replaces 339zzg C1 (blue outlines of the free slots). Side effect told to the owner: free slots are now read from the count n/6 only.
Sample: D:/GitHub/automon-scratch/s339zzf/g. No repo code, no values, no gate, no publish. Rebuild: s339zzg p1–p6, s339zzh p7, then `p8.py` here (it copies `bench_shadow.gd.txt`; a second run starts from the *.bak-s339zzi files). Undo = put the *.bak-s339zzi files back.

## Built
- scripts/ui/bench_shadow.gd (new): slot row + 7 units up and down, blurred by a Gaussian (14 units sideways, 8 up and down), exactly 0 at the edge of the node, ink #06080a (the outline ink of the count), 58 % held, 75 % over the bench, 0.12 s in and out. Behind the cards, the round box and the Fight button.
- Words: size 16 (count 12), same colour and outline as the count. Placement: middle of the slot row, on the same centre line as "ม้านั่ง n/6".
- Claude's own call: with the pointer over the bench, the words fade while the held creature stands on them (letters stuck out left and right of it in the first shot).
- bench_hand.gd: calls the shadow, new `held_at` (pointer from the input events). prep.gd: makes it. Text key `g_bench_put` in ui_th + ui_en. bench_slots.gd → *.bak-s339zzi.
- Not touched: gold ring for a merge, light-blue ring on a card of a full bench (swap).

## Checked
- tests/click.gd got the bench (18 checks, mouse events in the running game: hold, over the bench, let go beside it, let go on it, 0 and 1 card): 186/186 PASS, TH headless · TH 1920x1061 · EN 1366x768. In headless the drop itself is replaced by do_buy (the drop copies the screen, there is none).
- Drags with a window, bench 0–5 cards + away + merge + board tile: shadow, words, darkness and the card count right in all 10, no script error (TH 1920; EN 1366 shots without error).
- Suites ui + project + credits 46/46, the same 6 script errors in the log as before.
- ×3 zoom of both ends, the top edge and the words: no line, no step, letters sharp.

## Not checked
- A hand on a real mouse · design-critique skill (not installed in this chat) · phone (owner: skip).

## Port
Carry bench_shadow.gd + the two text keys + the click.gd part. Do not carry: bench_slots.gd, bench_light.gd (unused since 339zzg), data/ui_shop/s339zzg_slot_fill.png (unused now). s339zzg_slot.png stays (ring on cards, slot_cell.gd).

## Next (339zzj): owner's order of 23 Dec, nothing edited (chat was over 200k)
Owner, with two shots: "หน้า กลาง เอาออก" (the floor labels หลัง / กลาง / หน้า →, they show only while a card is held) · "วงสีฟ้า เหลือง มันคืออะไร มันล้นการ์ดด้วย" (two Foxlash on the bench: left gold ring, right blue ring, no card held).
- **What the rings are** (slot_cell.gd look()): gold = `mergeable`, this card can merge with the tapped / held one · blue = `picked`, the card that was tapped (its detail is open); the same blue family also marks a swap on a full bench while dragging (`drop_ok`, DROP).
- **Why they stick out** (measured on the owner's shot): ring 7 px left and 11 px right of the card frame. slot_cell.gd _ring_show() lays the ring over the whole cell (107 x 91.9 units), the painted card frame inside it is 92 x 80 at 7.5, 5.95 (bench_hand.gd FRAME). The tapped card also pops up (`pick3d`), its ring stays on the cell: card frame bottom 20 px above the ring's bottom line.
- **Labels:** prep.gd _show_col_labels (drag start / end), col_labels, text keys col_back / col_mid / g_col_front; xs_label is a copy of the third one (overflow slot, separate job, keep unless the owner says so).
- **Ask first:** A = labels: all three off (the owner named only หน้า + กลาง) or หลัง stays · B = blue ring on the tapped card: off (the card already pops up, recommended) or refit to the card frame and move with it · C = gold ring: refit to the card frame (recommended, it is the only merge sign) or off · the shop cards use the same ring (locked, merge target): same fix there?
