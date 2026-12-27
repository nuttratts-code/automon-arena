# set 411zt: python patch_411zt.py  (bak-411zs -> g). Fire form 2 toned down a little (owner A1), fire form 3 without the sparks that float over from the attacker
import io, re
B = "D:/GitHub/automon-scratch/s411fx/bak-411zs/"
G = "D:/GitHub/automon-scratch/s411fx/g/scripts/ui/"

def do(name, edits, cut=()):
    s = io.open(B + name, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in edits:
        assert s.count(a) == 1, (name, s.count(a), a[:90])
        s = s.replace(a, b)
    for a, b in cut: # from a up to (not with) b
        assert s.count(a) == 1 and s.count(b) == 1, (name, a, b)
        s = s[:s.index(a)] + s[s.index(b):]
    if crlf: s = s.replace("\n", "\r\n")
    io.open(G + name, "w", encoding="utf-8", newline="").write(s)
    print("ok", name)

do("afx_swirl.gd", [
("const BALL := [0.45, 0.75, 1.0]\nconst BURST := [0.50, 0.78, 1.0]\n",
 "const BALL := [0.45, 0.62, 1.0]        # 411zt (owner A1): form 2 a little less in the eye, was 0.75 / burst 0.78 / tail 5.6\nconst BURST := [0.50, 0.65, 1.0]\n"),
("const TAIL := 5.6 ", "const TAIL := 4.0 "),
("""		if r.has("lean"): # 411zs D1: the sparks float over from the creature that leans
			if h < 0.30 and f.get("src") != null: V8._part(fx, f, "way9", [pick], Vector3.ZERO, 1.0, h, _float.bind(fx, f, foot + fx._up() * _heart(f)))
		elif h < 0.62: V8""",
"""		if not r.has("lean") and h < 0.62: V8""" ),
], cut=[("# form 3: the sparks leave the creature that leans", "static func _way(")])

do("attack_fx.gd", [
("const DARK := [0.0, 0.5, 1.0]    # how much of the night, per form\n",
 "const DARK := [0.0, 0.5, 1.0]    # how much of the night, per form\nconst FIRE_2 := 0.6              # 411zt (owner A1): fire form 2 gets only this much of its half night (= 0.3); lightning form 2 stays 0.5\n"),
("Color(sd, k, _dark_at(h, f[\"lv\"]), ", "Color(sd, k, _dark_of(f, h), "),
("			var dk := _dark_at(h, f[\"lv\"])\n", "			var dk := _dark_of(f, h)\n"),
("static func _dark_at(h: float, lv: int) -> float:",
 "static func _dark_of(f: Dictionary, h: float) -> float: return _dark_at(h, f[\"lv\"]) * (FIRE_2 if f[\"kind\"] == \"fire\" and int(f[\"lv\"]) == 2 else 1.0)\n\nstatic func _dark_at(h: float, lv: int) -> float:"),
])
