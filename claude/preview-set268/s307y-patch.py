# set 307 y (owner, 30 Nov): "fit the tribe icon and the coin to the slot" = the dark name strip on the card top.
# Picks A1 = 3 levels to compare · B1 = the usual compare sheet. Replaces round x (badge up) when on.
# Strip = card_frame*.png src rows 18..70 (dark inside), mapped through the 9-slice (m 30, scale fsc).
# S307FIT (env): unset = 1 (owner pick Y1, 30 Nov) · 0 = round w2 as is · 1 = icon + coin as tall as the strip · 2 = 1 unit gap · 3 = 2 units gap.
# Icon keeps its left edge (3.5 units in), coin keeps its right edge; both centred on the strip; price size follows the coin.
# Usage: python s307y-patch.py <g286>   (after s307x; backup r43.gd.s307y)
import sys, os, shutil
p = os.path.join(sys.argv[1], "scripts", "ui", "r43.gd")
if not os.path.exists(p + ".s307y"): shutil.copy(p, p + ".s307y")
s = open(p, encoding="utf-8", newline="").read()
T = "\t"
reps = [
    (T*1 + 'var bh := roundf(r.size.y * 0.20)\n',
     T*1 + 'var bh := roundf(r.size.y * 0.20)\n'
     + T*1 + 'var fit307 := int(OS.get_environment("S307FIT")) if OS.get_environment("S307FIT") != "" else 1   # set 307 y: icon + coin fit the name strip · owner pick Y1 = 1\n'
     + T*1 + 'var st307 := 18.0 * fsc   # strip top (src row 18, inside the 9-slice top band)\n'
     + T*1 + 'var sb307 := 30.0 * fsc + (70.0 - 30.0) / (364.0 - 60.0) * (r.size.y - 60.0 * fsc)   # strip bottom (src row 70, stretched band)\n'
     + T*1 + 'var sz307 := sb307 - st307 - 2.0 * float(maxi(fit307 - 1, 0))\n'),
    (T*2 + 'var md := 15.0\n',
     T*2 + 'var md := 15.0\n'
     + T*2 + 'if fit307 > 0: md = sz307; bc = Vector2(r.position.x + 3.5 + md * 0.5, r.position.y + (st307 + sb307) * 0.5)   # set 307 y\n'),
    (T*1 + 'var chh := bh - 1.0\n',
     T*1 + 'var chh := bh - 1.0\n'
     + T*1 + 'if fit307 > 0: chh = sz307   # set 307 y\n'),
    (T*1 + 'var crc := Rect2(r.end.x - 5 - cw, r.position.y + 1 + (bh - chh) * 0.5, cw, chh)\n',
     T*1 + 'var crc := Rect2(r.end.x - 5 - cw, r.position.y + 1 + (bh - chh) * 0.5, cw, chh)\n'
     + T*1 + 'if fit307 > 0: crc.position.y = r.position.y + (st307 + sb307 - chh) * 0.5   # set 307 y\n'),
    (T*1 + 'var pfs := 11\n',
     T*1 + 'var pfs := 11\n'
     + T*1 + 'if fit307 > 0: pfs = clampi(roundi(chh * 0.73), 8, 11)   # set 307 y: price follows the coin (old 11 on 15)\n'),
]
if "fit307" not in s:
    for old, new in reps:
        assert s.count(old) == 1, old
        s = s.replace(old, new, 1)
open(p, "w", encoding="utf-8", newline="").write(s); print("r43.gd ok")
