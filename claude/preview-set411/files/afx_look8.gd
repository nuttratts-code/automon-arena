# set 411n SAMPLE, look 8 = the smooth flames of forms 1 + 2 (afx_fire.gd kind 0: noise that climbs), bigger, with fine strands of look 7 sliding up over them.
# Nothing jumps: every quad is built ONCE per strike and moved by the shader from the time "t", so seek() works both ways and a frame costs next to nothing.
const V5 := preload("res://scripts/ui/afx_look5.gd")
const V7 := preload("res://scripts/ui/afx_look7.gd")
# details the owner compares (key 7 in the demo): 0 none · 1 torn tips · 2 hot core · 3 more sparks · 4 smoke · 5 all
static var detail := 0

const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform sampler2D pic : filter_linear_mipmap, repeat_disable;
uniform vec3 up_v = vec3(0.0, 1.0, 0.0);
instance uniform float fade = 1.0;
instance uniform float t = 0.0; // seconds from the hit
varying flat vec4 col0; // heat · strength · torn · core
varying flat vec4 a; // kind (0 flame, 1 strand, 2 spark, 3 smoke) · seed · age 0..1 · seconds alive
varying flat vec2 size; // world units
varying flat float vis;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 ramp(float h) { // as forms 1 + 2
	vec3 c = mix(vec3(0.62, 0.05, 0.02), vec3(1.0, 0.30, 0.03), smoothstep(0.0, 0.22, h));
	c = mix(c, vec3(1.0, 0.72, 0.14), smoothstep(0.20, 0.48, h));
	return mix(c, vec3(1.0, 0.97, 0.78), smoothstep(0.46, 0.80, h));
}
void vertex() {
	// CUSTOM0 = width · height · kind · seed | CUSTOM1 = birth · life · p1 · p2 | CUSTOM2 = dir.x or lean · dir.y or rest · way · sway
	col0 = COLOR;
	float kind = CUSTOM0.z; float w = CUSTOM0.x; float h = CUSTOM0.y;
	float age = (t - CUSTOM1.x) / CUSTOM1.y;
	float sec = t - CUSTOM1.x;
	vis = (age <= 0.0 || age >= 1.0) ? 0.0 : 1.0;
	float cx = UV.x - 0.5; float cy = 1.0 - UV.y;
	vec3 R = vec3(1.0, 0.0, 0.0);
	vec3 p = VERTEX;
	if (kind < 0.5) { // p1 = seconds to full height, p2 = when a flame in front starts to go (0 = stays)
		float g = smoothstep(0.0, CUSTOM1.z, sec);
		h *= mix(0.22, 1.0, g) * mix(1.0, CUSTOM2.y, smoothstep(0.17, 0.50, t));
		w *= mix(0.55, 1.0, g);
		if (CUSTOM1.w > 0.0) vis *= 1.0 - smoothstep(CUSTOM1.w, CUSTOM1.w + 0.09, t);
		p += R * (cx * w + CUSTOM2.x * h * cy) + up_v * cy * h;
	} else if (kind < 1.5) { // a card that slides along dir, p1 → p2 = burnt from … to
		float q = clamp(age, 0.0, 1.0);
		vec2 d = CUSTOM2.xy; vec2 s = vec2(d.y, -d.x);
		vec2 o = d * CUSTOM2.z * pow(q, 0.82) + s * CUSTOM2.w * (sin(CUSTOM0.w * 6.2832 + q * 4.5) - sin(CUSTOM0.w * 6.2832)) * q;
		w *= mix(0.62, 1.0, smoothstep(0.0, 0.25, q)) * mix(1.0, 0.45, smoothstep(0.30, 1.0, q));
		h = w * mix(1.6, 2.8, q);
		vec2 c = o + s * cx * w + d * (cy - 0.5) * h;
		p += R * c.x + up_v * c.y;
		vis *= smoothstep(0.0, 0.10, q);
		age = mix(CUSTOM1.z, CUSTOM1.w, q);
	} else if (kind < 2.5) { // a square of the creature's own pixel size, thrown out and carried up
		vec2 o = CUSTOM2.xy * CUSTOM2.z * (1.0 - exp(-sec * 5.0)) + vec2(CUSTOM2.w * sin(CUSTOM0.w * 6.28 + sec * 12.0), CUSTOM1.z * sec);
		w *= age < 0.7 ? 1.0 : 0.7;
		p += R * (o.x + cx * w) + up_v * (o.y + (cy - 0.5) * w);
	} else { // smoke
		w *= mix(0.65, 1.35, age); h = w;
		p += R * (CUSTOM2.x * sec + cx * w) + up_v * (CUSTOM1.z * sec + (cy - 0.5) * h);
		vis *= smoothstep(0.0, 0.22, age) * (1.0 - smoothstep(0.50, 1.0, age));
	}
	if (vis <= 0.0) p = VERTEX;
	a = vec4(kind, CUSTOM0.w, age, sec);
	size = vec2(w, h);
	VERTEX = p;
}
void fragment() {
	float s = a.y * 61.0; float age = a.z;
	vec2 p = UV * 2.0 - 1.0;
	vec3 c = vec3(0.0); float al = 0.0;
	if (a.x < 0.5) {
		float y = 1.0 - UV.y;
		float way = (a.w + 0.35) * 5.2;
		vec2 w = vec2(p.x * size.x * 0.5, y * size.y);
		float fine = clamp(2.1 / size.x, 0.75, 2.2);
		float sway = (vn(vec2(s, w.y * 0.75 * fine - way * 0.8)) - 0.5) * 1.3 * y;
		w.x += sway * size.x * 0.4;
		w *= fine; way *= mix(1.0, fine, 0.6);
		float n = vn(vec2(w.x * 2.3 + s, w.y * 0.72 - way)) * 0.46 + vn(vec2(w.x * 5.0 + s * 1.7, w.y * 1.5 - way * 1.5)) * 0.32 + vn(vec2(w.x * 10.5 + s, w.y * 3.4 - way * 2.3)) * 0.22;
		// thin threads that run up inside the flame: this is what keeps a big flame from looking like a lump
		float bend = (vn(vec2(w.x * 1.6 + s, w.y * 1.1 - way * 1.1)) - 0.5) * 0.9;
		float th = 1.0 - abs(2.0 * vn(vec2((w.x + bend * 0.5) * 6.5 + s, w.y * 0.95 - way * 1.35)) - 1.0);
		float th2 = 1.0 - abs(2.0 * vn(vec2((w.x - bend * 0.4) * 13.0 + s * 2.0, w.y * 1.9 - way * 1.9)) - 1.0);
		float thread = pow(th, 3.0) * 0.65 + pow(th2, 3.0) * 0.35;
		float die = smoothstep(0.45, 1.0, age);
		float wide = mix(0.80, 0.24, pow(y, 1.05)) * (0.42 + 0.58 * smoothstep(0.0, 0.20, y));
		float d = 1.0 - abs(p.x + sway) / max(wide, 0.01);
		float v = d * 0.80 + (n - 0.5) * (1.15 + 1.5 * y) - y * y * 0.62 + 0.16 - die * 1.25 - smoothstep(0.80, 1.0, y) * 0.9 - (1.0 - smoothstep(0.0, 0.07, y + (n - 0.5) * 0.10)) * 0.7;
		v += (thread - 0.36) * (0.30 + 0.55 * y);
		// torn: gaps are eaten into the upper half, pieces come off and rise
		float gap = vn(vec2(w.x * 3.4 + s * 3.0, w.y * 1.7 - way * 1.25));
		v -= col0.b * smoothstep(0.25, 0.75, y) * smoothstep(0.40, 0.62, gap) * 0.95;
		al = smoothstep(0.0, 0.06, v) * (1.0 - smoothstep(0.84, 1.0, abs(p.x))) * smoothstep(0.0, 0.06, y);
		float heat = clamp(v * 0.50 + 0.04 + (n - 0.5) * 1.05 + (thread - 0.34) * 0.75 + (0.34 - y * 0.75) * 0.45 - die * 0.25, 0.0, 1.0) * col0.r;
		heat = min(heat, 0.62); // white only where the core is asked for
		float core = col0.a * smoothstep(0.30, 0.80, d + (n - 0.5) * 0.9) * (1.0 - smoothstep(0.22, 0.62, y)) * (1.0 - smoothstep(0.30, 0.75, age));
		heat = mix(heat, 0.92, core);
		c = ramp(heat);
		al *= mix(0.80, 0.97, smoothstep(0.0, 0.4, heat));
		c *= al * (1.0 + 0.55 * smoothstep(0.5, 0.95, heat));
	} else if (a.x < 1.5) { // a card of look 7's strands
		vec2 q0 = UV - 0.5;
		float r = length(q0) * 2.0;
		float an = a.y * 6.2832;
		vec2 q = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * q0 * 0.46 + 0.13 * vec2(sin(an * 7.0), cos(an * 11.0));
		float l = texture(pic, q + 0.5).r;
		float eat = mix(0.18, 0.60, smoothstep(0.05, 0.80, age)) + 0.75 * smoothstep(0.45, 1.0, r);
		al = smoothstep(eat, eat + 0.16, l) * (1.0 - smoothstep(0.86, 1.0, age));
		float hot = clamp(col0.r * (0.30 + 0.72 * l) * (1.10 - 0.80 * age) + col0.a * 0.45 * (1.0 - smoothstep(0.35, 0.75, age)), 0.0, 1.0);
		c = mix(vec3(0.55, 0.04, 0.01), vec3(1.0, 0.30, 0.02), smoothstep(0.15, 0.42, hot));
		c = mix(c, vec3(1.0, 0.64, 0.13), smoothstep(0.42, 0.72, hot));
		c = mix(c, vec3(1.0, 0.95, 0.76), smoothstep(0.76, 0.98, hot)) * al;
	} else if (a.x < 2.5) {
		c = mix(mix(vec3(1.0, 0.95, 0.70), vec3(1.0, 0.62, 0.12), clamp(age * 1.6 + col0.r * 0.4, 0.0, 1.0)), vec3(0.86, 0.15, 0.04), smoothstep(0.55, 1.0, age));
		al = 1.0 - smoothstep(0.75, 1.0, age);
		c *= al;
	} else {
		vec2 q = UV * 2.6 + s; q.y += a.w * 1.8;
		float n = vn(q) * 0.55 + vn(q * 2.2 + 5.0) * 0.30 + vn(q * 4.7) * 0.15;
		float b = 1.0 - smoothstep(0.0, 1.0, length(p + (vec2(vn(q * 0.8 + 3.0), vn(q * 0.8 + 11.0)) - 0.5) * 0.8));
		al = smoothstep(0.16 + age * 0.35, 0.70 + age * 0.35, b * (0.25 + 1.3 * n));
		c = mix(vec3(0.07, 0.045, 0.05), vec3(0.30, 0.16, 0.12), n * (1.0 - age * 0.6)) * al;
	}
	float k = col0.g * vis * fade;
	ALBEDO = c * k;
	ALPHA = clamp(al * k, 0.0, 1.0);
}
"""

static func mats(fx: Node3D) -> void:
	for k in ["xu", "xf"]:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SH.replace("%s", V5.BELOW if k == "xu" else "")
		m.set_shader_parameter("pic", V5.tex)
		m.render_priority = 116 if k == "xu" else 121
		fx._mats[k + "8"] = m

# ---------- parts: [foot, CUSTOM0, CUSTOM1, CUSTOM2, colour] ----------
static func _flame(out: Array, foot: Vector3, w: float, h: float, sd: float, born: float, life: float, grow: float, lean: float, rest: float, heat: float, al: float, torn: float, core: float, off := 0.0) -> void:
	out.append([foot, Color(w, h, 0.0, sd), Color(born, life, grow, off), Color(lean, rest, 0, 0), Color(heat, al, torn, core)])
static func _card(out: Array, from: Vector3, dir: Vector2, way: float, sway: float, w: float, sd: float, born: float, life: float, a0: float, a1: float, heat: float, al: float, white := 0.0) -> void:
	out.append([from, Color(w, w, 1.0, sd), Color(born, life, a0, a1), Color(dir.x, dir.y, way, sway), Color(heat, al, 0, white)])

static func _part(fx: Node3D, f: Dictionary, part: String, key: Array, at: Vector3, al: float, t: float, make: Callable) -> void:
	if al <= 0.01: return
	var keep := V7._keep(fx)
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
	node.visible = true

static func _build(fx: Node3D, mesh: ArrayMesh, key: String, list: Array) -> void:
	if list.is_empty(): return
	var n := list.size()
	var ve := PackedVector3Array()
	var co := PackedColorArray()
	var uv := PackedVector2Array()
	var cu := [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
	var ix := PackedInt32Array()
	for i in n:
		var c: Array = list[i]
		for o in 4:
			ve.append(c[0])
			uv.append([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)][o])
			co.append(c[4])
			for j in 3:
				var k: Color = c[j + 1]
				cu[j].append_array([k.r, k.g, k.b, k.a])
		for o in [0, 1, 2, 0, 2, 3]: ix.append(i * 4 + o)
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = ve
	ar[Mesh.ARRAY_COLOR] = co
	ar[Mesh.ARRAY_TEX_UV] = uv
	ar[Mesh.ARRAY_INDEX] = ix
	var fl := 0
	for j in 3:
		ar[Mesh.ARRAY_CUSTOM0 + j] = cu[j]
		fl |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + Mesh.ARRAY_FORMAT_CUSTOM_BITS * j)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, fl)
	fx._mats[key].set_shader_parameter("up_v", fx._up())
	mesh.surface_set_material(mesh.get_surface_count() - 1, fx._mats[key])

# which detail this strike was started with
static func _d(f: Dictionary) -> int:
	if not f.has("d8"): f["d8"] = detail
	return f["d8"]

# across · height · width · lean · born · what is left of the height · life
const BACK := [[-1.02, 1.75, 0.92, -0.07, 0.045, 0.62, 0.90], [-0.56, 2.65, 1.10, -0.05, 0.025, 0.46, 0.84], [0.50, 3.00, 1.16, 0.05, 0.015, 0.44, 0.82], [1.00, 1.95, 0.96, 0.08, 0.040, 0.60, 0.92], [-0.02, 3.55, 1.34, 0.00, 0.005, 0.38, 0.78]]
const FRONT := [[-0.98, 1.00, 0.66, -0.06, 0.05, 0.80, 0.90], [0.98, 1.10, 0.70, 0.06, 0.04, 0.80, 0.92], [-0.52, 0.52, 0.48, 0.00, 0.07, 0.95, 0.86], [0.50, 0.56, 0.50, 0.00, 0.06, 0.95, 0.88]]

static func fire(fx: Node3D, f: Dictionary, foot: Vector3, hw: float, h: float) -> void:
	if h < 0.0: return
	_part(fx, f, "fire", [hw, foot, _d(f)], Vector3.ZERO, 1.0 - smoothstep(0.76, 0.94, h), h, _fire.bind(fx, f, foot, hw))

static func _fire(fx: Node3D, f: Dictionary, foot: Vector3, hw: float) -> Array:
	var up: Vector3 = fx._up()
	var X := Vector3.RIGHT
	var tall: float = f["tall"]
	var star: Vector3 = foot + up * (tall * 0.5 + 0.05)
	var dt := _d(f)
	var torn := 1.0 if dt in [1, 5] else 0.0
	var core := 1.0 if dt in [2, 5] else 0.0
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 11
	var high := 1.0 + 0.22 * torn # the gaps eat the tips, so torn flames start higher
	var guest := 0.0 # the attacker stands on this side until 0.24
	if f["run"] != null: guest = -signf((f["run"]["to"] as Vector3).x)
	var back := []
	var front := []
	if dt in [4, 5]: # smoke, behind the flames, climbs out of the tips
		var s := RandomNumberGenerator.new()
		s.seed = int(f["seed"]) + 401
		for i in 13:
			back.append([foot + X * hw * s.randf_range(-0.8, 0.8) + up * tall * s.randf_range(1.0, 2.3), Color(s.randf_range(1.3, 2.3), 1.0, 3.0, s.randf()), Color(s.randf_range(0.08, 0.42), s.randf_range(0.38, 0.52), s.randf_range(1.6, 2.6), 0), Color(s.randf_range(-0.5, 0.5), 0, 0, 0), Color(0, 0.80, 0, 0)])
	# the hit: fire shoots out of the middle of the body to all sides and slides outwards while it burns out
	for i in 16:
		var d := Vector2.from_angle(lerpf(-0.30, PI + 0.30, (float(i) + r.randf_range(0.15, 0.85)) / 16.0))
		_card(back, star, d, hw * r.randf_range(1.0, 1.7) * (1.0 + 0.5 * maxf(d.y, 0.0)), 0.1, hw * r.randf_range(0.55, 0.85), r.randf(), -0.012, r.randf_range(0.14, 0.24), 0.0, 0.9, 1.0, 1.0, 0.35)
	for i in 6: # over the body: short, so the creature is still seen
		var d := Vector2.from_angle(lerpf(-0.4, PI + 0.4, (float(i) + r.randf()) / 6.0))
		_card(front, star, d, tall * 0.45, 0.0, hw * 0.36, r.randf(), -0.012, r.randf_range(0.08, 0.12), 0.1, 0.9, 1.0, 0.9, 0.7)
	# the flames, behind the creatures
	for a in BACK:
		_flame(back, foot + X * hw * a[0] + up * -0.10, hw * a[2] * r.randf_range(0.95, 1.05), tall * high * a[1] * r.randf_range(0.92, 1.08), r.randf(), a[4] - 0.03, a[6], 0.12, a[3], a[5], 1.0, 1.0, torn, core)
	# the column out of the body at the hit
	_flame(back, foot, hw * 1.05, tall * 4.3 * high, r.randf(), -0.02, 0.36, 0.085, 0.0, 0.8, 1.15, 1.0, torn, maxf(core, 0.45))
	# strands that slide up over them, thin
	for i in 62:
		var x := r.randf_range(-1.05, 1.05)
		var born := -0.02 + 0.66 * (float(i) + r.randf()) / 62.0
		var rest := smoothstep(0.15, 0.45, born)
		var hi := tall * lerpf(2.7, 1.25, absf(x)) * lerpf(1.0, 0.44, rest) * r.randf_range(0.7, 1.1)
		_card(back, foot + X * hw * x + up * r.randf_range(0.0, 0.25), Vector2(x * 0.07 + r.randf_range(-0.07, 0.07), 1.0).normalized(), hi, 0.14, hw * r.randf_range(0.30, 0.52) * lerpf(1.0, 0.8, rest), r.randf(), born, r.randf_range(0.22, 0.34) * lerpf(1.0, 0.85, rest), 0.05, 0.98, r.randf_range(0.85, 1.05), 0.72)
	# in front of the feet and at the sides
	for a in FRONT:
		var on: bool = guest * a[0] > 0.0 # the attacker's side: behind the creatures first, in front once it has run home
		var at: Vector3 = foot + X * hw * a[0] + up * -0.16
		var w: float = hw * a[2]
		var hi: float = tall * a[1] * r.randf_range(0.9, 1.1)
		var sd := r.randf()
		if on: _flame(back, at, w, hi, sd, a[4], a[6], 0.10, a[3], a[5], 1.0, 1.0, torn * 0.6, 0.0)
		_flame(front, at, w, hi, sd, 0.24 if on else a[4], a[6] - (0.24 - a[4] if on else 0.0), 0.14 if on else 0.10, a[3], a[5], 1.0, 1.0, torn * 0.6, 0.0)
	for i in 16:
		var side := 1.0 if i % 2 == 0 else -1.0
		var x := side * r.randf_range(0.55, 1.08)
		var born := (0.26 if side * guest > 0.0 else 0.05) + r.randf() * 0.42
		_card(front, foot + X * hw * x + up * r.randf_range(-0.12, 0.05), Vector2(r.randf_range(-0.1, 0.1), 1.0).normalized(), tall * r.randf_range(0.45, 0.85), 0.10, hw * r.randf_range(0.22, 0.34), r.randf(), born, r.randf_range(0.18, 0.28), 0.05, 0.98, 0.95, 0.72)
	if dt in [1, 5]: # shreds that come off the tips, rise and burn out
		var s := RandomNumberGenerator.new()
		s.seed = int(f["seed"]) + 101
		for i in 34:
			var x := s.randf_range(-1.1, 1.1)
			var born := 0.05 + 0.55 * (float(i) + s.randf()) / 34.0
			var top := tall * lerpf(2.7, 1.3, absf(x)) * lerpf(1.0, 0.45, smoothstep(0.15, 0.45, born))
			_card(back, foot + X * hw * x + up * top * s.randf_range(0.65, 1.0), Vector2(x * 0.25 + s.randf_range(-0.2, 0.2), 1.0).normalized(), tall * s.randf_range(0.7, 1.4), 0.20, hw * s.randf_range(0.26, 0.48), s.randf(), born, s.randf_range(0.20, 0.32), 0.28, 0.95, 1.05, 1.0)
	if dt in [3, 5]: # sparks: the creature's own pixel size, thrown wider than the 84 every form-3 fire has
		var s := RandomNumberGenerator.new()
		s.seed = int(f["seed"]) + 301
		var px: float = f["px"]
		for i in 110:
			var d := Vector2.from_angle(s.randf_range(-0.15, PI + 0.15))
			var early := i < 60
			front.append([(star if early else foot + X * hw * s.randf_range(-1.0, 1.0) + up * tall * s.randf_range(0.2, 1.8)), Color(px * [1, 1, 2, 2, 2, 3][s.randi_range(0, 5)], 1.0, 2.0, s.randf()), Color(s.randf_range(0.0, 0.05) if early else s.randf_range(0.10, 0.50), s.randf_range(0.26, 0.52), s.randf_range(0.8, 3.6), 0), Color(d.x, d.y * 0.8, s.randf_range(0.8, 3.0) if early else s.randf_range(0.1, 0.8), 0.10), Color(s.randf(), 1.0, 0, 0)])
	return [["xu8", back], ["xf8", front]]

# the runner's way: each flame lights when the runner has passed and dies by itself, the far end first. Behind the creatures.
static func way(fx: Node3D, f: Dictionary, foot: Vector3, along: Vector3, h: float) -> void:
	_part(fx, f, "way", [foot, along, _d(f)], Vector3.ZERO, 1.0 - smoothstep(0.33, 0.40, h), h, _way.bind(fx, f, foot, along))

static func _way(fx: Node3D, f: Dictionary, foot: Vector3, along: Vector3) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 5
	var torn := 0.8 if _d(f) in [1, 5] else 0.0
	var o := []
	var x := 0.02
	while x < 0.97:
		var big := pow(r.randf(), 1.7)
		var q := x
		x += r.randf_range(0.026, 0.05) + 0.022 * big + (0.045 if r.randf() < 0.14 else 0.0)
		var born := -0.31 + 0.20 * q
		var life := 0.44 + 0.16 * q
		var hi := (0.42 + 1.05 * big) * lerpf(0.60, 1.0, q)
		var at: Vector3 = foot + along * q + fx._up() * (r.randf_range(-0.10, 0.10) - 0.03)
		_flame(o, at, 0.42 + 0.50 * big, hi, r.randf(), born, life, 0.09, -signf(along.x) * r.randf_range(0.0, 0.22), 1.0, 0.95, 1.0, torn, 0.0)
		for i in 1 + int(2.0 * big):
			_card(o, at, Vector2(-signf(along.x) * r.randf_range(0.0, 0.25), 1.0).normalized(), hi * r.randf_range(0.7, 1.0), 0.08, 0.22 + 0.22 * big, r.randf(), born + r.randf_range(0.02, 0.24), r.randf_range(0.16, 0.24), 0.05, 0.98, 0.95, 0.75)
	return [["xu8", o]]

# the runner itself: flames that lean back from its run
static func runner(fx: Node3D, f: Dictionary, low: Vector3, size: Vector2, h: float, k: float) -> void:
	_part(fx, f, "runner", [size, _d(f)], low, k, h, _runner.bind(fx, f, size))

static func _runner(fx: Node3D, f: Dictionary, size: Vector2) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 1700
	var to := signf((f["run"]["to"] as Vector3).x) if f["run"] != null else 0.0
	var o := []
	for x in [-0.34, 0.02, 0.34]:
		_flame(o, Vector3.RIGHT * size.x * x, size.x * r.randf_range(0.62, 0.80), size.y * r.randf_range(1.30, 1.70), r.randf(), -0.42, 3.0, 0.12, -0.28 * to, 1.0, 1.0, 1.0, 0.5, 0.0)
	for i in 14:
		_card(o, Vector3.RIGHT * size.x * r.randf_range(-0.45, 0.35) + fx._up() * size.y * r.randf_range(0.1, 0.5), Vector2(-to * r.randf_range(0.2, 0.7), 1.0).normalized(), size.y * r.randf_range(0.7, 1.2), 0.08, size.x * 0.34, r.randf(), -0.36 + 0.42 * float(i) / 14.0, 0.18, 0.05, 0.98, 1.0, 0.8)
	return [["xu8", o]]
