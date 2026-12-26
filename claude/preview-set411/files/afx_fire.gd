extends RefCounted
# Set 411e SAMPLE: the fire family of attack_fx.gd (that file keeps the time, the run, the dark scene and the limits; this one only draws).
# Look measured on the look reference (claude/preview-set411/notes.md "Round 5"), all by code, everything from seed + time.
# form 1 = one flame from the feet, about 2 bodies high, brown smoke at the tips
# form 2 = a higher flame + a turning ring of fire on the ground
# form 3 (set 411g, after the owner's clip) = one white mass of fire with a thin yellow edge torn into small points, about 2 bodies wide and high:
#   red spots on the ground → a pool of fire → the mass climbs over the body → it tears into shreds from the top down → the pool breaks into embers → burnt mark

const LOOK := preload("res://scripts/ui/afx_look3.gd") # 411h sample
const NIGHT := Color(0.50, 0.135, 0.15)      # the scene is multiplied by this at full dark: deep red (owner G1)
const NIGHT_UNIT := Color(0.98, 0.74, 0.68)  # creatures that are not part of the strike, at full dark
const FLASH := Color(1.0, 0.66, 0.30)
const NEAR := Color(1.55, 1.02, 0.62)        # neighbours lit by the fire
const HIT := Color(4.4, 3.5, 2.3)            # the body at the hit
const GLOW := Color(1.0, 0.42, 0.08)         # light in the air and on the ground
const HIGH := [3.0, 4.5, 6.6]                # height of the main flame, world units (a creature = about 1.4-2)

