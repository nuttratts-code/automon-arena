# set 320 z3 (owner, 30 Nov): 2-tribe creatures = ข — second tribe medallion half behind the main one, 85 % of its size,
# bottom edges level (B2), 45 % of it hidden; name moves right after it (+ 3.5 units). S307DUAL=0 = main tribe only (round z).
# Usage: python s307z3-patch.py <g286>   (after s307z; backup r43.gd.s307z3)
import sys, os, shutil
p = os.path.join(sys.argv[1], "scripts", "ui", "r43.gd")
if not os.path.exists(p + ".s307z3"): shutil.copy(p, p + ".s307z3")
s = open(p, encoding="utf-8", newline="").read()
T = "\t"
anchor = T * 2 + 'ci.draw_texture_rect(_tex("medallion"), Rect2(bc - Vector2(md, md) * 0.5, Vector2(md, md)), false, _badge_col307(tk, tc, fa))'
dual = (T * 2 + 'if ts.size() > 1 and fit307 > 0 and OS.get_environment("S307DUAL") != "0":   # set 320 z3: second tribe behind, 85 %, bottom level\n'
        + T * 3 + 'var s2 := md * 0.85\n'
        + T * 3 + 'var r2 := Rect2(bc.x + md * 0.5 - 0.45 * s2, bc.y + md * 0.5 - s2, s2, s2)\n'
        + T * 3 + 'var tk2: String = BADGE50.FILE.get(str(ts[1]), "")\n'
        + T * 3 + 'var tc2: Color = cols[1] if cols.size() > 1 else tc\n'
        + T * 3 + 'ci.draw_texture_rect(_tex("medallion"), r2, false, _badge_col307(tk2, tc2, fa))\n'
        + T * 3 + 'ci.draw_texture_rect(_tex("medallion_spec"), r2, false, Color(1, 1, 1, fa))\n'
        + T * 3 + 'var gl2: Texture2D = BADGE50.glyph(str(ts[1]))\n'
        + T * 3 + 'if gl2 != null:\n'
        + T * 4 + 'var gs2 := s2 * 0.57\n'
        + T * 4 + 'ci.draw_texture_rect(gl2, Rect2(r2.get_center() - Vector2(gs2, gs2) * 0.5, Vector2(gs2, gs2)), false, Color(0.98, 0.965, 0.945, fa))\n')
nx_old = T + 'var room := r.size.x - nx307 - cw - 9\n'
nx_new = (T + 'if nx307 != 21.0 and ts.size() > 1 and OS.get_environment("S307DUAL") != "0": nx307 += sz307 * 0.85 * 0.55   # set 320 z3: name after the second icon\n'
          + nx_old)
if "s2 := md * 0.85" not in s:
    assert s.count(anchor) == 1 and s.count(nx_old) == 1
    s = s.replace(anchor, dual + anchor, 1).replace(nx_old, nx_new, 1)
open(p, "w", encoding="utf-8", newline="").write(s); print("r43.gd ok")
