# set 321 (owner, 30 Nov): tribe badge = GPT coin, attempt 2 (S321-coin2_<tribe>.png, painted per tribe, colours ก =
# equal lightness) drawn UNTINTED, no orb highlight layer, owner glyph 74 % (was 57 %). Main + second (dual) badge.
# S321COIN=0 = round g/z3 orb. Usage: python s321coin-patch.py <g286>   (after s307z3; backup r43.gd.s321coin)
import sys, os, shutil
here = os.path.dirname(os.path.abspath(__file__))
g = sys.argv[1]
for t in ["steel", "fire", "bolt", "wind", "spirit", "fiend"]:
    shutil.copy(os.path.join(here, "S321-coin2_%s.png" % t), os.path.join(g, "ui_r48", "badge_coin_%s.png" % t))
p = os.path.join(g, "scripts", "ui", "r43.gd")
if not os.path.exists(p + ".s321coin"): shutil.copy(p, p + ".s321coin")
s = open(p, encoding="utf-8", newline="").read()
T = "\t"
rep = [
    (T * 3 + 'ci.draw_texture_rect(_tex("medallion"), r2, false, _badge_col307(tk2, tc2, fa))\n'
     + T * 3 + 'ci.draw_texture_rect(_tex("medallion_spec"), r2, false, Color(1, 1, 1, fa))\n',
     T * 3 + '_badge321(ci, r2, tk2, tc2, fa)   # set 321: GPT coin (S321COIN=0 = orb)\n'),
    (T * 4 + 'var gs2 := s2 * 0.57\n', T * 4 + 'var gs2 := s2 * _glyph321()\n'),
    (T * 2 + 'ci.draw_texture_rect(_tex("medallion"), Rect2(bc - Vector2(md, md) * 0.5, Vector2(md, md)), false, _badge_col307(tk, tc, fa))   # set 307 g: card body hue (owner G1)\n'
     + T * 2 + 'ci.draw_texture_rect(_tex("medallion_spec"), Rect2(bc - Vector2(md, md) * 0.5, Vector2(md, md)), false, Color(1, 1, 1, fa))   # set 307 c\n',
     T * 2 + '_badge321(ci, Rect2(bc - Vector2(md, md) * 0.5, Vector2(md, md)), tk, tc, fa)   # set 321: GPT coin (S321COIN=0 = set 307 g orb)\n'),
    (T * 3 + 'var gs := md * 0.57\n', T * 3 + 'var gs := md * _glyph321()\n'),
]
if "_badge321(" not in s:
    for a, b in rep:
        assert s.count(a) == 1, a[:60]
        s = s.replace(a, b, 1)
    s = s.rstrip("\n") + "\n\n" + (
        'static func _badge321(ci: CanvasItem, rr: Rect2, tk: String, tc: Color, fa: float) -> void:   # set 321: coin badge per tribe\n'
        + T + 'if OS.get_environment("S321COIN") != "0" and tk != "":\n'
        + T * 2 + 'ci.draw_texture_rect(_tex("badge_coin_" + tk), rr, false, Color(1, 1, 1, fa))\n'
        + T * 2 + 'return\n'
        + T + 'ci.draw_texture_rect(_tex("medallion"), rr, false, _badge_col307(tk, tc, fa))\n'
        + T + 'ci.draw_texture_rect(_tex("medallion_spec"), rr, false, Color(1, 1, 1, fa))\n\n'
        + 'static func _glyph321() -> float:   # set 321: owner glyph 74 % on the coin (orb 57 %)\n'
        + T + 'return 0.57 if OS.get_environment("S321COIN") == "0" else 0.74\n')
open(p, "w", encoding="utf-8", newline="").write(s); print("r43.gd ok")
