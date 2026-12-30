extends RefCounted
# set 411: the fire of the three forms (OK by the owner 27 Dec): ribbons of flame wound into a ball that bursts into square pixels at the hit (number + jolt = the burst).
# form 1 = a small ball thrown in an arc, form 2 = one big shooting star, form 3 = the ball closes round the target.
# Drawn from seed + time only. One mesh per strike and part (Keep of afx_look8.gd); everything moves in the shader.
const V8 := preload("res://scripts/ui/afx_look8.gd")
const ROWS := 9 # a sheet of flame bends round the ball, so it is cut across too
const END := 0.95
# 411zs: form 1 = a small ball thrown in an arc (owner B2), form 2 = one big shooting star (C1), form 3 = look 8 as it was (D1). The same ball in all three
const BALL := [0.45, 0.62, 1.0]        # 411zt (owner A1): form 2 a little less in the eye, was 0.75 / burst 0.78 / tail 5.6
const BURST := [0.50, 0.65, 1.0]
const FROM := [-0.24, -0.30]           # it leaves the creature / shows up in the sky
const SKY := Vector2(5.2, 7.4)         # form 2: where it comes from, seen from the target (x = towards the user's side)
const TAIL := 4.0                      # form 2: length of its tail

const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
const bool FRONT = %f;
uniform vec3 up_v = vec3(0.0, 1.0, 0.0);
instance uniform float fade = 1.0;
instance uniform float t = 0.0; // seconds from the hit
instance uniform float pace = 1.0;
varying flat vec4 k0;
varying flat float px;
varying flat float sd;
varying vec4 g; // along · across (-2.2 .. 2.2) · side (1 = near, -1 = far) · late (s after this spot broke)
varying vec2 wp;
varying flat vec2 lim;
varying vec2 ll; // look 8: rad behind the head of its flame · how high on the ball (rad)
varying float shut; // 0 wide .. 1 closed on the body
const float WIDE = 2.2;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 tones(float h) { // few clear tones: deep orange, orange, yellow, white
	vec3 c = mix(vec3(0.86, 0.15, 0.02), vec3(1.0, 0.40, 0.04), smoothstep(0.08, 0.20, h));
	c = mix(c, vec3(1.0, 0.72, 0.16), smoothstep(0.34, 0.60, h));
	return mix(c, vec3(1.0, 0.98, 0.86), smoothstep(0.66, 0.90, h));
}
vec3 fire(float h) { // looks 6 + 7: a flame gives light itself, few clear tones: dark red edge .. white core
	vec3 c = mix(vec3(0.58, 0.06, 0.02), vec3(0.93, 0.21, 0.02), smoothstep(0.10, 0.17, h));
	c = mix(c, vec3(1.0, 0.47, 0.04), smoothstep(0.27, 0.34, h));
	c = mix(c, vec3(1.0, 0.76, 0.17), smoothstep(0.47, 0.55, h));
	return mix(c, vec3(1.0, 0.97, 0.80), smoothstep(0.72, 0.82, h));
}
// height of a row of flames at x: sharp tips, round hollows, every tip its own height; y bends them
float lick(float x, float y, float s0, float lean) {
	x += y * lean + 0.20 * sin(y * 2.4 - t * 17.0 + s0 + floor(x) * 1.9) * smoothstep(0.0, 0.8, y);
	float id = floor(x); float f = fract(x);
	float mid = mix(0.34, 0.66, hash(vec2(id, s0 + 2.0)));
	float r = f < mid ? f / mid : (1.0 - f) / (1.0 - mid);
	return pow(r, 1.7) * mix(0.35, 1.0, hash(vec2(id, s0)));
}
"""

const PATH := """
// look 8 (set 411zq). bits: 8 = attack from the right (turns the other way)
float bit(float b, float n) { return step(0.5, mod(floor(b / n + 0.01), 2.0)); }
// 411zs, bit 4 = it flies: closed into a ball at the start already, not only just before the hit
float shape(float b) { return bit(b, 4.0) > 0.5 ? max(min(-0.25 + (t + 0.36) * 1.65, -0.045), t) : t; }
float turned(float T) { float x = max(T, 0.0) / 0.36; return 9.4248 * (0.55 * x + 0.45 * x * x); } // 1.5 turns to the hit, always forward, faster and faster
float tight(float T) { return smoothstep(-0.25, -0.05, T - 0.36); }
float heart_y(float R, float R1, float tall, float c) { return mix(max(tall * 0.52, R * 0.80), max(tall * 0.52, R1 * 0.88), c); }
// u tail .. head, q across (up = the tongues). x, y, near (1 = towards us, -1 = far). l = rad behind the head, height on the ball
vec3 orb(float i, float n, float u, float q, float R1, float tall, float s, float b, out vec2 l) {
	float T = t + 0.36; float c = tight(shape(b) + 0.36); float up = max(q, 0.0);
	float L = 3.3 * (0.75 + 0.25 * smoothstep(0.0, 0.18, T)) * (1.0 + 0.20 * c); // grows slower than it turns: the tail never runs back
	l.x = -(1.0 - u) * L;
	float lat = mix(-0.80, 0.60, (mod(i * 3.0, n) + 0.5) / n) + q * 0.25 * mix(1.0, 0.86, c);
	l.y = min(lat, 1.50);
	float a = i * 2.3999 + s * 6.2832 + turned(T) + l.x;
	float near = cos(a);
	float R = R1 * mix(1.70, 1.0, c);
	float rad = R * cos(l.y) * (1.0 + 0.07 * up * (1.0 - c));
	float lean = (hash(vec2(i, 3.0 + floor(s * 40.0))) - 0.5) * 0.95 * (1.0 - 0.45 * c); // every ring lies at its own slant
	vec2 p = vec2(rad * sin(a), R * sin(l.y) * 0.97 - near * rad * 0.25 + sin(a) * rad * lean) * (1.0 + 0.15 * near);
	p.y += heart_y(R, R1, tall, c);
	float bang = 1.0 - exp(-max(t, 0.0) * 15.0);
	vec2 h = vec2(0.0, heart_y(R1, R1, tall, 1.0));
	p = h + (p - h) * (1.0 + 0.7 * bang);
	return vec3(p.x * (1.0 - 2.0 * bit(b, 8.0)), p.y, near);
}
"""

const REST := """
void vertex() {
	k0 = CUSTOM0;
	vec3 R = vec3(1.0, 0.0, 0.0);
	vec3 p = VERTEX;
	vec2 c2 = UV * 2.0 - 1.0; c2.y = -c2.y;
	g = vec4(0.0); shut = 0.0; lim = vec2(-9.0, 9.0); px = 0.04; sd = 0.0; wp = vec2(0.0); ll = vec2(0.0);
	if (k0.x > 59.5) { // the tail of the shooting star: 60 · seed | back along x y · length · half width | height of its head
		float L = CUSTOM1.z * smoothstep(-0.33, -0.14, t) * (1.0 - smoothstep(0.0, 0.10, t));
		vec2 d = CUSTOM1.xy;
		vec2 q = vec2(0.0, CUSTOM2.x) + d * (UV.x * (L + CUSTOM1.w * 1.2) - CUSTOM1.w * 1.2) + vec2(-d.y, d.x) * c2.y * 1.5 * CUSTOM1.w;
		p += R * q.x + up_v * q.y;
		g = vec4(UV.x, c2.y * 1.5, L / CUSTOM1.w + 1.2, t); sd = k0.y;
	} else if (k0.x > 39.5) { // the ball itself: 40 + bits | radius · height · seed
		float r = CUSTOM1.x * 1.8;
		p += R * c2.x * r + up_v * (heart_y(CUSTOM1.x, CUSTOM1.x, CUSTOM1.y, 1.0) + c2.y * r);
		g = vec4(c2 * 1.8, 1.0, t); sd = CUSTOM1.z;
	} else if (k0.x > 19.5) { // 20 + bits | radius · body · seed · how many | room left · right · pixel · row
		float u = mix(k0.z, k0.w, UV.x);
		float q = mix(-1.3, 3.9, (CUSTOM2.w + UV.y) / 9.0);
		vec3 o = orb(k0.y, CUSTOM1.w, u, q, CUSTOM1.x, CUSTOM1.y, CUSTOM1.z, k0.x - 20.0, ll);
		p += R * o.x + up_v * o.y;
		g = vec4(u, q, o.z, t); shut = tight(shape(k0.x - 20.0) + 0.36); wp = o.xy;
		lim = CUSTOM2.xy; px = CUSTOM2.z; sd = CUSTOM1.z;
	} else if (k0.x < 10.5) { // square: 10 · seed · born · life | x · y · size · ground | vx · vy · drag · weight
		float s = max(t - k0.z, 0.0); float age = s / k0.w;
		px = 1.0;
		vec2 q = CUSTOM1.xy + CUSTOM2.xy * (1.0 - exp(-CUSTOM2.z * s)) / CUSTOM2.z;
		q.y -= 0.5 * CUSTOM2.w * s * s;
		q.y = max(q.y, CUSTOM1.w);
		float one = COLOR.r * 0.2; // one pixel of the creature
		q = floor(q / one + 0.5) * one;
		float r = CUSTOM1.z * 0.5 * (age > 0.72 ? 0.6 : 1.0) * 2.6;
		if (t < k0.z || age >= 1.0) r = 0.0;
		p += R * (q.x + c2.x * r) + up_v * (q.y + c2.y * r);
		g = vec4(c2 * 2.6, age, s);
	} else if (k0.x < 11.5) { // streak: 11 · seed · born · life | x · y · length · width | dir · speed
		float s = max(t - k0.z, 0.0); float age = s / k0.w;
		vec2 d = CUSTOM2.xy;
		float l = CUSTOM1.z * mix(0.5, 1.0, smoothstep(0.0, 0.4, age)); float w = CUSTOM1.w * (1.0 - age * 0.8);
		vec2 q = CUSTOM1.xy + d * (CUSTOM2.z * (1.0 - exp(-9.0 * s)) / 9.0 + l * 0.5 * c2.x) + vec2(-d.y, d.x) * c2.y * w * WIDE;
		if (t < k0.z || age >= 1.0) q = vec2(0.0);
		p += R * q.x + up_v * q.y;
		g = vec4(c2.x, c2.y * WIDE, age, s);
		if (t < k0.z || age >= 1.0) p = VERTEX;
	} else { // 12 = the flash | x · y · radius
		float r = CUSTOM1.z * 2.0;
		p += R * (CUSTOM1.x + c2.x * r) + up_v * (CUSTOM1.y + c2.y * r);
		g = vec4(c2 * 2.0, 0.0, 0.0); sd = k0.y;
	}
	VERTEX = p;
}
void fragment() {
	vec3 c = vec3(0.0); float al = 0.0;
	if (k0.x > 59.5) { // the tail: flames torn off the ball, they stay behind while it falls; hot at the ball, dark red shreds at the end
		float u = g.x; float y = g.y; float a = u * g.z; float run = a * 0.62 - t * 21.0; // a = ball radii behind its front
		float n = vn(vec2(run, y * 2.4 + sd * 9.0)) * 0.62 + vn(vec2(run * 2.3, y * 5.0 + sd * 5.0)) * 0.38;
		float bow = min(a / 1.2, 1.0); // it wraps round the ball, no seam
		float wide = 1.16 * sqrt(max(1.0 - (1.0 - bow) * (1.0 - bow), 0.0)) * pow(1.0 - u, 0.85);
		float e = wide * (1.0 + (n - 0.5) * mix(0.30, 1.7, smoothstep(0.05, 0.55, u))) - abs(y + (n - 0.5) * 0.5 * u);
		e -= smoothstep(0.45, 1.0, u) * smoothstep(0.62, 0.30, n) * 0.55; // holes towards the end
		float aa = clamp(fwidth(e), 0.02, 0.15);
		float body = smoothstep(0.0, aa, e);
		float heat = 0.02 + 0.62 * clamp(e, 0.0, 1.0) + (n - 0.5) * 0.75 + 0.12 * (1.0 - u) - 0.10 * u;
		float ha = smoothstep(-0.55, 0.0, e) * (1.0 - body) * 0.26 * (1.0 - u) * smoothstep(1.5, 1.2, abs(y)) * smoothstep(0.0, 0.5, a);
		float on = smoothstep(-0.36, -0.30, t) * (1.0 - smoothstep(0.03, 0.10, t));
		c = (fire(heat) * body * (1.0 + 0.40 * smoothstep(0.75, 1.0, heat)) + vec3(1.0, 0.32, 0.05) * ha) * on; al = (body * 0.96 + ha * 0.20) * on;
	} else if (k0.x > 39.5) { // the ball: a hot heart, a dark red rim, its skin turns with the flames. No light from above
		float b = k0.x - 40.0; float dir = 1.0 - 2.0 * bit(b, 8.0);
		float st = shape(b); float k = smoothstep(-0.19, -0.07, st);
		vec2 q = vec2(g.x * dir, g.y) / mix(0.45, 0.94, k);
		float an = atan(q.y, q.x); float r = length(q);
		r *= 1.0 - 0.13 * (vn(vec2(an * 2.6 + t * 20.0, sd * 9.0)) - 0.35);
		float z = sqrt(max(1.0 - r * r, 0.0));
		float lon = atan(q.x, z + 0.001) - turned(t + 0.36); float lat = asin(clamp(q.y, -1.0, 1.0));
		float n = vn(vec2(lon * 1.5 + lat * 1.3, lat * 3.4 + sd * 7.0)) * 0.65 + vn(vec2(lon * 3.2 + lat * 2.0, lat * 7.0 + sd * 3.0)) * 0.35;
		float body = smoothstep(0.0, 0.05, 1.0 - r);
		float heat = 0.06 + 0.16 * bit(b, 4.0) + 0.70 * z * z + (n - 0.5) * 0.85 * (0.35 + 0.65 * z) + 0.45 * smoothstep(-0.03, 0.0, t);
		float ha = max(exp(-r * r * 1.5) - 0.03, 0.0) * (1.0 - body) * 0.75 * smoothstep(1.8, 1.4, max(abs(g.x), abs(g.y)));
		float on = smoothstep(-0.19, -0.12, st) * (1.0 - smoothstep(0.0, 0.05, t));
		c = (fire(heat) * body * (1.0 + 0.40 * smoothstep(0.75, 1.0, heat)) + vec3(1.0, 0.34, 0.06) * ha) * on; al = (body + ha * 0.25) * on;
	} else if (k0.x > 19.5) { // the flames round it: e = how deep inside the flame, tones as looks 6 + 7
		bool near = g.z >= 0.0 && ((wp.x > lim.x && wp.x < lim.y) || (t < -0.04 && bit(k0.x - 20.0, 4.0) > 0.5));
		if (near != FRONT) discard;
		float back = smoothstep(0.30, -0.50, g.z);
		float s0 = floor(sd * 40.0) + k0.y * 5.0; float y = max(g.y, 0.0);
		float room = smoothstep(0.0, 0.38, g.x) * smoothstep(1.0, 0.78, g.x);
		room *= smoothstep(-0.36, -0.23, t) * mix(0.12, 1.0, smoothstep(0.0, 0.70, abs(g.z))); // they shoot up at the start, and are low where the ring turns behind
		float low = -0.85 * mix(0.25, 1.0, room) + (vn(vec2(ll.x * 3.0 + t * 3.0, s0)) - 0.5) * 0.45;
		float a1 = lick(ll.x * 1.15 + t * 1.4 + s0, y, s0, 0.34) * 2.7 * room + 0.10; // the tongues trail behind the turn
		float a2 = lick(ll.x * 1.15 * 1.3 + t * 2.0 + s0 * 1.7 + 0.4, y, s0 + 11.0, 0.26) * 3.2 * room - 0.05;
		float ends = min((g.x - 0.02) * 9.0 + (vn(vec2(g.y * 2.0, s0)) - 0.5), (1.0 - g.x) * 9.0);
		float e = min(min((a1 - g.y) * 0.75, (g.y - low) * 1.5), ends);
		float e2 = min(min((a2 - g.y) * 0.75, (g.y - low) * 1.5), ends);
		float edge = (1.0 - smoothstep(0.0, 0.26, abs(g.z))) * 0.34; // no wire where a sheet is seen from its edge
		e -= edge; e2 -= edge * 1.5;
		float aa = clamp(fwidth(e), 0.02, 0.12);
		float first = smoothstep(0.0, aa, e); float body = max(first, smoothstep(0.0, aa, e2));
		float hot = min(e, 1.0) * 0.62 + smoothstep(1.5, -0.2, g.y) * 0.30 - 0.06 + 0.10 * max(g.z, 0.0);
		hot = mix(min(e2 * 0.30 + 0.02, 0.30), hot, first) - back * 0.36 + 0.35 * smoothstep(-0.04, 0.0, g.w);
		float rim = smoothstep(-0.8, 0.0, max(e, e2)) * (1.0 - body) * smoothstep(-1.3, -0.9, g.y) * smoothstep(3.9, 3.2, g.y);
		float ha = rim * 0.24 * (1.0 - 0.6 * back) * (1.0 - 0.7 * shut);
		float dark = FRONT ? rim * smoothstep(0.35, -0.35, g.y) * smoothstep(0.1, 0.5, g.z) * mix(0.35, 0.65, shut) * (1.0 - smoothstep(-0.07, -0.02, t)) : 0.0; // a near flame throws a dark red edge on what lies behind
		if (g.w > 0.0) {
			float gone = g.w / 0.12;
			body *= step(gone, hash(floor(wp / (px * 3.0)) + sd)); ha *= max(1.0 - gone, 0.0); dark *= max(1.0 - gone * 3.0, 0.0);
		}
		float born = smoothstep(-0.36, -0.31, t);
		c = (fire(hot) * body * (1.0 - 0.30 * back) * (1.0 + 0.40 * smoothstep(0.75, 1.0, hot)) + vec3(1.0, 0.32, 0.05) * ha + vec3(0.30, 0.02, 0.0) * dark) * born;
		al = (body * 0.98 + ha * 0.20 + dark) * born;
	} else if (k0.x < 10.5) {
		float r = max(abs(g.x), abs(g.y));
		float hot = clamp(g.z * 1.25 + hash(vec2(k0.y, 3.0)) * 0.30 - 0.10, 0.0, 1.0);
		vec3 co = mix(vec3(1.0, 0.98, 0.84), vec3(1.0, 0.80, 0.24), smoothstep(0.0, 0.22, hot));
		co = mix(co, vec3(1.0, 0.46, 0.06), smoothstep(0.25, 0.55, hot));
		co = mix(co, vec3(0.80, 0.13, 0.04), smoothstep(0.58, 0.92, hot));
		float in_ = step(r, 1.0);
		float ha = (1.0 - in_) * (exp(-dot(g.xy, g.xy) * 0.55) - 0.024) * (1.0 - g.z) * 0.45;
		c = co * in_ * (1.0 + 0.35 * (1.0 - hot)) + vec3(1.0, 0.40, 0.08) * max(ha, 0.0);
		al = in_ + max(ha, 0.0) * 0.25;
		al *= 1.0 - smoothstep(0.86, 1.0, g.z); c *= 1.0 - smoothstep(0.86, 1.0, g.z);
	} else if (k0.x < 11.5) {
		float w = smoothstep(-1.0, 0.1, g.x) * sqrt(max(1.0 - g.x, 0.0)) * 1.1;
		float F = 1.0 - abs(g.y) / max(w, 0.02);
		float body = smoothstep(0.0, 0.25, F);
		float ha = exp(-g.y * g.y * 1.6) * 0.30 * w * (1.0 - body);
		float k = 1.0 - smoothstep(0.55, 1.0, g.z);
		c = (tones(0.30 + 0.62 * clamp(F, 0.0, 1.0) - g.z * 0.30) * body * 1.2 + vec3(1.0, 0.42, 0.10) * ha) * k;
		al = (body * 0.95 + ha * 0.3) * k;
	} else { // the flash of the burst: white middle, warm light round it, both run out to nothing
		float r2 = dot(g.xy, g.xy);
		float k = smoothstep(-0.012, 0.004, t) * exp(-max(t, 0.0) * 15.0);
		float core = exp(-r2 * 7.0) * k; float ha = max(exp(-r2 * 1.5) - 0.0025, 0.0) * k;
		c = vec3(1.0, 0.96, 0.82) * core * 1.5 + vec3(1.0, 0.45, 0.10) * ha * 0.70;
		al = clamp(core + ha * 0.20, 0.0, 1.0);
	}
	ALBEDO = c * fade;
	ALPHA = clamp(al * fade, 0.0, 1.0);
}
"""

static func _mats(fx: Node3D) -> void:
	if fx._mats.has("xu9"): return
	for k in ["xu9", "xf9"]:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		var head := SH
		m.shader.code = head.replace("%s", V8.BELOW if k == "xu9" else "").replace("%f", "false" if k == "xu9" else "true") + PATH + REST
		m.render_priority = 116 if k == "xu9" else 121
		fx._mats[k] = m

static func warm(fx: Node3D) -> void: # drawn once at strength 0 when the fight opens: the first use cost 1.2 s
	_mats(fx)
	var m := MeshInstance3D.new()
	m.mesh = ArrayMesh.new()
	m.extra_cull_margin = 16000.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.add_child(m)
	for k in ["xu9", "xf9"]: V8._build(fx, m.mesh, k, [[Vector3.ZERO, Color(12, 0, 0, 0), Color(0, 0, 0.5, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)]])
	m.set_instance_shader_parameter("fade", 0.0)
	fx.get_tree().create_timer(0.3).timeout.connect(m.queue_free)

# 411zs: how big the ball is, and its middle above the foot of the target (= heart_y() in the shader)
static func _ball(f: Dictionary) -> float:
	return clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.62, 0.72, 1.25) * BALL[int(f["lv"]) - 1] * float(f.get("k", 1.0)) # k (415p) = a small moment
static func _heart(f: Dictionary) -> float: return maxf(float(f["tall"]) * 0.52, _ball(f) * 0.88)

# where the ball of form 1 / 2 is when q (0 .. 1) of its way is done. to = the middle of the target's body
static func _path(fx: Node3D, f: Dictionary, to: Vector3, q: float) -> Vector3:
	var src: Variant = f.get("src")
	var side := 1.0 if src != null and (src as Vector3).x > to.x else -1.0
	if int(f["lv"]) == 2: return to + (Vector3.RIGHT * side * SKY.x + fx._up() * SKY.y) * (1.0 - q)
	var a: Vector3 = src if src != null else to + Vector3.RIGHT * side * 3.0
	return a.lerp(to, q) + fx._up() * clampf(a.distance_to(to) * 0.20, 0.7, 1.7) * 4.0 * q * (1.0 - q)
static func _done(lv: int, h: float) -> float: # how much of the way, h s from the hit
	var q := clampf(1.0 - h / FROM[lv - 1], 0.0, 1.0)
	return q if lv == 1 else pow(q, 1.25) # the star falls faster and faster
static func _when(lv: int, q: float) -> float: return FROM[lv - 1] * (1.0 - (q if lv == 1 else pow(q, 0.8)))

# ---------- called for every picture of a form 3 fire, before and after the hit ----------
static func draw(fx: Node3D, f: Dictionary, h: float) -> void:
	var v: Variant = fx.stage.unit(f["g"], f["to"])
	if v == null: return
	_mats(fx)
	var mid: Vector2 = f["mid"]
	var tall: float = f["tall"]
	var hw := clampf(float(f["wide"]) * 0.98, 0.95, 1.7)
	var foot: Vector3 = v["home"] + fx._to_cam() * 0.5 + Vector3.RIGHT * mid.x + fx._up() * (mid.y - tall * 0.5 - 0.05)
	if not f.has("near"): f["near"] = V8._near(fx, f, foot)
	if h >= 0.0: V8.mark(fx, f, h)
	var lv: int = f["lv"]
	var warm := smoothstep(-0.30, -0.02, h) * 0.55 * (1.0 - smoothstep(-0.02, 0.02, h)) + (exp(-h * 5.0) * (1.0 - smoothstep(0.30, 0.60, h)) if h >= -0.02 else 0.0)
	if lv < 3:
		_small(fx, f, h, foot, hw, warm)
		return
	fx._flat("u1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 3.4, Color(1.0, 0.42, 0.08, clampf(0.34 * warm, 0.0, 1.0)))
	if f["run"] != null:
		var r: Dictionary = f["run"]
		if not r.has("lean") and h < 0.62: V8._part(fx, f, "way9", [r["feet"], r["to"]], Vector3.ZERO, 1.0, h, _way.bind(fx, f, r))
	V8._part(fx, f, "fire9", [hw, foot], Vector3.ZERO, 1.0 - smoothstep(0.90, END, h), h, _make.bind(fx, f, foot, hw))

# 411zs: forms 1 + 2. One mesh per strike, built at the target; before the hit it is moved along its way as a whole
static func _small(fx: Node3D, f: Dictionary, h: float, foot: Vector3, hw: float, warm: float) -> void:
	var lv: int = f["lv"]
	var to: Vector3 = foot + fx._up() * _heart(f)
	var feet: Vector3 = (f["feet"] as Vector3) + Vector3(0, 0.05, 0)
	var last: float = fx.LAST[lv - 1]
	var kk: float = f.get("k", 1.0)
	fx._flat("u1", feet, 3.4 * BURST[lv - 1] * (0.4 + 0.6 * kk), Color(1.0, 0.42, 0.08, clampf((0.30 if lv == 1 else 0.34) * warm * kk, 0.0, 1.0)))
	var at := Vector3.ZERO
	if f.get("drop", false):
		if h >= 0.0: V8._part(fx, f, "fire9", [hw, foot], at, 1.0 - smoothstep(last - 0.05, last, h), h, _make.bind(fx, f, foot, hw))
		return
	if h < 0.0:
		var q := _done(lv, h)
		at = _path(fx, f, to, q) - to
		if lv == 1: # its light runs along on the ground
			fx._flat("u1", feet + Vector3(at.x, 0.0, at.z), 1.5, Color(1.0, 0.42, 0.08, 0.16 * kk * smoothstep(-0.34, -0.24, h) * (1.0 - q)))
	if lv == 2 and h < FROM[1]: return # still far up in the sky
	if h < 0.45: V8._part(fx, f, "way9", [], Vector3.ZERO, 1.0, h, _trail.bind(fx, f, to))
	V8._part(fx, f, "fire9", [hw, foot], at, 1.0 - smoothstep(last - 0.05, last, h), h, _make.bind(fx, f, foot, hw))

# pixel sparks the ball loses on its way (forms 1 + 2)
static func _trail(fx: Node3D, f: Dictionary, to: Vector3) -> Array:
	var lv: int = f["lv"]
	var s := RandomNumberGenerator.new()
	s.seed = int(f["seed"]) + 707
	var px := minf(float(f["px"]), 0.05)
	var r := _ball(f) * 0.50
	var out := V8.Cols.new()
	var many := int((90 if lv == 1 else 110) * float(f.get("k", 1.0)))
	for i in many:
		var q := (i + s.randf()) / many
		var p := _path(fx, f, to, q)
		var go := (_path(fx, f, to, minf(q + 0.05, 1.0)) - _path(fx, f, to, maxf(q - 0.05, 0.0))) * s.randf_range(0.2, 1.4)
		_square(out, p, Vector2(s.randf_range(-r, r), s.randf_range(-r, r)), Vector2(go.x + s.randf_range(-0.7, 0.7), go.dot(fx._up()) + s.randf_range(-0.4, 0.9)), px, [1, 1, 2, 2, 2, 3][s.randi_range(0, 5)], _when(lv, q) + s.randf_range(0.0, 0.025), s.randf_range(0.14, 0.34), 3.0, 3.0, -9.0, s.randf())
	return [["xf9", out]]

static func _way(fx: Node3D, f: Dictionary, r: Dictionary) -> Array:
	var foot: Vector3 = (r["feet"] as Vector3) + fx._up() * 0.02
	var to: Vector3 = r["to"]
	var s := RandomNumberGenerator.new()
	s.seed = int(f["seed"]) + 505
	s.randf() # kept: the squares stay where the owner saw them
	var px := minf(float(f["px"]), 0.05)
	var sp := V8.Cols.new()
	for i in 95:
		var q := (i + s.randf()) / 95.0
		var up_ := s.randf() < 0.30 # some float up with the heat, most hop and fall
		_square(sp, foot + to * q, Vector2(s.randf_range(-0.12, 0.12), s.randf_range(0.02, 0.42)), Vector2(s.randf_range(-0.8, 0.8), s.randf_range(0.6, 2.6)), px, [1, 1, 1, 2, 2, 3][s.randi_range(0, 5)], -0.31 + 0.22 * q + s.randf_range(0.0, 0.06), s.randf_range(0.26, 0.62), 3.2, -0.8 if up_ else 7.0, s.randf_range(-0.05, 0.03), s.randf())
	return [["xu9", sp]] # low on the ground: the creatures stand before it

static func _square(out: V8.Cols, foot: Vector3, o: Vector2, v: Vector2, px: float, n: int, born: float, life: float, drag: float, weight: float, ground: float, sd: float) -> void:
	out.add(foot, Color(10.0, sd * 91.0, born, minf(life, 0.93 - born)), Color(o.x, o.y, px * n, ground), Color(v.x, v.y, drag, weight), Color(px * 5.0, 1, 1, 1))

# set 416b (speed): the pieces of the flame ribbons. Only one column is really different from piece to piece, it is made once for each form
static var _rib_a := {}
static func _ribs(foot: Vector3, bits: float, many: int, cut: int, b: Color, lo: float, hi: float, px: float) -> V8.Cols:
	var key := [bits, many, cut]
	if not _rib_a.has(key):
		var l := PackedColorArray()
		for i in many:
			for k in cut:
				for r in ROWS: l.push_back(Color(20.0 + bits, i, float(k) / cut, float(k + 1) / cut))
		_rib_a[key] = l
	var out := V8.Cols.new()
	var n := many * cut * ROWS
	out.v.resize(n)
	out.v.fill(foot)
	out.a = (_rib_a[key] as PackedColorArray).duplicate()
	out.b.resize(n)
	out.b.fill(b)
	for r in ROWS: out.c.push_back(Color(lo, hi, px, r))
	while out.c.size() < n: out.c.append_array(out.c.slice(0, n - out.c.size()))
	out.d.resize(n)
	out.d.fill(Color(1, 1, 1, 1))
	return out

static func _make(fx: Node3D, f: Dictionary, foot: Vector3, hw: float) -> Array:
	var tall: float = f["tall"]
	var px := minf(float(f["px"]), 0.05)
	var lo := -9.0
	var hi := 9.0
	for n in f.get("near", []): # a ribbon never lies over a neighbour: out there it is drawn behind
		if (n[0] + n[1]) * 0.5 < foot.x: lo = maxf(lo, n[1] - foot.x)
		else: hi = minf(hi, n[0] - foot.x)
	var s := RandomNumberGenerator.new()
	s.seed = int(f["seed"]) + 601
	var sd := s.randf()
	var lv: int = f["lv"]
	var many := 2 + lv
	var k415: float = f.get("k", 1.0)
	var bz: float = BURST[lv - 1] * k415
	var ball := _ball(f)
	var right: bool = (f["run"]["to"] as Vector3).x > 0.0 if f["run"] != null else int(fx.stage.unit(f["g"], f["to"])["side"]) == 1
	var bits := (0.0 if right else 8.0) + (4.0 if lv < 3 else 0.0)
	var cut: int = [20, 28, 36][lv - 1]
	var rib := _ribs(foot, bits, many, cut, Color(ball, tall, sd, many), lo, hi, px)
	var front := V8.Cols.new()
	var heart := Vector2(0, maxf(tall * 0.52, ball * 0.88))
	if lv == 2:
		var d := (_path(fx, f, foot, 0.0) - foot).normalized()
		front.add(foot, Color(60, sd * 50.0, 0, 0), Color(d.x, d.dot(fx._up()), TAIL, ball), Color(heart.y, 0, 0, 0), Color(1, 1, 1, 1))
	front.add(foot, Color(40.0 + bits, 0, 0, 0), Color(ball, tall, sd, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1))
	front.join(rib)
	# streaks: the first moment of the burst
	var rays := int([7, 11, 14][lv - 1] * k415)
	for i in rays:
		s.randf_range(-0.25, PI + 0.25) # kept, as above
		var a := -0.3 + (PI + 0.6) * (i + s.randf_range(0.2, 0.8)) / float(rays)
		var d := Vector2(cos(a), sin(a))
		var o := heart
		front.add(foot, Color(11, s.randf() * 50.0, 0.0, s.randf_range(0.11, 0.19)), Color(o.x + d.x * hw * 0.45 * bz, o.y + d.y * tall * 0.30 * bz, s.randf_range(0.55, 1.15) * bz, s.randf_range(0.045, 0.085)), Color(d.x, d.y, s.randf_range(9.0, 17.0) * bz, 0), Color(1, 1, 1, 1))
	# the squares
	for i in int([80, 150, 220][lv - 1] * k415):
		var n: int = [1, 1, 2, 2, 2, 2, 3, 3, 4][s.randi_range(0, 8)]
		s.randi_range(0, many - 1) # these two are kept too
		s.randf_range(0.10, 0.97)
		var born := s.randf_range(0.0, 0.05)
		var life := s.randf_range(0.34, 0.85)
		var drag := 4.2
		var weight := 5.5
		var speed := s.randf_range(1.2, 6.5) * (1.15 - 0.10 * n)
		var a := s.randf_range(0.0, TAU)
		var o := heart + Vector2.from_angle(a) * ball * sqrt(s.randf_range(0.05, 1.0))
		var v := Vector2.from_angle(a + s.randf_range(-0.25, 0.25)) * speed * 1.5 * bz + Vector2(0, 0.9)
		if lv < 3: life *= [0.52, 0.74][lv - 1]
		drag = 4.6
		born *= 0.5
		if s.randf() < 0.20: weight = -1.2
		_square(front, foot, o, v, px, n, born, life, drag, weight, s.randf_range(-0.30, 0.16), s.randf())
	front.add(foot, Color(12, 0, 0, 0), Color(heart.x, heart.y, 1.15 * hw * bz, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1))
	return [["xu9", rib], ["xf9", front]]
