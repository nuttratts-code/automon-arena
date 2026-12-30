extends RefCounted
# set 411zzc (after moving references, timing table = claude/preview-set411/notes.md Round 55). Form 1 = a hollow ball of lightning, thrown from the
# attacker into the target in an arc, a tail of pixel grains behind it; it breaks into pixel grains, no lines. Form 2 = the strike from the sky as before
# 411zza (attack_fx.gd _strike_big). Form 3 = three balls go round the target, thin lightning between them, close in, rest as one ball, then ONE thin bolt.
# A line keeps ONE shape as long as it lives: it flickers, then pieces break out of it and leave grains (before: a new shape every 0.034-0.05 s).
# Built from seed + time only, as everything else. h = seconds after the hit.
const GROW := -0.35         # form 1: the ball grows at the attacker
const LEAVES := -0.24       # form 1: … and leaves (as the fire ball)
const HOLD := 0.05          # a small arc keeps its shape this long
const COME := [-0.90, -0.76] # form 3: the balls light up (-0.90 = LEAD3 in attack_fx.gd)
const SHUT := [-0.38, -0.20] # form 3: they close in, then one ball rests until the hit
const SKY := -0.12          # form 3: a hair-thin first line leaves the sky, it is down at the hit
const BEAT := 0.17          # form 3: a link keeps its shape this long: bright, dim, bright, breaks
const ROUND := 1.15         # form 3: how often they go round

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
	for k in under + over: fx.quads(k).add(Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3(0.1, 0.1, 0), Vector3.UP * 0.1, Color(0, 0, 0, 0))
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
	var keys := ["y1", "y2", "y3"] if back else ["z1", "z2", "z3"]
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
			fx._quad(keys[k], a1 - side * wa, a1 + side * wa, b1 + side * wb, b1 - side * wb, lay[k][1])

# the zigzag of the lightning sign: long strokes forward, short ones back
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
	return clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.225, 0.30, 0.52) * float(f.get("k", 1.0)) # k (415p) = a small moment

static func _orb(fx: Node3D, back: bool, at: Vector3, r: float, sd: float, t: float, hot: float, al: float) -> void:
	var x := Vector3.RIGHT * r * 1.8
	var y: Vector3 = fx._up() * r * 1.8
	var key := "oa" if back else "ob"
	fx.quads(key).add2(at - x + y, at + x + y, at + x - y, at - x - y, Color(hot, 0, 0, clampf(al, 0.0, 1.0)), Vector2(sd, t))

# the ball with the little arcs that crawl on it and stick out over its edge
static func ball(fx: Node3D, back: bool, at: Vector3, r: float, seed_: int, h: float, al: float = 1.0, fine: bool = false) -> void:
	_orb(fx, back, at, r, float(seed_ % 97) / 97.0, h + 1.0, 0.0, al)
	var g := RandomNumberGenerator.new()
	for i in 4:
		g.seed = seed_ + i * 53 + int((h + 2.0) / (0.09 if fine else HOLD) + i * 0.25) * 131 # they do not all jump at once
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
			w.append(r * (0.16 if i == 0 else 0.10) * (0.6 if fine else 1.0) * sin(PI * (0.12 + 0.76 * q)) * al)
		_line(fx, back, pts, w)

# ---------- form 1 ----------
static func _fly(fx: Node3D, a: Vector3, b: Vector3, q: float) -> Vector3: # the arc of the fire ball
	return a.lerp(b, q) + fx._up() * clampf(a.distance_to(b) * 0.20, 0.7, 1.7) * 4.0 * q * (1.0 - q)

# 415p: the head of a small shot. The ball of form 1 is dark in the middle: at half its size it reads as a hole. So: bright squares close together, they flicker
static func _spark(fx: Node3D, f: Dictionary, at: Vector3, r: float, h: float) -> void:
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var px := minf(float(f["px"]), 0.05)
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 900 + int((h + 2.0) / 0.034) * 131
	fx._disc(1, at, r * 2.2, Color(sp[1].r, sp[1].g, sp[1].b, 0.55))
	for i in 22:
		var q := sqrt(g.randf())
		var o := Vector2.from_angle(g.randf_range(0.0, TAU)) * q * r * 0.95
		_grain(fx, at + Vector3.RIGHT * o.x + fx._up() * o.y, [2, 3, 3, 4][g.randi_range(0, 3)], px, sp[0] if q < 0.62 else (sp[2] if i % 5 == 0 else sp[1]))

