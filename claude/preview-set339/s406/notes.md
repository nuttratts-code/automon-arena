# set 406 (24 Dec 2026, PC): creature shadows stay under the creature and follow it · sample only · COMPLETE WITH NOTES (waits for the owner's play)
Order: "แก้เรื่องเงาตัวละครหน่อย บางตัวเงาทับขา เงาไม่ตามตัว".
Picks: **A1** seen in the sample's arena · **B1** under the creature + down at the feet · **C1** follows in every moment, HP bar stays · **D1** HL-1's HP bar fixed in the game, hub value untouched.
Picture: s406-before-after.jpg. Sample: D:/GitHub/automon-scratch/s339zzf/g. No repo game code, no values, no gate, no publish.
Rebuild: … p17 → `python -I p18.py <game root>` (each file is patched from its *.bak-s406 copy). Undo = put those copies back.

| Symptom | Cause (seen on the old code) | Fix |
|---|---|---|
| Shadow over the legs | hub `sun` z = +0.73 = toward the camera, sheet at y 0.15 while the feet stand at 0.05 → the sheet is in front of the shins. The hub draws creature over shadow, so it never showed there | creatures write stencil 7 (`unit_mat`, unit_outline, merge_line_3d, the picked unit's line in battle), the shadow shader skips those pixels · lift 0.15 → 0.06 |
| Attack step: shadow stays | `lunge()` tweened only the sprite | the cast moves in the same tween; the blob (HP bar anchor) stays |
| Idle: shadow stands still | silhouette = frame 1 only | shader reads the whole sheet, `_follow()` sets the frame on show |
| Summon / merge light: full shadow before the creature | summon_fx hides / sinks only the sprite | `_follow()`: hidden with it; a rising creature casts only the part above the ground |
| HL-1 form 1: HP bar 122 px left, 35 px up (1920 wide) | old oval offset (−0.916, −1) in the hub, oval itself off by the owner's rule | an oval that is off moves nothing |

Unchanged: hub feet, size, flip, strength, length, blur, direction; how the creatures look (shots without shadow: 0 difference inside the body, 96 pictures, both views).

## Checks (`run406.sh <game root> <out>` → `measure406.py <out> [<old out>]`; parts run side by side, ~50 s)
| | old | new |
|---|---|---|
| creature pixels under shadow, battle / shop board | 48,752 / 99,254 | 0 / 0 |
| shadow406.gd move part (attack step, idle, summon, merge, picked) | 5 FAIL | 9 ok |
| HP bar anchor on the slot, 96 pictures | FAIL (HL-1 f1) | ok |
ui + project 43/43 · click.gd TH 1366x768 headless 216/216 · one real fight with HP bars, picked line, both board lines looked at.
regression test: shadow406.gd (seen failing on the old code, passing now); needs a window, so it is not in the suite.

## Claude's own calls (ask)
- A shadow also never falls on a neighbour (same stencil).
- The white line of the picked unit is free of shadow too.

ไม่ได้ตรวจ: stencil in the web export (check before any export) · phone · frame cost · bosses (B1–B6 have no arena picture in the sample, so no cast shadow at all, as before) · a hand on a real mouse.
Port list: stage3d.gd · battle_team.gd (1 line) · unit_outline / merge_line_3d / s239_unitshadow.gdshader.
