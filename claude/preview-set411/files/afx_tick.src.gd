extends RefCounted
# Set 411v SAMPLE (owner 26 Dec): the tiny flash at the moment a status hurts. Shock = beside a plain hit, burn = every second.
# 411zze (owner: "tone them down, all overdone"): burn = two low tongues of fire form 2 + a few squares, shock = four short lines of lightning form 3 out of the sides of the body.
# No night, no run, no shake, no mark on the ground, nothing over the middle of the creature.
const V8 := preload("res://scripts/ui/afx_look8.gd")
const BOLT := preload("res://scripts/ui/afx_bolt.gd")
const SWIRL := preload("res://scripts/ui/afx_swirl.gd")
const LAST := {"bolt": 0.50, "fire": 0.80} # s of fight time at x1 (411y, owner A1)
const LEAST := {"bolt": 0.35, "fire": 0.50} # 411y, owner C1: real seconds on screen at any speed (proposed)
const CUT := 0.10 # s: an older flash gives way to a new one
const TONGUES := [[-0.52, 0.36, 0.26, -0.08], [0.46, 0.28, 0.22, 0.10]] # across, height, half width (shares of the body), lean
const LINES := [0.62, 2.52, -0.35, 3.50] # the ways of the shock lines: to the sides, above and under it the cards hide them

static func speed(kind: String, rate: float) -> float: # how fast a flash runs through its fight time, so that it stays LEAST
	return minf(1.0, LAST[kind] / (LEAST[kind] * maxf(rate, 0.01)))
static func left(f: Dictionary) -> float: # 1 = full, 0 = given way
	return 1.0 - smoothstep(0.0, CUT, float(f["t"]) - float(f["cut"])) if f.has("cut") else 1.0

static func draw(fx: Node3D, f: Dictionary, v: Dictionary, tint: Dictionary) -> void:
	var h: float = f["t"]
	var key := [f["g"], f["to"]]
	var t: Array = tint.get(key, [0.0, 0.0, 0.0, 0.0])
	var glow: float = (0.38 * (1.0 - smoothstep(0.12, 0.46, h))) if f["kind"] == "bolt" else (0.28 * smoothstep(0.0, 0.05, h) * (1.0 - smoothstep(0.46, 0.76, h)))
	glow *= left(f)
	if glow > float(t[0]) + float(t[1]):
		t[1] = glow
		t[3] = 1.0 if f["kind"] == "fire" else 0.0
	tint[key] = t
	if f["kind"] == "bolt": _bolt(fx, f, v, h)
	else: _fire(fx, f, h)

static func _bolt(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	var half := Vector2(f["wide"], f["tall"]) * 0.5
	var up: Vector3 = fx._up()
	var on := left(f)
	var o: Vector3 = v["home"] + fx._to_cam() * 0.5 + Vector3.RIGHT * (f["mid"] as Vector2).x + up * (f["mid"] as Vector2).y
	var px := minf(float(f["px"]), 0.05)
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var g := RandomNumberGenerator.new()
	var flip := int(f["seed"]) % 2 == 1
	if not f.has("ways"): # way and end of the picture on it, found once
		f["ways"] = []
		for i in LINES.size():
			g.seed = int(f["seed"]) + 53 + i * 29
			var an: float = LINES[i] + g.randf_range(-0.22, 0.22)
			var d := Vector2.from_angle(PI - an if flip else an)
			f["ways"].append([d, fx.rim(v["spr"], d * half)])
	for i in LINES.size():
		var t := h - 0.02 * i
		if t < 0.0 or t > 0.26: continue
		g.seed = int(f["seed"]) + 77 + i * 29
		var d: Vector2 = f["ways"][i][0]
		var rim: Vector2 = d * half * float(f["ways"][i][1])
		var from := rim * 0.55
		var to := rim * 0.95 + d * g.randf_range(0.26, 0.46)
		var pts: Array = BOLT._lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.20, 3), o + Vector3.RIGHT * from.x + up * from.y, o + Vector3.RIGHT * to.x + up * to.y)
		var w := []
		for k in pts.size(): w.append(0.052 * (1.25 if t < 0.04 else 1.0) * (1.0 - 0.75 * float(k) / (pts.size() - 1)) * on)
		BOLT._thin(fx, false, pts, w, maxf(0.0, (t - 0.08) / 0.12), g, px) # stands 0.08 s, then breaks up into grains
	g.seed = int(f["seed"]) + 41
	for i in 12:
		var d := Vector2.from_angle((float(i) + g.randf()) / 12.0 * TAU)
		var from := d * half * g.randf_range(0.60, 0.95)
		var reach := g.randf_range(0.10, 0.34)
		var born := g.randf_range(0.02, 0.09)
		var life := g.randf_range(0.14, 0.26)
		var big := g.randi_range(1, 2)
		var cc := g.randf()
		var t := h - born
		if t < 0.0 or t > life: continue
		var p := from + d * reach * (1.0 - exp(-t * 8.0)) - Vector2(0.0, 0.8 * t * t)
		BOLT._grain(fx, o + Vector3.RIGHT * p.x + up * p.y, big if t < life * 0.6 else 1, px, sp[0] if cc < 0.30 else (sp[2] if cc > 0.72 else sp[1]), on)

