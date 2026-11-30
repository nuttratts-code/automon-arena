# set 320 z (owner, 30 Nov, after the Y1 pick + Claude's review):
#  A1 can't-afford card = no fade any more; only the price number turns red (as before). S307CANTFADE=1 = old 0.45 fade.
#  3  name moves next to the tribe icon: gap = the icon's left margin (3.5 units). S307NAMEX=0 = old fixed x 21.
# Usage: python s307z-patch.py <g286>   (after s307y; backup r43.gd.s307z)
import sys, os, shutil
p = os.path.join(sys.argv[1], "scripts", "ui", "r43.gd")
if not os.path.exists(p + ".s307z"): shutil.copy(p, p + ".s307z")
s = open(p, encoding="utf-8", newline="").read()
T = "\t"
reps = [
    (T + 'var fa := 0.45 if cant else 1.0\n',
     T + 'var fa := 0.45 if cant else 1.0\n'
     + T + 'if OS.get_environment("S307CANTFADE") != "1": fa = 1.0   # set 320 A1: no fade, red price only\n'),
    (T + 'var room := r.size.x - 21 - cw - 9\n',
     T + 'var nx307 := 21.0\n'
     + T + 'if fit307 > 0 and ts.size() > 0 and OS.get_environment("S307NAMEX") != "0": nx307 = 3.5 + sz307 + 3.5   # set 320: name next to the icon\n'
     + T + 'var room := r.size.x - nx307 - cw - 9\n'),
    (T + 'v._txt(ci, fb, Vector2(r.position.x + 21, r.position.y + bh - 4), nm, nfs, Color("#f4f1ea"), 0, Color.BLACK, false)\n',
     T + 'v._txt(ci, fb, Vector2(r.position.x + nx307, r.position.y + bh - 4), nm, nfs, Color("#f4f1ea"), 0, Color.BLACK, false)\n'),
]
if "nx307" not in s:
    for old, new in reps:
        assert s.count(old) == 1, old
        s = s.replace(old, new, 1)
open(p, "w", encoding="utf-8", newline="").write(s); print("r43.gd ok")
