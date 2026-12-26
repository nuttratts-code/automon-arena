# set 411k SAMPLE, look 7 = look 5A (fine strands, afx_look5.gd) with the lightning's way of working:
# a start point in the middle of the body, three beats (hit → peak → what is left), one shape held 0.034 s and then a NEW one, a bright core.
# Everything comes from seed + time step, so seek() works.
const V5 := preload("res://scripts/ui/afx_look5.gd")
const STEP := 0.034 # as attack_fx.gd STEP
const SLOW := 0.067 # what is left changes slower, as the lightning's spikes at the feet

static func mats(fx: Node3D) -> void:
	var code: String = V5.SH
	# the core: young cards of full heat turn nearly white where the strands are thick
	code = code.replace("	// smoke:", "	float core = smoothstep(0.93, 1.0, card.b) * smoothstep(0.55, 0.85, l) * (1.0 - smoothstep(0.12, 0.42, age));\n	col = mix(col, vec3(1.0, 0.97, 0.84), core);\n	// smoke:")
	for k in ["xu", "xf"]:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = code.replace("%s", V5.BELOW if k == "xu" else "")
		m.set_shader_parameter("pic", V5.tex)
		m.render_priority = 116 if k == "xu" else 121
		fx._mats[k + "7"] = m

static func _step(h: float) -> int:
	return int(floor(h / STEP)) if h < 0.24 else 100 + int(floor(h / SLOW))

# the middle of the step h is in: every size and height is read there, so a shape really stands still until the next one
static func _held(h: float) -> float:
	return (floor(h / STEP) + 0.5) * STEP if h < 0.24 else maxf(0.24, (floor(h / SLOW) + 0.5) * SLOW)

