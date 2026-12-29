# set 411h SAMPLE: three looks for the strongest moment of fire form 3 (still pictures; the owner picks one, then it gets animated).
# look 0 = 411g as it was · 1 = torn yellow-orange flames · 2 = pixel fire · 3 = painted pictures (Gemini)
# Flames = a set of pointed tongues worked out in the shader (1 quad per layer), so no round lumps and no flat white inside.
const V4 := preload("res://scripts/ui/afx_look4.gd") # 411i sample
const V5 := preload("res://scripts/ui/afx_look5.gd") # 411j sample
const V7 := preload("res://scripts/ui/afx_look7.gd") # 411k sample
const V8 := preload("res://scripts/ui/afx_look8.gd") # 411n sample
static var look := 8 # 411n: 8 = the fire that plays, 7 = 411m, 0 = 411g
static var tex := {} # "big", "s0".."s5" for look 3

const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform int look = 1;
uniform float px_w = 0.02; // one picture pixel of the creature
varying flat vec4 tint; // seed · time · mode (0 whole fire, .5 low flames, 1 way) · strength
varying flat vec2 size; // world units
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float h1(float n) { return fract(sin(n * 91.345) * 47453.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
// one tongue: x0 = foot, y0 = bottom, H = height, W = half width, lean = sideways at the tip. >0 inside; x = across, y = heat
vec2 tongue(vec2 w, float x0, float y0, float H, float W, float lean, float ph, float loose) {
	float u = (w.y - y0) / H;
	if (u <= 0.0 || u >= 1.0) return vec2(-1.0, 0.0);
	float c = x0 + lean * u * u + W * 1.15 * sin(u * 5.2 - ph) * u;
	float prof = W * pow(1.0 - u, 0.82) * mix(0.80 + 0.75 * u, 2.1 * smoothstep(0.0, 0.45, u), loose);
	float v = 1.0 - abs(w.x - c) / max(prof, 0.0005);
	return vec2(v, 1.0 - u);
}
void vertex() { tint = COLOR; size = UV2; }
void fragment() {
	float s = tint.r * 61.0; float t = tint.g * 2.0; float mode = tint.b;
	vec2 w = vec2((UV.x - 0.5) * size.x, (1.0 - UV.y) * size.y);
	float p = px_w;
	if (look == 2) w = (floor(w / p) + 0.5) * p;
	float hx = size.x * 0.5;
	// the air shakes the flames sideways, more the higher they are
	vec2 r = vec2(w.x * 2.2 + s, w.y * 1.5 - t * 6.0);
	w.x += (vn(r) - 0.5) * 0.34 * smoothstep(0.0, 1.1, w.y) + (vn(r * 2.7 + 5.0) - 0.5) * 0.13 * smoothstep(0.0, 0.6, w.y);
	float F = -1.0; float best = 0.0; float edge = -1.0;
	int n = mode < 0.25 ? 21 : (mode < 0.75 ? 15 : 34);
	for (int i = 0; i < n; i++) {
		float k = float(i) + s; float a = h1(k + 0.3); float b = h1(k + 7.7); float c = h1(k + 3.1);
		vec2 v;
		if (mode < 0.25) {
			if (i < 13) { // standing tongues, tall in the middle
				float q = (float(i) + 0.5) / 13.0 * 2.0 - 1.0;
				float tall = mix(1.0, 0.36, pow(abs(q), 1.4)) * (0.78 + 0.22 * a) * (i % 2 == 0 ? 1.0 : 0.62);
				v = tongue(w, q * hx * 0.70, 0.02 + 0.10 * b, tall * size.y * 0.90, hx * (0.19 + 0.09 * b), (-q * 0.30 + (c - 0.5) * 0.55) * hx, a * 6.28 + t * 9.0, 0.0);
			} else { // licks torn off above
				float q = b * 2.0 - 1.0;
				v = tongue(w, q * hx * 0.72, size.y * (0.38 + 0.44 * a) * (1.0 - 0.45 * abs(q)), 0.26 + 0.42 * c, 0.055 + 0.055 * a, (c - 0.5) * 0.4, b * 6.28 + t * 9.0, 1.0);
			}
		} else if (mode < 0.75) { // low flames in front of the feet, lowest in the middle: the body stays free
			float q = (float(i) + 0.5) / 15.0 * 2.0 - 1.0;
			float side = smoothstep(0.35, 0.95, abs(q));
			v = tongue(w, q * hx * 0.74 + (a - 0.5) * 0.1, 0.30 * q * q + 0.05 * b, size.y * mix(0.26, 0.74, side * (1.0 - 0.5 * smoothstep(0.90, 1.0, abs(q)))) * (0.55 + 0.45 * a), 0.15 + 0.12 * b, -q * 0.10 + (c - 0.5) * 0.22, a * 6.28 + t * 9.0, 0.0);
		} else { // what is left of the way: single flames, the farther back the smaller
			float q = (float(i) + a) / 34.0;
			float live = smoothstep(0.10 + 0.35 * b, 1.0, q);
			v = tongue(w, (q - 0.5) * size.x, 0.12 + 0.12 * c, max(0.03, size.y * 0.85 * live * (0.35 + 0.65 * c)), 0.05 + 0.13 * live, (-0.10 - 0.25 * b) * live, a * 6.28 + t * 9.0, 0.0);
		}
		if (v.x > 0.0) {
			float f = pow(v.x, 0.80) * (0.24 + 0.76 * v.y);
			F = max(F, f); edge = max(edge, v.x);
		}
	}
	if (F <= 0.0) discard;
	vec3 col; float al;
	if (look == 2) {
		float d = F + (hash(floor(w / p)) - 0.5) * 0.05;
		if (d < 0.20) col = vec3(0.42, 0.03, 0.03);
		else if (d < 0.42) col = vec3(0.80, 0.13, 0.02);
		else if (d < 0.70) col = vec3(0.98, 0.36, 0.03);
		else col = vec3(1.0, 0.70, 0.16);
		al = tint.a;
	} else {
		// strands that run up inside each tongue
		float st = vn(vec2(w.x * 11.0 + s, w.y * 1.7 - t * 7.0)) * 0.6 + vn(vec2(w.x * 24.0, w.y * 3.2 - t * 9.0)) * 0.4;
		float d = F + (st - 0.5) * 0.52 * (0.35 + F);
		col = mix(vec3(0.38, 0.02, 0.01), vec3(0.82, 0.13, 0.01), smoothstep(0.05, 0.28, d));
		col = mix(col, vec3(0.98, 0.35, 0.02), smoothstep(0.28, 0.52, d));
		col = mix(col, vec3(1.0, 0.68, 0.14), smoothstep(0.58, 0.90, d));
		al = smoothstep(0.0, 0.16, edge + (st - 0.62) * 0.35) * tint.a * smoothstep(0.0, mode < 0.25 ? 0.45 : 0.12, w.y);
	}
	ALBEDO = col * al;
	ALPHA = al;
}
"""

const SH_P := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform sampler2D pic : source_color, filter_linear_mipmap;
varying flat vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	vec3 c = texture(pic, UV).rgb;
	float a = smoothstep(0.05, 0.42, max(c.r, max(c.g, c.b)));
	c = pow(c, vec3(1.25)) * vec3(0.92, 0.80, 0.70); // the screen pass brightens it again
	ALBEDO = c * tint.a * smoothstep(0.02, 0.10, max(c.r, c.g));
	float foot = 1.0 - smoothstep(0.86, 0.99, UV.y + 0.05 * abs(UV.x - 0.5));
	ALBEDO *= foot;
	ALPHA = a * tint.a * foot;
}
"""
const BELOW := "stencil_mode read, compare_not_equal, 7;"

static func mats(fx: Node3D) -> void:
	V5.mats(fx)
	V7.mats(fx)
	V8.mats(fx)
	for l in [1, 2]:
		for k in ["xu", "xf"]:
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = SH.replace("%s", BELOW if k == "xu" else "")
			m.set_shader_parameter("look", l)
			m.render_priority = 116 if k == "xu" else 121
			fx._mats[k + str(l)] = m
	for n in tex:
		for k in ["xu", "xf"]:
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = SH_P % (BELOW if k == "xu" else "")
			m.set_shader_parameter("pic", tex[n])
			m.render_priority = 116 if k == "xu" else 121
			fx._mats[k + n] = m

static func order(under: bool) -> Array:
	var o := []
	for n in ["1", "2", "5", "6", "7", "big", "s0", "s1", "s2", "s3", "s4", "s5"]: o.append(("xu" if under else "xf") + n)
	return o

# foot = middle of the bottom edge
static func _quad(fx: Node3D, key: String, foot: Vector3, w: float, h: float, col: Color, flip := false) -> void:
	if not fx._mats.has(key): return
	var x := Vector3.RIGHT * w * (-0.5 if flip else 0.5)
	var y: Vector3 = fx._up() * h
	if not fx._q.has(key): fx._q[key] = []
	fx._q[key].append([foot - x + y, foot + x + y, foot + x, foot - x, col, Vector2(w, h)])

# the fire on the target
static func fire(fx: Node3D, f: Dictionary, foot: Vector3, hw: float, h: float) -> void:
	var tall: float = f["tall"]
	var sd := float(int(f["seed"]) % 89) / 89.0
	var t := clampf((h + 0.1) * 0.5, 0.0, 1.0)
	if look == 4:
		V4.fire(fx, f, foot, hw)
		return
	if look == 8:
		V8.fire(fx, f, foot, hw, h)
		return
	if look == 7:
		V7.fire(fx, f, foot, hw, h)
		return
	if look > 4:
		V5.fire(fx, f, look, foot, hw, h)
		return
	for k in ["xu2", "xf2"]: fx._mats[k].set_shader_parameter("px_w", f["px"])
	if look < 3:
		_quad(fx, "xu%d" % look, foot - fx._up() * 0.05, hw * 2.3, tall * 3.05, Color(sd, t, 0.0, 1.0))
		_quad(fx, "xf%d" % look, foot - fx._up() * 0.30, hw * 2.35, tall * 1.05, Color(sd * 0.7 + 0.1, t, 0.5, 1.0))
		return
	_quad(fx, "xubig", foot - fx._up() * 0.10, hw * 2.35, tall * 2.45, Color(1, 1, 1, 1))
	for a in [[-0.86, 0.10, 0.62, 3, false], [0.88, 0.10, 0.66, 1, true], [-0.52, -0.10, 0.44, 0, false], [0.50, -0.12, 0.42, 4, false], [0.02, -0.20, 0.30, 2, false]]:
		var r: Vector2 = tex["s%d" % a[3]].get_size()
		var hh: float = tall * a[2]
		_quad(fx, "xfs%d" % a[3], foot + Vector3.RIGHT * hw * a[0] + fx._up() * (a[1] - 0.06), hh * r.x / r.y, hh, Color(1, 1, 1, 1), a[4])

# what is left of the runner's way
static func way(fx: Node3D, f: Dictionary, foot: Vector3, along: Vector3, h: float) -> void:
	var sd := float(int(f["seed"]) % 97) / 97.0
	var al := 1.0 - smoothstep(0.25, 0.40, h)
	if look == 4:
		V4.way(fx, f, foot, along)
		return
	if look == 8:
		V8.way(fx, f, foot, along, h)
		return
	if look == 7:
		V7.way(fx, f, foot, along, h)
		return
	if look > 4:
		V5.way(fx, f, look, foot, along, h, al)
		return
	if look < 3:
		_quad(fx, "xf%d" % look, foot + along * 0.5, along.length(), 0.85, Color(sd, clampf((h + 0.4) * 0.5, 0.0, 1.0), 1.0, al))
		return
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 5
	for i in 20:
		var q := (float(i) + r.randf()) / 20.0
		var n := r.randi_range(0, 5)
		var z: Vector2 = tex["s%d" % n].get_size()
		var hh := 0.85 * smoothstep(0.12, 1.0, q) * r.randf_range(0.5, 1.0)
		if hh > 0.08: _quad(fx, "xfs%d" % n, foot + along * q + fx._up() * r.randf_range(0.10, 0.22), hh * z.x / z.y, hh, Color(1, 1, 1, al), r.randf() < 0.5)
