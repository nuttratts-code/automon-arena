# set 415o (owner 28 Dec, A1): burn / shock jump grows OUTWARDS, both sides: the inner end of its digits stays where the normal mark ends,
# so the white damage number on the body no longer covers it. Sizes, times, colours = 415n.
# usage: python -I o_build.py <game root>   (on top of 415n; backup: automon-scratch/s339zzf/bak-415o-scripts)
import os
import sys

p = os.path.join(sys.argv[1], "scripts", "ui", "battle_team.gd")
t = open(p, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in t else "\n"
a = "\t\tvar xb := _sn407(maxf(x, win.position.x + room) if own else minf(x, win.end.x - room))\n".replace("\n", nl)
b = ("\t\tvar more := f.get_string_size(String(m[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, JUMP_FS[n]).x - f.get_string_size(String(m[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x   # 415o (owner A1): it grows away from the body, the damage number stands there\n"
     "\t\tvar xb := _sn407(maxf(x - more, win.position.x + room) if own else minf(x + more, win.end.x - room))\n").replace("\n", nl)
assert t.count(a) == 1, t.count(a)
open(p, "w", encoding="utf-8", newline="").write(t.replace(a, b))
print("built")