static func _rng(f: Dictionary, n: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + n
	return r

# one flame along `dir`: young bright cards at the root, old torn ones at the tip. old = age of the cards at the tip (1 = down to smoke)
static func _jet(out: Array, r: RandomNumberGenerator, root: Vector3, dir: Vector2, up: Vector3, ln: float, wide: float, bend: float, n: int, heat: float, old: float) -> void:
	var side := Vector2(dir.y, -dir.x)
	var ph := r.randf() * TAU
	for i in n:
		var q := (float(i) + r.randf() * 0.8) / float(n)
		var w := wide * r.randf_range(0.82, 1.18) * lerpf(0.62, 1.0, smoothstep(0.0, 0.22, q)) * lerpf(1.0, 0.40, smoothstep(0.30, 0.95, q))
		var o := dir * (ln * pow(q, 0.90)) + side * (bend * q * q + r.randf_range(-0.26, 0.26) * wide * (1.0 - 0.5 * q) + sin(ph + q * 5.0) * wide * 0.20 * q)
		var d := (dir + side * (bend * 1.6 * q / maxf(ln, 0.2))).normalized()
		o += d * w * lerpf(1.45, 2.5, q) * 0.44 # cards stand on the root, not around it
		out.append([q * old, root + Vector3.RIGHT * o.x + up * o.y, w, w * lerpf(1.45, 2.5, q), Color(q * old, r.randf(), heat, 1.0), d])

static func _lay(fx: Node3D, key: String, cards: Array, al := 1.0) -> void:
	if cards.is_empty() or al <= 0.01: return
	var up: Vector3 = fx._up()
	cards.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	if not fx._q.has(key): fx._q[key] = []
	for c in cards:
		var d: Vector2 = c[5]
		var y: Vector3 = (Vector3.RIGHT * d.x + up * d.y) * c[3] * 0.5
		var x: Vector3 = (Vector3.RIGHT * d.y - up * d.x) * c[2] * 0.5
		var p: Vector3 = c[1]
		var k: Color = c[4]
		k.a *= al
		fx._q[key].append([p - x + y, p + x + y, p + x - y, p - x - y, k, Vector2(c[2], c[3])])

# across · height · width · lean · cards. Unequal on purpose
static var BACK := [[-0.92, 1.35, 0.46, -0.20, 7], [-0.46, 2.05, 0.56, -0.18, 8], [0.04, 2.60, 0.66, 0.06, 10], [0.50, 2.35, 0.60, 0.20, 9], [0.96, 1.55, 0.50, 0.22, 7]]
static var FRONT := [[-0.88, 0.62, 0.34, -0.08, 6, 0.00], [-0.50, 0.30, 0.24, 0.04, 4, -0.14], [0.50, 0.34, 0.26, -0.04, 4, -0.16], [0.92, 0.70, 0.36, 0.10, 6, -0.02]]

static func fire(fx: Node3D, f: Dictionary, foot: Vector3, hw: float, h: float) -> void:
	var up: Vector3 = fx._up()
	var tall: float = f["tall"]
	var star: Vector3 = foot + up * (tall * 0.5 + 0.05) # the middle of the body, where the lightning meets too
	var step := _step(h)
	var r := _rng(f, 11 + step * 131)
	var back := []
	var front := []
	if h < 0.0: return
	var fade := 1.0 - smoothstep(0.62, 0.92, h)
	h = _held(h)
	# the attacker stands on this side until it has run home: there the flames stay behind the creatures, its feet are free
	var guest := 0.0
	if f["run"] != null and h < 0.24: guest = -signf((f["run"]["to"] as Vector3).x)
	# beat 1, the hit: fire shoots out of the middle of the body to all sides, one shape for each of the first two steps
	if h < STEP * 2.0:
		var far := 1.0 if step == 0 else 1.35
		for i in 11:
			var an := lerpf(-0.30, PI + 0.30, (float(i) + r.randf_range(0.15, 0.85)) / 11.0)
			var d := Vector2.from_angle(an)
			var ln := hw * r.randf_range(0.75, 1.45) * far * (1.0 + 0.55 * maxf(d.y, 0.0))
			_jet(back, r, star + (Vector3.RIGHT * d.x + up * d.y) * 0.10, d, up, ln, hw * r.randf_range(0.34, 0.48), r.randf_range(-0.25, 0.25), 5, 1.0, 0.80)
		for i in 5: # over the body: short, so the creature is still seen
			var d := Vector2.from_angle(lerpf(-0.5, PI + 0.5, (float(i) + r.randf()) / 5.0))
			_jet(front, r, star, d, up, tall * 0.34, hw * 0.24, 0.0, 3, 1.0, 0.62)
	# beat 2, the peak: a white-hot column out of the body first (0.07 s), then the whole width burns (0.10-0.20 s)
	var wide_k := smoothstep(0.02, 0.115, h)
	var rest := smoothstep(0.20, 0.42, h) # beat 3: 0 = peak, 1 = only what is left
	var out := smoothstep(0.62, 0.92, h)
	if h >= STEP:
		var col := (1.0 - smoothstep(0.125, 0.20, h))
		if col > 0.05:
			_jet(back, r, foot + up * 0.1, Vector2(r.randf_range(-0.10, 0.10), 1.0).normalized(), up, tall * r.randf_range(2.9, 3.3) * (0.75 + 0.25 * col), hw * lerpf(0.46, 0.74, wide_k), r.randf_range(-0.3, 0.3), 13, 1.0, 0.74)
		for a in BACK:
			var k: float = lerpf(0.30, 1.0, wide_k) * lerpf(1.0, 0.60 - 0.18 * (1.0 - smoothstep(0.1, 0.6, absf(a[0]))), rest) * (1.0 - 0.7 * out) * r.randf_range(0.78, 1.18) # 411l: what is left stays below the feet of the creature behind
			if rest > 0.5 and r.randf() < 0.18: k *= 0.45 # gaps between the last flames
			_jet(back, r, foot + Vector3.RIGHT * hw * (a[0] + r.randf_range(-0.07, 0.07)) + up * -0.10, Vector2(a[3] * 0.4 + r.randf_range(-0.07, 0.07), 1.0).normalized(), up, tall * a[1] * k, hw * a[2] * lerpf(1.0, 0.62, rest), r.randf_range(-0.30, 0.30) * k, a[4], lerpf(0.93, 0.80, rest), lerpf(0.76, 0.86, rest))
		for a in FRONT:
			var k: float = lerpf(0.4, 1.0, wide_k) * lerpf(1.0, 1.25, rest) * (1.0 - 0.7 * out) * r.randf_range(0.80, 1.20)
			_jet(back if guest * a[0] > 0.0 else front, r, foot + Vector3.RIGHT * hw * (a[0] * lerpf(1.0, 0.80, rest) + r.randf_range(-0.05, 0.05)) + up * (a[5] * 0.6 - 0.06), Vector2(r.randf_range(-0.12, 0.12), 1.0).normalized(), up, tall * a[1] * k, hw * a[2] * lerpf(1.0, 0.60, rest), r.randf_range(-0.12, 0.12), a[4] + int(2.0 * rest), lerpf(0.88, 0.78, rest), 0.86)
	_lay(fx, "xu7", back, fade)
	_lay(fx, "xf7", front, fade)

# the runner's way: it catches fire where the runner has been, burns out from the far end. Under the creatures, so nobody's chest or feet are covered.
static func way(fx: Node3D, f: Dictionary, foot: Vector3, along: Vector3, h: float) -> void:
	var fix := _rng(f, 5) # places stay, shapes jump
	var r := _rng(f, 900 + _step(h + 1.0 if h < 0.0 else h) * 131)
	h = _held(h)
	var cards := []
	var x := 0.02
	while x < 0.97:
		var big := pow(fix.randf(), 1.7) # many small ones, a few tall ones
		var q := x
		x += fix.randf_range(0.022, 0.046) + 0.022 * big + (0.045 if fix.randf() < 0.14 else 0.0)
		var lean := fix.randf_range(-0.42, 0.18)
		var deep := fix.randf_range(-0.10, 0.10)
		var t := h + 0.31 - 0.20 * q
		if t <= 0.0: continue
		var k := smoothstep(0.0, 0.06, t) * (1.0 - smoothstep(0.24 + 0.10 * q, 0.42 + 0.16 * q, t)) * lerpf(0.55, 1.0, q)
		if k < 0.08: continue
		var hi := (0.26 + 0.95 * big) * k * r.randf_range(0.75, 1.25)
		_jet(cards, r, foot + along * q + fx._up() * deep, Vector2(lean + r.randf_range(-0.12, 0.12), 1.0).normalized(), fx._up(), hi, (0.20 + 0.24 * big) * (0.6 + 0.4 * k), r.randf_range(-0.14, 0.14), 3 + int(3.0 * big), 0.92, 0.84)
	_lay(fx, "xu7", cards)

# the runner itself: a few flames behind its body, no filled mass
static func runner(fx: Node3D, f: Dictionary, low: Vector3, size: Vector2, h: float, k: float) -> void:
	var r := _rng(f, 1700 + int(floor((h + 1.0) / STEP)) * 131)
	var cards := []
	for i in 4:
		_jet(cards, r, low + Vector3.RIGHT * size.x * lerpf(-0.42, 0.42, (float(i) + r.randf()) / 4.0) + fx._up() * size.y * 0.15, Vector2(r.randf_range(-0.35, 0.05), 1.0).normalized(), fx._up(), size.y * r.randf_range(0.7, 1.15), size.x * 0.30, r.randf_range(-0.2, 0.2), 5, 0.95, 0.80)
	_lay(fx, "xu7", cards, k)