static func shot(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if f["src"] == null or h < GROW or h > 0.16: return
	var a: Vector3 = f["src"]
	var b := _mid(fx, f, v)
	var r := _r(f)
	var q := clampf(1.0 - h / LEAVES, 0.0, 1.0)
	var at := _fly(fx, a, b, q)
	if h < 0.0:
		var k := smoothstep(GROW, LEAVES, h)
		if f.has("k"): _spark(fx, f, at, r, h)
		else: ball(fx, false, at, r * (0.25 + 0.75 * k), int(f["seed"]), h, minf(1.0, k * 1.6))
	# the tail: pixel grains that stay where the ball has passed, big and close at the ball, small and few at the end
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var px := minf(float(f["px"]), 0.05) # a placeholder boss has huge pixels
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 700
	var many := int(clampi(int(a.distance_to(b) * 46.0), 130, 300) * float(f.get("k", 1.0)))
	for i in many:
		var s := (float(i) + g.randf()) / many
		var o := Vector2.from_angle(g.randf_range(0.0, TAU)) * sqrt(g.randf()) * r * 0.95
		var life := lerpf(0.045, 0.21, pow(g.randf(), 1.5))
		var big: int = [2, 3, 3, 4, 4, 5][g.randi_range(0, 5)]
		var go := Vector2(g.randf_range(-0.5, 0.5), g.randf_range(-0.8, 0.4))
		var c := g.randf()
		var age := h - LEAVES * (1.0 - s)
		if age < 0.0 or age > life: continue
		var k := age / life
		var p := o * (1.0 - 0.6 * k) + go * age
		var to: Vector3 = _fly(fx, a, b, s) + Vector3.RIGHT * p.x + fx._up() * p.y
		if not f.has("k") and h < 0.0 and Vector2(to.x - at.x, (to - at).dot(fx._up())).length() < r * 0.92: continue # the ball stays clear
		_grain(fx, to, maxi(1, roundi(big * (1.0 - 0.8 * k))), px, sp[0] if k < 0.35 and c < 0.6 else (sp[2] if k > 0.6 and c > 0.55 else sp[1]))

# one square on the creatures' own pixel grid, n pixels wide
static func _grain(fx: Node3D, at: Vector3, n: int, px: float, c: Color, al: float = 1.0) -> void:
	var up: Vector3 = fx._up()
	var y := at.dot(up)
	if al <= 0.003: return
	var m := at + Vector3.RIGHT * (roundf(at.x / px) * px - at.x) + up * (roundf(y / px) * px - y)
	var r := px * n * 0.5
	var dx := Vector3.RIGHT * r
	var dy := up * r
	fx.quads(2).add(m - dx + dy, m + dx + dy, m + dx - dy, m - dx - dy, Color(c.r, c.g, c.b, al)) # 416g: = fx._disc, two calls less for each of a thousand grains

static func burst1(fx: Node3D, f: Dictionary, at: Vector3, star: Vector2, low: Vector2, h: float) -> void: # where it lands: a white flash, the ball flies apart as grains
	var c: Color = fx.COL
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var px := minf(float(f["px"]), 0.05) # a placeholder boss has huge pixels
	var r := _r(f)
	var o: Vector3 = at + Vector3.RIGHT * star.x + fx._up() * star.y
	var k: float = f.get("k", 1.0)
	var far := clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.85, 0.85, 1.9) * k
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 77
	var many := int(96 * k)
	for i in many:
		var d := Vector2.from_angle((float(i) + g.randf()) / many * TAU)
		var from := r * 1.15 * sqrt(g.randf())
		var reach := far * lerpf(0.05, 1.25, g.randf())
		var life := g.randf_range(0.18, 0.46)
		var big: int = [2, 3, 3, 4, 4, 5][g.randi_range(0, 5)]
		var cc := g.randf()
		if h > life: continue
		var q := h / life
		var p := d * (from + reach * (1.0 - pow(1.0 - minf(h / 0.32, 1.0), 3.0))) - Vector2(0.0, 2.4 * h * h) # fast, then slower, and it sinks a little
		var col: Color = sp[0] if q < 0.22 or (q < 0.5 and cc < 0.35) else (sp[2] if q > 0.5 and cc > 0.62 else sp[1])
		_grain(fx, o + Vector3.RIGHT * p.x + fx._up() * p.y, maxi(1, roundi(big * (1.0 - 0.8 * q))), px, col)
	var fl := exp(-h * 26.0)
	fx._disc(1, o, 0.95 * k * (0.7 + 0.3 * fl), Color(c.r, c.g, c.b, minf(1.0, fl * 1.2)))
	fx._flat("b1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 1.4 * (0.4 + 0.6 * k), Color(c.r, c.g, c.b, 0.55 * k * exp(-h * 9.0)))

# 415p (owner C1): one short thin bolt from right above the creature to its middle, pixel twigs, gone in 0.2 s
static func drop(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if h < -0.10 or h > 0.24: return
	var m := _mid(fx, f, v)
	var px := minf(float(f["px"]), 0.05)
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 40
	var top: Vector3 = m + Vector3.RIGHT * g.randf_range(-0.30, 0.30) + fx._up() * (float(f["tall"]) * 0.5 + 0.9)
	var pts := _lay(fx, _rough(g, 0.10, 4), top, m)
	if h < 0.0:
		pts = _cut(pts, 0.0, pow(1.0 + h / 0.10, 0.8))
		if pts.size() < 2: return
	var w := 0.026 if h < 0.0 else (0.050 if h < 0.05 else lerpf(0.038, 0.018, minf(1.0, (h - 0.05) / 0.15)))
	var ws := []
	for i in pts.size(): ws.append(w * g.randf_range(0.85, 1.15) * (minf(1.0, float(pts.size() - 1 - i) / 3.0) if h < 0.0 else 1.0))
	if h < 0.0: _line(fx, false, pts, ws)
	else: _thin(fx, false, pts, ws, maxf(0.0, (h - 0.05) / 0.19), g, px)

# ---------- form 3 ----------
# thin lightning: a shape between two points (0 .. 1 along, fine and coarse bends), laid between a and b on the screen
static func _lay(fx: Node3D, shape: Array, a: Vector3, b: Vector3, swing: float = 1.0) -> Array:
	var s := _side(fx, a, b) * a.distance_to(b) * swing
	var out := []
	for p: Vector2 in shape: out.append(a.lerp(b, p.x) + s * p.y)
	return out

# draws it; die 0 -> 1.3: piece after piece breaks out for good, every one leaves a grain. mid_z: what is farther away goes behind the creature
static func _thin(fx: Node3D, back: bool, pts: Array, w: Array, die: float, g: RandomNumberGenerator, px: float, mid_z: float = INF) -> void:
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var run := []
	var rw := []
	for i in pts.size():
		var when := g.randf()
		var go := Vector2(g.randf_range(-0.35, 0.35), g.randf_range(-0.5, 0.25))
		var kind := g.randf()
		var last := i == pts.size() - 1
		var gone := last or when < die
		if not gone:
			if run.is_empty():
				run.append(pts[i])
				rw.append(w[i])
			run.append(pts[i + 1])
			rw.append(w[i + 1])
			continue
		if run.size() > 1:
			if die > 0.0: # broken ends are pointed
				if (run[0] as Vector3) != (pts[0] as Vector3): rw[0] = float(rw[0]) * 0.3
				rw[-1] = float(rw[-1]) * 0.3
			if mid_z == INF: _line(fx, back, run, rw)
			else: _round(fx, run, rw, mid_z)
		run = []
		rw = []
		var since := die - when
		if last or since > 0.30: continue
		var at: Vector3 = ((pts[i] as Vector3) + (pts[i + 1] as Vector3)) * 0.5 + Vector3.RIGHT * go.x * since + fx._up() * go.y * since
		_grain(fx, at, 2 if since < 0.14 and kind < 0.6 else 1, px, sp[0] if kind < 0.3 else (sp[2] if kind > 0.75 else sp[1]))

# ---------- form 3 ----------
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
	var gone := smoothstep(-0.235, -0.195, h) # the three are one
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
		var tie := smoothstep(-0.78, -0.68, h) * (1.0 - smoothstep(-0.27, -0.22, h))
		if tie > 0.01: # from ball to ball: one line and a hair beside it, fixed to the edge of the balls
			for e in 3:
				var d: Vector3 = ((at[(e + 1) % 3] as Vector3) - (at[e] as Vector3)).normalized() * r * 0.75
				var t := (h - COME[0]) / BEAT + e * 0.37 # they do not all break at once
				var q := t - floorf(t)
				var power := 1.0 if q < 0.30 else (0.5 if q < 0.46 else 0.85)
				for j in 2:
					g.seed = int(f["seed"]) + 900 + int(t) * 77 + e * 311 + j * 1009
					var pts := _lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.10 if j == 0 else 0.15, 4), (at[e] as Vector3) + d, (at[(e + 1) % 3] as Vector3) - d, 1.0 - 0.5 * shut)
					var w := []
					for k in pts.size(): w.append((0.050 if j == 0 else 0.024) * tie * power * (0.30 + 0.70 * sin(PI * float(k) / (pts.size() - 1))))
					_thin(fx, false, pts, w, maxf(0.0, (q - 0.70) / 0.30) * 0.75, g, minf(float(f["px"]), 0.05), m.z)
		for i in 3:
			var tail := []
			var tw := []
			for j in 7: # the light it leaves on its way round
				tail.append(place.call(i, maxf(COME[0], h - 0.075 * (1.0 - float(j) / 6.0))))
				tw.append(r * 0.08 * sin(PI * pow(float(j) / 6.0, 1.6)) * on * (1.0 - gone)) # nothing on the ball itself
			_round(fx, tail, tw, m.z)
			var back: bool = (at[i] as Vector3).z < m.z
			ball(fx, back, at[i], r * (0.3 + 0.7 * on) * (1.0 - 0.25 * shut), int(f["seed"]) + i * 17, h, minf(1.0, on * 1.5) * (1.0 - gone), true)
			fx._disc("b1a" if back else 1, at[i], r * 0.42, Color(c.r, c.g, c.b, on * (1.0 - gone))) # the spark in it
	var one := smoothstep(-0.255, -0.17, h) # pressed into one ball full of light, it rests, it breaks open at the hit
	if one > 0.0:
		var out := clampf(h / 0.07, 0.0, 1.0)
		_orb(fx, false, m, r * (0.45 + 0.75 * one + 1.1 * (1.0 - pow(1.0 - out, 2.0))), 0.3, h, 1.0, one * (1.0 - out))
		if h < 0.0: # thin arcs crawl on it while it rests
			var ga := RandomNumberGenerator.new()
			for i in 5:
				ga.seed = int(f["seed"]) + 1500 + i * 53 + int((h + 2.0) / 0.09 + i * 0.2) * 131
				var an := ga.randf_range(0.0, TAU)
				var p0 := Vector2.from_angle(an) * r * 1.05
				var p1 := Vector2.from_angle(an + ga.randf_range(0.7, 1.3) * (1.0 if i % 2 == 0 else -1.0)) * r * ga.randf_range(1.3, 1.9)
				var arc := _lay(fx, fx._path(ga, Vector2.ZERO, Vector2.RIGHT, 0.20, 3), m + Vector3.RIGHT * p0.x + fx._up() * p0.y, m + Vector3.RIGHT * p1.x + fx._up() * p1.y)
				var aw := []
				for k in arc.size(): aw.append(0.036 * one * (1.0 - 0.8 * float(k) / (arc.size() - 1)))
				_line(fx, false, arc, aw)