static func _fire(fx: Node3D, f: Dictionary, h: float) -> void: # up in 0.08 s, gone by 0.28 s, a few squares float on
	var on := left(f)
	var foot: Vector3 = f["foot"]
	var tall: float = clampf(f["tall"], 0.8, 2.6)
	var hw: float = clampf(float(f["wide"]) * 0.5, 0.40, 1.3)
	SWIRL._mats(fx)
	var t := -0.33 + h * 2.75 if h < 0.08 else (-0.11 + (h - 0.08) * 1.1 if h < 0.18 else (h - 0.18) * 0.9)
	V8._part(fx, f, "fire9", [hw, foot], Vector3.ZERO, (1.0 - smoothstep(0.22, 0.28, h)) * on, t, _tongues.bind(f, foot, hw, tall))
	V8._part(fx, f, "way9", [hw, foot], Vector3.ZERO, (1.0 - smoothstep(0.46, 0.54, h)) * on, h, _embers.bind(f, foot, hw, tall))
	fx._flat("g1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 0.7, Color(1.0, 0.42, 0.08, 0.15 * on * smoothstep(0.0, 0.05, h) * (1.0 - smoothstep(0.20, 0.36, h))))

static func _tongues(f: Dictionary, foot: Vector3, hw: float, tall: float) -> Array: # the flame of fire form 2 (shader part 60)
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 211
	var out := []
	for a in TONGUES:
		var w := hw * float(a[2])
		var d := Vector2(float(a[3]) + g.randf_range(-0.08, 0.08), 1.0).normalized()
		out.append([foot + Vector3.RIGHT * hw * (float(a[0]) + g.randf_range(-0.08, 0.08)), Color(60, g.randf() * 50.0, 0, 0), Color(d.x, d.y, tall * float(a[1]) * g.randf_range(0.92, 1.08), w), Color(w * 1.1, 0, 0, 0), Color(1, 1, 1, 1)])
	return [["xf9", out]]

static func _embers(f: Dictionary, foot: Vector3, hw: float, tall: float) -> Array: # the squares of fire 1 2 3, here they rise
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 41
	var px := minf(float(f["px"]), 0.05)
	var out := []
	for i in 14:
		SWIRL._square(out, foot, Vector2(g.randf_range(-1.0, 1.0) * hw * 0.80, tall * g.randf_range(0.08, 0.34)), Vector2(g.randf_range(-0.4, 0.4), g.randf_range(0.7, 1.6)), px, g.randi_range(1, 2), 0.05 + 0.16 * (i + g.randf()) / 14.0, g.randf_range(0.16, 0.28), 2.0, -1.0, -9.0, g.randf())
	return [["xf9", out]]
