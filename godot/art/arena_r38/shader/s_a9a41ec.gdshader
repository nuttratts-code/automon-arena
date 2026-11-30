// s233 sample (own code): rolling ground around the plaza. Height th() = shelf at the plaza rim + positive-only mounds
// further out + the old plateau drop (r 20-45). th() is mirrored in the set 226 sample script (automon-scratch g286) _s233_th() - change both.
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(0.78, 0.8, 0.72);
uniform float tile = 7.0;
uniform float teal = 0.22;
uniform float plaza_r = 11.7;
uniform float amp = 1.6;
uniform float node_y = -0.15;
uniform float sink = 0.0;
uniform vec3 dirt = vec3(0.45, 0.37, 0.27);
uniform vec3 dry = vec3(0.78, 0.72, 0.45);
uniform float dirt_amt = 1.0;
uniform float dry_amt = 0.5;
uniform float path_amt = 1.0;
uniform float hue_amt = 1.0;
uniform float fall = 0.0; // s233 C1: metres the land drops from the rim out to fall_r (0 = old plateau drop)
uniform float fall_r0 = 16.0;
uniform float fall_r1 = 70.0;
uniform float hill1 = 0.0; // s233 R11: ridge band rising again past the valley (m)
uniform float hill2 = 0.0; // far ridge band (m)
uniform vec3 haze_col = vec3(0.62, 0.74, 0.86);
uniform float haze_amt = 0.0;
uniform float vroll = 0.0; // s233 R12: rolling hills filling the valley floor (it read as a sea)
uniform float hill3 = 0.0; // middle ridge at dr 140
uniform float clump_amt = 0.0; // s233 R15 B2: dark/light grass clumps (meadow not a lawn)
uniform vec3 grade = vec3(1.0); // s233 R15 B2: shared colour grade
uniform float meadow = 0.0; // s237 A1: real meadow layout (owner AI picture): lake basin far back, left rock ridge, right hills, mountains. th237() mirrors the set 226 sample script (automon-scratch g286) _s237_th() - change both.
uniform float shore_y = -5.2;
uniform float mt_k = 1.0; // s237: terrain mountain scale (mtk)
uniform float rdg = 1.0; // s238: left rock ridge scale (owner crossed it out -> 0). twin: _s238_rdg in the set 226 sample script
uniform float hrc = 0.0; // s238: owner crossed out the right land behind the lake -> right hills end at z -185..-215. twin: _s238_hrc
uniform float lkz = 0.0; // s238: lake + far plain shift in z (negative = further back). twin: _s238_lk
varying float slope;
varying vec3 wp;
varying float roll;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { return vn(p) * 0.55 + vn(p * 2.03 + 5.1) * 0.3 + vn(p * 4.1 + 9.7) * 0.15; }
float mound(vec2 p) {
	float r = length(p) / plaza_r;
	return amp * smoothstep(1.35, 2.8, r) * pow(fbm(p * 0.07), 1.3);
}
float th237(vec2 p) {
	float r = length(p) / plaza_r;
	float shelf = -0.04 - 0.11 * smoothstep(1.15, 1.6, r);
	float mnd = 1.0 * smoothstep(1.35, 2.8, r) * pow(fbm(p * 0.07), 1.3);
	float zf = -105.0 + lkz - 15.0 * fbm(vec2(p.x * 0.03, 3.1));
	float plain = -0.3 * smoothstep(-14.0, -60.0, p.y) - 2.4 * smoothstep(-60.0, zf, p.y);
	float ex = (p.x + 15.0) / 150.0; float ez = (p.y + 172.0 - lkz) / 72.0;
	float e = ex * ex + ez * ez;
	float basin = -6.5 * (1.0 - smoothstep(0.5, 1.0, e));
	float hr = 13.0 * smoothstep(18.0, 85.0, p.x) * smoothstep(-15.0, -45.0, p.y) * (0.55 + 0.45 * fbm(p * 0.02 + vec2(4.2, 1.3))) * smoothstep(0.9, 1.4, e) * (1.0 - hrc * smoothstep(-185.0, -215.0, p.y));
	vec2 a = vec2(-16.0, -46.0); vec2 b = vec2(-62.0, -122.0);
	vec2 ab = b - a; vec2 ap = p - a;
	float t = clamp(dot(ap, ab) / dot(ab, ab), 0.0, 1.0);
	float d = length(ap - ab * t);
	float sd = ab.x * ap.y - ab.y * ap.x;
	float w = (sd > 0.0 || t < 0.05) ? 11.0 : 26.0;
	float ridge = rdg * (4.5 + 2.5 * fbm(p * 0.05 + vec2(8.8, 2.2))) * (1.0 - smoothstep(2.5, w, d)) * (1.0 - 0.6 * smoothstep(0.75, 1.0, t)) * smoothstep(0.0, 0.06, t + 0.02);
	float dm = length(vec2((p.x + 15.0) * 0.8, p.y + 172.0 - lkz));
	float back = smoothstep(-40.0, -110.0, p.y) * mt_k;
	float mt = (60.0 * smoothstep(150.0, 270.0, dm) * (0.35 + 0.65 * fbm(p * 0.011 + vec2(2.7, 9.1))) + 25.0 * smoothstep(110.0, 200.0, dm) * fbm(p * 0.025 + vec2(6.3, 1.1))) * back;
	return shelf + mnd + plain + basin + hr + ridge + mt;
}
float path237(vec2 p) {
	float pz = -1.0 + 1.8 * sin(p.x * 0.05 + 0.6);
	float d1 = abs(p.y - pz) - 0.8 - 0.35 * vn(p * 0.4) + 99.0 * step(95.0, abs(p.x));
	float px = 3.0 + 14.0 * smoothstep(-14.0, -100.0, p.y) + 2.5 * sin(p.y * 0.13);
	float d2 = abs(p.x - px) - 0.7 - 0.3 * vn(p * 0.4 + 3.0) + 99.0 * (1.0 - step(p.y, -11.0) * step(-104.0, p.y));
	return min(d1, d2);
}
float th(vec2 p) {
	if (meadow > 0.5) { return th237(p); }
	float r = length(p) / plaza_r;
	float shelf = -0.04 - 0.11 * smoothstep(1.15, 1.6, r);
	float dr = length(vec2(p.x * 0.85, p.y + 2.0));
	if (fall > 0.0 && hill1 > 0.0) {
		float c1 = (dr - 95.0) / 26.0; float c2 = (dr - 190.0) / 42.0; // two ridge lines = two layers like the owner painting
		float r1 = hill1 * exp(-c1 * c1) * (0.45 + 0.55 * fbm(p * 0.016 + vec2(3.3, 1.7)));
		float r2 = hill2 * exp(-c2 * c2) * (0.45 + 0.55 * fbm(p * 0.009 + vec2(7.1, 2.9)));
		float c3 = (dr - 140.0) / 22.0;
		float r3 = hill3 * exp(-c3 * c3) * (0.4 + 0.6 * fbm(p * 0.013 + vec2(5.2, 8.4)));
		float vr = vroll * smoothstep(38.0, 75.0, dr) * fbm(p * 0.022 + vec2(1.9, 6.1));
		return shelf + mound(p) - fall * smoothstep(fall_r0, fall_r1, dr) + r1 + r2 + r3 + vr - 30.0 * smoothstep(250.0, 330.0, dr);
	}
	if (fall > 0.0) { return shelf + mound(p) - fall * smoothstep(fall_r0, fall_r1, dr) - 40.0 * smoothstep(90.0, 140.0, dr); }
	return shelf + mound(p) - 60.0 * smoothstep(20.0, 45.0, dr);
}
float path_px(float z) { return 1.0 + 0.32 * (-z - 11.0) + 1.2 * sin(z * 0.21); }