static func _rough(g: RandomNumberGenerator, wild: float, splits: int) -> Array: # as _path of attack_fx.gd, with stronger small corners
	var pts := [Vector2.ZERO, Vector2.RIGHT]
	for k in splits:
		var out := [pts[0]]
		for i in pts.size() - 1:
			var p: Vector2 = pts[i]
			var q: Vector2 = pts[i + 1]
			out.append(p.lerp(q, g.randf_range(0.36, 0.64)) + (q - p).normalized().orthogonal() * wild * g.randf_range(0.35, 1.0) * (1.0 if g.randf() < 0.5 else -1.0))
			out.append(q)
		pts = out
		wild *= 0.60
	return pts

# ONE thin bolt from the sky into the ball: a hair comes down first, at the hit the same line is bright, flickers once, the twigs go, then it breaks up
static func sky(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if h < SKY or h > 0.46: return
	var m := _mid(fx, f, v)
	var up: Vector3 = fx._up()
	var px := minf(float(f["px"]), 0.05) # a placeholder boss has huge pixels
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 40
	var top := m + Vector3.RIGHT * g.randf_range(0.5, 1.6) * (1.0 if g.randf() < 0.5 else -1.0) + up * 10.5
	var pts := _lay(fx, _rough(g, 0.062, 5), top, m)
	pts.append_array(_lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.14, 2), m, m - up * float(f["tall"]) * 0.5).slice(1))
	if h < 0.0:
		var hair := _cut(pts, 0.0, pow((h - SKY) / -SKY, 0.8))
		var hw := []
		for i in hair.size(): hw.append(0.026 * minf(1.0, float(hair.size() - 1 - i) / 3.0))
		if hair.size() > 1: _line(fx, false, hair, hw)
		return
	var w := 0.100 if h < 0.045 else (0.040 if h < 0.075 else (0.070 if h < 0.13 else lerpf(0.050, 0.024, minf(1.0, (h - 0.13) / 0.22))))
	for i in 4: # twigs, pointed, they are gone long before the trunk
		var on := 9 + i * 5 + g.randi_range(0, 3)
		var dir := ((pts[on + 2] as Vector3) - (pts[on] as Vector3)).normalized().rotated(fx._to_cam(), g.randf_range(0.45, 0.95) * (1.0 if i % 2 == 0 else -1.0))
		var twig := _lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.13, 3), pts[on], (pts[on] as Vector3) + dir * g.randf_range(0.9, 2.3))
		var tw := []
		for k in twig.size(): tw.append(w * 0.55 * (1.0 - float(k) / (twig.size() - 1)))
		var gt := RandomNumberGenerator.new()
		gt.seed = int(f["seed"]) + 60 + i * 13
		if h < 0.24: _thin(fx, false, twig, tw, maxf(0.0, (h - 0.045) / 0.14), gt, px)
	var ws := []
	for i in pts.size(): ws.append(w * g.randf_range(0.85, 1.15))
	_thin(fx, false, pts, ws, maxf(0.0, (h - 0.12) / 0.25), g, px)

