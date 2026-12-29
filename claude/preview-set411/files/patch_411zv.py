# set 411zv: python patch_411zv.py  (bak-411zu -> g). First burst of the buff squares comes from round the body, some before it, some behind it.
# BUF.dim: 0 = look C1 (size + hidden by the body), 1 = look C2 (C1 + the squares behind are darker). Demo key D switches.
import io
S = "D:/GitHub/automon-scratch/s411fx/"
def do(src, dst, edits):
    s = io.open(S + src, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in edits:
        assert s.count(a) == 1, (src, s.count(a), a[:90])
        s = s.replace(a, b)
    if crlf: s = s.replace("\n", "\r\n")
    io.open(S + dst, "w", encoding="utf-8", newline="").write(s)
    print("ok", dst)

do("bak-411zu/afx_buf.gd", "g/scripts/ui/afx_buf.gd", [
("	} else if (kind == 4) { // the burst at the start: pieces of light in the size of the squares that fly apart\n		float N = 13.0; float open_ = 1.0 - pow(1.0 - clamp(h / 0.22, 0.0, 1.0), 2.0); float bits = 0.0; float warm_ = 0.0;\n",
 """	} else if (kind == 4) { // the burst at the start: pieces of light in the size of the squares. 411zv: they lie on a shell round the body and fly outwards; front > 0.5 = its half before the creature, else the half behind it; turn = 1: that half is darker
		p *= 1.6; // the quad is 1.6 x as big as the burst was
		float U = size.x / 3.2; vec2 ax = vec2(body.x * 0.95, body.y * 0.50) / U; float side = front > 0.5 ? 1.0 : -1.0;
		float N = 13.0; float open_ = 1.0 - pow(1.0 - clamp(h / 0.22, 0.0, 1.0), 2.0); float bits = 0.0; float warm_ = 0.0; float S = 1.0 + 0.50 * open_;
		vec2 C = vec2(0.0, 0.14 * body.y / U - side * 0.24 * ax.x * (0.35 + 0.65 * open_)); float many = clamp(0.55 / (ax.x * ax.y), 1.0, 1.6);
"""),
("			vec2 id = floor(p * N) + vec2(float(i), float(j)); float n = hash(id + seed); vec2 mid = id + vec2(hash(id + 3.1), hash(id + 7.7));\n",
 """			vec2 id = floor((p - C) / S * N) + vec2(float(i), float(j)); float n = hash(id + seed); vec2 mid = id + vec2(hash(id + 3.1), hash(id + 7.7));
			float e_ = length(mid / N / ax); if (e_ > 1.08 || (hash(id + seed + 5.3) < 0.5) != (front > 0.5) || hash(id + seed + 9.1) > (0.5 + 0.5 * smoothstep(0.3, 1.0, e_)) * many) continue;
			float deep_ = side * sqrt(max(1.0 - e_ * e_, 0.0)); // 1 = nearest, -1 = farthest
"""),
("			float r = length(mid / N); float s_ = mix(0.62, 0.24, smoothstep(0.03, 0.20, h)) * (0.6 + 0.7 * n) * step(r + (n - 0.5) * 0.4, mix(0.20, 0.95, open_)) * step(open_ * 0.95 - 0.30 + (n - 0.5) * 0.5, r + 0.05);\n			vec2 f = abs(p * N - mid); ",
 "			float r = length(mid / N); float s_ = mix(0.62, 0.24, smoothstep(0.03, 0.20, h)) * (0.6 + 0.7 * n) * (1.0 + 0.45 * deep_) * step(open_ * 0.95 - 0.30 + (n - 0.5) * 0.5, e_ + 0.05);\n			vec2 f = abs((p - C) * N - mid * S); "),
("		float e = 1.0 - smoothstep(0.17, 0.25, h); bits *= e;\n",
 "		float e = 1.0 - smoothstep(0.17, 0.25, h); bits *= e; if (front < 0.5) { blob = 0.0; g = 0.0; }\n"),
("a = clamp(max(bits, blob) * 0.92 + g * 0.30, 0.0, 1.0) * on;\n",
 "a = clamp(max(bits, blob) * 0.92 + g * 0.30, 0.0, 1.0) * on; if (front < 0.5) c *= 1.0 - 0.50 * turn;\n"),
("			card(fx, 4, false, 123, Vector2(big, big), foot + fx._up() * tall * 0.36, o)\n",
 """			for near in [0.0, 1.0]: # 411zv: half of the squares behind the creature
				card(fx, 4, near < 0.5, 114 if near < 0.5 else 123, Vector2(big, big) * 1.6, foot + fx._up() * tall * 0.36, o.merged({"front": near, "turn": dim}))
"""),
("# squares of light in the size of the creature's own pixels. buff = fly apart,",
 "static var dim := 0.0 # 411zv: 0 = the squares behind the body keep their colour, 1 = they are darker\n# squares of light in the size of the creature's own pixels. buff = fly apart,"),
("		var at := Vector2.ZERO\n		if heal:\n",
 "		var at := Vector2.ZERO\n		var near := 1.0 # 1 = before the body, -1 = behind it\n		if heal:\n"),
("""			at = Vector2(cos(a) * rx * (0.3 + 1.35 * e * (0.5 + 0.5 * k)), tall * 0.45 + sin(a) * tall * 0.75 * e * (0.5 + 0.5 * m) + tall * 0.18 * q * q)
""",
"""			var g := (float(i) + a / TAU) * TAU / 18.0 # 411zv: evenly round the body, feet to head, then straight outwards
			var y := lerpf(0.06, 0.96, fposmod(float(i) * 0.618 + k * 0.12, 1.0))
			var far := rx * (0.95 + 0.85 * e * (0.5 + 0.5 * k))
			near = cos(g)
			at = Vector2(sin(g) * far, tall * (y + (y - 0.42) * 0.60 * e * (0.5 + 0.5 * m) + 0.14 * q * q) - TILT * far * near)
			sz = maxf(px, sz + px * (1.0 if near > 0.35 else (-1.0 if near < -0.35 else 0.0))) # whole pixels
"""),
("		var p: Vector3 = foot + Vector3.RIGHT * at.x + fx._up() * at.y\n		fx._disc(2, p, sz * 0.5, c)\n",
 """		if near < 0.0: c = Color(c.r, c.g, c.b) * lerpf(1.0, 0.5, dim) + Color(0, 0, 0, c.a - lerpf(1.0, 0.5, dim)) # darker, not thinner
		var p: Vector3 = foot + Vector3.RIGHT * at.x + fx._up() * at.y
		fx._disc("g2" if near < 0.0 else 2, p, sz * 0.5, c) # g2 = the same squares, hidden by the creatures
"""),
("	fx._put(fx._air, [2])\n",
 "	fx._put(fx._air, [2])\n	fx._disc(\"g2\", Vector3.ZERO, 0.01, Color(1.0, 1.0, 1.0, 0.004))\n	fx._put(fx._ground, [\"g2\"])\n"),
])
do("bak-411zu/attack_fx.gd", "g/scripts/ui/attack_fx.gd", [
("		_mats[\"g%d\" % k] = _mat(k, true, 112)\n",
 "		_mats[\"g%d\" % k] = _mat(k, true, 112)\n	_mats[\"g2\"] = _mat(2, true, 115) # 411zv: squares behind a creature\n"),
("\"u0\", \"u6\", \"tu\"] + FIRE.LOOK.order(true))", "\"u0\", \"u6\", \"tu\", \"g2\"] + FIRE.LOOK.order(true))"),
])
do("bak-411zu-demo.gd", "g/scripts/fx411_demo.gd", [
("· X ฟื้นแบบสั้น (x8)\"\n",
 "· X ฟื้นแบบสั้น (x8)\"\n	lab.text += \"\\nเม็ดบัฟด้านหลังตัว: %s   ·   D สลับ C1 / C2 (แล้วเล่นบัฟให้ดู)\" % (\"C2 หรี่ลง\" if AFX.BUF.dim > 0.5 else \"C1 สีคงเดิม\")\n"),
("		KEY_H: buffs()\n",
 "		KEY_H: buffs()\n		KEY_D: # 411zv\n			AFX.BUF.dim = 1.0 - AFX.BUF.dim\n			_text()\n			buffs()\n"),
])
# the picture test: 6th argument = dim
do("g/out/chk411zu.gd", "g/out/chk411zv.gd", [
("	var what: String = A[4]\n", "	var what: String = A[4]\n	if A.size() > 5 and what != \"ring\": AFX.BUF.dim = float(A[5])\n"),
])
