extends RefCounted
# set 411zm SAMPLE: fire form 3 as ribbons of flame (F2) that wind up round the target while the attacker runs, close on it, and burst
# into square pixels at the hit (number + jolt = the burst, owner A1). pick: 0 = the fire as it was, 1 coil, 2 ball, 3 pillar, 4 rings.
# Drawn from seed + time only. One mesh per strike and part (Keep of afx_look8.gd); everything moves in the shader.
const V8 := preload("res://scripts/ui/afx_look8.gd")
const V5 := preload("res://scripts/ui/afx_look5.gd")
static var pick := 0
const NAMES := ["ไฟเดิม", "1 เกลียวรัดตัว", "2 บีบเป็นลูกไฟ", "3 เสาไฟหมุน", "4 ห่วงไฟรัดทีละวง", "5 กรวยไฟแหลม"]
const MANY := [0, 3, 6, 4, 6, 5] # ribbons
const CONE := 0.5 # look 5 in the mesh data (5.0 there = the way of the runner)
const SEG := 30
const END := 0.95
const PRE := 0.36 # = LEAD
const TOP := 0.28 # look 3: s until the pillar is broken up to its top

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
varying vec2 axv; // look 5: the way across the ribbon on the screen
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
vec3 tones5(float h) { // look 5: as above, with a dark side
	vec3 c = mix(vec3(0.34, 0.02, 0.02), vec3(0.74, 0.09, 0.02), smoothstep(0.02, 0.20, h));
	c = mix(c, vec3(1.0, 0.36, 0.03), smoothstep(0.18, 0.40, h));
	c = mix(c, vec3(1.0, 0.70, 0.13), smoothstep(0.42, 0.66, h));
	return mix(c, vec3(1.0, 0.97, 0.80), smoothstep(0.72, 0.98, h));
}
void vertex() {
	k0 = CUSTOM0; vis_all();
}
"""

# the way of a ribbon. The same sums stand in the shader (PATH) and in at() below, which says where the squares start.
const PATH := """
// look 5, F2's cone: wide at the foot, a point 3 bodies up. x, y, side, v (0 foot .. 1 point). = at() m == 5
vec4 cone(float i, float n, float u, float hw, float tall, float s, float c) {
	float T = t + 0.36;
	float top = 1.0 - 0.17 * mod(i, 3.0); // every third ribbon makes the point, the others end lower
	float hd = clamp((T - i * 0.010) / 0.19, 0.0, 1.0); hd = (1.0 - (1.0 - hd) * (1.0 - hd)) * top;
	float v = hd - (1.0 - u) * mix(0.72, 1.02, c); // closing: the tails run down round the body
	float R = hw * mix(1.28, 0.74, c) * pow(max(1.0 - 0.96 * v, 0.0), 0.80);
	float a = i * 6.2832 / n + s * 6.2832 + v * 6.0 - T * 9.0 - c * 2.2;
	return vec4(R * sin(a), v * mix(min(tall * 3.0, 6.2), min(tall * 2.75, 5.8), c) - cos(a) * R * 0.22, cos(a), v);
}
// out: x, y (from the foot), side, half width
vec4 path(float m, float i, float n, float u, float hw, float tall, float s, out vec2 axis, out float late, out float close) {
	float T = t + 0.36;
	float c = smoothstep(-0.16, -0.02, t);
	close = c; late = t; axis = vec2(0.0, 1.0);
	float ph = i * 6.2832 / n + s * 6.2832;
	float x = 0.0; float y = 0.0; float side = 0.0; float w = hw * 0.20;
	float taper = smoothstep(0.0, 0.40, u) * smoothstep(1.0, 0.84, u);
	if (m < 0.75) {
		c = smoothstep(-0.12, -0.02, t); close = c;
		vec4 o = cone(i, n, u, hw, tall, s, c);
		vec4 o2 = cone(i, n, u + 0.015, hw, tall, s, c);
		vec2 d = o2.xy - o.xy + vec2(0.0, 0.00001);
		d = normalize(d); axis = vec2(-d.y, d.x);
		x = o.x; y = o.y; side = o.z;
		float turn = 1.0 - abs(side); // seen from its edge at the side of the cone
		w = hw * 0.185 * smoothstep(0.0, mix(0.45, 0.16, c), u) * smoothstep(1.0, 0.66, u) * smoothstep(-0.02, mix(0.14, 0.05, c), o.w) * (1.0 - 0.42 * turn * turn) * (side < 0.0 ? 1.0 + 0.34 * side : 1.0) * (1.0 - 0.22 * c) * smoothstep(0.0, 0.05, T);
		late = t - max(o.w, 0.0) * 0.06;
	} else if (m < 1.5) {
		float hd = clamp((T - mod(i, 3.0) * 0.022) / 0.20, 0.0, 1.0) * 1.10;
		float v = hd - (1.0 - u) * 0.85;
		float R = hw * mix(1.30, 0.62, c) * (1.0 - 0.28 * v);
		float a = ph + v * 5.5 - T * 9.0 - c * 2.4;
		x = R * sin(a); side = cos(a); y = v * tall * mix(1.45, 1.08, c) - side * R * 0.20;
		w *= 0.62 * taper * smoothstep(-0.02, 0.12, v) * (1.0 + 0.15 * c);
	} else if (m < 2.5) {
		float k = smoothstep(-0.33, -0.05, t - (1.0 - u) * 0.07);
		float R = hw * 1.55 * (1.0 - k) + 0.05;
		float a = ph + T * 10.0 + u * 1.9 + k * 3.0;
		float inc = i / n * 3.1416 + 0.3;
		vec2 e = vec2(cos(inc), sin(inc)); axis = vec2(-e.y, e.x);
		vec2 q = R * (cos(a) * e + sin(a) * 0.38 * axis);
		x = q.x; y = tall * 0.52 + q.y; side = sin(a); close = k;
		w *= taper * smoothstep(0.0, 0.08, T - i * 0.008) * (1.0 - 0.45 * k) * (1.0 - smoothstep(-0.03, 0.0, t));
	} else if (m < 3.5) {
		float hd = clamp((T - i * 0.012) / 0.23, 0.0, 1.0);
		float v = hd * u;
		float R = hw * mix(1.0, 0.64, c) * (0.82 + 0.30 * v * v + 0.30 * exp(-v * 9.0));
		float a = ph + v * 8.0 - T * 13.0 - c * 2.0;
		x = R * sin(a); side = cos(a); y = v * tall * 3.0 - side * R * 0.20;
		w *= 0.80 * smoothstep(1.0, 0.72, u) * mix(0.55, 1.0, smoothstep(0.0, 0.10, u)) * smoothstep(0.0, 0.05, T);
		late = t - v * 0.28;
	} else if (m < 4.5) {
		float j = floor(i / 2.0);
		float s0 = 0.02 + j * 0.075;
		float k = clamp((T - s0) / 0.14, 0.0, 1.0); k = k * k * (2.2 - 1.2 * k);
		float R = hw * mix(1.95, 0.64, k) * (1.0 - 0.14 * sin(3.1416 * clamp((T - s0 - 0.13) / 0.08, 0.0, 1.0)));
		float way = mod(j, 2.0) < 0.5 ? 1.0 : -1.0;
		float a = way * (mod(i, 2.0) * 3.1416 + u * 3.9 + T * 11.0) + j;
		x = R * sin(a); side = cos(a); y = tall * (0.17 + 0.35 * j) - side * R * 0.24 + 0.14 * R * sin(a) * (j - 1.0);
		close = k;
		w *= 0.56 * smoothstep(0.0, 0.30, u) * smoothstep(1.0, 0.88, u) * smoothstep(0.0, 0.05, T - s0);
	}
	float b = 1.0 - exp(-max(late, 0.0) * 15.0);
	x *= 1.0 + 0.85 * b;
	y += (y - tall * 0.5) * ((m > 2.5 || m < 0.75) ? 0.0 : 0.6 * b);
	return vec4(x, y, side, w * (m < 0.75 ? 1.0 : 0.78 + 0.22 * side));
}
"""

const REST := """
void vertex() {
	k0 = CUSTOM0;
	vec3 R = vec3(1.0, 0.0, 0.0);
	vec3 p = VERTEX;
	vec2 c2 = UV * 2.0 - 1.0; c2.y = -c2.y;
	g = vec4(0.0); shut = 0.0; lim = vec2(-9.0, 9.0); px = 0.04; sd = 0.0; wp = vec2(0.0); axv = vec2(0.0, 1.0);
	if (k0.x < 4.5) { // ribbon: look · which · from · to | half width · body · seed · how many | room left · right · pixel
		float u = mix(k0.z, k0.w, UV.x);
		vec2 ax; float late; float cl;
		vec4 o = path(k0.x, k0.y, CUSTOM1.w, u, CUSTOM1.x, CUSTOM1.y, CUSTOM1.z, ax, late, cl);
		vec2 q = o.xy + ax * c2.y * WIDE * o.w;
		p += R * q.x + up_v * q.y;
		g = vec4(u, c2.y * WIDE, o.z, late); shut = cl; wp = q; axv = ax;
		lim = CUSTOM2.xy; px = CUSTOM2.z; sd = CUSTOM1.z;
	} else if (k0.x < 5.5) { // the way of the runner: 5 · which · from · to | along x y z · seed | - · - · pixel
		float u = mix(k0.z, k0.w, UV.x);
		float hd = (t + 0.31) / 0.22; // it runs behind the attacker
		float a = u * 15.0 + k0.y * 2.1 + CUSTOM1.w * 6.2832 - t * 9.0;
		float high = 0.13 + 0.05 * k0.y;
		float w = 0.115 * smoothstep(0.0, 0.10, u) * smoothstep(hd, hd - 0.10, u) * (0.65 + 0.35 * sin(u * 9.0 + k0.y * 1.7));
		vec2 q = vec2(0.0, high + high * 0.75 * sin(a) + c2.y * WIDE * w);
		p += CUSTOM1.xyz * u + up_v * q.y;
		g = vec4(fract(u * 2.0), c2.y * WIDE, cos(a), t + 0.02 - u * 0.10); wp = vec2((CUSTOM1.xyz * u).x, q.y);
		px = CUSTOM2.z; sd = CUSTOM1.w; lim = vec2(1.0, -1.0); shut = 0.25;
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
	} else { // 12 = the flash · 13 = the ball | x · y · radius
		float r = CUSTOM1.z * 2.0;
		p += R * (CUSTOM1.x + c2.x * r) + up_v * (CUSTOM1.y + c2.y * r);
		if (k0.x > 13.5) p += up_v * c2.y * (CUSTOM1.w - CUSTOM1.z) * 2.0; // 14 = the light inside the cone: half height in w
		g = vec4(c2 * 2.0, 0.0, 0.0); sd = k0.y;
	}
	VERTEX = p;
}
void fragment() {
	vec3 c = vec3(0.0); float al = 0.0;
	if (k0.x < 0.75) { // look 5: the ribbon as a round body, lit from above
		bool near = g.z >= 0.0 && wp.x > lim.x && wp.x < lim.y;
		if (near != FRONT) discard;
		float n = vn(vec2(g.x * 9.0 + k0.y * 5.0 - t * 5.0, g.y * 1.6 + sd * 9.0));
		float n2 = vn(vec2(g.x * 5.0 + k0.y * 3.0 - t * 6.0, g.y * 4.5 + sd * 5.0)); // fibres along the ribbon
		float tail = 1.0 - smoothstep(0.10, 0.60, g.x);
		float F = 1.0 - abs(g.y);
		float e = F + (n - 0.5) * (0.30 + 0.70 * tail);
		float body = smoothstep(0.0, 0.16, e) * step(abs(g.y), 1.12);
		float a = clamp(g.y, -1.0, 1.0);
		vec2 ax = normalize(axv);
		float up = dot(ax * a, vec2(-0.30, 0.95)); // -1 lower edge .. 1 upper edge
		float lit = up * 0.52 + sqrt(1.0 - a * a) * 0.40;
		float back = smoothstep(0.30, -0.55, g.z);
		float heat = 0.20 + lit * 0.70 + (n2 - 0.5) * 0.34 + (g.x - 0.55) * 0.22 - back * 0.30 + (1.0 - abs(g.z)) * 0.07 + shut * 0.08 + 0.35 * smoothstep(-0.04, 0.0, g.w);
		float ridge = exp(-pow((up - 0.42) / 0.20, 2.0)) * smoothstep(0.25, 0.70, g.x) * (1.0 - back); // the hot line on its shoulder
		heat += ridge * 0.16;
		float out_ = max(abs(g.y) - 0.90, 0.0);
		float soft = max(exp(-out_ * out_ * 5.0) - exp(-(WIDE - 0.90) * (WIDE - 0.90) * 5.0), 0.0) * (1.0 - body) * smoothstep(0.05, 0.35, g.x) * smoothstep(1.0, 0.85, g.x);
		float under = smoothstep(0.10, -0.55, dot(ax * sign(g.y), vec2(0.0, 1.0)));
		float dark = soft * under * (FRONT ? 0.50 : 0.0); // it darkens what lies behind its lower edge
		float halo = soft * (1.0 - under * (FRONT ? 1.0 : 0.3)) * (0.42 - 0.22 * back);
		if (g.w > 0.0) {
			float gone = g.w / 0.12;
			body *= step(gone, hash(floor(wp / (px * 3.0)) + sd));
			halo *= max(1.0 - gone, 0.0); dark *= max(1.0 - gone * 3.0, 0.0);
		}
		c = tones5(heat) * body * (1.0 - 0.18 * back) * (1.0 + 0.45 * smoothstep(0.75, 1.0, heat)) + vec3(1.0, 0.34, 0.06) * halo + vec3(0.20, 0.01, 0.0) * dark;
		al = body * 0.98 + halo * 0.25 + dark;
	} else if (k0.x < 5.5) {
		bool near = g.z >= 0.0 && wp.x > lim.x && wp.x < lim.y;
		if (near != FRONT) discard;
		float n = vn(vec2(g.x * 8.0 + k0.y * 5.0 - t * 5.0, g.y * 1.7 + sd * 9.0));
		float n2 = vn(vec2(g.x * 17.0 + k0.y * 3.0 - t * 8.0, g.y * 3.4 + sd * 5.0));
		float F = 1.0 - abs(g.y);
		float tail = 1.0 - smoothstep(0.10, 0.75, g.x);
		float e = F + (n - 0.5) * (0.35 + 0.75 * tail) + (n2 - 0.5) * 0.25 * tail;
		float body = smoothstep(0.0, 0.20, e) * step(-1.0, -abs(g.y) * 0.9);
		float heat = 0.02 + 0.72 * pow(clamp(F, 0.0, 1.0), 1.25) * (0.55 + 0.45 * g.x) + (n - 0.5) * 0.30 + g.y * 0.08 - (1.0 - g.z) * 0.10 + shut * 0.12 + 0.25 * smoothstep(-0.05, 0.0, g.w);
		float halo = exp(-g.y * g.y * 1.35) - exp(-WIDE * WIDE * 1.35);
		halo *= (0.30 + 0.22 * shut) * smoothstep(0.0, 0.25, g.x) * (1.0 - body);
		if (g.w > 0.0) { // it breaks up along the creatures' own pixels
			float gone = g.w / 0.12;
			float left = step(gone, hash(floor(wp / (px * 3.0)) + sd));
			body *= left; halo *= max(1.0 - gone, 0.0);
		}
		c = tones(heat) * body * (1.0 + 0.5 * smoothstep(0.6, 0.95, heat)) + vec3(1.0, 0.38, 0.08) * halo;
		al = body * 0.96 + halo * 0.30;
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
	} else if (k0.x < 12.5) { // the flash of the burst: white middle, warm light round it, both run out to nothing
		float r2 = dot(g.xy, g.xy);
		float k = smoothstep(-0.012, 0.004, t) * exp(-max(t, 0.0) * 15.0);
		float core = exp(-r2 * 7.0) * k; float ha = max(exp(-r2 * 1.5) - 0.0025, 0.0) * k;
		c = vec3(1.0, 0.96, 0.82) * core * 1.5 + vec3(1.0, 0.45, 0.10) * ha * 0.70;
		al = clamp(core + ha * 0.20, 0.0, 1.0);
	} else if (k0.x > 13.5) { // look 5: warm light inside the cone, behind the creature
		float k = smoothstep(-0.30, -0.10, t) * (1.0 - smoothstep(0.0, 0.10, t)) * (0.75 + 0.45 * smoothstep(-0.12, 0.0, t));
		float ha = max(exp(-dot(g.xy, g.xy) * 1.5) - 0.0025, 0.0) * smoothstep(2.0, 1.6, abs(g.x)) * smoothstep(2.0, 1.6, abs(g.y)) * k;
		c = vec3(1.0, 0.36, 0.07) * ha * 0.62 + vec3(1.0, 0.80, 0.42) * ha * ha * 0.45; al = ha * 0.22;
	} else { // the ball the ribbons are pressed into
		float r = length(g.xy); float an = atan(g.y, g.x);
		float big = smoothstep(-0.27, -0.09, t) * mix(1.0, 0.62, smoothstep(-0.07, 0.0, t));
		r /= max(big, 0.01);
		float n = vn(vec2(an * 1.6 + r * 2.4 - t * 16.0, r * 2.2 + sd * 7.0)); float n2 = vn(g.xy * 5.0 + vec2(t * 9.0, sd * 3.0));
		float F = 1.0 - r + (n - 0.5) * 0.50 * smoothstep(0.35, 1.0, r);
		float body = smoothstep(0.0, 0.14, F);
		float heat = 0.16 + 0.75 * clamp(F, 0.0, 1.0) + (n2 - 0.5) * 0.35 * (1.0 - smoothstep(-0.10, 0.0, t)) + 0.40 * smoothstep(-0.10, 0.0, t);
		float ha = max(exp(-r * r * 1.4) - 0.004, 0.0) * (1.0 - body) * 0.55;
		float k = smoothstep(-0.27, -0.18, t) * (1.0 - smoothstep(0.0, 0.05, t));
		c = (tones(heat) * body * 1.25 + vec3(1.0, 0.40, 0.08) * ha) * k; al = (body * 0.92 + ha * 0.3) * k;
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
		var head := SH.substr(0, SH.find("void vertex()"))
		m.shader.code = head.replace("%s", V5.BELOW if k == "xu9" else "").replace("%f", "false" if k == "xu9" else "true") + PATH + REST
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
	var warm := smoothstep(-0.30, -0.02, h) * 0.55 * (1.0 - smoothstep(-0.02, 0.02, h)) + (exp(-h * 5.0) * (1.0 - smoothstep(0.30, 0.60, h)) if h >= -0.02 else 0.0)
	fx._flat("u1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 3.4, Color(1.0, 0.42, 0.08, clampf(0.34 * warm, 0.0, 1.0)))
	if f["run"] != null:
		var r: Dictionary = f["run"]
		if h < 0.62: V8._part(fx, f, "way9", [pick, r["feet"], r["to"]], Vector3.ZERO, 1.0, h, _way.bind(fx, f, r))
	V8._part(fx, f, "fire9", [pick, hw, foot], Vector3.ZERO, 1.0 - smoothstep(0.90, END, h), h, _make.bind(fx, f, foot, hw))

static func _way(fx: Node3D, f: Dictionary, r: Dictionary) -> Array:
	var foot: Vector3 = (r["feet"] as Vector3) + fx._up() * 0.02
	var to: Vector3 = r["to"]
	var s := RandomNumberGenerator.new()
	s.seed = int(f["seed"]) + 505
	var sd := s.randf()
	var px := minf(float(f["px"]), 0.05)
	if pick == 5: # owner 411zn: no ribbons on the way, only pixel sparks
		var sp := []
		for i in 95:
			var q := (i + s.randf()) / 95.0
			var up_ := s.randf() < 0.30 # some float up with the heat, most hop and fall
			_square(sp, foot + to * q, Vector2(s.randf_range(-0.12, 0.12), s.randf_range(0.02, 0.42)), Vector2(s.randf_range(-0.8, 0.8), s.randf_range(0.6, 2.6)), px, [1, 1, 1, 2, 2, 3][s.randi_range(0, 5)], -0.31 + 0.22 * q + s.randf_range(0.0, 0.06), s.randf_range(0.26, 0.62), 3.2, -0.8 if up_ else 7.0, s.randf_range(-0.05, 0.03), s.randf())
		return [["xu9", sp]]
	var out := []
	for i in 3:
		for k in 40:
			out.append([foot, Color(5.0, i, k / 40.0, (k + 1) / 40.0), Color(to.x, to.y, to.z, sd), Color(0, 0, px, 0), Color(1, 1, 1, 1)])
	var bits := []
	for i in 46:
		var q := s.randf()
		_square(bits, foot + to * q, Vector2(s.randf_range(-0.1, 0.1), s.randf_range(0.05, 0.40)), Vector2(s.randf_range(-0.9, 0.9), s.randf_range(0.5, 2.2)), px, [1, 1, 2, 2, 3][s.randi_range(0, 4)], 0.01 + q * 0.10 + s.randf_range(0.0, 0.08), s.randf_range(0.22, 0.44), 3.0, 5.0, s.randf_range(-0.05, 0.03), s.randf())
	return [["xu9", out + bits], ["xf9", out]] # low on the ground: the creatures stand before it

static func _square(out: Array, foot: Vector3, o: Vector2, v: Vector2, px: float, n: int, born: float, life: float, drag: float, weight: float, ground: float, sd: float) -> void:
	out.append([foot, Color(10.0, sd * 91.0, born, minf(life, 0.93 - born)), Color(o.x, o.y, px * n, ground), Color(v.x, v.y, drag, weight), Color(px * 5.0, 1, 1, 1)])

# where a ribbon is at the hit: x, y, side, v (= path() in the shader at t = 0)
static func at(m: int, i: int, n: int, u: float, hw: float, tall: float, s: float) -> Array:
	var ph := i * TAU / n + s * TAU
	if m == 1:
		var v := 1.10 - (1.0 - u) * 0.85
		var ra := hw * 0.62 * (1.0 - 0.28 * v)
		var a := ph + v * 5.5 - PRE * 9.0 - 2.4
		return [ra * sin(a), v * tall * 1.08 - cos(a) * ra * 0.20, cos(a), v]
	if m == 3:
		var ra := hw * 0.64 * (0.82 + 0.30 * u * u + 0.30 * exp(-u * 9.0))
		var a := ph + u * 8.0 - PRE * 13.0 - 2.0
		return [ra * sin(a), u * tall * 3.0 - cos(a) * ra * 0.20, cos(a), u]
	if m == 4:
		var j := i / 2
		var ra := hw * 0.64
		var a := (1.0 if j % 2 == 0 else -1.0) * ((i % 2) * PI + u * 3.9 + PRE * 11.0) + j
		return [ra * sin(a), tall * (0.17 + 0.35 * j) - cos(a) * ra * 0.24 + 0.14 * ra * sin(a) * (j - 1.0), cos(a), u]
	if m == 5: # = cone() at t = 0, closed
		var v := 1.0 - 0.17 * (i % 3) - (1.0 - u) * 1.02
		var ra := hw * 0.74 * pow(maxf(1.0 - 0.96 * v, 0.0), 0.80)
		var a := ph + v * 6.0 - PRE * 9.0 - 2.2
		return [ra * sin(a), v * minf(tall * 2.75, 5.8) - cos(a) * ra * 0.22, cos(a), v]
	return [0.0, tall * 0.52, 0.0, u]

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
	var m := pick
	var many: int = MANY[m]
	var rib := []
	var seg := 96 if m == 5 else SEG # broad bent ribbons show a saw edge inside with 30
	for i in many:
		for k in seg:
			rib.append([foot, Color(m if m != 5 else CONE, i, float(k) / seg, float(k + 1) / seg), Color(hw, tall, sd, many), Color(lo, hi, px, 0), Color(1, 1, 1, 1)])
	var front := rib.duplicate()
	if m == 5: rib.push_front([foot, Color(14, sd, 0, 0), Color(0, tall * 0.95, hw * 1.05, tall * 1.45), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
	var heart := Vector2(0, tall * 0.52)
	if m == 2: front.append([foot, Color(13, sd, 0, 0), Color(heart.x, heart.y, tall * 0.56, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
	# streaks: the first moment of the burst
	for i in [0, 9, 14, 6, 10, 11][m]:
		var a := s.randf_range(-0.25, PI + 0.25) if m != 4 else (0.0 if i % 2 == 0 else PI) + s.randf_range(-0.20, 0.35) * (1.0 if i % 2 == 0 else -1.0)
		if m == 1 or m == 2 or m == 5: a = -0.3 + (PI + 0.6) * (i + s.randf_range(0.2, 0.8)) / [0, 9, 14, 1, 1, 11][m]
		var d := Vector2(cos(a), sin(a))
		var o := heart if m != 4 else Vector2(0, tall * (0.17 + 0.35 * (i % 3)))
		if m == 3: o = Vector2(0, tall * 0.25)
		front.append([foot, Color(11, s.randf() * 50.0, 0.0, s.randf_range(0.11, 0.19)), Color(o.x + d.x * hw * 0.45, o.y + d.y * tall * 0.30, s.randf_range(0.55, 1.15), s.randf_range(0.045, 0.085)), Color(d.x, d.y, s.randf_range(9.0, 17.0), 0), Color(1, 1, 1, 1)])
	# the squares
	for i in [0, 170, 190, 230, 170, 230][m]:
		var n: int = [1, 1, 2, 2, 2, 2, 3, 3, 4][s.randi_range(0, 8)]
		var p := at(m, s.randi_range(0, many - 1), many, s.randf_range(0.10, 0.97), hw, tall, sd)
		var o := Vector2(p[0], p[1])
		var v: Vector2
		var born := s.randf_range(0.0, 0.05)
		var life := s.randf_range(0.34, 0.85)
		var drag := 4.2
		var weight := 5.5
		var speed := s.randf_range(1.2, 6.5) * (1.15 - 0.10 * n)
		match m:
			1:
				v = (o - heart + Vector2(0, tall * 0.15)).normalized().rotated(s.randf_range(-0.5, 0.5)) * speed + Vector2(0, 1.0)
				if s.randf() < 0.22: weight = -1.2 # some go up with the heat
			2:
				v = Vector2.from_angle(s.randf_range(-0.35, PI + 0.35)) * speed * 1.45 + Vector2(0, 0.6)
				o += v.normalized() * tall * s.randf_range(0.0, 0.22)
				drag = 4.8
				born *= 0.5
			3: # broken from the ground up, it rains down round the target
				born = float(p[3]) * TOP + s.randf_range(-0.01, 0.05)
				v = Vector2(signf(p[0]) * s.randf_range(0.6, 4.2), s.randf_range(-0.4, 2.0))
				drag = 3.0
				weight = 9.0
				life = s.randf_range(0.40, 0.75)
			5: # the whole cone flies apart, low squares fast and wide, the point throws its own up
				if float(p[3]) < 0.0: o.y = tall * s.randf_range(0.02, 0.5)
				born = maxf(float(p[3]), 0.0) * 0.06 + s.randf_range(0.0, 0.04)
				v = (o - Vector2(0, tall * lerpf(0.35, 1.5, clampf(p[3], 0.0, 1.0)))).normalized().rotated(s.randf_range(-0.6, 0.6)) * speed + Vector2(signf(p[0]) * 0.8, 1.2)
				if s.randf() < 0.20: weight = -1.2
			4: # each ring flies apart to its own sides
				v = Vector2(signf(p[0]) * speed * 1.5 * (0.35 + 0.65 * absf(p[0]) / (hw * 0.64)), s.randf_range(-0.3, 1.5) - 0.5 * float(p[2]))
				weight = 6.5
		_square(front, foot, o, v, px, n, born, life, drag, weight, s.randf_range(-0.30, 0.16), s.randf())
	front.append([foot, Color(12, 0, 0, 0), Color(heart.x, heart.y if m != 3 else tall * 0.35, [0.0, 1.10, 1.25, 0.95, 1.0, 1.15][m] * hw, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
	return [["xu9", rib], ["xf9", front]]