static func burst3(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void: # the ball breaks open: thin lines to all sides, more run off over the ground
	if h < 0.38:
		var o := _mid(fx, f, v)
		var g := RandomNumberGenerator.new()
		for i in 8:
			g.seed = int(f["seed"]) + 77 + i * 29
			var an := (float(i) + g.randf_range(-0.3, 0.3)) / 8.0 * TAU
			var pts := _lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.13, 4), o, o + (Vector3.RIGHT * cos(an) + fx._up() * sin(an)) * g.randf_range(1.1, 2.1))
			var n := pts.size()
			var w := []
			for k in n: w.append((0.055 if h < 0.05 else 0.038) * (1.0 - 0.85 * float(k) / (n - 1)))
			var out := 1.0 - pow(1.0 - minf(1.0, h / 0.05), 2.0)
			if out < 1.0:
				pts = _cut(pts, 0.0, maxf(0.1, out))
				w = w.slice(0, pts.size())
			_thin(fx, false, pts, w, maxf(0.0, (h - 0.09) / 0.20), g, minf(float(f["px"]), 0.05))
	burst2(fx, f, v, h)

static func _foot(fx: Node3D, f: Dictionary, v: Dictionary) -> Vector3: # on the ground, on the one middle of 411zz
	var p: Vector3 = f["feet"]
	return Vector3((v["home"] as Vector3).x + (f["mid"] as Vector2).x, p.y, p.z)

