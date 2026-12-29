# set 347 r6 A1 (owner 11 Dec): gear + cloche + skull + replay icons as big as the lock icon on the shop plate.
# Lock = 15x20 box, art 175x209 keep-aspect -> drawn 15 x 17.9 UI -> rule: each icon fits an 18x18 box (was 16x16),
# same centre in its 29.1 button (offset (29.1-18)/2 = 5.55), shadow stays +1 down. No frames (they are gone).
# Run: python -I r6-patch-icons.py <sample g folder>
import sys, re
p = sys.argv[1] + "/scenes/prep_layout.tscn"
s = open(p, encoding="utf-8").read()
nodes = ["Top/GearBtn\"]\n", "Top/SideRune\"]\n", "Top/SideBoss\"]\n", "Top/SideReplay\"]\n"]
old_i = "offset_left = 6.55\noffset_top = 6.55\noffset_right = 22.55\noffset_bottom = 22.55\n"
new_i = "offset_left = 5.55\noffset_top = 5.55\noffset_right = 23.55\noffset_bottom = 23.55\n"
old_s = "offset_left = 6.55\noffset_top = 7.55\noffset_right = 22.55\noffset_bottom = 23.55\n"
new_s = "offset_left = 5.55\noffset_top = 6.55\noffset_right = 23.55\noffset_bottom = 24.55\n"
ni = s.count(old_i); ns = s.count(old_s)
assert ni == 4 and ns == 4, (ni, ns)
s = s.replace(old_i, new_i).replace(old_s, new_s)
open(p, "w", encoding="utf-8").write(s)
print("r6 icons patched", ni, ns)
