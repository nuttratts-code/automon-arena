extends RefCounted
# set 415z (owner, z-1-boss.jpg): a boss loses a bar = white flash + pieces of the bar; it changes phase = longer flash, dark scene, ring on the ground, more pieces.
# Also: the boss that cannot be hit is see-through (B5). Times, colours, number of pieces = (ค่าเสนอ).
const LAST := [0.45, 0.70]    # s at x1: bar, phase
const LEAST := [0.25, 0.40]   # real seconds at x2 and up
const WHITE := [0.04, 0.12]   # plain white so long
const TO := [0.18, 0.34]
const MANY := [24, 46]
const FAR := [6.1, 8.3]       # world units per s of the fastest piece. 415z-4: ring and pieces have the sizes of the picked still (z/z_sheet.py: 1 unit = 92 px at 1080)
const DARK := 0.75
const RING := [1.0, 6.7]      # world units at the start, and more per s
const COLS := [Color8(112, 200, 80), Color8(255, 200, 80), Color8(255, 252, 235), Color8(255, 120, 40)]
const FAINT := 0.45
const LIFE := [Color("#bf8530"), Color("#c65a95"), Color("#2f9fae"), Color("#8a5fc0"), Color("#5e9a45")] # 415z-7 (owner S1): colour of a boss's life bar, the LAST bar first; more than 5: the same row again

static func life_col(k: int) -> Color: # k = this bar and all under it
	return LIFE[(k - 1) % LIFE.size()]

# 415z-7: the present life bar of a boss with several: left = bars left, this one too; share = life in it 0..1; one = life of a bar; under = life below it. Empty = no such boss
static func life(v: Dictionary) -> Dictionary:
	var n := int(v.get("bars", 0))
	var one := float(v.get("barHp", 0.0))
	if n < 2 or one <= 0.0: return {}
	var hp := maxf(0.0, float(v["hp"]))
	var k := clampi(ceili(hp / one - 0.0001), 1, n) # a bar that is just empty = the next one, full (sums of the hits are a hair off)
	return {"left": k, "n": n, "one": one, "under": (k - 1) * one, "share": clampf((hp - (k - 1) * one) / one, 0.0, 1.0)}

static func broke(v: Dictionary) -> Color: # colour of the pieces: the bar that just went, a little brighter (z6-4-pieces.jpg P2)
	var q := life(v)
	if q.is_empty(): return COLS[0]
	var c := life_col(mini(q["n"], q["left"] + (1 if q["share"] > 0.999 else 0)))
	return Color(minf(1.0, c.r * 1.115), minf(1.0, c.g * 1.115), minf(1.0, c.b * 1.115))

static func _node(fx: Node3D) -> MeshInstance3D:
	if fx.brk_node != null and is_instance_valid(fx.brk_node): return fx.brk_node
	var n := MeshInstance3D.new()
	n.mesh = ImmediateMesh.new()
	n.extra_cull_margin = 16000.0
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("mats", [_mat(112, false), _mat(124, true)])
	fx.add_child(n)
	fx.brk_node = n
	return n

static func _mat(prio: int, front: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = front
	m.render_priority = prio
	return m

static func warm(fx: Node3D) -> void: # both looks once while the game loads, strength 0
	var im: ImmediateMesh = _node(fx).mesh
	im.clear_surfaces()
	for m in _node(fx).get_meta("mats"):
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, m)
		_quad(im, Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3.UP * 0.1, Color(0, 0, 0, 0))
		im.surface_end()

static func add(fx: Node3D, group: String, id: Variant, big: bool, col: Color = COLS[0]) -> void:
	var v: Variant = fx.stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]) or v.get("down") == true: return
	for f in fx.breaks:
		if f["to"] == id and f["g"] == group and float(f["t"]) < 0.10: # bar and phase of one moment = one picture, the bigger one
			f["big"] = maxi(f["big"], int(big))
			return
	clear(fx)
	fx._n += 1
	fx.breaks.append({"g": group, "to": id, "t": 0.0, "big": int(big), "col": col, "seed": fx._n * 7919 + 5})
	(v["spr"] as Sprite3D).material_overlay = fx.FALL.white(v["spr"])

static func _off(fx: Node3D, f: Dictionary) -> void:
	var v: Variant = fx.stage.unit(f["g"], f["to"])
	if v == null or not is_instance_valid(v["spr"]): return
	for o in fx.falls: if o["to"] == f["to"] and o["g"] == f["g"]: return # the fall has its own white
	(v["spr"] as Sprite3D).material_overlay = null

static func clear(fx: Node3D) -> void:
	for f in fx.breaks: _off(fx, f)
	fx.breaks = []

static func step(fx: Node3D, dt: float) -> void:
	var r := clampf(fx.rate, 0.01, 4.0)
	var keep := []
	for f in fx.breaks:
		var b: int = f["big"]
		f["t"] = float(f["t"]) + dt * minf(1.0, LAST[b] / (LEAST[b] * r))
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		if v != null and is_instance_valid(v["spr"]) and v.get("down") != true and float(f["t"]) < LAST[b]: keep.append(f)
		else: _off(fx, f)
	fx.breaks = keep

static func busy(fx: Node3D, group: String, id: Variant) -> bool: # its phase picture (white flash, ring, dark scene) still runs
	return fx.breaks.any(func(f): return f["big"] == 1 and f["to"] == id and f["g"] == group)