static func burst2(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void: # thin lightning runs off over the ground, the same rules
	if h > 0.46: return
	var foot := _foot(fx, f, v) + Vector3(0, 0.06, 0)
	var sz := _size(f)
	var g := RandomNumberGenerator.new()
	for i in 8:
		g.seed = int(f["seed"]) + 40 + i * 71
		var an := (float(i) + g.randf_range(-0.3, 0.3)) / 8.0 * TAU
		var ln := sz.x * g.randf_range(1.3, 2.1)
		var d := Vector3(cos(an), 0.0, sin(an)) * ln
		var s := Vector3(-sin(an), 0.0, cos(an)) * ln
		var pts := []
		for p: Vector2 in fx._path(g, Vector2(0.10, 0.0), Vector2.RIGHT, 0.13, 4): pts.append(foot + d * p.x + s * p.y)
		var n := pts.size()
		var w := []
		for k in n: w.append(lerpf(0.050, 0.012, float(k) / (n - 1)) * (1.0 if h < 0.06 else 0.75))
		var out := 1.0 - pow(1.0 - minf(1.0, h / 0.09), 2.0)
		if out < 1.0:
			pts = _cut(pts, 0.0, maxf(0.1, out))
			w = w.slice(0, pts.size())
		_thin(fx, true, pts, w, maxf(0.0, (h - 0.15) / 0.23), g, minf(float(f["px"]), 0.05))
