extends Node3D
# Set 411 SAMPLE (owner 25 Dec: A1 B1 C1 D3): attack effects of the fight, first family = lightning, version "code" (no pictures).
# Shown only: reads nothing from the rules, changes no result. battle_view.gd calls hit() a little BEFORE the attack's event, so the
# strike lands on the picture where the number appears.
# big = a skill fired with the attack: the ground darkens, bolts from the sky, white flash, ground ring, square sparks, small arcs.
# small = a plain attack: one short bolt and a few sparks around the target only (owner C1).
# Timing (s, 0 = the hit) measured picture by picture on the look reference (claude/preview-set411/notes.md).
# Everything is built from a seed + the time, so the same moment always gives the same picture (shots, replays).

const STENCIL := 7          # stage3d.gd: creatures mark their pixels with it, the dark layer and ground lights leave them out
const PITCH := 8.5
const LEAD := 0.20          # s between the start and the hit
const LAST := 0.95          # s after the hit until everything is gone
const STEP := 0.04          # a bolt keeps one shape this long
const MAX_BIG := 2          # more big ones at once turn small (screen stays readable)
const DIM := 0.48           # darkest value of the ground layer
const DIM_COL := Color(0.015, 0.035, 0.12)
const COL := Color(0.16, 0.60, 1.0)   # lightning colour (halo)
const DEEP := Color(0.10, 0.42, 1.0)  # outer halo

const SH_LIGHT := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform int kind = 0; // 0 strip (UV.x across) · 1 round light · 2 square · 3 ring
varying flat vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float core = 0.0; float halo = 0.0;
	if (kind == 0) {
		float d = abs(p.x);
		core = 1.0 - smoothstep(0.10, 0.22, d);
		halo = (exp(-d * d * 14.0) + 0.45 * exp(-d * d * 3.0)) * (1.0 - smoothstep(0.7, 1.0, d));
	} else if (kind == 1) {
		float d = length(p);
		core = 1.0 - smoothstep(0.10, 0.62, d);
		halo = exp(-d * d * 4.0) * (1.0 - smoothstep(0.6, 1.0, d));
	} else if (kind == 2) {
		core = 0.75; halo = 1.0;
	} else {
		float d = length(p);
		core = smoothstep(0.80, 0.93, d) * (1.0 - smoothstep(0.93, 0.97, d)) * 0.8;
		halo = smoothstep(0.35, 0.95, d) * (1.0 - smoothstep(0.95, 1.0, d)) * 0.55;
	}
	core *= tint.a; halo *= tint.a;
	ALBEDO = tint.rgb * halo * (1.0 - core) + vec3(0.93, 1.0, 1.0) * core;
	ALPHA = clamp(core + halo * 0.35, 0.0, 1.0);
	if (kind == 2) { ALBEDO = tint.rgb * tint.a; ALPHA = tint.a; }
}
"""
const SH_DIM := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_mix, fog_disabled, shadows_disabled;
stencil_mode read, compare_not_equal, 7;
uniform vec4 col : source_color = vec4(0.0);
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
void fragment() { ALBEDO = col.rgb; ALPHA = col.a; }
"""

