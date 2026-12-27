# set 411zs: python patch_411zs.py  (bak-411zr -> g). Nobody runs (lean), fire form 1 = thrown ball, form 2 = shooting star, form 3 = look 8 with floating sparks
import io
B = "D:/GitHub/automon-scratch/s411fx/bak-411zr/"
G = "D:/GitHub/automon-scratch/s411fx/g/scripts/ui/"

def do(name, edits, src=None, dst=None):
    s = io.open(src or B + name, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in edits:
        assert s.count(a) == 1, (name, s.count(a), a[:90])
        s = s.replace(a, b)
    if crlf: s = s.replace("\n", "\r\n")
    io.open(dst or G + name, "w", encoding="utf-8", newline="").write(s)
    print("ok", name)

# ---------- shared: the lean ----------
do("attack_fx.gd", [
("const BACK := [0.17, 0.33]  # … and back home\n",
"""const BACK := [0.17, 0.33]  # … and back home
static var runs := false    # 411zs (owner A, "for now"): nobody runs to its target, every attacker leans forward a little instead. true = the run as it was
const LEAN := 0.45          # how far (the fight's own short step is as far)
const LEAN_CAST := -0.22    # fire, lightning: all the way forward at this moment, the ball leaves
const LEAN_HIT := -0.01     # plain hit: together with the slash
"""),
('"off": _rest(s), "run": null})\n	if run:\n',
 '"off": _rest(s), "run": null, "src": _source(group, from_id, v)})\n	if run:\n'),
('		if run and id == main:\n			h["run"] = _plan_run(group, from_id, v, b)\n			if h["run"] != null:\n',
 '		if run and id == main:\n			h["run"] = _plan_run(group, from_id, v, b, LEAN_HIT)\n			if h["run"] != null and runs:\n'),
("func _plan_run(group: String, from_id: Variant, v: Dictionary, b: Rect2) -> Variant:\n",
"""static func _lean_to(ah: Vector3, th: Vector3) -> Vector3: # forward on the screen, whatever row the target stands in
	return Vector3(signf(th.x - ah.x) * LEAN, 0.0, clampf((th.z - ah.z) * 0.04, -0.10, 0.10))

# 411zs: where a thrown fire starts: the front of the attacker's body while it leans. null = nobody there
func _source(group: String, from_id: Variant, v: Dictionary) -> Variant:
	var a: Variant = stage.unit(group, from_id)
	if a == null or not is_instance_valid(a["spr"]):
		return null
	var ab := body(a["spr"])
	var d: Vector3 = v["home"] - a["home"]
	return (a["home"] as Vector3) + _lean_to(a["home"], v["home"]) + _to_cam() * 0.5 + Vector3.RIGHT * (ab.get_center().x + signf(d.x) * ab.size.x * 0.42) + _up() * (ab.get_center().y + ab.size.y * 0.12)

func _plan_run(group: String, from_id: Variant, v: Dictionary, b: Rect2, go: float = LEAN_CAST) -> Variant:
"""),
("	var side := signf(ah.x - th.x)\n	var x := th.x",
"""	var side := signf(ah.x - th.x)
	if not runs:
		return {"lean": go, "from": (a["spr"] as Sprite3D).position - ah, "to": _lean_to(ah, th), "side": side, "feet": (a["shadow"] as Node3D).position}
	var x := th.x"""),
("static func _run_off(r: Dictionary, h: float) -> Vector3: # where the attacker is, from its home\n",
"""static func _lean_off(r: Dictionary, h: float, stay: float = 0.0) -> Vector3: # 411zs: a little back, forward, wait for the hit, home
	var go: float = r["lean"]
	var to: Vector3 = r["to"]
	if h < go:
		return (r["from"] as Vector3).lerp(to * -0.25, smoothstep(go - 0.14, go - 0.08, h)).lerp(to, smoothstep(go - 0.08, go, h))
	return to * (1.0 - smoothstep(0.05 + stay, 0.24 + stay, h))

static func _run_off(r: Dictionary, h: float) -> Vector3: # where the attacker is, from its home
	if r.has("lean"): return _lean_off(r, h)
"""),
('	var r: Dictionary = f["run"]\n	var rng := RandomNumberGenerator.new()\n	rng.seed = int(f["seed"]) + 1300\n',
 '	var r: Dictionary = f["run"]\n	if r.has("lean"): return # 411zs: no way, no dust\n	var rng := RandomNumberGenerator.new()\n	rng.seed = int(f["seed"]) + 1300\n'),
("		if h < 0.0:\n			continue\n		if fire:\n",
 "		elif fire: FIRE.charge(self, f, h) # 411zs: the thrown ball of form 1\n		if h < 0.0:\n			continue\n		if fire:\n"),
])

do("afx_hit.gd", [
('	var r: Dictionary = f["run"]\n	if h <= 0.0: return fx._run_off(r, h)\n',
 '	var r: Dictionary = f["run"]\n	if r.has("lean"): # 411zs: one lean per attack, a small push for each further slash\n		var p := 0.0\n		for i in range(1, int(f["most"])): p = maxf(p, bump(h - float(f["gap"]) * i))\n		return fx._lean_off(r, h, float(f["stay"])) + (r["to"] as Vector3) * 0.25 * p\n	if h <= 0.0: return fx._run_off(r, h)\n'),
])

do("afx_fire.gd", [
("	if lv == 3 and SWIRL.pick > 0: # 411zm: draws itself before and after the hit\n",
 "	if (lv == 3 and SWIRL.pick > 0) or SWIRL.pick == 8: # 411zm: draws itself before and after the hit; 411zs: forms 1 + 2 too\n"),
("	if lv == 3 and SWIRL.pick > 0:\n		(v[", "	if (lv == 3 and SWIRL.pick > 0) or SWIRL.pick == 8:\n		(v["),
('	var way: Vector3 = r["to"]\n	if way.length() < 0.3: return\n	if lv == 3:\n',
 '	var way: Vector3 = r["to"]\n	if way.length() < 0.3 or r.has("lean"): return\n	if lv == 3:\n'),
])

# ---------- the ball ----------
do("afx_swirl.gd", [
("const TOP := 0.28 # look 3: s until the pillar is broken up to its top\n",
"""const TOP := 0.28 # look 3: s until the pillar is broken up to its top
# 411zs: form 1 = a small ball thrown in an arc (owner B2), form 2 = one big shooting star (C1), form 3 = look 8 as it was (D1). The same ball in all three
const BALL := [0.45, 0.75, 1.0]
const BURST := [0.50, 0.78, 1.0]
const FROM := [-0.24, -0.30]           # it leaves the creature / shows up in the sky
const SKY := Vector2(5.2, 7.4)         # form 2: where it comes from, seen from the target (x = towards the user's side)
const TAIL := 5.6                      # form 2: length of its tail
"""),
("float bit(float b, float n) { return step(0.5, mod(floor(b / n + 0.01), 2.0)); }\n",
"""float bit(float b, float n) { return step(0.5, mod(floor(b / n + 0.01), 2.0)); }
// 411zs, bit 4 = it flies: closed into a ball at the start already, not only just before the hit
float shape(float b) { return bit(b, 4.0) > 0.5 ? max(min(-0.25 + (t + 0.36) * 1.65, -0.045), t) : t; }
"""),
("	float T = t + 0.36; float c = tight(T); float up = max(q, 0.0);\n",
 "	float T = t + 0.36; float c = tight(shape(b) + 0.36); float up = max(q, 0.0);\n"),
("	if (k0.x > 39.5) { // the ball itself: 40 + bits | radius · height · seed\n",
"""	if (k0.x > 59.5) { // the tail of the shooting star: 60 · seed | back along x y · length · half width | height of its head
		float L = CUSTOM1.z * smoothstep(-0.33, -0.14, t) * (1.0 - smoothstep(0.0, 0.10, t));
		vec2 d = CUSTOM1.xy;
		vec2 q = vec2(0.0, CUSTOM2.x) + d * (UV.x * (L + CUSTOM1.w * 1.2) - CUSTOM1.w * 1.2) + vec2(-d.y, d.x) * c2.y * 1.5 * CUSTOM1.w;
		p += R * q.x + up_v * q.y;
		g = vec4(UV.x, c2.y * 1.5, L / CUSTOM1.w + 1.2, t); sd = k0.y;
	} else if (k0.x > 39.5) { // the ball itself: 40 + bits | radius · height · seed
"""),
("shut = tight(t + 0.36); wp = o.xy;\n", "shut = tight(shape(k0.x - 20.0) + 0.36); wp = o.xy;\n"),
("	if (k0.x > 39.5) { // the ball: a hot heart, a dark red rim, its skin turns with the flames. No light from above\n",
"""	if (k0.x > 59.5) { // the tail: flames torn off the ball, they stay behind while it falls; hot at the ball, dark red shreds at the end
		float u = g.x; float y = g.y; float a = u * g.z; float run = a * 0.62 - t * 21.0; // a = ball radii behind its front
		float n = vn(vec2(run, y * 2.4 + sd * 9.0)) * 0.62 + vn(vec2(run * 2.3, y * 5.0 + sd * 5.0)) * 0.38;
		float bow = min(a / 1.2, 1.0); // it wraps round the ball, no seam
		float wide = 1.16 * sqrt(max(1.0 - (1.0 - bow) * (1.0 - bow), 0.0)) * pow(1.0 - u, 0.85);
		float e = wide * (1.0 + (n - 0.5) * mix(0.30, 1.7, smoothstep(0.05, 0.55, u))) - abs(y + (n - 0.5) * 0.5 * u);
		e -= smoothstep(0.45, 1.0, u) * smoothstep(0.62, 0.30, n) * 0.55; // holes towards the end
		float aa = clamp(fwidth(e), 0.02, 0.15);
		float body = smoothstep(0.0, aa, e);
		float heat = 0.02 + 0.62 * clamp(e, 0.0, 1.0) + (n - 0.5) * 0.75 + 0.12 * (1.0 - u) - 0.10 * u;
		float ha = smoothstep(-0.55, 0.0, e) * (1.0 - body) * 0.26 * (1.0 - u) * smoothstep(1.5, 1.2, abs(y)) * smoothstep(0.0, 0.5, a);
		float on = smoothstep(-0.36, -0.30, t) * (1.0 - smoothstep(0.03, 0.10, t));
		c = (fire(heat) * body * (1.0 + 0.40 * smoothstep(0.75, 1.0, heat)) + vec3(1.0, 0.32, 0.05) * ha) * on; al = (body * 0.96 + ha * 0.20) * on;
	} else if (k0.x > 39.5) { // the ball: a hot heart, a dark red rim, its skin turns with the flames. No light from above
"""),
("		float k = smoothstep(-0.19, -0.07, t);\n		vec2 q = vec2(g.x * dir, g.y) / mix(0.45, 0.94, k);\n",
 "		float st = shape(b); float k = smoothstep(-0.19, -0.07, st);\n		vec2 q = vec2(g.x * dir, g.y) / mix(0.45, 0.94, k);\n"),
("		float heat = 0.06 + 0.70 * z * z", "		float heat = 0.06 + 0.16 * bit(b, 4.0) + 0.70 * z * z"),
("		float on = smoothstep(-0.19, -0.12, t) * (1.0 - smoothstep(0.0, 0.05, t));\n",
 "		float on = smoothstep(-0.19, -0.12, st) * (1.0 - smoothstep(0.0, 0.05, t));\n"),
("	} else if (k0.x > 19.5) { // the flames round it: e = how deep inside the flame, tones as looks 6 + 7\n		bool near = g.z >= 0.0 && wp.x > lim.x && wp.x < lim.y;\n",
 "	} else if (k0.x > 19.5) { // the flames round it: e = how deep inside the flame, tones as looks 6 + 7\n		bool near = g.z >= 0.0 && ((wp.x > lim.x && wp.x < lim.y) || (t < -0.04 && bit(k0.x - 20.0, 4.0) > 0.5));\n"),
# ---- draw
("# ---------- called for every picture of a form 3 fire, before and after the hit ----------\n",
"""# 411zs: how big the ball is, and its middle above the foot of the target (= heart_y() in the shader)
static func _ball(f: Dictionary) -> float:
	return clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.62, 0.72, 1.25) * (BALL[int(f["lv"]) - 1] if pick == 8 else 1.0)
static func _heart(f: Dictionary) -> float: return maxf(float(f["tall"]) * 0.52, _ball(f) * 0.88)

# where the ball of form 1 / 2 is when q (0 .. 1) of its way is done. to = the middle of the target's body
static func _path(fx: Node3D, f: Dictionary, to: Vector3, q: float) -> Vector3:
	var src: Variant = f.get("src")
	var side := 1.0 if src != null and (src as Vector3).x > to.x else -1.0
	if int(f["lv"]) == 2: return to + (Vector3.RIGHT * side * SKY.x + fx._up() * SKY.y) * (1.0 - q)
	var a: Vector3 = src if src != null else to + Vector3.RIGHT * side * 3.0
	return a.lerp(to, q) + fx._up() * clampf(a.distance_to(to) * 0.20, 0.7, 1.7) * 4.0 * q * (1.0 - q)
static func _done(lv: int, h: float) -> float: # how much of the way, h s from the hit
	var q := clampf(1.0 - h / FROM[lv - 1], 0.0, 1.0)
	return q if lv == 1 else pow(q, 1.25) # the star falls faster and faster
static func _when(lv: int, q: float) -> float: return FROM[lv - 1] * (1.0 - (q if lv == 1 else pow(q, 0.8)))

# ---------- called for every picture of a form 3 fire, before and after the hit ----------
"""),
('	if h >= 0.0: V8.mark(fx, f, h)\n	var warm :=', '	if h >= 0.0: V8.mark(fx, f, h)\n	var lv: int = f["lv"]\n	var warm :='),
('	fx._flat("u1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 3.4, Color(1.0, 0.42, 0.08, clampf(0.34 * warm, 0.0, 1.0)))\n	if f["run"] != null:\n		var r: Dictionary = f["run"]\n		if h < 0.62:',
"""	if lv < 3:
		_small(fx, f, h, foot, hw, warm)
		return
	fx._flat("u1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 3.4, Color(1.0, 0.42, 0.08, clampf(0.34 * warm, 0.0, 1.0)))
	if f["run"] != null:
		var r: Dictionary = f["run"]
		if r.has("lean"): # 411zs D1: the sparks float over from the creature that leans
			if h < 0.30 and f.get("src") != null: V8._part(fx, f, "way9", [pick], Vector3.ZERO, 1.0, h, _float.bind(fx, f, foot + fx._up() * _heart(f)))
		elif h < 0.62:"""),
("static func _way(fx: Node3D, f: Dictionary, r: Dictionary) -> Array:\n",
"""# 411zs: forms 1 + 2. One mesh per strike, built at the target; before the hit it is moved along its way as a whole
static func _small(fx: Node3D, f: Dictionary, h: float, foot: Vector3, hw: float, warm: float) -> void:
	var lv: int = f["lv"]
	var to: Vector3 = foot + fx._up() * _heart(f)
	var feet: Vector3 = (f["feet"] as Vector3) + Vector3(0, 0.05, 0)
	var last: float = fx.LAST[lv - 1]
	fx._flat("u1", feet, 3.4 * BURST[lv - 1], Color(1.0, 0.42, 0.08, clampf((0.30 if lv == 1 else 0.34) * warm, 0.0, 1.0)))
	var at := Vector3.ZERO
	if h < 0.0:
		var q := _done(lv, h)
		at = _path(fx, f, to, q) - to
		if lv == 1: # its light runs along on the ground
			fx._flat("u1", feet + Vector3(at.x, 0.0, at.z), 1.5, Color(1.0, 0.42, 0.08, 0.16 * smoothstep(-0.34, -0.24, h) * (1.0 - q)))
	if lv == 2 and h < FROM[1]: return # still far up in the sky
	if h < 0.45: V8._part(fx, f, "way9", [pick], Vector3.ZERO, 1.0, h, _trail.bind(fx, f, to))
	V8._part(fx, f, "fire9", [pick, hw, foot], at, 1.0 - smoothstep(last - 0.05, last, h), h, _make.bind(fx, f, foot, hw))

# pixel sparks the ball loses on its way (forms 1 + 2)
static func _trail(fx: Node3D, f: Dictionary, to: Vector3) -> Array:
	var lv: int = f["lv"]
	var s := RandomNumberGenerator.new()
	s.seed = int(f["seed"]) + 707
	var px := minf(float(f["px"]), 0.05)
	var r := _ball(f) * 0.50
	var out := []
	var many := 90 if lv == 1 else 110
	for i in many:
		var q := (i + s.randf()) / many
		var p := _path(fx, f, to, q)
		var go := (_path(fx, f, to, minf(q + 0.05, 1.0)) - _path(fx, f, to, maxf(q - 0.05, 0.0))) * s.randf_range(0.2, 1.4)
		_square(out, p, Vector2(s.randf_range(-r, r), s.randf_range(-r, r)), Vector2(go.x + s.randf_range(-0.7, 0.7), go.dot(fx._up()) + s.randf_range(-0.4, 0.9)), px, [1, 1, 2, 2, 2, 3][s.randi_range(0, 5)], _when(lv, q) + s.randf_range(0.0, 0.025), s.randf_range(0.14, 0.34), 3.0, 3.0, -9.0, s.randf())
	return [["xf9", out]]

# form 3: the sparks leave the creature that leans, float over in loose arcs and are there when the flames close
static func _float(fx: Node3D, f: Dictionary, to: Vector3) -> Array:
	var from: Vector3 = f["src"]
	var s := RandomNumberGenerator.new()
	s.seed = int(f["seed"]) + 505
	var px := minf(float(f["px"]), 0.05)
	var d := Vector2((to - from).x, (to - from).dot(fx._up()))
	var out := []
	for i in 95:
		var q := (i + s.randf()) / 95.0
		var born := -0.35 + 0.17 * q
		var fly := -0.03 - born + s.randf_range(-0.05, 0.03) # it arrives round the hit
		var a := Vector2(s.randf_range(-0.40, 0.25) * signf(d.x), s.randf_range(-0.45, 0.45))
		var b := d + Vector2(s.randf_range(-0.55, 0.55), s.randf_range(-0.60, 0.60))
		var fall := s.randf_range(-4.0, 26.0) # how high its arc goes
		var drag := 0.4
		var k := drag / (1.0 - exp(-drag * fly))
		var v := (b - a) * k + Vector2(0.0, 0.5 * fall * fly * fly * k)
		_square(out, from, a, v, px, [1, 1, 1, 2, 2, 3][s.randi_range(0, 5)], born, fly / 0.90, drag, fall, -9.0, s.randf())
	return [["xf9", out]]

static func _way(fx: Node3D, f: Dictionary, r: Dictionary) -> Array:
"""),
("	var many: int = MANY[m]\n", "	var lv: int = f[\"lv\"] if m == 8 else 3\n	var many: int = MANY[m] - 3 + lv\n	var bz: float = BURST[lv - 1]\n"),
('	var ball := clampf(maxf(tall, float(f["wide"])) * 0.62, 0.72, 1.25) # look 8\n', "	var ball := _ball(f) # look 8\n"),
("		bits = 0.0 if right else 8.0\n", "		bits = (0.0 if right else 8.0) + (4.0 if lv < 3 else 0.0)\n	var cut: int = [20, 28, 36][lv - 1]\n"),
("			for k in 36:\n", "			for k in cut:\n"),
("Color(20.0 + bits, i, k / 36.0, (k + 1) / 36.0)", "Color(20.0 + bits, i, float(k) / cut, float(k + 1) / cut)"),
("		front.push_front([foot, Color(40.0 + bits, 0, 0, 0), Color(ball, tall, sd, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])\n",
"""		front.push_front([foot, Color(40.0 + bits, 0, 0, 0), Color(ball, tall, sd, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
		if lv == 2:
			var d := (_path(fx, f, foot, 0.0) - foot).normalized()
			front.push_front([foot, Color(60, sd * 50.0, 0, 0), Color(d.x, d.dot(fx._up()), TAIL, ball), Color(heart.y, 0, 0, 0), Color(1, 1, 1, 1)])
"""),
("	for i in [0, 9, 14, 6, 10, 11, 11, 11, 14][m]:\n", "	var rays: int = [0, 9, 14, 6, 10, 11, 11, 11, 14][m] if lv == 3 else [0, 7, 11][lv]\n	for i in rays:\n"),
("/ [0, 9, 14, 1, 1, 11, 11, 11, 14][m]\n", "/ (float(rays) if m >= 8 else float([0, 9, 14, 1, 1, 11, 11, 11, 14][m]))\n"),
("Color(o.x + d.x * hw * 0.45, o.y + d.y * tall * 0.30, s.randf_range(0.55, 1.15), s.randf_range(0.045, 0.085)), Color(d.x, d.y, s.randf_range(9.0, 17.0), 0)",
 "Color(o.x + d.x * hw * 0.45 * bz, o.y + d.y * tall * 0.30 * bz, s.randf_range(0.55, 1.15) * bz, s.randf_range(0.045, 0.085)), Color(d.x, d.y, s.randf_range(9.0, 17.0) * bz, 0)"),
("	for i in [0, 170, 190, 230, 170, 230, 230, 230, 220][m]:\n", "	for i in ([0, 170, 190, 230, 170, 230, 230, 230, 220][m] if lv == 3 else [0, 80, 150][lv]):\n"),
("speed * 1.5 + Vector2(0, 0.9)\n", "speed * 1.5 * bz + Vector2(0, 0.9)\n				if lv < 3: life *= [0.52, 0.74][lv - 1]\n"),
("[0.0, 1.10, 1.25, 0.95, 1.0, 1.15, 1.15, 1.15, 1.15][m] * hw, 0)", "[0.0, 1.10, 1.25, 0.95, 1.0, 1.15, 1.15, 1.15, 1.15][m] * hw * bz, 0)"),
])

# ---------- the demo: forms 1, 2, 3 in turn ----------
D = "D:/GitHub/automon-scratch/s411fx/"
do("demo", [
("var only3 := true # 411zm: with nothing pressed only form 3 strikes, so the looks can be compared",
 "var only3 := false # 411zs: with nothing pressed forms 1, 2, 3 strike in turn (true = only form 3, as in 411zm)"),
], D + "bak-411zr-demo.gd", D + "g/scripts/fx411_demo.gd")
