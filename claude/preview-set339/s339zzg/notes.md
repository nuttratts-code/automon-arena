# set 339zzg (23 Dec 2026, PC): fixes of the 339zzf audit, sample only · COMPLETE WITH NOTES (waits for the owner's look)
Findings, tooltip rule and sources: ../s339zzf/notes.md. Owner: A1 all pages in one sample · B1 core kept · C1 light-blue outlines · full right to edit.
Sample: D:/GitHub/automon-scratch/s339zzf/g (s342h/g not edited). No repo code, no values, no gate, no publish.

**Rebuild:** copy s342h/g, drop the MCPRuntimeServer autoload line, then in `patches/`: p1 → p2 → p2b → p3 → p4 → p5 → p6 (each needs lib.py beside it; paths are literal) → in tests/shots.gd replace `run_end.get_node("Scroll")` by `run_end.details` (2×) → `--headless --import`. The foe-cell change of popups.gd (quiet ground, no frame) was a one-off edit between p1 and p2: see "Loose edit".
Loose edit: popups.gd foe_mini(), the cell stylebox `TH.box(...)` → StyleBoxFlat, white at 0.08 (unit) / 0.03 (empty), margin 5, no border.

## Done (audit # → what)
- 1 windows: painted plate, dark in both themes, thin scroll thumb, over the 3D cards · 2 card tribe icons everywhere · 6 match details: two columns (yours left), picture + number + bar, no pills · 10 texts: shop = odds table (this Lv + next 3, "from round"), enemy = 4 facts, tribes = 2 / 4 / 6, food page = one title · 11 "อาหาร" on screen.
- 3 credits over the cards (bug gone) · 4 name + continue: the live arena behind a fade, one plate, Fight-plate button · 5 run end: plates, final team as portraits, no ids, short bonus line.
- 14 hover boxes: hover_tip.gd (new). Stay: food, boss, replay (name beside the icon), gold (3 short lines), wins / lives. Cut: reroll, lock, odds, gear, tribe rail, battle speed, stop, ✕, the dead ◆n one.
- 7 + 8 bench: bench_slots.gd (new), outlines = number of free slots, brighter with the pointer over the bench; drop ring light blue, merge gold, painted with 2 cut corners.
- 9 message = plate as wide as its text, red line on an error, income line gone, "ร้านขึ้นเป็น Lv n".
- 12 clock + result chips silver · 13 battle panel: the shop panel's icons instead of 6 words · 15 partly (below).

## Checked
- Tests ui + project + credits PASS 46/46 on the final files; 6 script errors in the log, the untouched base has the same 6 (detail_panel.gd:119, tests run outside a tree).
- Drags with mouse events sent into the running game (button down, moves, button up; not a hand on the mouse): bench 0–5 cards + a shop card, 6/6 show the right number of outlines and add the card, in TH + EN at 1920 and 1366. Also: pointer away, merge (gold ring), board tile.
- Shots of all windows and pages: TH 1920x1061 (56) and EN 1366x768 (56), looked at on contact sheets. TH 1366 and EN 1920: only the drag run, its pictures were not looked at.
- Zoom crop: battle panel. It showed two grey boxes: a texture held only by a local variable is freed before the frame is drawn → kept in `_vtex` (p6).

## Not checked / not done
- x3 zoom of the other new plates (slot outline, silver clock, 640-wide credits plate, message plate) · hover state of the new buttons · design-critique · tell count · phone (owner: skip).
- #15 English still Thai: food names and texts, scope ("ทั้งทีม"), damage kinds in match details, status words in battle, log table, credits, most game messages. Wording is the owner's.
- Battle status words (เกราะ 8, ติดไฟ 5) stay words: only the 6 value labels became icons.

## Claude's own calls (owner can turn any back)
Odds table has a "ตั้งแต่รอบ" column · match details stays 780 wide but in two columns · "สวม" → "ใส่ให้" for food · main button of the run end says "เล่นต่อ" (was "เล่นต่อ (แมตช์พิเศษ)") · name / continue show the live arena, not a still · text field has the gold button frame.

## Ask the owner
- Name page says the log is sent to the game maker; the log window says nothing leaves the device. One of them is wrong.
- Enemy, symbols, tribes list, words and replay windows have no button any more (339zzf): keep or drop?

## Port list (later, on the owner's order)
"รูน" in scripts/runrunes.gd, scripts/shop.gd and labels.json is swapped on screen by TH.food(); the port changes src/core + Godot together, then removes it. prep.gd show_msg matches "รายได้ " and "ร้านขึ้นเป็นระดับ " by text: at the port give those messages keys instead.