static func dark(fx: Node3D) -> float:
	var d := 0.0
	for f in fx.breaks:
		if f["big"] == 1: d = maxf(d, DARK * smoothstep(0.0, 0.05, f["t"]) * (1.0 - smoothstep(0.42, LAST[1], f["t"])))
	return d

static func _quad(im: ImmediateMesh, at: Vector3, x: Vector3, y: Vector3, c: Color) -> void:
	im.surface_set_color(c)
	for p in [at - x - y, at + x - y, at + x + y, at - x - y, at + x + y, at - x + y]: im.surface_add_vertex(p)

static func draw(fx: Node3D) -> void:
	if fx.breaks.is_empty() and (fx.brk_node == null or not is_instance_valid(fx.brk_node)): return
	var n := _node(fx)
	var im: ImmediateMesh = n.mesh
	im.clear_surfaces()
	for f in fx.breaks:
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		if v == null or not is_instance_valid(v["spr"]): continue
		var s: Sprite3D = v["spr"]
		var b: int = f["big"]
		var t: float = f["t"]
		if s.material_overlay is ShaderMaterial:
			(s.material_overlay as ShaderMaterial).set_shader_parameter("tex", s.texture)
			(s.material_overlay as ShaderMaterial).set_shader_parameter("near", s.get_meta("near_now", 1.0))
			(s.material_overlay as ShaderMaterial).set_shader_parameter("w", 1.0 - smoothstep(WHITE[b], TO[b], t))
		var px: float = s.pixel_size
		var foot: Vector3 = (v["shadow"] as Node3D).position # 415z-4: the ground under it ("home" is the MIDDLE of the body: pieces and ring hung at its chest)
		if b == 1: # the ring: whole squares of the picture's pixel, so its edge has steps
			var rad: float = RING[0] + RING[1] * t
			var col := Color(1.0, 0.77, 0.35, maxf(0.0, 1.0 - t / 0.6))
			if col.a > 0.01:
				im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, n.get_meta("mats")[0])
				var m := int(ceilf(rad / px)) + 1
				var w := 0.16 * rad
				for i in range(-m, m + 1):
					var x := i * px
					var a := rad * rad - x * x
					if a <= 0.0: continue
					var z1 := roundf(sqrt(a) / px) * px
					var a0 := (rad - w) * (rad - w) - x * x
					var z0 := roundf(sqrt(a0) / px) * px if a0 > 0.0 else 0.0
					if z1 <= z0: continue
					for q in [1.0, -1.0]: _quad(im, foot + Vector3(x, 0.03, q * (z0 + z1) * 0.5), Vector3.RIGHT * px * 0.5, Vector3.BACK * (z1 - z0) * 0.5, col)
				im.surface_end()
		var rng := RandomNumberGenerator.new()
		rng.seed = f["seed"]
		var up: Vector3 = fx._up()
		var from: Vector3 = foot + Vector3(0, 0, 0.40) # its bar (battle_team.gd _bar_rect)
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, n.get_meta("mats")[1])
		for i in MANY[b]:
			var x0 := rng.randf_range(-0.5, 0.5)
			var way := rng.randf_range(PI * 0.05, PI * 0.95)
			var v0: float = rng.randf_range(0.45, 1.0) * FAR[b]
			var size := px * float([1, 2, 2, 3][rng.randi() % (3 + b)])
			var ci := rng.randi() % (3 + b)
			var c: Color = f["col"] if ci == 0 else COLS[ci]
			c.a = 1.0 - smoothstep(LAST[b] * 0.7, LAST[b], t)
			var x := roundf((x0 + cos(way) * v0 * (t + 0.04)) / px) * px
			var y := roundf((sin(way) * v0 * (t + 0.04) - 2.3 * t * t) / px) * px
			var at := from + Vector3.RIGHT * x + up * y
			_quad(im, at - fx._to_cam() * 0.01, Vector3.RIGHT * (size * 0.5 + px * 0.3), up * (size * 0.5 + px * 0.3), Color(0.09, 0.07, 0.08, c.a))
			_quad(im, at, Vector3.RIGHT * size * 0.5, up * size * 0.5, c)
		if t < 0.12: # the old bar itself breaks in two, white hot
			for q: float in [-1.0, 1.0]:
				var h: Vector3 = from + Vector3.RIGHT * q * roundf((0.27 + 1.4 * t) / px) * px + up * roundf(4.2 * t / px) * px
				_quad(im, h, Vector3.RIGHT * (0.22 + px * 0.3), up * px * 1.05, Color(0.09, 0.07, 0.08))
				_quad(im, h, Vector3.RIGHT * 0.22, up * px * 0.75, COLS[2])
		im.surface_end()

static func faint(stage: Node3D, group: String, id: Variant, on: bool) -> void:
	var v: Variant = stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]) or not ((v["spr"] as Sprite3D).material_override is StandardMaterial3D): return
	var m: StandardMaterial3D = (v["spr"] as Sprite3D).material_override
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if on else BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.albedo_color.a = FAINT if on else 1.0
	if not m.has_meta("sten"): m.set_meta("sten", m.stencil_mode)
	m.stencil_mode = BaseMaterial3D.STENCIL_MODE_DISABLED if on else m.get_meta("sten") # 415z-4: see-through marks its whole square, the dark scene left a bright box round B3
