extends RefCounted
# set 411: what the effects share: the burnt mark on the ground, meshes that are built once per strike and then moved by the shader, the bodies beside the target.
# 411zzm: the flames that once were look 8 are not here any more (they stay in the s411fx sample).
const BELOW := "stencil_mode read, compare_not_equal, 7;"
const GONE := 1.42 # s after the hit: the mark is gone (the fire itself at 0.94)
# 411u: forms 1 + 2 are the same fire, smaller and shorter (sizes = ค่าเสนอ). Time runs PACE times as fast through the same shapes, so they end with their form.
const PACE := [1.9, 1.32, 1.0]
# the mark: [size, seconds until it is gone]; no entry = no mark
const MARKS := {"fire2": [0.60, 0.92], "fire3": [1.0, GONE], "bolt3": [1.0, GONE]}
static func _lv(f: Dictionary) -> int: return int(f.get("lv", 3)) - 1
static func _marks(f: Dictionary) -> Variant: return MARKS.get("%s%d" % [f.get("kind", "fire"), _lv(f) + 1])
static func stays(f: Dictionary, h: float) -> bool:
	var m: Variant = _marks(f)
	return m != null and h < m[1]

# the ground is hit too: soot spreads from the middle, cracks and rim glow, cool down from the outside in, then the soot goes as well
const SH_MARK := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
instance uniform float fade = 1.0;
instance uniform float t = 0.0; // seconds from the hit
instance uniform float cold = 0.0; // 0 = fire, 1 = lightning blue, 2 = yellow + violet, 3 = yellow (411zza)
varying flat vec2 size; // world units
varying flat float seed;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float crack(vec2 p) { // distance to the nearest border between two cells
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 mr = vec2(0.0); vec2 mg = vec2(0.0); float md = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y));
		vec2 r = g + 0.15 + 0.7 * vec2(hash(i + g), hash(i + g + 31.7)) - f;
		float d = dot(r, r);
		if (d < md) { md = d; mr = r; mg = g; }
	}
	md = 8.0;
	for (int y = -2; y <= 2; y++) for (int x = -2; x <= 2; x++) {
		vec2 g = mg + vec2(float(x), float(y));
		vec2 r = g + 0.15 + 0.7 * vec2(hash(i + g), hash(i + g + 31.7)) - f;
		if (dot(mr - r, mr - r) > 0.0001) md = min(md, dot(0.5 * (mr + r), normalize(r - mr)));
	}
	return md;
}
void vertex() {
	size = CUSTOM0.xy; seed = CUSTOM0.w * 61.0;
	VERTEX += vec3((UV.x - 0.5) * size.x, 0.0, (UV.y - 0.5) * size.y);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec2 q = p * size * 0.5 + seed;
	float big = vn(q * 1.1); float mid = vn(q * 2.9 + 7.0); float small = vn(q * 7.5 + 3.0);
	float r = length(p) + (big - 0.5) * 0.26 + (mid - 0.5) * 0.26 + (small - 0.5) * 0.10;
	float R = mix(0.25, 0.74, smoothstep(0.0, 0.26, t));
	float inside = 1.0 - smoothstep(R - 0.26, R + 0.03, r);
	float soot = inside * mix(0.62, 0.86, mid * 0.5 + small * 0.5) * (1.0 - smoothstep(1.12, 1.42, t + (r - 0.4) * 0.10));
	float d = crack(q * 1.75 + (vec2(mid, small) - 0.5) * 0.45);
	float open = smoothstep(0.30, 0.62, big * 0.45 + mid * 0.55) * (1.0 - smoothstep(R - 0.22, R - 0.02, r));
	float line = (1.0 - smoothstep(0.012, 0.060, d)) * open;
	float halo = exp(-d * d * 55.0) * open;
	float rim = exp(-pow((r - R + 0.12) / 0.055, 2.0)) * smoothstep(0.35, 0.65, vn(q * 3.7 + 19.0));
	float heat = 1.0 - smoothstep(0.92, 1.36, t + r * 0.14 + (mid - 0.5) * 0.12); // the rim cools first
	heat *= 0.78 + 0.22 * vn(vec2(q.x * 1.5 + q.y, t * 5.0 + seed)); // breathes slowly
	float hot = max(line, rim * 0.80) * heat;
	vec3 glow = mix(vec3(0.42, 0.03, 0.01), vec3(1.0, 0.27, 0.03), smoothstep(0.10, 0.50, hot));
	glow = mix(glow, vec3(1.0, 0.70, 0.22), smoothstep(0.55, 0.95, hot)) * smoothstep(0.0, 0.30, hot);
	glow += vec3(1.0, 0.20, 0.03) * (halo * 0.34 + rim * 0.16) * heat;
	vec3 ice = mix(vec3(0.02, 0.07, 0.42), vec3(0.08, 0.42, 1.0), smoothstep(0.10, 0.50, hot));
	ice = mix(ice, vec3(0.62, 0.90, 1.0), smoothstep(0.55, 0.95, hot)) * smoothstep(0.0, 0.30, hot);
	ice += vec3(0.06, 0.34, 1.0) * (halo * 0.34 + rim * 0.16) * heat;
	if (cold > 1.5) { // yellow in the middle of a crack; what cools and shines round it: violet (2) or dull yellow (3)
		vec3 lo = cold > 2.5 ? vec3(0.40, 0.27, 0.01) : vec3(0.26, 0.05, 0.62);
		vec3 round_ = cold > 2.5 ? vec3(0.75, 0.55, 0.03) : vec3(0.42, 0.14, 1.0);
		ice = mix(lo, vec3(1.0, 0.80, 0.05), smoothstep(0.22, 0.55, hot));
		ice = mix(ice, vec3(1.0, 1.0, 0.72), smoothstep(0.60, 0.95, hot)) * smoothstep(0.0, 0.30, hot);
		ice += round_ * (halo * 0.34 + rim * 0.16) * heat;
	}
	float volt = min(cold, 1.0);
	glow = mix(glow, ice, volt);
	float edge = 1.0 - smoothstep(0.86, 0.99, max(abs(p.x), abs(p.y)));
	float k = fade * edge;
	ALBEDO = (vec3(0.030, 0.020, 0.022) * soot + glow) * k;
	ALPHA = clamp(max(soot, max(mix(glow.r, cold > 1.5 ? max(glow.r, glow.b) : glow.b, volt) * 0.85, 0.0)) * k, 0.0, 1.0);
}
"""

static func mats(fx: Node3D) -> void:
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = SH_MARK.replace("%s", BELOW)
	g.render_priority = 111 # under every light, flame and dust on the ground
	fx._mats["xg8"] = g

# ---------- parts: [foot, CUSTOM0, CUSTOM1, CUSTOM2, colour] ----------
# ---------- 411m: shapes are kept ----------
# One mesh per strike and part (runner, way, fire), built only when its step changes; every other frame it just fades. The runner is built round (0, 0, 0) and moved.
# It lives beside attack_fx.gd's own meshes, whose _put() sends everything again each frame and is shared with the lightning.
class Keep extends Node3D:
	var fx: Node3D
	var rows := [] # {f = strike, part, key = the step it was built for, node, q = the picture it was last drawn in}
	var seen: Variant = null # attack_fx.gd makes a new _q for every picture
	var n := 0
	func _enter_tree() -> void: RenderingServer.frame_pre_draw.connect(_tidy)
	func _exit_tree() -> void: RenderingServer.frame_pre_draw.disconnect(_tidy)
	func _tidy() -> void: # what was not drawn in the newest picture is gone
		for w in rows:
			if w["node"].visible and not is_same(w["q"], fx._q): w["node"].visible = false
	func row(f: Dictionary, part: String) -> Dictionary:
		if not is_same(seen, fx._q):
			seen = fx._q
			n = 0
		n += 1
		var free: Variant = null
		for w in rows:
			if is_same(w["f"], f):
				if w["part"] == part: return w
			elif free == null and not (fx.live + fx.after).any(func(l: Dictionary) -> bool: return is_same(l, w["f"])): free = w
		if free == null:
			var m := MeshInstance3D.new()
			m.mesh = ArrayMesh.new()
			m.extra_cull_margin = 16000.0
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visible = false
			add_child(m)
			free = {"node": m}
			rows.append(free)
		free.merge({"f": f, "part": part, "key": null, "q": null, "al": -1.0}, true)
		return free

static func _keep(fx: Node3D) -> Keep:
	var k: Node = fx.get_node_or_null("Look7")
	if k == null:
		k = Keep.new()
		k.name = "Look7"
		k.fx = fx
		fx.add_child(k)
	return k

static func _part(fx: Node3D, f: Dictionary, part: String, key: Array, at: Vector3, al: float, t: float, make: Callable, pace := 1.0, cold := 0.0) -> void:
	if al <= 0.01: return
	var keep := _keep(fx)
	var w: Dictionary = keep.row(f, part)
	var node: MeshInstance3D = w["node"]
	if w["key"] != key:
		w["key"] = key
		(node.mesh as ArrayMesh).clear_surfaces()
		for l in make.call(): _build(fx, node.mesh, l[0], l[1])
	w["q"] = fx._q
	node.position = at
	node.sorting_offset = 100.0 * keep.n
	node.set_instance_shader_parameter("fade", al)
	node.set_instance_shader_parameter("t", t)
	node.set_instance_shader_parameter("cold" if part == "mark" else "pace", cold if part == "mark" else pace)
	node.visible = true

# the corners and the index list only depend on the number of cards: made once, kept, cut to length
static var _uv := PackedVector2Array()
static var _ix := PackedInt32Array()
static func _grow(n: int) -> void:
	var i := _uv.size() / 4
	_uv.resize(n * 4)
	_ix.resize(n * 6)
	while i < n:
		var o := i * 4
		var q := i * 6
		_uv[o] = Vector2(0, 0); _uv[o + 1] = Vector2(1, 0); _uv[o + 2] = Vector2(1, 1); _uv[o + 3] = Vector2(0, 1)
		_ix[q] = o; _ix[q + 1] = o + 1; _ix[q + 2] = o + 2; _ix[q + 3] = o; _ix[q + 4] = o + 2; _ix[q + 5] = o + 3
		i += 1

static func corners(ar: Array, n: int) -> void: # UV + order of n cards whose corners stand one after the other
	if _uv.size() < n * 4: _grow(maxi(n, 4096))
	ar[Mesh.ARRAY_TEX_UV] = _uv.slice(0, n * 4)
	ar[Mesh.ARRAY_INDEX] = _ix.slice(0, n * 6)

# set 416b (speed): the cards as five lists, one entry per card
class Cols extends RefCounted:
	var v := PackedVector3Array()
	var a := PackedColorArray()
	var b := PackedColorArray()
	var c := PackedColorArray()
	var d := PackedColorArray()
	func add(p: Vector3, x: Color, y: Color, z: Color, w: Color) -> void:
		v.push_back(p); a.push_back(x); b.push_back(y); c.push_back(z); d.push_back(w)
	func join(o: Cols) -> void:
		v.append_array(o.v); a.append_array(o.a); b.append_array(o.b); c.append_array(o.c); d.append_array(o.d)

# all first corners, then all second ones …: the lists are just put behind each other four times. The order of the cards stays
static var _four := {} # number of cards → [UV, index list]
static func _corners4(n: int) -> Array:
	if not _four.has(n):
		if _four.size() > 80: _four.clear()
		var uv := PackedVector2Array()
		for q in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			var one := PackedVector2Array()
			one.resize(n)
			one.fill(q)
			uv.append_array(one)
		var ix := PackedInt32Array()
		ix.resize(n * 6)
		var q := 0
		for i in n:
			ix[q] = i; ix[q + 1] = i + n; ix[q + 2] = i + 2 * n; ix[q + 3] = i; ix[q + 4] = i + 2 * n; ix[q + 5] = i + 3 * n
			q += 6
		_four[n] = [uv, ix]
	return _four[n]

static func _x4(l: PackedColorArray) -> PackedColorArray:
	var out := l.duplicate()
	for i in 3: out.append_array(l)
	return out

static func _build(fx: Node3D, mesh: ArrayMesh, key: String, list: Variant) -> void: # list = Cols, or an Array of [foot, CUSTOM0, CUSTOM1, CUSTOM2, colour]
	var l: Cols
	if list is Array:
		l = Cols.new()
		for q: Array in list: l.add(q[0], q[1], q[2], q[3], q[4])
	else: l = list
	var n := l.v.size()
	if n == 0: return
	var ve := l.v.duplicate()
	for i in 3: ve.append_array(l.v)
	var co: Array = _corners4(n)
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = ve
	ar[Mesh.ARRAY_COLOR] = _x4(l.d)
	ar[Mesh.ARRAY_TEX_UV] = co[0]
	ar[Mesh.ARRAY_INDEX] = co[1]
	var cu := [l.a, l.b, l.c]
	var fl := 0
	for j in 3:
		ar[Mesh.ARRAY_CUSTOM0 + j] = _x4(cu[j]).to_byte_array().to_float32_array()
		fl |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + Mesh.ARRAY_FORMAT_CUSTOM_BITS * j)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, fl)
	fx._mats[key].set_shader_parameter("up_v", fx._up())
	mesh.surface_set_material(mesh.get_surface_count() - 1, fx._mats[key])

# the burnt mark (fire forms 2 + 3, lightning form 3). attack_fx.gd calls it on by itself (list "after") once the strike has ended
static func mark(fx: Node3D, f: Dictionary, h: float) -> void:
	if h <= 0.0 or not stays(f, h): return
	var m: Array = _marks(f)
	var al := smoothstep(0.0, 0.10, h)
	for l in fx.live: # a newer mark on the same target, as big or bigger: the old one goes, soot never piles up
		if _marks(l) != null and l["lv"] >= f["lv"] and l["to"] == f["to"] and l["g"] == f["g"] and l["seed"] > f["seed"]:
			al *= 1.0 - smoothstep(0.0, 0.16, float(l["t"]) - fx.LEAD)
	_part(fx, f, "mark", [], (f["feet"] as Vector3) + Vector3(0, 0.04, 0), al, h * GONE / m[1], _mark.bind(f), 1.0, 0.0 if f["kind"] == "fire" else float(fx.LOOKS[fx.look]["mark"]))

static func _mark(f: Dictionary) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 611
	var w: float = clampf(float(f["wide"]) * 0.98, 0.95, 1.7) * 3.3 * (_marks(f) as Array)[0]
	return [["xg8", [[Vector3.ZERO, Color(w, w * 1.25, 0, r.randf()), Color(), Color(), Color()]]]]

# 411r: the bodies beside the target (same lane, standing, not the attacker) as [left, right] in world x at the depth of the fire, worked out once at the hit
static func _near(fx: Node3D, f: Dictionary, foot: Vector3) -> Array:
	var out := []
	var g: Dictionary = fx.stage.groups.get(f["g"], {})
	var home: Vector3 = g[f["to"]]["home"]
	var x0: float = fx.stage.on_screen(foot).x
	var one: float = fx.stage.on_screen(foot + Vector3.RIGHT).x - x0
	for id in g:
		var u: Dictionary = g[id]
		if id == f["to"] or id == f["from"] or u.get("down") == true or absf(u["home"].z - home.z) > 0.8: continue
		var b: Rect2 = fx.body(u["spr"])
		var at: Vector3 = u["home"] + Vector3.RIGHT * b.position.x
		out.append([foot.x + (fx.stage.on_screen(at).x - x0) / one, foot.x + (fx.stage.on_screen(at + Vector3.RIGHT * b.size.x).x - x0) / one])
	return out