const SH_PAINT := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
varying flat vec4 tint; // r = fade the top in · g, b = v range of this quad · a = strength
void vertex() { tint = COLOR; }
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	float a = tint.a;
	if (tint.r > 0.5) { a *= smoothstep(0.0, 0.35, (UV.y - tint.g) / max(tint.b - tint.g, 0.01)); }
	float white = smoothstep(0.35, 0.95, min(c.r, min(c.g, c.b)));
	float lum = max(c.r, max(c.g, c.b));
	ALBEDO = c * a;
	ALPHA = clamp(white + lum * 0.35, 0.0, 1.0) * a;
}
"""
# set 411b: "code" = everything drawn by code · "paint" = burst, ground splash and bolts are Gemini pictures (data/fx411), the rest stays code
const SHEETS := {"burst": 8, "splash": 6, "bolts": 4} # cells side by side in each picture
const SPLASH_BASE := 0.92 # the splash stands on this height of its cell
const BURST_T := [-0.034, 0.0, 0.04, 0.08, 0.12, 0.17, 0.23, 0.31, 0.42] # start of each step, last = end
const SPLASH_T := [0.0, 0.03, 0.10, 0.18, 0.28, 0.40, 0.52]
static var look := "code"

var stage: Node3D
var hold := false           # shots: time moves only by seek()
var rate := 1.0             # the fight's speed (view.speed)
var live: Array = []        # running strikes
var tinted := {}            # unit id → true while its colour is ours
var _n := 0
var count := [0, 0]         # strikes shown: small, big
var _mats := {}
var _dim: MeshInstance3D
var _ground: MeshInstance3D
var _air: MeshInstance3D

func _ready() -> void:
	for k in 4:
		var ground := k == 3
		_mats[k] = _mat(k, false, 121 if k != 1 else 120)
		if ground or k == 1:
			_mats["g%d" % k] = _mat(k, true, 112)
	for k in SHEETS:
		var path := "res://data/fx411/%s.png" % k
		if not FileAccess.file_exists(path):
			continue
		var im := Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
			continue
		im.generate_mipmaps()
		var pm := ShaderMaterial.new()
		pm.shader = Shader.new()
		pm.shader.code = SH_PAINT
		pm.set_shader_parameter("tex", ImageTexture.create_from_image(im))
		pm.render_priority = 121
		_mats[k] = pm
	_dim = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	_dim.mesh = q
	_dim.extra_cull_margin = 16000.0
	var dm := ShaderMaterial.new()
	dm.shader = Shader.new()
	dm.shader.code = SH_DIM
	dm.render_priority = 110
	_dim.material_override = dm
	_dim.visible = false
	add_child(_dim)
	_ground = MeshInstance3D.new()
	_air = MeshInstance3D.new()
	for m in [_ground, _air]:
		m.mesh = ImmediateMesh.new()
		m.extra_cull_margin = 16000.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)

func _mat(kind: int, on_ground: bool, prio: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SH_LIGHT % ("stencil_mode read, compare_not_equal, 7;" if on_ground else "")
	m.set_shader_parameter("kind", kind)
	m.render_priority = prio
	return m

# ---------- calls from the fight ----------
static var _bodies := {} # texture path → painted box of frame 1, picture px
# painted box of a creature in world units, seen from the sprite's middle (x right, y up)
static func body(s: Sprite3D) -> Rect2:
	var key := s.texture.resource_path
	var fw := int(s.texture.get_width() / float(maxi(1, s.hframes)))
	if not _bodies.has(key) or key == "":
		var im := s.texture.get_image()
		if im.is_compressed():
			im.decompress()
		_bodies[key] = im.get_region(Rect2i(0, 0, fw, im.get_height())).get_used_rect()
	var u: Rect2i = _bodies[key]
	var x0 := float(u.position.x) - fw / 2.0
	if s.flip_h:
		x0 = -x0 - float(u.size.x)
	var y0 := s.texture.get_height() / 2.0 - float(u.end.y)
	return Rect2(Vector2(x0, y0) * s.pixel_size, Vector2(u.size) * s.pixel_size)

func hit(group: String, from_id: Variant, to_id: Variant, big: bool) -> void:
	var v: Variant = stage.unit(group, to_id)
	if v == null:
		return
	if big:
		var n := 0
		for f in live:
			if f["big"]: n += 1
		big = n < MAX_BIG
	_n += 1
	count[1 if big else 0] += 1
	var s: Sprite3D = v["spr"]
	var b := body(s)
	live.append({"g": group, "from": from_id, "to": to_id, "big": big, "t": 0.0, "seed": _n * 7919 + 17, "px": s.pixel_size,
		"feet": (v["shadow"] as Node3D).position, "tall": b.size.y, "mid": b.get_center(), "wide": b.size.x, "off": s.offset})

func clear() -> void:
	for f in live: _end(f)
	live = []
	_draw()

func seek(dt: float) -> void: # shots: move the time by hand
	_step(dt)

func _process(delta: float) -> void:
	if not hold and (not live.is_empty() or not tinted.is_empty()):
		_step(delta * clampf(rate, 0.0, 4.0))

func _step(dt: float) -> void:
	var keep := []
	for f in live:
		f["t"] = float(f["t"]) + dt
		if float(f["t"]) - LEAD < (LAST if f["big"] else 0.45):
			keep.append(f)
		else:
			_end(f)
	live = keep
	_draw()

func _end(f: Dictionary) -> void:
	var v: Variant = stage.unit(f["g"], f["to"])
	if v != null and is_instance_valid(v["spr"]):
		(v["spr"] as Sprite3D).offset = f["off"]

# ---------- drawing ----------
static func _up() -> Vector3:
	var p := deg_to_rad(PITCH)
	return Vector3(0.0, cos(p), -sin(p))
static func _to_cam() -> Vector3:
	var p := deg_to_rad(PITCH)
	return Vector3(0.0, sin(p), cos(p))

var _q := {} # material key → [[a, b, c, d, colour], …] quads collected for this picture

func _quad(key: Variant, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	if col.a <= 0.003:
		return
	if not _q.has(key):
		_q[key] = []
	_q[key].append([a, b, c, d, col])

func _painted() -> bool:
	return look == "paint" and _mats.has("burst") and _mats.has("splash") and _mats.has("bolts")

# one cell of a painted sheet: middle c and half size in the screen plane, v0..v1 = the part of the height that is used
func _cell(key: String, at: Vector3, c: Vector2, half: Vector2, i: int, al: float, flip: bool = false, v0: float = 0.0, fade: bool = false) -> void:
	if al <= 0.003:
		return
	var m := at + Vector3.RIGHT * c.x + _up() * c.y
	var x := Vector3.RIGHT * half.x * (-1.0 if flip else 1.0)
	var y := _up() * half.y
	if not _q.has(key):
		_q[key] = []
	var n := float(SHEETS[key])
	_q[key].append([m - x + y, m + x + y, m + x - y, m - x - y, Color(1.0 if fade else 0.0, v0, 1.0, al), Rect2(i / n, v0, 1.0 / n, 1.0 - v0)])

static func _step_at(t: Array, h: float) -> int: # -1 = not on show
	if h < t[0] or h >= t[t.size() - 1]:
		return -1
	var i := 0
	while h >= t[i + 1]: i += 1
	return i

func _disc(key: Variant, at: Vector3, r: float, col: Color, squash: float = 1.0) -> void:
	var x := Vector3.RIGHT * r
	var y := _up() * r * squash
	_quad(key, at - x + y, at + x + y, at + x - y, at - x - y, col)

func _flat(key: Variant, at: Vector3, r: float, col: Color) -> void:
	var x := Vector3.RIGHT * r
	var z := Vector3.BACK * r
	_quad(key, at - x - z, at + x - z, at + x + z, at - x + z, col)

# a jagged ribbon through screen-plane points (Vector2 from "at"), w = half width of the halo at each point
func _ribbon(at: Vector3, pts: Array, w: Array, col: Color, gaps: float = 0.0, rng: RandomNumberGenerator = null) -> void:
	var n := pts.size()
	var side := []
	for i in n:
		var a: Vector2 = pts[maxi(0, i - 1)]
		var b: Vector2 = pts[mini(n - 1, i + 1)]
		side.append((b - a).normalized().orthogonal())
	var up := _up()
	for i in n - 1:
		if gaps > 0.0 and rng.randf() < gaps:
			continue
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var s0: Vector2 = side[i] * float(w[i])
		var s1: Vector2 = side[i + 1] * float(w[i + 1])
		var f := func(p: Vector2) -> Vector3: return at + Vector3.RIGHT * p.x + up * p.y
		_quad(0, f.call(p0 - s0), f.call(p0 + s0), f.call(p1 + s1), f.call(p1 - s1), col)

# lightning path from a to b: midpoints pushed sideways, less and less with each split
static func _path(rng: RandomNumberGenerator, a: Vector2, b: Vector2, wild: float, splits: int) -> Array:
	var pts := [a, b]
	var amp := (b - a).length() * wild
	for s in splits:
		var out := [pts[0]]
		for i in pts.size() - 1:
			var p: Vector2 = pts[i]
			var q: Vector2 = pts[i + 1]
			var side := (q - p).normalized().orthogonal()
			out.append(p.lerp(q, rng.randf_range(0.38, 0.62)) + side * rng.randf_range(-amp, amp))
			out.append(q)
		pts = out
		amp *= 0.52
	return pts

func _bolt(rng: RandomNumberGenerator, at: Vector3, a: Vector2, b: Vector2, w: float, al: float, twigs: int, gaps: float, from_sky: bool) -> void:
	var pts := _path(rng, a, b, 0.10, 4)
	var ws := []
	for i in pts.size():
		var q := float(i) / float(pts.size() - 1)
		ws.append(w * (lerpf(1.0, 0.72, q) if from_sky else smoothstep(0.0, 0.55, q)) * rng.randf_range(0.85, 1.15)) # a small bolt starts in the air: pointed
	_ribbon(at, pts, ws, Color(COL.r, COL.g, COL.b, al), gaps, rng)
	for t in twigs:
		var i := rng.randi_range(2, pts.size() - 5)
		var o: Vector2 = pts[i]
		var dir := (b - a).normalized().rotated(rng.randf_range(0.5, 1.0) * (1.0 if rng.randf() < 0.5 else -1.0))
		var tw := _path(rng, o, o + dir * rng.randf_range(0.8, 2.0), 0.14, 3)
		var tws := []
		for j in tw.size():
			tws.append(w * 0.42 * (1.0 - float(j) / float(tw.size())) + 0.012)
		_ribbon(at, tw, tws, Color(COL.r, COL.g, COL.b, al * 0.85), gaps, rng)

func _spike(at: Vector3, o: Vector2, dir: Vector2, r0: float, r1: float, w: float, al: float) -> void: # thin ray, pointed at both ends
	var a := o + dir * r0
	var m := o + dir * lerpf(r0, r1, 0.25)
	var b := o + dir * r1
	_ribbon(at, [a, m, b], [w * 0.4, w, 0.0], Color(COL.r, COL.g, COL.b, al))

func _draw() -> void:
	_q = {}
	var dim := 0.0
	var tint := {} # unit id → [white 0..1, blue 0..1]
	for f in live:
		var v: Variant = stage.unit(f["g"], f["to"])
		if v == null:
			continue
		var big: bool = f["big"]
		var h := float(f["t"]) - LEAD
		if big:
			dim = maxf(dim, _dim_at(h))
			_charge(f, h)
		if _painted() and h >= BURST_T[0]:
			_paint_burst(f, v, h, big)
		if h < 0.0:
			continue
		_strike(f, v, h, big)
		_light_up(f, v, h, big, tint)
	_dim.visible = dim > 0.002
	(_dim.material_override as ShaderMaterial).set_shader_parameter("col", Color(DIM_COL.r, DIM_COL.g, DIM_COL.b, dim))
	_put(_ground, ["g1", "g3"])
	_put(_air, ["splash", 1, 0, "bolts", "burst", 2])
	_paint(tint)

static func _dim_at(h: float) -> float: # reference: 14 % darker at the hit, darkest 0.3 s after it, normal 0.5 s after it
	if h < 0.0:
		return DIM * 0.55 * smoothstep(-LEAD, 0.0, h)
	if h < 0.30:
		return DIM * lerpf(0.55, 1.0, smoothstep(0.0, 0.22, h))
	return DIM * (1.0 - smoothstep(0.30, 0.58, h))

func _charge(f: Dictionary, h: float) -> void: # small arcs on the attacker before the strike
	var a: Variant = stage.unit(f["g"], f["from"])
	if a == null or h > 0.02:
		return
	var k := smoothstep(-LEAD, -0.03, h)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f["seed"]) + 900 + int((h + LEAD) / STEP)
	var s: Sprite3D = a["spr"]
	var b := body(s)
	var at: Vector3 = a["home"] + _to_cam() * 0.4
	for i in 4:
		_curl(rng, at, b.get_center(), b.size * 0.56, 0.11, k)
	_disc(1, at + Vector3.RIGHT * b.get_center().x + _up() * b.get_center().y, b.size.y * 0.8 * k, Color(COL.r, COL.g, COL.b, 0.28 * k))

func _curl(rng: RandomNumberGenerator, at: Vector3, mid: Vector2, r: Vector2, w: float, al: float) -> void: # a bent little arc near the body's edge
	var a0 := rng.randf_range(0.0, TAU)
	var span := rng.randf_range(0.5, 1.3)
	var rr := rng.randf_range(0.75, 1.1)
	var pts := []
	var ws := []
	for i in 7:
		var q := float(i) / 6.0
		var an := a0 + span * q
		pts.append(mid + Vector2(cos(an) * r.x, sin(an) * r.y) * (rr + rng.randf_range(-0.13, 0.13)))
		ws.append(w * (1.0 - absf(q * 2.0 - 1.0) * 0.6))
	_ribbon(at, pts, ws, Color(COL.r, COL.g, COL.b, al))

func _paint_burst(f: Dictionary, v: Dictionary, h: float, big: bool) -> void:
	var i := _step_at(BURST_T, h if big else h * 2.0)
	if i < 0:
		return
	var at: Vector3 = v["home"] + _to_cam() * 0.5
	var r := 3.2 if big else 1.2
	_cell("burst", at, f["mid"], Vector2(r, r), i, 1.0, int(f["seed"]) % 2 == 0)

func _paint_strike(f: Dictionary, at: Vector3, mid: Vector2, low: Vector2, h: float, big: bool) -> void:
	var rng := RandomNumberGenerator.new()
	var step := int(h / STEP)
	rng.seed = int(f["seed"]) + step * 131
	var end := 0.21 if big else 0.13
	if h < end:
		var al := 1.0 - smoothstep(0.55, 1.0, h / end)
		if big:
			var tall := 10.5 - low.y
			_cell("bolts", at, low + Vector2(0, tall * 0.5), Vector2(tall * 0.125, tall * 0.5), [0, 1, 0, 2, 3, 3][mini(step, 5)], al, rng.randf() < 0.5)
			if step == 0:
				for i in 3:
					var x: float = [-2.6, -1.2, 2.0][i]
					_cell("bolts", at, Vector2(low.x + x * 0.55, low.y + tall * 0.5 + 0.3), Vector2(tall * 0.10, tall * 0.5), [2, 3, 1][i], 0.95, rng.randf() < 0.5)
		else:
			var tall2: float = float(f["tall"]) + 2.4
			_cell("bolts", at, low + Vector2(0, tall2 * 0.5), Vector2(tall2 * 0.22, tall2 * 0.5), [1, 3, 2, 3][mini(step, 3)], al, rng.randf() < 0.5, 0.45, true)
	if big:
		var j := _step_at(SPLASH_T, h)
		if j >= 0:
			var r := 1.75
			_cell("splash", at, low + Vector2(0, r * (2.0 * SPLASH_BASE - 1.0)), Vector2(r, r), j, 1.0, int(f["seed"]) % 3 == 0)

func _strike(f: Dictionary, v: Dictionary, h: float, big: bool) -> void:
	var tall: float = f["tall"]
	var feet: Vector3 = f["feet"]
	var at: Vector3 = v["home"] + _to_cam() * 0.5 # the sprite's middle; everything on the body is measured from here
	var mid: Vector2 = f["mid"]
	var low := Vector2(mid.x, mid.y - tall * 0.5) # under the body
	var rng := RandomNumberGenerator.new()
	var step := int(h / STEP)
	var end := 0.21 if big else 0.13
	var painted := _painted()
	if painted:
		_paint_strike(f, at, mid, low, h, big)
	# bolts
	if h < end and not painted:
		rng.seed = int(f["seed"]) + step * 131
		var q := h / end
		var w := (0.72 if big else 0.26) * (1.0 - q * 0.72)
		var top := Vector2(rng.randf_range(-0.5, 0.9), 10.5) if big else mid + Vector2(rng.randf_range(-0.6, 0.6), tall * 0.5 + 2.4)
		_bolt(rng, at, top, low + Vector2(0.0, 0.06), w, 1.0, (3 if step == 0 else 1) if big else 1, 0.0 if q < 0.72 else 0.35, big)
		if big and step == 0:
			for i in 3:
				var x: float = [-2.6, -1.2, 2.0][i]
				_bolt(rng, at, Vector2(x + rng.randf_range(-0.4, 0.4), 10.5), low + Vector2(x * 0.42, rng.randf_range(0.2, tall)), w * 0.45, 0.95, 2, 0.0, true)
	# star of rays
	var ray_end := 0.23 if big else 0.12
	if h < ray_end and not painted:
		rng.seed = int(f["seed"]) + 77
		var q := h / ray_end
		for i in (22 if big else 8):
			var an := rng.randf_range(0.0, TAU)
			var ln := rng.randf_range(1.5, 4.2) if big else rng.randf_range(0.6, 1.4)
			var life := rng.randf_range(0.45, 1.0)
			if q > life:
				continue
			_spike(at, mid, Vector2.from_angle(an), 0.1 + ln * q * 0.45, ln * (0.75 + 0.35 * q), (0.17 if big else 0.09) * (1.0 - q / life * 0.75), 1.0)
	# white flash on the body + the splash at the feet
	var fl := exp(-h * (13.0 if big else 22.0))
	if not painted:
		_disc(1, at + Vector3.RIGHT * mid.x + _up() * mid.y, maxf(tall, 1.1) * (1.35 if big else 0.72) * (0.75 + 0.35 * fl), Color(COL.r, COL.g, COL.b, clampf(fl * 1.25, 0.0, 1.0)))
	if big:
		var sp := exp(-h * 3.6)
		if not painted:
			_disc(1, at + Vector3.RIGHT * low.x + _up() * (low.y + 0.15), 0.95 * (0.7 + 0.3 * sp), Color(COL.r, COL.g, COL.b, clampf(sp * 1.1, 0.0, 1.0)), 0.55)
		if h < 0.50 and not painted:
			rng.seed = int(f["seed"]) + 300 + int(h / 0.07)
			for i in 11:
				var an := lerpf(0.12, PI - 0.12, (float(i) + rng.randf()) / 9.0)
				_spike(at, low + Vector2(0, 0.05), Vector2.from_angle(an), 0.05, rng.randf_range(0.7, 1.5) * (1.0 - h * 1.3), 0.20 * (1.0 - h * 1.8), 0.95)
		# ground: light + ring
		_flat("g1", feet + Vector3(0, 0.05, 0), 3.6, Color(COL.r, COL.g, COL.b, 0.95 * exp(-h * 3.2)))
		if h > 0.03 and h < 0.36:
			var q := (h - 0.03) / 0.33
			var r := lerpf(0.5, 3.9, 1.0 - pow(1.0 - q, 2.0))
			_flat("g3", feet + Vector3(0, 0.06, 0), r, Color(COL.r, COL.g, COL.b, 0.95 * (1.0 - q)))
	else:
		_flat("g1", feet + Vector3(0, 0.05, 0), 1.3, Color(COL.r, COL.g, COL.b, 0.55 * exp(-h * 9.0)))
	# square sparks: the same squares as the creatures' own pixels, 1-3 of them wide
	rng.seed = int(f["seed"]) + 41
	var px: float = f["px"]
	for i in (64 if big else 14):
		var an := rng.randf_range(-0.35, PI + 0.35)
		var sp2 := rng.randf_range(1.6, 8.5) if big else rng.randf_range(1.0, 3.0)
		var born := rng.randf_range(0.0, 0.07)
		var life := rng.randf_range(0.34, 0.90) if big else rng.randf_range(0.15, 0.32)
		var o := mid + Vector2(rng.randf_range(-0.4, 0.4) * float(f["wide"]), rng.randf_range(-0.4, 0.45) * tall)
		var sc := Color(0.95, 1.0, 1.0) if rng.randf() < 0.5 else Color(0.35, 0.80, 1.0)
		var sz := px * float([1, 2, 2, 2, 3, 3][rng.randi_range(0, 5)]) * (1.0 if big else 0.8)
		var a := h - born
		if a < 0.0 or a > life:
			continue
		var go := (1.0 - exp(-a * 4.5)) / 4.5 # thrown out fast, then the air stops it
		var p := o + Vector2.from_angle(an) * sp2 * go + Vector2(0, 0.25 * a - 1.6 * a * a)
		var q := a / life
		var al := 1.0 if q < 0.55 else (1.0 if int(a / 0.045) % 2 == 0 else 0.35) * (1.0 - (q - 0.55) / 0.45)
		_disc(2, at + Vector3.RIGHT * p.x + _up() * p.y, sz * 0.5 * (1.0 if q < 0.7 else 0.7), Color(sc.r, sc.g, sc.b, al))
	# arcs that crawl over the body afterwards
	var arc_from := 0.12 if big else 0.08
	var arc_to := 0.85 if big else 0.34
	if h > arc_from and h < arc_to:
		var k := 1.0 - (h - arc_from) / (arc_to - arc_from)
		rng.seed = int(f["seed"]) + 500 + int(h / 0.055)
		for i in (int(ceil(5.0 * k)) if big else 2):
			_curl(rng, at, mid, Vector2(float(f["wide"]), tall) * 0.52, 0.11 if big else 0.08, 0.55 + 0.45 * k)
	# the body shakes by whole picture pixels
	var s: Sprite3D = v["spr"]
	var sh := 0
	if h < (0.24 if big else 0.10):
		sh = (2 if big else 1) * (1 if int(h / 0.035) % 2 == 0 else -1)
	s.offset = f["off"] + Vector2(sh, 0)

func _light_up(f: Dictionary, v: Dictionary, h: float, big: bool, tint: Dictionary) -> void:
	var g: Dictionary = stage.groups.get(f["g"], {})
	var home: Vector3 = v["home"]
	for id in g:
		var u: Dictionary = g[id]
		var t: Array = tint.get([f["g"], id], [0.0, 0.0])
		if id == f["to"]:
			t[0] = maxf(t[0], 1.0 - smoothstep(0.03, 0.16 if big else 0.08, h))
		elif big:
			var d := (u["home"] as Vector3).distance_to(home)
			t[1] = maxf(t[1], exp(-h * 6.0) * clampf(1.0 - d / 9.0, 0.0, 1.0))
		tint[[f["g"], id]] = t

func _paint(tint: Dictionary) -> void:
	var lit: Color = stage.LIT
	for k in tint:
		var v: Variant = stage.unit(k[0], k[1])
		if v == null or v.get("down") == true:
			continue
		var t: Array = tint[k]
		if t[0] + t[1] < 0.004:
			continue
		if not tinted.has(k) and not (v["spr"] as Sprite3D).modulate.is_equal_approx(lit):
			continue # someone else colours it right now (tribe highlight, skill flash)
		tinted[k] = true
		var c := lit.lerp(Color(0.72, 1.25, 1.55), float(t[1]) * 0.8).lerp(Color(3.6, 4.2, 4.6), float(t[0]))
		(v["spr"] as Sprite3D).modulate = Color(c.r, c.g, c.b, 1.0)
	for k in tinted.keys():
		var t: Array = tint.get(k, [0.0, 0.0])
		if t[0] + t[1] >= 0.004:
			continue
		tinted.erase(k)
		var v: Variant = stage.unit(k[0], k[1])
		if v != null and v.get("down") != true:
			(v["spr"] as Sprite3D).modulate = lit

func _put(node: MeshInstance3D, order: Array) -> void:
	var im: ImmediateMesh = node.mesh
	im.clear_surfaces()
	for key in order:
		if not _q.has(key):
			continue
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _mats[key])
		for q in _q[key]:
			im.surface_set_color(q[4])
			var uv: Rect2 = q[5] if q.size() > 5 else Rect2(0, 0, 1, 1)
			for i in [0, 1, 2, 0, 2, 3]:
				im.surface_set_color(q[4])
				im.surface_set_uv(uv.position + uv.size * ([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)][i] as Vector2))
				im.surface_add_vertex(q[i])
		im.surface_end()