const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform int kind = 0; // 0 flame · 1 round light · 2 ring on the ground · 3 smoke · 4 burnt mark · 5 burst
varying flat vec4 tint; // seed · age 0..1 · way travelled 0..1 · strength
varying flat vec2 size; // world units
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 ramp(float h) { // red edge → orange → yellow → nearly white
	vec3 c = mix(vec3(0.62, 0.05, 0.02), vec3(1.0, 0.30, 0.03), smoothstep(0.0, 0.22, h));
	c = mix(c, vec3(1.0, 0.72, 0.14), smoothstep(0.20, 0.48, h));
	return mix(c, vec3(1.0, 0.97, 0.78), smoothstep(0.46, 0.80, h));
}
void vertex() { tint = COLOR; size = UV2; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float s = tint.r * 61.0; float age = tint.g; float way = tint.b * 8.0; float al = tint.a;
	vec3 c = vec3(0.0); float a = 0.0;
	if (kind == 0) {
		float y = 1.0 - UV.y;
		vec2 w = vec2(p.x * size.x * 0.5, y * size.y);
		float fine = clamp(2.1 / size.x, 0.75, 2.2); // small flames get small tongues
		float sway = (vn(vec2(s, w.y * 0.75 * fine - way * 0.8)) - 0.5) * 1.3 * y;
		w.x += sway * size.x * 0.4;
		w *= fine; way *= mix(1.0, fine, 0.6);
		float n = vn(vec2(w.x * 2.3 + s, w.y * 0.72 - way)) * 0.46 + vn(vec2(w.x * 5.0 + s * 1.7, w.y * 1.5 - way * 1.5)) * 0.32 + vn(vec2(w.x * 10.5 + s, w.y * 3.4 - way * 2.3)) * 0.22;
		float die = smoothstep(0.45, 1.0, age);
		float wide = mix(0.80, 0.24, pow(y, 1.05)) * (0.42 + 0.58 * smoothstep(0.0, 0.20, y));
		float d = 1.0 - abs(p.x + sway) / max(wide, 0.01);
		float v = d * 0.80 + (n - 0.5) * (1.15 + 1.5 * y) - y * y * 0.62 + 0.16 - die * 1.25 - smoothstep(0.80, 1.0, y) * 0.9 - (1.0 - smoothstep(0.0, 0.07, y + (n - 0.5) * 0.10)) * 0.7;
		a = smoothstep(0.0, 0.06, v) * (1.0 - smoothstep(0.84, 1.0, abs(p.x))) * smoothstep(0.0, 0.06, y);
		float heat = clamp(v * 0.62 + 0.09 + (n - 0.5) * 1.15 + (0.34 - y * 0.75) * 0.45 - die * 0.25, 0.0, 1.0);
		c = ramp(heat);
		a *= mix(0.80, 0.97, smoothstep(0.0, 0.4, heat));
		c *= a * (1.0 + 0.55 * smoothstep(0.5, 0.95, heat));
		float sm = smoothstep(-0.24, 0.02, v) * smoothstep(0.35, 0.75, y) * 0.55 * (1.0 - die) * (1.0 - smoothstep(0.80, 1.0, abs(p.x))) * (1.0 - smoothstep(0.90, 1.0, y)); // brown smoke round the tips
		c = c + vec3(0.21, 0.10, 0.05) * sm * (1.0 - a); a = a + sm * (1.0 - a);
	} else if (kind == 1) {
		float d = length(p);
		float core = (1.0 - smoothstep(0.08, 0.62, d)) * al;
		float halo = exp(-d * d * 4.0) * (1.0 - smoothstep(0.6, 1.0, d)) * al;
		c = tint.rgb * halo * (1.0 - core) + vec3(1.0, 0.95, 0.76) * core * 1.1;
		a = clamp(core + halo * 0.30, 0.0, 1.0); al = 1.0;
	} else if (kind == 2) { // the ring turns: the noise is read on a twisted disc, so there is no seam
		float r = length(p);
		float an = r * 4.2 - way * 1.3;
		vec2 q = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * p;
		float n = vn(q * vec2(2.6, 5.4) + s) * 0.60 + vn(q * vec2(6.0, 11.0) + s * 1.7) * 0.40;
		float band = 1.0 - abs(r - 0.66) / 0.33;
		float v = band * 0.9 + (n - 0.5) * 1.9 - 0.30 - smoothstep(0.55, 1.0, age) * 1.1;
		a = smoothstep(0.0, 0.12, v) * (1.0 - smoothstep(0.92, 1.0, r));
		c = ramp(clamp(v * 1.15 + 0.12, 0.0, 1.0)) * a * 1.15;
	} else if (kind == 3) {
		vec2 q = UV * 2.6 + s; q.y += way * 0.35;
		float n = vn(q) * 0.55 + vn(q * 2.2 + 5.0) * 0.30 + vn(q * 4.7) * 0.15;
		float b = 1.0 - smoothstep(0.0, 1.0, length(p + (vec2(vn(q * 0.8 + 3.0), vn(q * 0.8 + 11.0)) - 0.5) * 0.8));
		a = smoothstep(0.16 + age * 0.35, 0.70 + age * 0.35, b * (0.25 + 1.3 * n));
		c = mix(vec3(0.13, 0.07, 0.06), vec3(0.46, 0.24, 0.15), n * (1.0 - age * 0.5)) * a;
	} else if (kind == 4) {
		float n = vn(p * 3.2 + s) * 0.6 + vn(p * 8.0 + s) * 0.4;
		float v = 1.0 - length(p) + (n - 0.5) * 0.75;
		a = smoothstep(0.12, 0.42, v) * 0.80;
		float edge = smoothstep(0.08, 0.22, v) * (1.0 - smoothstep(0.24, 0.46, v)) * (1.0 - smoothstep(0.25, 0.85, age));
		c = vec3(0.055, 0.030, 0.028) * a + vec3(1.0, 0.33, 0.05) * edge * smoothstep(0.35, 0.6, n + 0.1);
	} else {
		float r = length(p);
		vec2 dir = p / max(r, 0.001);
		float n = mix(0.5, vn(dir * 4.6 + s + vec2(0.0, way * 0.4)), smoothstep(0.22, 0.50, r)) * 0.16 + vn(p * 5.4 / (1.0 + way * 0.30) + s) * 0.48 + vn(p * 12.5 / (1.0 + way * 0.40) + s * 1.3) * 0.36; // grows outwards
		float v = (0.74 - r) * 1.35 + (n - 0.5) * 2.1 - smoothstep(0.25, 1.0, age) * 1.9 - smoothstep(0.30, 0.66, p.y) * 1.6;
		a = smoothstep(0.0, 0.08, v) * (1.0 - smoothstep(0.93, 1.0, r));
		c = ramp(clamp(v * 0.95 + 0.34 + (n - 0.5) * 0.5 - age * 0.62, 0.0, 1.0)) * a * 1.25;
	}
	ALBEDO = c * al;
	ALPHA = clamp(a * al, 0.0, 1.0);
}
"""

# 411f tongues: UV = (side * half width, half width), UV2 = (way along * half width, half width) → no skew where the ribbon gets thin
const SH_T := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
varying flat vec4 tint; // seed · heat · foot let go 0..1 · strength
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() { tint = COLOR; }
void fragment() {
	float x = UV.x / max(UV.y, 0.0001);
	float v = clamp(UV2.x / max(UV2.y, 0.0001), 0.0, 1.0);
	float sd = tint.r * 61.0;
	float t1 = vn(vec2(x * 3.4 + sd, v * 2.2 + sd * 0.3)) - 0.5;  // long threads along the tongue, never round
	float t2 = vn(vec2(x * 8.5 + sd * 1.7, v * 3.6 + sd)) - 0.5;
	float torn = (t1 * 1.5 + t2 * 0.6) * smoothstep(0.10, 0.75, v); // the upper part splits into points
	float d = abs(x) / 0.66;
	float e = 1.0 - d + torn;
	float hot = tint.g * (1.06 - 0.95 * v) + (e - 0.62) * 0.80 + t1 * 0.46 + t2 * 0.22;
	vec3 c = mix(vec3(0.55, 0.035, 0.015), vec3(0.98, 0.22, 0.02), smoothstep(-0.10, 0.24, hot));
	c = mix(c, vec3(1.0, 0.56, 0.06), smoothstep(0.26, 0.52, hot));
	c = mix(c, vec3(1.0, 0.86, 0.32), smoothstep(0.54, 0.84, hot));
	c = mix(c, vec3(1.0, 0.98, 0.80), smoothstep(0.92, 1.16, hot) * (1.0 - 0.6 * v));
	float v0 = tint.b * 0.45;
	float foot = smoothstep(0.0, mix(0.10, 0.34, tint.b), (v - v0) / (1.0 - v0) + e * 0.05 * (1.0 - tint.b)); // a tongue in the air has no flat foot
	float a = smoothstep(0.0, max(0.16, fwidth(e) * 1.6), e) * (1.0 - smoothstep(0.90, 1.0, abs(x))) * mix(0.96, 0.80, v) * foot;
	float glow = exp(-d * d * 1.5) * (1.0 - smoothstep(0.75, 1.0, abs(x))) * (1.0 - v) * 0.16;
	ALBEDO = (c * a * 1.08 + vec3(1.0, 0.36, 0.05) * glow * (1.0 - a)) * tint.a;
	ALPHA = clamp(a * tint.a, 0.0, 1.0);
}
"""

