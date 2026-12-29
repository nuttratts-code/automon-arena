# set 415t: a creature that shakes (hurt, fall) shakes alone: its marks (burn, shock, buff chips) stand where they stand when nothing moves it.
# usage: python -I t_build.py <game root>. On top of 415s; backup s339zzf/bak-415t-scripts
import sys
p = sys.argv[1] + "/scripts/ui/battle_team.gd"
assert "s339zzf" in p, "only the sample"
s = open(p, encoding="utf-8", newline="").read()
for a, b in [
    ("	var inv := get_global_transform_with_canvas().affine_inverse()\n	var r: Variant = null\n	for c in [u.position, u.end]:",
     "	var inv := get_global_transform_with_canvas().affine_inverse()\n	var off: Vector2 = s.get_meta(\"off411\", s.offset)   # set 415t (owner): where its picture stands at rest, a shake (attack_fx.gd jerk, afx_fall.gd) moves the creature alone\n	var r: Variant = null\n	for c in [u.position, u.end]:"),
    ("(o.x + float(c.x) + s.offset.x) * s.pixel_size, (-(o.y + float(c.y)) + s.offset.y)", "(o.x + float(c.x) + off.x) * s.pixel_size, (-(o.y + float(c.y)) + off.y)"),
]:
    if s.count(a) != 1:
        a, b = a.replace("\n", "\r\n"), b.replace("\n", "\r\n")
    assert s.count(a) == 1, a[:60]
    s = s.replace(a, b)
open(p, "w", encoding="utf-8", newline="").write(s)
print("ok")