uniform float wl = -22.0;
uniform vec3 deep = vec3(0.16, 0.36, 0.46);
uniform vec3 skyc = vec3(0.66, 0.80, 0.90);
uniform vec3 shore_c = vec3(0.78, 0.86, 0.80);
uniform float shore_w = 2.2;
uniform float glit = 0.0; // s234: glints like the owner's water ref (bright flecks, stretched across the view)
uniform float gsx = 0.7;
uniform float gsz = 0.18;
uniform float gthr = 0.55;
varying vec3 wp2;
void vertex() { wp2 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float g = th(wp2.xz);
	float depth = wl - g;
	if (depth < -0.05) { discard; }
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	vec2 q = wp2.xz * 0.08;
	float rip = vn(q + vec2(TIME * 0.05, TIME * 0.03)) * 0.6 + vn(q * 3.1 - vec2(TIME * 0.08, 0.0)) * 0.4;
	vec3 c = mix(deep, skyc, clamp(fres + (rip - 0.5) * 0.25, 0.0, 1.0));
	c += vec3(0.9, 0.85, 0.7) * smoothstep(0.82, 0.95, rip) * 0.12; // sparkles
	if (glit > 0.0) {
		vec2 g2 = vec2(wp2.x * gsx, wp2.z * gsz);
		float s1 = vn(g2 + vec2(TIME * 0.4, TIME * 0.15));
		float s2 = vn(g2 * 2.3 + vec2(-TIME * 0.3, 7.3));
		float gl = smoothstep(gthr, gthr + 0.12, s1 * s2 * 1.8) * (0.4 + 0.6 * fres);
		c += vec3(1.0, 0.98, 0.92) * gl * glit;
	}
	float sh = 1.0 - smoothstep(0.0, shore_w, depth);
	c = mix(c, shore_c, sh * 0.75);
	ALBEDO = c;
}