# 411g mass of fire: one quad per layer, the shape is made in the shader
const SH_M := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform float only_target = 0.0; // 1 = front layer: same shape, fades out before the neighbours
uniform int kind = 6; // 6 mass · 7 pool on the ground · 8 low fire along the runner's way
varying flat vec4 tint; // 6: seed · time · torn 0..1 · grown 0..1 | 7: seed · filled · heat · strength | 8: seed · time · - · strength
varying flat vec2 size; // world units, with the margin for the glow
varying flat float lit; // 0 = no glow round it (height given as a minus)
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float crease(float v) { return 1.0 - abs(2.0 * v - 1.0); } // sharp folds, no round lumps
float torn(vec2 q) { // about 0..1, points that lean and climb
	q += (vec2(vn(q * 1.6), vn(q * 1.6 + 9.2)) - 0.5) * 0.75;
	return crease(vn(vec2(q.x * 2.5, q.y * 1.3))) * 0.44 + crease(vn(vec2(q.x * 5.6, q.y * 2.7) + 4.0)) * 0.34 + vn(vec2(q.x * 12.0, q.y * 6.5)) * 0.22;
}
vec3 heat(float v) { // edge → inside: red, orange, yellow, white
	vec3 c = mix(vec3(0.80, 0.05, 0.01), vec3(1.0, 0.36, 0.02), smoothstep(-0.05, 0.10, v));
	c = mix(c, vec3(1.0, 0.80, 0.14), smoothstep(0.08, 0.24, v));
	return mix(c, vec3(1.0, 0.99, 0.88) * 1.12, smoothstep(0.22, 0.48, v));
}
void vertex() { tint = COLOR; size = abs(UV2); lit = step(0.0, UV2.y); }
void fragment() {
	float s = tint.r * 61.0;
	vec3 c = vec3(0.0); float a = 0.0; float al = 1.0;
	if (kind == 6) {
		float t = tint.g * 1.28; float die = tint.b;
		vec2 w = vec2((UV.x - 0.5) * size.x, (1.0 - UV.y) * size.y - 0.5);
		float hw = size.x * 0.5 - 0.8; float top = (size.y - 1.4) * tint.a;
		vec2 q = vec2(w.x, w.y - t * 5.5) + s;
		float n = torn(q);
		float thin = crease(vn(vec2(q.x * 7.5 + (vn(q * 2.1) - 0.5) * 3.0, q.y * 1.7))) * 0.62 + vn(vec2(q.x * 17.0, q.y * 6.0)) * 0.38; // long narrow strands
		n = mix(n + (vn(q * vec2(21.0, 13.0)) - 0.5) * 0.16, thin, 0.72 * smoothstep(0.05, 0.45, die)); // it tears into strands, not into round holes
		float yn = clamp(w.y / max(top, 0.2), 0.0, 1.0);
		float lump = (vn(vec2(w.x * 0.9 + s, t * 5.0)) - 0.5) * 0.55 * tint.a; // the top is not level
		float side = hw * (0.98 - 0.16 * yn * yn) - abs(w.x);
		float foot = w.y + 0.26 - 0.42 * (w.x * w.x) / (hw * hw);
		float d = min(min(side, top + lump - w.y), foot * 1.6);
		float inside = min(d / 0.50, 1.9);
		float v = inside + (n - 0.56) * (mix(1.5, 2.6, yn) + die * 3.4) - die * (1.7 + 1.9 * yn);
		a = smoothstep(0.0, max(0.05, fwidth(v) * 0.8), v);
		c = heat(v * 0.62 - die * 0.16) * a;
		float edge = smoothstep(0.0, 0.8, size.x * 0.5 - abs(w.x)) * smoothstep(0.0, 0.9, size.y - 0.5 - w.y) * smoothstep(-0.5, 0.1, w.y) * smoothstep(1.35, 0.75, length(vec2(w.x / (size.x * 0.5), (w.y / (size.y - 0.5)) * 2.0 - 1.0)));
		float glow = exp(min(d, 0.0) * 2.4) * edge * edge * 0.62 * (1.0 - die) * tint.a;
		c += vec3(1.0, 0.34, 0.04) * glow * (1.0 - a) * (1.0 - only_target) * lit; // warm light round the mass
		al = mix(1.0, (1.0 - smoothstep(0.52, 0.80, abs(w.x) / hw)) * (1.0 - smoothstep(0.58, 0.80, w.y / (size.y - 1.4))), only_target);
	} else if (kind == 7) {
		vec2 p = UV * 2.0 - 1.0; float r = length(p);
		vec2 q = p * size * 0.5 * vec2(1.25, 2.3) + s;
		q += (vec2(vn(q * 1.3), vn(q * 1.3 + 7.0)) - 0.5) * 0.9;
		float n = vn(q * vec2(1.6, 2.4)) * 0.40 + crease(vn(q * vec2(3.0, 5.0))) * 0.36 + vn(q * vec2(7.0, 11.0)) * 0.24;
		float v = n - mix(0.80, -0.05, tint.g) - smoothstep(mix(0.60, 0.72, tint.g), 1.0, r) * 1.0;
		a = smoothstep(0.0, max(0.03, fwidth(v)), v);
		c = heat(v * 1.05 + tint.b * 0.20 - 0.10) * a;
		c += vec3(1.0, 0.26, 0.03) * exp(-r * r * 3.4) * (1.0 - smoothstep(0.7, 1.0, r)) * tint.g * 0.55 * tint.b * (1.0 - a);
		al = tint.a;
	} else {
		float h = tint.g * 1.28 - 0.40;
		vec2 w = vec2(UV.x * size.x, (1.0 - UV.y) * size.y - 0.15);
		float age = (h + 0.31 - 0.24 * UV.x) / mix(0.34, 0.46, vn(vec2(w.x * 1.7 + s, 3.0)));
		float hi = (0.10 + 0.85 * vn(vec2(w.x * 1.15 + s, 8.0))) * smoothstep(0.0, 0.16, age) * (1.0 - 0.75 * smoothstep(0.35, 1.0, age));
		float n = torn(vec2(w.x, w.y - h * 4.5) * 1.25 + s);
		float d = min(hi - w.y, w.y + 0.10);
		float v = min(d / 0.30, 1.3) + (n - 0.60) * (2.3 + 1.2 * age) - smoothstep(0.55, 1.0, age) * 2.4 - step(age, 0.0) * 9.0;
		v -= (1.0 - smoothstep(0.0, 0.25, w.x)) * 2.0;
		a = smoothstep(0.0, max(0.06, fwidth(v) * 0.8), v);
		c = heat(v * 0.50 + 0.02 - age * 0.14) * a;
		al = tint.a;
	}
	ALBEDO = c * al;
	ALPHA = clamp(a * al, 0.0, 1.0);
}
"""

# "f" = in front of everything, "u" = under the creatures (they stay readable in front of the wall of fire)
static func mats(fx: Node3D) -> void:
	LOOK.mats(fx)
	var front := {"f0": 121, "f1": 119, "f3": 119, "f5": 122}
	var under := {"u4": 111, "u1": 112, "u2": 113, "u3": 114, "u0": 116, "u5": 116}
	for k in front: fx._mats[k] = _mat(int(k[1]), false, front[k])
	for k in under: fx._mats[k] = _mat(int(k[1]), true, under[k])
	for k in {"u7": 113, "u6": 116, "f8": 119, "f6": 120}:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SH_M % ("stencil_mode read, compare_not_equal, 7;" if k[0] == "u" else "")
		m.set_shader_parameter("kind", int(k[1]))
		m.set_shader_parameter("only_target", 1.0 if k == "f6" else 0.0)
		m.render_priority = {"u7": 113, "u6": 116, "f8": 119, "f6": 120}[k]
		fx._mats[k] = m
	for k in ["tu", "tf"]:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SH_T % ("stencil_mode read, compare_not_equal, 7;" if k == "tu" else "")
		m.render_priority = 116 if k == "tu" else 121
		fx._mats[k] = m

static var _sh := {} # one shader for all materials with the same stencil line
static func _mat(kind: int, below: bool, prio: int) -> ShaderMaterial:
	if not _sh.has(below):
		var s := Shader.new()
		s.code = SH % ("stencil_mode read, compare_not_equal, 7;" if below else "")
		_sh[below] = s
	var m := ShaderMaterial.new()
	m.shader = _sh[below]
	m.set_shader_parameter("kind", kind)
	m.render_priority = prio
	return m

# ---------- parts ----------
static func _q(fx: Node3D, key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, size: Vector2) -> void:
	if col.a <= 0.003: return
	if not fx._q.has(key): fx._q[key] = []
	fx._q[key].append([a, b, c, d, col, size])

static func _tone(sd: float, age: float, sec: float, al: float) -> Color: # sec = seconds alive → how far the noise has climbed
	return Color(sd, clampf(age, 0.0, 1.0), clampf(sec * 5.2 / 8.0, 0.0, 1.0), clampf(al, 0.0, 1.0))

static func _flame(fx: Node3D, key: String, foot: Vector3, w: float, h: float, tone: Color) -> void: # stands on "foot"
	var x := Vector3.RIGHT * w * 0.5
	var y: Vector3 = fx._up() * h
	_q(fx, key, foot - x + y, foot + x + y, foot + x, foot - x, tone, Vector2(w, h))

static func _round(fx: Node3D, key: String, at: Vector3, r: float, tone: Color, squash: float = 1.0) -> void:
	var x := Vector3.RIGHT * r
	var y: Vector3 = fx._up() * r * squash
	_q(fx, key, at - x + y, at + x + y, at + x - y, at - x - y, tone, Vector2(r, r) * 2.0)

static func _ground(fx: Node3D, key: String, at: Vector3, r: float, tone: Color) -> void:
	var x := Vector3.RIGHT * r
	var z := Vector3.BACK * r
	_q(fx, key, at - x - z, at + x - z, at + x + z, at - x + z, tone, Vector2(r, r) * 2.0)

# one tongue: a bent ribbon, pointed at the top. o = foot, dir = way it grows, l = length, w = half width, bend = sideways at the tip,
# wave = the S in it, ph = where the S is, cut 0..1 = the foot lets go of the ground and gets pointed too
const SEG := 13
static func _tongue(fx: Node3D, key: String, at: Vector3, o: Vector2, dir: Vector2, l: float, w: float, bend: float, wave: float, ph: float, cut: float, sd: float, heat: float, al: float) -> void:
	if al <= 0.01 or l <= 0.05: return
	var side := Vector2(-dir.y, dir.x)
	var up: Vector3 = fx._up()
	var pts := PackedVector2Array()
	for i in SEG + 1:
		var u := lerpf(cut * 0.62, 1.0, float(i) / SEG)
		pts.append(o + dir * l * u + side * (bend * u * u + wave * sin(u * 7.0 - ph) * u))
	var out := []
	for i in SEG + 1:
		var q := float(i) / SEG
		var n := (pts[mini(SEG, i + 1)] - pts[maxi(0, i - 1)]).normalized().orthogonal()
		var hw := maxf(w * pow(1.0 - q, 0.85) * lerpf(0.78 + 0.34 * smoothstep(0.0, 0.25, q), 1.25 * smoothstep(-0.02, 0.40, q), cut), 0.004) # a belly low down, then a point
		var a := pts[i] - n * hw
		var b := pts[i] + n * hw
		out.append([at + Vector3.RIGHT * a.x + up * a.y, at + Vector3.RIGHT * b.x + up * b.y, hw, lerpf(cut * 0.45, 1.0, q)])
	if not fx._q.has(key): fx._q[key] = []
	fx._q[key].append([out, Color(sd, clampf(heat, 0.0, 1.0), cut, clampf(al, 0.0, 1.0))])

# all tongues of one layer in one strip (called by attack_fx.gd _put)
static func strips(im: ImmediateMesh, mat: Material, list: Array) -> void:
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, mat)
	for t in list:
		var out: Array = t[0]
		im.surface_set_color(t[1])
		for i in out.size():
			var p: Array = out[i]
			var hw: float = p[2]
			im.surface_set_uv2(Vector2(float(p[3]) * hw, hw))
			im.surface_set_uv(Vector2(-hw, hw))
			im.surface_add_vertex(p[0])
			if i == 0: im.surface_add_vertex(p[0]) # twice = jump from the tongue before
			im.surface_set_uv(Vector2(hw, hw))
			im.surface_add_vertex(p[1])
			if i == out.size() - 1: im.surface_add_vertex(p[1])
	im.surface_end()

# the mass: hw = half width, hi = height, foot = middle of its bottom edge
static func _mass(fx: Node3D, key: String, foot: Vector3, hw: float, hi: float, sd: float, t: float, die: float, grow: float, glow: bool = true) -> void:
	if grow <= 0.02 or die >= 0.99: return
	var x := Vector3.RIGHT * (hw + 0.8)
	var lo: Vector3 = foot - fx._up() * 0.5
	var y: Vector3 = fx._up() * (hi + 1.4)
	_q(fx, key, lo - x + y, lo + x + y, lo + x, lo - x, Color(sd, clampf(t / 1.28, 0.0, 1.0), clampf(die, 0.0, 1.0), clampf(grow, 0.0, 1.0)), Vector2(hw * 2.0 + 1.6, (hi + 1.4) * (1.0 if glow else -1.0)))

static func _glow(al: float) -> Color: return Color(GLOW.r, GLOW.g, GLOW.b, clampf(al, 0.0, 1.0))

# ---------- before the hit ----------
# flames on the attacker while it runs; form 3: fire stays on the ground behind it, all the way to the target
static func charge(fx: Node3D, f: Dictionary, h: float) -> void:
	var lv: int = f["lv"]
	var rng := RandomNumberGenerator.new()
	var a: Variant = fx.stage.unit(f["g"], f["from"])
	if a != null and h < 0.10:
		var s: Sprite3D = a["spr"]
		var b: Rect2 = fx.body(s)
		var k := smoothstep(-0.36, -0.14, h) * (1.0 - smoothstep(0.0, 0.10, h))
		var at: Vector3 = s.position + (fx._to_cam() as Vector3) * 0.4
		var low: Vector3 = at + Vector3.RIGHT * b.get_center().x + fx._up() * b.position.y
		rng.seed = int(f["seed"]) + 900
		if lv == 3 and LOOK.look == 8: LOOK.V8.runner(fx, f, low, b.size, h, k) # 411n
		elif lv == 3 and LOOK.look == 7: LOOK.V7.runner(fx, f, low, b.size, h, k) # 411k
		elif lv == 3:
			_mass(fx, "u6", low, b.size.x * 0.52, b.size.y * 1.55, 0.27, h + 0.5, 0.26 + 0.72 * smoothstep(0.0, 0.10, h), k, false)
		for i in (0 if lv == 3 else 2):
			var x: float = rng.randf_range(-0.32, 0.32) * b.size.x
			_flame(fx, "u0", low + Vector3.RIGHT * x, b.size.x * rng.randf_range(0.8, 1.1), b.size.y * rng.randf_range(1.25, 1.7) * (0.4 + 0.6 * k), _tone(rng.randf(), 0.2, h + 0.4, k))
		_round(fx, "u1", low + fx._up() * b.size.y * 0.5, b.size.y * 1.1, _glow(0.45 * k))
	if f["run"] == null: return
	var r: Dictionary = f["run"]
	var way: Vector3 = r["to"]
	if way.length() < 0.3: return
	if lv == 3:
		if h < 0.40:
			var foot0: Vector3 = (r["feet"] as Vector3) - fx._up() * 0.15
			var up: Vector3 = fx._up() * 1.9
			if LOOK.look > 0: LOOK.way(fx, f, foot0, way, h)
			else: _q(fx, "f8", foot0 + up, foot0 + way + up, foot0 + way, foot0, Color(float(int(f["seed"]) % 97) / 97.0, clampf((h + 0.40) / 1.28, 0.0, 1.0), 0.0, 1.0), Vector2(way.length(), 1.9))
			for i in 4:
				var q := (float(i) + 0.5) / 4.0
				var t := h + 0.31 - 0.24 * q
				if t > 0.0: _ground(fx, "u1", (r["feet"] as Vector3) + way * q + Vector3(0, 0.05, 0), 1.5, _glow((0.34 if LOOK.look < 5 else 0.12) * smoothstep(0.0, 0.07, t) * (1.0 - smoothstep(0.10, 0.44, t))))

# ring of fire under the target: form 2 and 3, starts while the attacker runs
static func ring(fx: Node3D, f: Dictionary, h: float) -> void:
	if f["lv"] == 3 and LOOK.look > 0: return # 411h: no pool
	if f["lv"] == 3: # 411g: no ring, the ground itself catches fire: spots, a full pool, then it breaks up again
		var full := lerpf(0.16, 0.42, smoothstep(-0.24, -0.06, h)) + 0.58 * smoothstep(-0.06, 0.05, h)
		full *= 1.0 - 0.45 * smoothstep(0.26, 0.48, h) - 0.40 * smoothstep(0.44, 0.88, h)
		var hot := smoothstep(-0.14, 0.02, h) * (1.0 - smoothstep(0.28, 0.66, h))
		_ground(fx, "u7", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), _half(f) * 1.55 + 0.25, Color(0.37, full, hot, smoothstep(-0.24, -0.18, h) * (1.0 - smoothstep(0.86, 0.94, h))))
		return
	var z: float = fx.SIZE[f["lv"] - 1]
	var t0 := -0.24
	var end := 0.26 if f["lv"] == 3 else 0.22
	if h < t0 or h > end: return
	var q := (h - t0) / (end - t0)
	_ground(fx, "u2", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), lerpf(1.0, 3.5 * z, 1.0 - pow(1.0 - q, 2.2)), _tone(0.37, q, (h - t0) * 1.4, smoothstep(0.0, 0.12, q)))

# ---------- the hit ----------
static func strike(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	var lv: int = f["lv"]
	var z: float = [0.45, 0.68, 1.0][lv - 1]
	var tall: float = f["tall"]
	var wide: float = f["wide"]
	var feet: Vector3 = f["feet"]
	var mid: Vector2 = f["mid"]
	var at: Vector3 = v["home"] + fx._to_cam() * 0.5
	var pt := func(p: Vector2) -> Vector3: return at + Vector3.RIGHT * p.x + fx._up() * p.y
	var low := Vector2(mid.x, mid.y - tall * 0.5)
	var last: float = fx.LAST[lv - 1]
	var rng := RandomNumberGenerator.new()
	var main_life: float = [0.38, 0.54, 0.74][lv - 1]
	# light in the air and on the ground
	var fade := exp(-h * [7.0, 4.5, 3.2][lv - 1]) * (1.0 - smoothstep(last * 0.7, last, h))
	if lv == 3: # 411g: the light stays as long as the mass does
		fade = smoothstep(-0.02, 0.08, h) * (1.0 - smoothstep(0.26, 0.82, h))
		_ground(fx, "u1", feet + Vector3(0, 0.05, 0), 6.4, Color(1.0, 0.27, 0.05, (0.80 if LOOK.look == 0 else (0.20 if LOOK.look < 5 else 0.06)) * fade))
	_ground(fx, "u1", feet + Vector3(0, 0.05, 0), [1.7, 3.0, 4.0][lv - 1], _glow((0.75 if lv < 3 or LOOK.look == 0 else (0.10 if LOOK.look < 5 else 0.05)) * fade))
	_round(fx, "u1", pt.call(mid + Vector2(0, tall * 0.4)), [1.5, 2.9, 5.2][lv - 1], _glow((0.42 if lv < 3 or LOOK.look == 0 else (0.20 if LOOK.look < 5 else 0.05)) * fade))
	# burst on the middle of the body
	var bl: float = [0.12, 0.17, 0.22][lv - 1]
	if h < bl and lv < 3:
		var q := h / bl
		_round(fx, "f5", pt.call(mid + Vector2(0, tall * [0.05, 0.22, 0.45][lv - 1])), [1.15, 2.2, 3.9][lv - 1] * (0.62 + 0.38 * sqrt(q)), _tone(0.61, q, h * 1.6, 1.0), 0.92)
		_round(fx, "f1", pt.call(mid), [1.0, 1.8, 2.3][lv - 1], _glow((1.0 if lv < 3 else 0.85) * (1.0 - smoothstep(0.15, 0.75 if lv < 3 else 0.55, q))))
	# the main flame climbs from the feet: in front of everything at the hit, then behind the creatures
	if lv == 3: _mass3(fx, f, at, low, h)
	elif h < main_life:
		var up := 0.45 + 0.55 * smoothstep(0.0, [0.10, 0.10, 0.12][lv - 1], h)
		var front := 1.0 - smoothstep(0.10, 0.20, h) if lv > 1 else 1.0 - smoothstep(0.12, 0.24, h)
		rng.seed = int(f["seed"]) + 60
		for i in [2, 4, 7][lv - 1]:
			var x: float = [0.0, -0.32, 0.34, -0.66, 0.70, -1.02, 1.05][i] * [0.6, 1.2, 2.0][lv - 1]
			var hh: float = HIGH[lv - 1] * [1.0, 0.74, 0.80, 0.52, 0.57, 0.30, 0.34][i] * rng.randf_range(0.92, 1.08) * up
			var ww: float = [1.7, 2.3, 3.0][lv - 1] * [1.0, 0.80, 0.80, 0.68, 0.68, 0.55, 0.55][i]
			var sd := rng.randf()
			var tone := _tone(sd, h / main_life * rng.randf_range(0.94, 1.06), h + 0.12, 1.0)
			var foot := Vector2(low.x + x, low.y - 0.06)
			_flame(fx, "u0", pt.call(foot), ww, hh, tone)
			if i < 3: _flame(fx, "f0", pt.call(foot), ww, hh, Color(tone.r, tone.g, tone.b, front))
	# small flames that stay on the body and round the feet
	var stay := last - 0.06
	rng.seed = int(f["seed"]) + 500
	for i in [4, 6, 0][lv - 1]:
		var q := (float(i) + rng.randf()) / float([4, 6, 9][lv - 1])
		var side := lerpf(-1.0, 1.0, q)
		var x := signf(side) * pow(absf(side), 0.7) * (wide * 0.5 + 0.9 * (z - 0.45))
		var born := rng.randf_range(0.03, 0.12)
		var life := (stay - born) * rng.randf_range(0.72, 1.0)
		var sd := rng.randf()
		var hh := (0.55 + 0.75 * pow(rng.randf(), 1.6)) * (0.75 + 0.4 * z) * (0.75 + 0.5 * absf(side))
		var ww := rng.randf_range(0.75, 1.35)
		var t := h - born
		if t < 0.0 or t > life: continue
		_flame(fx, "f0", pt.call(Vector2(low.x + x, low.y - 0.08 + 0.10 * absf(sin(float(i) * 2.4)))), ww, hh * (1.0 - 0.45 * t / life), _tone(sd, t / life, t + 0.1, 1.0))
	# smoke climbs from the tips
	rng.seed = int(f["seed"]) + 820
	for i in [3, 6, 11][lv - 1]:
		var born := rng.randf_range(0.10, 0.34) * (0.7 if lv == 1 else 1.0)
		var life := minf(rng.randf_range(0.26, 0.50), last - born)
		var x: float = rng.randf_range(-1.0, 1.0) * [0.4, 0.8, 0.9][lv - 1]
		var y0: float = (HIGH[lv - 1] if lv < 3 else tall * 2.0) * rng.randf_range(0.35, 0.80)
		var r := rng.randf_range(0.5, 0.9) * (0.7 + 0.6 * z)
		var sd := rng.randf()
		var t := h - born
		if t < 0.0 or t > life: continue
		var k := t / life
		_round(fx, "u3", pt.call(Vector2(low.x + x * (1.0 + 0.3 * k), low.y + y0 + 1.3 * t)), r * (0.7 + 0.6 * k), _tone(sd, k, t, 0.62 * smoothstep(0.0, 0.2, k) * (1.0 - smoothstep(0.55, 1.0, k))))
	# burnt mark, form 3 only
	if lv == 3 and h > 0.05 and LOOK.look == 0:
		_ground(fx, "u4", feet + Vector3(0, 0.04, 0), 2.5, Color(0.23, h / last, 0.0, smoothstep(0.05, 0.16, h) * (1.0 - smoothstep(last - 0.24, last - 0.02, h))))
	# embers: the same squares as the creatures' own pixels, carried up by the heat
	rng.seed = int(f["seed"]) + 41
	var px: float = f["px"]
	for i in [14, 44, 84][lv - 1]:
		var born := rng.randf_range(0.02, 0.10) if lv == 1 else rng.randf_range(0.03, 0.34)
		var life := minf(rng.randf_range(0.22, 0.38) if lv == 1 else rng.randf_range(0.28, 0.58), last - born)
		var o := Vector2(low.x + rng.randf_range(-1.0, 1.0) * (wide * 0.5 + 1.1 * z), low.y + rng.randf_range(0.1, 1.0) * (tall + 1.4 * z))
		var push := Vector2(rng.randf_range(-1.0, 1.0) * 2.6 * z, rng.randf_range(1.6, 4.6) * (0.5 + 0.5 * z))
		var wob := rng.randf_range(0.0, TAU)
		var hot := rng.randf()
		var sz := px * float([1, 1, 2, 2, 2, 3, 3, 4][rng.randi_range(0, 7)]) * (1.0 if lv > 1 else 0.8) * (0.55 if lv == 3 and LOOK.look > 4 and LOOK.look < 7 else 1.0)
		var t := h - born
		if t < 0.0 or t > life: continue
		var q := t / life
		var p := o + Vector2(push.x * (1.0 - exp(-t * 4.0)) / 4.0 + 0.10 * sin(wob + t * 14.0), push.y * t)
		var c := Color(1.0, 0.95, 0.70).lerp(Color(1.0, 0.62, 0.12), clampf(q * 1.6 + hot * 0.5, 0.0, 1.0)).lerp(Color(0.86, 0.15, 0.04), smoothstep(0.55, 1.0, q))
		fx._disc(2, pt.call(p), sz * 0.5 * (1.0 if q < 0.7 else 0.7), Color(c.r, c.g, c.b, 1.0 - smoothstep(0.75, 1.0, q)))
	# the body shakes by whole picture pixels, as with lightning
	var sh := 0
	if h < (0.24 if lv > 1 else 0.10):
		sh = (2 if lv == 3 else 1) * (1 if int(h / 0.035) % 2 == 0 else -1)
	(v["spr"] as Sprite3D).offset = f["off"] + Vector2(sh, 0)

# form 3: half width of the mass, about 2 bodies wide in all (owner C1, 411g)
static func _half(f: Dictionary) -> float: return clampf(float(f["wide"]) * 0.98, 0.95, 1.7)

# form 3: the same shape twice: behind the creatures in full, in front of them only over the target, so the neighbours stay readable
static func _mass3(fx: Node3D, f: Dictionary, at: Vector3, low: Vector2, h: float) -> void:
	var hw := _half(f)
	var hi := maxf(float(f["tall"]) * 2.0, 2.4)
	var sd := float(int(f["seed"]) % 89) / 89.0
	var foot: Vector3 = at + Vector3.RIGHT * low.x + fx._up() * (low.y - 0.05)
	if LOOK.look > 0:
		LOOK.fire(fx, f, foot, hw, h)
		return
	var grow := lerpf(0.30, 1.0, smoothstep(0.0, 0.11, h))
	var die := smoothstep(0.20, 0.58, h)
	for key in ["u6", "f6"]: _mass(fx, key, foot, hw, hi, sd, h + 0.1, die, grow)
	# loose shreds thrown off the edge
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 77
	for i in 10:
		var born := r.randf_range(0.06, 0.30)
		var life := r.randf_range(0.13, 0.22)
		var side := 1.0 if i % 2 == 0 else -1.0
		var o := low + Vector2(side * hw * r.randf_range(0.35, 1.05), hi * r.randf_range(0.25, 0.95))
		var dir := Vector2(side * r.randf_range(0.15, 0.95), 1.0).normalized()
		var l := r.randf_range(0.35, 0.80)
		var bend := r.randf_range(-0.40, 0.40)
		var ph := r.randf() * TAU
		var t := h - born
		if t < 0.0 or t > life: continue
		var k := t / life
		_tongue(fx, "tf", at, o + dir * (2.6 * t), dir, l * (0.6 + 0.4 * k), 0.15 * (1.0 - 0.6 * k), bend * l, 0.16 * l, ph + k * 3.0, 1.0, r.randf(), 1.25 - 0.5 * k, 1.0 - smoothstep(0.7, 1.0, k))
