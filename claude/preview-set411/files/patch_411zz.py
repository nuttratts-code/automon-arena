# set 411zz: what floats stands on the same middle as the light on the ground (the feet point of the hub), and the ground ring is as wide as what floats
# (owner A1 B1 C1). bak-411zx -> g


def do(name, pairs):
    s = open("bak-411zx/" + name, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:90])
        s = s.replace(a, b)
    open("g/scripts/ui/" + name, "w", encoding="utf-8", newline="").write(s.replace("\n", "\r\n") if crlf else s)


do("afx_buf.gd", [
    ("static func stands(v: Dictionary) -> Vector3:",
     "# 411zz: how far right of a creature's middle its feet point is (= the middle of its slot, the light on the ground, the HP bar), for things drawn\n"
     "# 0.5 nearer to the camera: without the second part they slide outwards, the more the further the creature stands from the middle of the screen\n"
     "static func axis(fx: Node3D, v: Dictionary) -> float:\n"
     "\tvar x: float = (v[\"shadow\"] as Node3D).position.x - (v[\"home\"] as Vector3).x\n"
     "\tvar cam: Camera3D = fx.get_viewport().get_camera_3d() if fx.is_inside_tree() else null\n"
     "\tif cam == null: return x\n"
     "\tvar to: Vector3 = cam.global_position - fx.to_global(v[\"home\"] as Vector3)\n"
     "\tvar deep_ := to.dot(cam.global_transform.basis.z)\n"
     "\treturn x if deep_ < 2.0 else x + (to.x - x) * 0.5 / deep_\n\n"
     "static func stands(v: Dictionary) -> Vector3:"),
    ("var foot: Vector3 = at + Vector3.RIGHT * b.get_center().x + fx._up() * b.position.y\n",
     "var foot: Vector3 = at + Vector3.RIGHT * axis(fx, v) + fx._up() * b.position.y # 411zz: before: the middle of the picture, tail and all\n"
     "\t\tvar skin: Vector3 = at + Vector3.RIGHT * b.get_center().x + fx._up() * (b.position.y + tall * 0.6) # the light ON the creature covers its picture\n"),
    ("card(fx, 1, true, 112, Vector2(rx, rx) * 3.3, ground, o, true)", "card(fx, 1, true, 112, Vector2(rx, rx) * 2.75, ground, o, true) # 411zz: ring = 1.10 x rx, as the shields"),
    ("card(fx, 2, true, 112, Vector2(rx, rx) * 3.4, ground,", "card(fx, 2, true, 112, Vector2(rx, rx) * 2.25, ground,"),
    ("card(fx, 2, true, 112, Vector2(rx, rx) * 3.7, ground, o, true)", "card(fx, 2, true, 112, Vector2(rx, rx) * 3.3, ground, o, true) # 411zz: as wide as the bands"),
    ("Vector2(rx * 2.2, tall * 1.2), foot + fx._up() * tall * 0.6, o.merged({\"on\": true}))", "Vector2(rx * 2.2, tall * 1.2), skin, o.merged({\"on\": true}))"),
    ("Vector2(rx * 2.2, tall * 1.2), foot + fx._up() * tall * 0.6, o.merged({\"on\": true, \"turn\": 1.0}))", "Vector2(rx * 2.2, tall * 1.2), skin, o.merged({\"on\": true, \"turn\": 1.0}))"),
])
do("afx_rev.gd", [
    ("Vector3.RIGHT * b.get_center().x + fx._up() * b.position.y", "Vector3.RIGHT * BUF.axis(fx, v) + fx._up() * b.position.y"),
    ("Vector2(rx, rx) * 3.9, ground", "Vector2(rx, rx) * 2.75, ground"),
])
s = open("bak-411zx/attack_fx.gd", encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in s else "\n"
do("attack_fx.gd", [
    ('"tall": b.size.y, "mid": b.get_center(), "wide": b.size.x, "off": _rest(s), "run": null, "src"',
     '"tall": b.size.y, "mid": Vector2(BUF.axis(self, v), b.get_center().y), "own": b.get_center(), "wide": b.size.x, "off": _rest(s), "run": null, "src"'),
    ('v["home"] + _to_cam() * 0.5 + Vector3.RIGHT * b.get_center().x + _up() * (b.position.y - 0.05)})',
     'v["home"] + _to_cam() * 0.5 + Vector3.RIGHT * BUF.axis(self, v) + _up() * (b.position.y - 0.05)})'),
    ('_curl(rng, at, mid, Vector2(float(f["wide"]), tall) * 0.52,', '_curl(rng, at, f.get("own", mid), Vector2(float(f["wide"]), tall) * 0.52,'),
])
print("ok")
