extends RefCounted
# set 411zzb (owner's two pictures): form 1 = a hollow ball of lightning, thrown from the attacker into the target in an arc, a broken bolt waves
# behind it. Form 2 = the strike from the sky as before 411zza (attack_fx.gd _strike_big). Form 3 = three of form 1's balls go round the target,
# lightning between them, close in on its middle, then the sky strikes, then it all bursts.
# Built from seed + time only, as everything else. h = seconds after the hit.
const GROW := -0.35         # form 1: the ball grows at the attacker
const LEAVES := -0.24       # form 1: … and leaves (as the fire ball)
const HOLD := 0.05          # a small arc keeps its shape this long
const COME := [-0.70, -0.56] # form 3: the balls light up (-0.70 = LEAD3 in attack_fx.gd)
const SHUT := [-0.26, -0.08] # form 3: they close in
const SKY := -0.055         # form 3: the bolt leaves the sky, it is down 0.03 s later
const ROUND := 1.15         # form 3: how often they go round
static var lines := 1       # form 3: 1 = one thick bolt, 4 = four, then the thick one (owner c: show both)

const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform vec3 main_c; uniform vec3 core_c; uniform vec3 rim_c;
const float OUT = 1.8; // half the quad, ball = 1
varying flat vec4 k; // x hot (0 glass .. 1 full of light) · a strength
varying flat vec2 st; // seed, time
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() { k = COLOR; st = UV2; }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * OUT; p.y = -p.y;
	float d = length(p);
	vec2 dir = p / max(d, 0.001);
	float aa = max(fwidth(d), 0.01);
	float in_ = 1.0 - smoothstep(1.0 - aa, 1.0 + aa, d);
	float n = vn(dir * 1.5 + vec2(st.x * 61.0 + st.y * 5.0, st.y * -4.0)); // the edge is not lit evenly, the bright part wanders
	float w = vn(p * 4.4 + vec2(st.y * 6.0, st.x * 17.0));
	float band = pow(min(d, 1.0), 8.0) * in_ * (0.30 + 0.90 * n);
	float line = exp(-pow((d - 0.94) / 0.055, 2.0)) * (0.35 + 0.75 * n);
	float wisp = smoothstep(0.55, 0.90, w) * in_ * 0.20 * d;
	float glow = exp(-max(d - 0.97, 0.0) * 4.2) * (1.0 - in_) * (1.0 - smoothstep(1.25, OUT, d));
	float gloss = in_ * smoothstep(0.62, 0.80, d) * (1.0 - smoothstep(0.80, 0.90, d)) * smoothstep(0.55, 0.95, dir.y);
	vec3 c = vec3(0.07, 0.02, 0.16) * in_ * 0.68 + main_c * (band + wisp) + rim_c * glow * 0.85;
	float a = in_ * 0.68 + band * 0.32 + wisp * 0.3 + glow * 0.62;
	c = mix(c, core_c, clamp(line, 0.0, 1.0)); a = max(a, line);
	c += vec3(0.9) * gloss * 0.30;
	float heart = 1.0 - smoothstep(0.25, 0.95, d);
	vec3 full = mix(main_c, core_c, heart) * in_ + main_c * glow; // hot: full of light, a wide yellow glow
	c = mix(c, full, k.x); a = mix(a, max(in_, glow * 0.8), k.x);
	ALBEDO = c * k.a; ALPHA = clamp(a, 0.0, 1.0) * k.a;
}
"""

static func mats(fx: Node3D) -> void: # oa = behind the creature, ob = in front
	for k in ["oa", "ob"]:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SH % ("stencil_mode read, compare_not_equal, 7;" if k == "oa" else "")
		m.render_priority = 114 if k == "oa" else 120
		fx._mats[k] = m
	wear(fx)

static func wear(fx: Node3D) -> void:
	var p: Dictionary = fx.LOOKS[fx.look]
	for k in ["oa", "ob"]:
		for c in ["main", "core", "rim"]: fx._mats[k].set_shader_parameter(c + "_c", Vector3(p[c].r, p[c].g, p[c].b))

static func warm(fx: Node3D) -> void: # drawn once at strength 0 when the fight opens, with every other material of the lightning, so the first strike does not stop the picture
	fx._q = {}
	for back in [true, false]: _orb(fx, back, Vector3.ZERO, 0.1, 0.0, 0.0, 0.0, 0.0)
	var under := ["b1", "g3", "b1a", "y1", "y2", "y3"]
	var over := [1, 5, 0, 2, "z1", "z2", "z3"]
	for k in under + over: fx._q[k] = [[Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3(0.1, 0.1, 0), Vector3.UP * 0.1, Color(0, 0, 0, 0)]]
	fx._put(fx._ground, ["oa"] + under)
	fx._put(fx._air, ["ob"] + over)

static func _side(fx: Node3D, a: Vector3, b: Vector3) -> Vector3: # across the line from a to b, on the screen
	var d := b - a
	var up: Vector3 = fx._up()
	var s := Vector2(d.x, d.dot(up)).normalized().orthogonal()
	return Vector3.RIGHT * s.x + up * s.y

# a bolt through points in the world, w = half width at each point. Three layers, each over ALL bolts (rim, yellow, white middle): where strokes
# meet or cross they melt into one shape, no seams. back = behind the creature. It fades by getting thinner, not by turning see-through
static func _line(fx: Node3D, back: bool, pts: Array, w: Array, gaps: float = 0.0, rng: RandomNumberGenerator = null) -> void:
	var n := pts.size()
	if n < 2: return
	var p: Dictionary = fx.LOOKS[fx.look]
	var lay := [[1.9, Color(p["rim"], 0.62)], [0.74, p["main"]], [0.30, p["core"]]] # the rim is a soft glow
	for i in n - 1:
		if gaps > 0.0 and rng.randf() < gaps: continue
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var side := _side(fx, a, b)
		var d := (b - a).normalized()
		for k in 3:
			var wa: float = float(w[i]) * float(lay[k][0])
			var wb: float = float(w[i + 1]) * float(lay[k][0])
			var a1 := a - d * wa * (0.55 if i > 0 else 0.0)
			var b1 := b + d * wb * (0.55 if i < n - 2 else 0.0)
			fx._quad(("y%d" if back else "z%d") % (k + 1), a1 - side * wa, a1 + side * wa, b1 + side * wb, b1 - side * wb, lay[k][1])

# the zigzag of the lightning sign: long strokes forward, short ones back
static func _zig(fx: Node3D, r: RandomNumberGenerator, a: Vector3, b: Vector3, m: int, amp: float) -> Array:
	var s := _side(fx, a, b) * (1.0 if r.randf() < 0.5 else -1.0)
	var pts := [a]
	for i in m:
		var q := (float(i) + r.randf_range(0.36, 0.64)) / float(m)
		var back := r.randf_range(0.08, 0.20) / float(m)
		var am := amp * r.randf_range(0.65, 1.15)
		pts.append(a.lerp(b, q + back) + s * am)
		pts.append(a.lerp(b, q - back) - s * am)
	pts.append(b)
	return pts

static func _cut(pts: Array, from: float, to: float) -> Array: # the part of a line between two shares of its length
	var n := pts.size() - 1
	var out := []
	var a := clampf(from, 0.0, 1.0) * n
	var b := clampf(to, 0.0, 1.0) * n
	if b - a < 0.02: return out
	out.append((pts[int(a)] as Vector3).lerp(pts[mini(int(a) + 1, n)], a - floorf(a)))
	for i in range(int(a) + 1, int(ceilf(b))): out.append(pts[i])
	out.append((pts[mini(int(b), n)] as Vector3).lerp(pts[mini(int(b) + 1, n)], b - floorf(b)))
	return out

static func _mid(fx: Node3D, f: Dictionary, v: Dictionary) -> Vector3:
	var m: Vector2 = f["mid"]
	return (v["home"] as Vector3) + fx._to_cam() * 0.5 + Vector3.RIGHT * m.x + fx._up() * m.y

# ---------- the ball ----------
static func _r(f: Dictionary) -> float: # across = about 45 % of the creature, as the fire ball
	return clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.225, 0.30, 0.52)

static func _orb(fx: Node3D, back: bool, at: Vector3, r: float, sd: float, t: float, hot: float, al: float) -> void:
	var x := Vector3.RIGHT * r * 1.8
	var y: Vector3 = fx._up() * r * 1.8
	var key := "oa" if back else "ob"
	if not fx._q.has(key): fx._q[key] = []
	fx._q[key].append([at - x + y, at + x + y, at + x - y, at - x - y, Color(hot, 0, 0, clampf(al, 0.0, 1.0)), Vector2(sd, t)])

# the ball with the little arcs that crawl on it and stick out over its edge
static func ball(fx: Node3D, back: bool, at: Vector3, r: float, seed_: int, h: float, al: float = 1.0) -> void:
	_orb(fx, back, at, r, float(seed_ % 97) / 97.0, h + 1.0, 0.0, al)
	var g := RandomNumberGenerator.new()
	for i in 4:
		g.seed = seed_ + i * 53 + int((h + 2.0) / HOLD + i * 0.25) * 131 # they do not all jump at once
		var a := g.randf_range(0.0, TAU)
		var span := g.randf_range(0.7, 1.5) * (1.0 if g.randf() < 0.5 else -1.0)
		var r0 := g.randf_range(0.55, 1.0)
		var r1 := g.randf_range(0.80, 1.25)
		var pts := []
		var w := []
		for j in 6:
			var q := float(j) / 5.0
			var o := Vector2.from_angle(a + span * q) * (lerpf(r0, r1, q) + (0.10 if j % 2 == 0 else -0.10) * g.randf_range(0.4, 1.2)) * r
			pts.append(at + Vector3.RIGHT * o.x + fx._up() * o.y)
			w.append(r * (0.16 if i == 0 else 0.10) * sin(PI * (0.12 + 0.76 * q)) * al)
		_line(fx, back, pts, w)

# ---------- form 1 ----------
static func _fly(fx: Node3D, a: Vector3, b: Vector3, q: float) -> Vector3: # the arc of the fire ball
	return a.lerp(b, q) + fx._up() * clampf(a.distance_to(b) * 0.20, 0.7, 1.7) * 4.0 * q * (1.0 - q)

static func shot(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if f["src"] == null or h < GROW or h > 0.16: return
	var a: Vector3 = f["src"]
	var b := _mid(fx, f, v)
	var r := _r(f)
	var q := clampf(1.0 - h / LEAVES, 0.0, 1.0)
	var at := _fly(fx, a, b, q)
	if h < 0.0:
		var k := smoothstep(GROW, LEAVES, h)
		ball(fx, false, at, r * (0.25 + 0.75 * k), int(f["seed"]), h, minf(1.0, k * 1.6))
	elif h < 0.08: _orb(fx, false, at, r * (1.0 + 1.1 * h / 0.08), 0.3, h, 1.0, 1.0 - h / 0.08) # it breaks open on the body
	# the broken bolt behind it: pieces that stay where the ball has passed, wave, get short and thin
	var far := a.distance_to(b) * 1.12
	var n := clampi(int(far / 0.62), 5, 16)
	var g := RandomNumberGenerator.new()
	for i in n:
		var s0 := (float(i) + 0.05) / n
		var k := 1.0 - (h - LEAVES * (1.0 - s0)) / 0.15 # 1 = the ball is just here
		if k > 1.0 or k <= 0.0: continue
		g.seed = int(f["seed"]) + 700 + i * 37 + int((h + 1.0) / HOLD) * 131
		var s1 := minf(s0 + (0.40 + 0.62 * k) / n, q - (r * 0.8 / far if h < 0.0 else 0.0))
		if s1 - s0 < 0.08 / n: continue
		var pts := []
		var w := []
		for j in 6:
			var u := float(j) / 5.0
			var s := lerpf(s0, s1, u)
			var off := sin(s * far * 2.6 + float(int(f["seed"]) % 7)) * r * 0.55 * minf(1.0, (q - s) * far / (r * 1.6)) # on the ball it is on its middle
			pts.append(_fly(fx, a, b, s) + fx._up() * (off + g.randf_range(-0.05, 0.05)))
			w.append(r * 0.36 * pow(k, 0.8) * sin(PI * (0.10 + 0.80 * u)) * g.randf_range(0.85, 1.15))
		_line(fx, false, pts, w)

static func burst1(fx: Node3D, f: Dictionary, at: Vector3, star: Vector2, low: Vector2, h: float) -> void: # where it lands
	var c: Color = fx.COL
	var r := RandomNumberGenerator.new()
	var o: Vector3 = at + Vector3.RIGHT * star.x + fx._up() * star.y
	if h < 0.15:
		var q := h / 0.15
		r.seed = int(f["seed"]) + 77 + int(h / 0.05) * 9
		for i in 7: # short zigzags thrown out to all sides
			var an := (float(i) + r.randf_range(-0.3, 0.3)) / 7.0 * TAU
			var d: Vector3 = Vector3.RIGHT * cos(an) + fx._up() * sin(an)
			var ln := r.randf_range(0.95, 1.55) * (0.75 + 0.35 * q)
			var w := 0.12 * (1.0 - q * 0.75)
			_line(fx, false, _zig(fx, r, o + d * (0.15 + 0.5 * q), o + d * ln, 1, 0.13), [w, w, w * 0.8, 0.0])
	var fl := exp(-h * 20.0)
	fx._disc(1, o, 0.95 * (0.7 + 0.3 * fl), Color(c.r, c.g, c.b, minf(1.0, fl * 1.2)))
	fx._flat("b1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 1.4, Color(c.r, c.g, c.b, 0.55 * exp(-h * 9.0)))

# ---------- form 3 ----------
static func _jag(fx: Node3D, g: RandomNumberGenerator, a: Vector3, b: Vector3, n: int, amp: float) -> Array: # a bolt with a few hard corners, always forward
	var s := _side(fx, a, b)
	var pts := [a]
	var sg := 1.0 if g.randf() < 0.5 else -1.0
	for i in n:
		pts.append(a.lerp(b, (float(i) + g.randf_range(0.70, 1.30)) / float(n + 1)) + s * sg * amp * g.randf_range(0.25, 1.0))
		if g.randf() < 0.75: sg = -sg
	pts.append(b)
	return pts

static func _size(f: Dictionary) -> Vector2: # half width, height of what goes on round it
	return Vector2(clampf(float(f["wide"]) * 0.5 + 0.62, 1.20, 2.6), clampf(float(f["tall"]) * 1.25 + 0.55, 1.9, 5.0))

# a bolt round the body: what is farther than its middle goes behind it
static func _round(fx: Node3D, pts: Array, w: Array, mid_z: float, gaps: float = 0.0, g: RandomNumberGenerator = null) -> void:
	var from := 0
	for i in pts.size() - 1:
		var back := ((pts[i] as Vector3).z + (pts[i + 1] as Vector3).z) * 0.5 < mid_z
		var next := i + 2 < pts.size() and ((pts[i + 1] as Vector3).z + (pts[i + 2] as Vector3).z) * 0.5 < mid_z
		if i + 2 < pts.size() and next == back: continue
		_line(fx, back, pts.slice(from, i + 2), w.slice(from, i + 2), gaps, g)
		from = i + 1

static func orbs(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if h < COME[0] or h > 0.10: return
	var m := _mid(fx, f, v)
	var c: Color = fx.COL
	var sz := _size(f)
	var r := _r(f)
	var on := smoothstep(COME[0], COME[1], h)
	var shut := pow(smoothstep(SHUT[0], SHUT[1], h), 1.5)
	var gone := smoothstep(-0.115, -0.075, h) # the three are one
	fx._flat("b1", _foot(fx, f, v) + Vector3(0, 0.05, 0), sz.x * 1.8, Color(c.r, c.g, c.b, 0.45 * on * (1.0 - smoothstep(0.0, 0.10, h))))
	var place := func(i: int, t: float) -> Vector3:
		var q := clampf((t - COME[0]) / (SHUT[1] - COME[0]), 0.0, 1.0)
		var an := float(int(f["seed"]) % 100) * 0.063 + (float(i) / 3.0 + ROUND * (0.45 * q + 0.55 * q * q)) * TAU
		var rad := sz.x * (1.0 - pow(smoothstep(SHUT[0], SHUT[1], t), 1.5))
		return m + Vector3(cos(an) * rad, 0.0, sin(an) * rad) - fx._up() * sin(an) * rad * 0.26 # leant towards us, so the triangle can be seen
	if gone < 1.0:
		var at := []
		for i in 3: at.append(place.call(i, h))
		var g := RandomNumberGenerator.new()
		var step := int((h + 1.0) / HOLD)
		var tie := smoothstep(-0.60, -0.48, h) * (1.0 - smoothstep(-0.17, -0.11, h))
		if tie > 0.01: # lightning from ball to ball: a thick bolt, two thin ones, a broken one
			for e in [[0, 1, 0.115, 0.20, 0.0], [1, 2, 0.050, 0.34, 0.0], [1, 2, 0.040, 0.24, 0.0], [2, 0, 0.060, 0.22, 0.40]]:
				g.seed = int(f["seed"]) + 900 + step * 77 + int(e[0]) * 311 + int(e[3] * 100.0) + g.randi() % 7
				var pts := _jag(fx, g, at[e[0]], at[e[1]], 5 if e[4] == 0.0 else 8, float(e[3]) * (1.0 - 0.7 * shut))
				var w := []
				for p in pts: w.append(float(e[2]) * tie * g.randf_range(0.8, 1.2))
				_round(fx, pts, w, m.z, e[4], g)
		for i in 3:
			var tail := []
			var tw := []
			for j in 7: # the light it leaves on its way round
				tail.append(place.call(i, maxf(COME[0], h - 0.075 * (1.0 - float(j) / 6.0))))
				tw.append(r * 0.20 * sin(PI * pow(float(j) / 6.0, 1.6)) * on * (1.0 - gone)) # nothing on the ball itself
			_round(fx, tail, tw, m.z)
			var back: bool = (at[i] as Vector3).z < m.z
			ball(fx, back, at[i], r * (0.3 + 0.7 * on) * (1.0 - 0.25 * shut), int(f["seed"]) + i * 17, h, minf(1.0, on * 1.5) * (1.0 - gone))
			fx._disc("b1a" if back else 1, at[i], r * 0.42, Color(c.r, c.g, c.b, on * (1.0 - gone))) # the spark in it
	var one := smoothstep(-0.135, -0.05, h) # pressed into one ball full of light, it breaks open at the hit
	if one > 0.0:
		var out := clampf(h / 0.10, 0.0, 1.0)
		_orb(fx, false, m, r * (0.5 + 1.0 * one + 3.2 * (1.0 - pow(1.0 - out, 2.0))), 0.3, h, 1.0, one * (1.0 - out))

# a wide bolt with mild corners: the same three layers, each one band without joints (_line shows little steps at the corners of a wide one)
static func _thick(fx: Node3D, pts: Array, w: Array) -> void:
	var p: Dictionary = fx.LOOKS[fx.look]
	var lay := [[1.9, Color(p["rim"], 0.62)], [0.74, p["main"]], [0.30, p["core"]]]
	var n := pts.size()
	var side := []
	for i in n:
		var a := _side(fx, pts[maxi(0, i - 1)], pts[maxi(1, i)])
		var b := _side(fx, pts[mini(n - 2, i)], pts[mini(n - 1, i + 1)])
		var m := (a + b).normalized()
		side.append(m / maxf(m.dot(a), 0.62)) # as wide at a corner as before it
	for k in 3:
		for i in n - 1:
			var s0: Vector3 = side[i] * float(w[i]) * float(lay[k][0])
			var s1: Vector3 = side[i + 1] * float(w[i + 1]) * float(lay[k][0])
			fx._quad("z%d" % (k + 1), pts[i] - s0, pts[i] + s0, pts[i + 1] + s1, pts[i + 1] - s1, lay[k][1])

# the strike from the sky into the ball
static func _down(fx: Node3D, g: RandomNumberGenerator, way: Array, w: float, down: float, twigs: int) -> void: # way = points in the world, down = how far it is
	var pts := [way[0]]
	for i in way.size() - 1: pts.append_array(_jag(fx, g, way[i], way[i + 1], [3, 1, 0][i], 0.62 if i == 0 else 0.30).slice(1))
	pts = _cut(pts, 0.0, down)
	if down < 1.0 and pts.size() > 2 and (pts[-1] as Vector3).distance_to(pts[-2]) < 0.9: pts.remove_at(pts.size() - 2) # room for a point
	if pts.size() < 2: return
	var ws := []
	for i in pts.size(): ws.append(w * g.randf_range(0.82, 1.18))
	if down < 1.0: ws[-1] = 0.0 # pointed while it comes down
	for t in twigs:
		var i := g.randi_range(1, maxi(1, pts.size() - 3))
		var on: Vector3 = pts[i]
		var d := (pts[mini(i + 1, pts.size() - 1)] as Vector3) - on
		if d.length() < 0.01: continue
		var end := on + d.normalized().rotated(fx._to_cam(), g.randf_range(0.45, 0.9) * (1.0 if g.randf() < 0.5 else -1.0)) * g.randf_range(1.0, 2.4)
		_line(fx, false, _jag(fx, g, on, end, 2, 0.16), [w * 0.42, w * 0.34, w * 0.22, 0.0])
	_thick(fx, pts, ws)

static func sky(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if h < SKY or h >= 0.135: return
	var m := _mid(fx, f, v)
	var up: Vector3 = fx._up()
	var foot := m - up * float(f["tall"]) * 0.5
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 40 + int((h + 1.0) / fx.STEP) * 131
	var down := clampf((h - SKY) / 0.03, 0.0, 1.0)
	if lines == 4 and h < 0.028: # four from all over the sky first
		for i in 4:
			var x: float = [-4.6, -2.3, 0.3, 3.2][i] + g.randf_range(-0.5, 0.5)
			_down(fx, g, [m + Vector3.RIGHT * x + up * 10.5, m + Vector3.RIGHT * x * 0.42 + up * g.randf_range(1.6, 2.6), m], 0.21 if i != 2 else 0.29, down, 1)
		return
	var w := (0.44 if lines == 4 else 0.52) * (1.0 - 0.62 * smoothstep(0.03, 0.135, h))
	_down(fx, g, [m + Vector3.RIGHT * g.randf_range(0.2, 1.3) + up * 10.5, m + Vector3.RIGHT * g.randf_range(-0.2, 0.8) + up * 3.0, m, foot], w, down, 1 if lines == 4 else 3)

static func burst3(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void: # the balls fly apart: big zigzags to all sides, lightning runs off over the ground
	if h < 0.18:
		var o := _mid(fx, f, v)
		var q := h / 0.18
		var g := RandomNumberGenerator.new()
		for i in 8:
			g.seed = int(f["seed"]) + 77 + i * 29 + int(h / HOLD) * 9
			var an := (float(i) + g.randf_range(-0.3, 0.3)) / 8.0 * TAU
			var d: Vector3 = Vector3.RIGHT * cos(an) + fx._up() * sin(an)
			var ln := g.randf_range(1.7, 2.9) * (0.60 + 0.5 * q)
			var w := 0.14 * (1.0 - q * 0.85)
			_line(fx, false, _jag(fx, g, o + d * (0.2 + 1.1 * q), o + d * ln, 3, 0.20), [w, w, w * 0.85, w * 0.65, 0.0])
	burst2(fx, f, v, h)

static func _foot(fx: Node3D, f: Dictionary, v: Dictionary) -> Vector3: # on the ground, on the one middle of 411zz
	var p: Vector3 = f["feet"]
	return Vector3((v["home"] as Vector3).x + (f["mid"] as Vector2).x, p.y, p.z)

static func burst2(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void: # lightning runs off over the ground
	if h > 0.34: return
	var foot := _foot(fx, f, v) + Vector3(0, 0.06, 0)
	var sz := _size(f)
	var r := RandomNumberGenerator.new()
	var head := 1.0 - pow(1.0 - clampf(h / 0.16, 0.0, 1.0), 2.0)
	var tail := smoothstep(0.06, 0.34, h)
	for i in 9:
		r.seed = int(f["seed"]) + 40 + i * 71
		var an := (float(i) + r.randf_range(-0.3, 0.3)) / 9.0 * TAU
		var ln := sz.x * r.randf_range(1.7, 2.5)
		r.seed += int(h / 0.05) * 131
		var pts := []
		var w := []
		for j in 8:
			var q := float(j) / 7.0
			var a := an + (0.16 if j % 2 == 0 else -0.16) * r.randf_range(0.4, 1.3) * minf(1.0, j)
			var d := lerpf(0.25, ln, q)
			pts.append(foot + Vector3(cos(a) * d, 0.0, sin(a) * d))
			w.append(lerpf(0.11, 0.03, q) * (1.0 - 0.7 * tail))
		pts = _cut(pts, tail, head)
		if pts.is_empty(): continue
		_line(fx, true, pts, w.slice(0, pts.size()), 0.0 if h < 0.2 else 0.2, r)
