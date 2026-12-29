extends RefCounted
# Set 411zc-411zg SAMPLE (owner 26 Dec): shield, buffs and heal. Buffs = a burst of light, then three thick bands of light that go round the body (owner's pick), the colour says which one;
# heal and cleanse (411zzd) = light flows into the body, a ring climbs from the feet to the head (owner's pick); shield = three curved shields with thickness that rise and go round the body. What goes round has a half BEHIND the creature (stencil) and a half in front.
# Both: a torn ring on the ground, squares as big as the creature's own pixels, white -> colour -> deeper colour, no black edge.
# The scratches of the plain hit (afx_hit.gd) are drawn here too (kind 6). Shown only: reads nothing from the rules.
# Owner's answers: 1.0 s, 0.55 real s at least at any speed · one picture per colour, at most 2 on one creature, the numbers all.
const LAST := 1.0    # s of fight time at x1
const LEAST := 0.55   # real seconds on screen at any speed
const MOST := 2       # pictures on one creature
const JOIN := 0.30    # s: the same colour again within this time belongs to the picture that is running
const LATE := 0.65    # s: from here on a picture is fading and may give its place to another colour
const TILT := 0.24     # how far the front of a turn hangs lower than its back (share of its radius)
const CUT := 0.08     # s: how fast it gives way
# what the fight logs -> colour of the tag under the creature (battle_team.gd TAG_COL3)
const WHAT := {"armor": "shield", "heal": "heal", "hpUp": "hpbuf", "healHitUp": "healup", "atkUp": "atk", "burnHitUp": "burn", "shockHitUp": "shock", "multiUp": "multi", "armorHitUp": "armhit", "cdPct": "cool", "cleanse": "clean", "hpCut": "hpcut", "cdSlowPct": "slow", "freeze": "slow", "stun": "slow", "silence": "slow"} # 411zg: cooldown, cleanse
const TAG := {"shield": Color(0.25, 0.66, 1.0), "armhit": Color(0.25, 0.66, 1.0), "heal": Color("#7ee08f"), "hpbuf": Color("#7ee08f"), "healup": Color8(70, 190, 150), "atk": Color("#ff6b6b"), "burn": Color(1.0, 0.46, 0.08), "shock": Color("#ffe066"), "multi": Color("#b99cff"), "cool": Color("#ff5fd2"), "clean": Color(0.72, 0.84, 1.0)}
const HUE := {"shield": 0.05, "armhit": 0.05, "heal": 0.09, "hpbuf": 0.09, "healup": 0.0, "atk": -0.04, "burn": -0.05, "shock": -0.07, "multi": 0.05, "cool": 0.02} # the deeper colour at the end
const SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform int kind = 0;
uniform vec3 col = vec3(1.0);
uniform vec3 deep = vec3(0.3);
uniform float h = 0.0;     // s since the start
uniform float seed = 0.0;
uniform vec2 size = vec2(2.0); // quad, world units
uniform vec2 body = vec2(0.6, 1.5); // half width, height of the creature
uniform float way = 1.0;
uniform float front = 0.0;
uniform float fade = 1.0;   // 1 = full, 0 = given way to a newer one
uniform float turn = 0.0;   // scratches: how they lie
uniform float sink = 0.0;   // how far the quad reaches below the feet
uniform float flip = 1.0;   // scratches: -1 = go upwards
uniform float top = 1.0;    // 415s: the brightest tone, 1 = white
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
vec3 ramp(float x) { vec3 c = mix(deep, col, smoothstep(0.05, 0.42, x)); return mix(c, vec3(top), smoothstep(0.50, 0.92, x)); }
float spin(float t) { return 6.2831853 * (1.05 * t + 0.20 * (1.0 - exp(-6.0 * t))); } // how far the light of a buff has gone round (spin_ in draw)
vec4 band(int k) { // orbit of a band of light: where on the round it starts, middle height, slope, radius (shares of the body)
	return k == 0 ? vec4(0.0, 0.20 + 0.18 * h, 0.16, 1.10) : (k == 1 ? vec4(2.0944, 0.44 + 0.18 * h, -0.26, 1.02) : vec4(4.1888, 0.68 + 0.18 * h, 0.22, 0.92)); }
float shape(vec2 p) { // outline of the shield, < 0 inside
	float ax = abs(p.x); float wide = 0.80 * pow(clamp((p.y + 1.0) / 1.15, 0.0, 1.0), 0.58);
	return max((ax - wide) * mix(0.72, 1.0, smoothstep(-0.6, 0.2, p.y)), p.y - (0.90 + 0.10 * cos(ax * 3.9))); }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, -1.0);
	vec2 w = vec2(p.x * size.x * 0.5, (1.0 - UV.y) * size.y - sink); // from the feet
	vec3 c = vec3(0.0); float a = 0.0;
	float on = smoothstep(0.0, 0.05, h);
	if (kind == 8) { // light on a tube round the body: front > 0.5 = the half before the creature, else the half behind it
		float R = body.x;
		float q = w.x / R;
		if (abs(q) < 1.0) {
			float th = front > 0.5 ? asin(q) : PI - asin(q); // 0 = towards the camera
			float cz = cos(th); float hh = w.y + 0.24 * R * cz; float ang = th * way; float near_ = 0.5 + 0.5 * cz;
			float v = 0.0; float heat = 0.0; float glow = 0.0; float bend = smoothstep(0.0, 0.55, abs(cz));
			{ // the light behind each of the three shields (turn = where the first one is, flip = their height)
				for (int k = 0; k < 3; k++) {
					float dl = mod(turn + float(k) * 2.0944 - ang, 6.2831853); float sh = dl / 1.75; if (sh > 1.0) continue;
					float d = hh - flip; float wv = body.y * 0.20 * (1.0 - sh * 0.8) * mix(0.30, 1.0, bend);
					float n = vn(vec2(d * 16.0 + float(k) * 7.0, dl * 1.2 + seed)) - 0.5;
					float x = (1.0 - smoothstep(0.1, 1.0, abs(d) / wv + n * 1.1)) * pow(1.0 - sh, 1.4);
					v = max(v, x * 0.85); heat = max(heat, x * 0.50); glow += exp(-pow(d / wv, 2.0) * 1.2) * pow(1.0 - sh, 2.0) * 0.16 * bend;
				}
			}
			float off = (1.0 - smoothstep(0.70, 0.98, h)) * on; float far_ = mix(0.62, 1.0, near_);
			glow = min(glow, 0.55);
			c = (ramp(clamp(heat - h * 0.16, 0.0, 1.0)) * v + col * glow * 0.75) * off * far_; a = clamp(v * 0.86 + glow * 0.26, 0.0, 1.0) * off * far_;
		}
	} else if (kind == 1) { // light on the ground (flat quad): a torn ring that opens + a soft pool
		float r = length(p);
		float rr = mix(0.25, 0.80, smoothstep(0.0, 0.20, h));
		float an = atan(p.y, p.x);
		float n = vn(vec2(cos(an), sin(an)) * 5.0 + seed + r * 2.0) * 0.6 + vn(vec2(cos(an), sin(an)) * 13.0 + seed) * 0.4;
		float off = 1.0 - smoothstep(0.45, 0.98, h);
		float ring = smoothstep(0.10, 0.42, (1.0 - abs(r - rr) / 0.085) * 0.75 + (n - 0.5) * 1.1 - (1.0 - off) * 0.7);
		float pool = exp(-r * r * 5.0) * (1.0 - smoothstep(0.7, 1.0, r)) * off * 0.75;
		ring *= 1.0 - smoothstep(0.90, 1.0, r);
		c = ramp(clamp(0.58 - h * 0.56 + n * 0.20, 0.0, 1.0)) * ring * on * 0.85 + col * pool * on * 0.9; a = ring * on * 0.62 + pool * on * 0.30;
	} else if (kind == 3) { // one shield: a curved plate with thickness; turn = its angle (0 = faces the camera), flip = where the shine is
		p *= 1.42; float ca = cos(turn); float sa = sin(turn);
		const float B = 0.34; const float T = 0.17; const float TL = 0.22; float k = B / 0.64;
		float A = max(k * sa * sa, 0.00002); float b = 2.0 * k * p.x * ca * sa - ca;
		float best = 1e5; int face = 0; vec2 at = vec2(0.0); float dd = 0.0;
		for (int i = 0; i < 2; i++) { // 0 = outer surface, 1 = inner surface
			float cc = p.x * sa - B + k * p.x * p.x * ca * ca + B * 0.35 * p.y * p.y + (i == 1 ? T : 0.0);
			float D = b * b - 4.0 * A * cc; if (D < 0.0) continue;
			float q = -0.5 * (b + (b < 0.0 ? -1.0 : 1.0) * sqrt(D)); if (abs(q) < 1e-5) q = 1e-5;
			for (int j = 0; j < 2; j++) {
				float t = j == 0 ? q / A : cc / q; vec2 g = vec2(p.x * ca + t * sa, p.y - TL * t); float dg = shape(g);
				if (dg > 0.0 || t > best) continue;
				float rise = 2.0 * A * t + b; best = t; at = g; dd = dg;
				face = i == 0 ? (rise < 0.0 ? 1 : 3) : (rise > 0.0 ? 2 : 3); // 1 outside, 2 inside, 3 = came in through the edge
			}
		}
		float shine = exp(-pow((p.x * 0.8 + p.y * 0.5 - flip) / 0.15, 2.0));
		float squeeze = max(abs(ca), 0.30); float d0 = shape(vec2((p.x - sa * B * 0.6) / squeeze, p.y)) * squeeze;
		float halo = exp(-max(d0, 0.0) * max(d0, 0.0) * 30.0) * 0.42;
		if (face == 0) { c = col * halo; a = halo * 0.30; }
		else {
			float e = 0.01; vec2 gr = vec2(shape(at + vec2(e, 0.0)) - shape(at - vec2(e, 0.0)), shape(at + vec2(0.0, e)) - shape(at - vec2(0.0, e))) / (2.0 * e);
			float frame = smoothstep(-0.215, -0.190, dd); float bev = (1.0 - smoothstep(0.0, 0.055, abs(dd + 0.030))) - (1.0 - smoothstep(0.0, 0.055, abs(dd + 0.180)));
			vec3 nl; // the way the surface looks, first in the shield's own space
			if (face == 3) nl = normalize(vec3(gr, 0.05));
			else {
				nl = vec3(2.0 * k * at.x * 0.9, 0.7 * B * at.y, 1.0); nl.xy += gr * bev * 0.95; // the frame stands out: light on one side of it, dark on the other
				nl.x += (1.0 - frame) * (at.x < 0.0 ? -0.34 : 0.34) * (1.0 - smoothstep(0.0, 0.50, abs(at.x)));  // two halves that meet in a ridge
				nl = normalize(nl) * (face == 1 ? 1.0 : -1.0);
			}
			vec3 nw = vec3(nl.x * ca + nl.z * sa, nl.y, -nl.x * sa + nl.z * ca);
			float lit = clamp(dot(nw, normalize(vec3(-0.55, 0.65, 0.60))), 0.0, 1.0); float spec = pow(clamp(dot(nw, normalize(vec3(-0.30, 0.38, 0.95))), 0.0, 1.0), 26.0);
			float heat; float op;
			if (face == 1) { heat = 0.10 + 0.46 * lit + frame * 0.20 + spec * 0.42 + shine * 0.26; op = mix(0.74, 0.94, frame); }
			else if (face == 2) { heat = 0.03 + 0.20 * lit + frame * 0.12 + shine * 0.08; op = mix(0.62, 0.86, frame); }
			else { heat = 0.34 + 0.56 * lit + shine * 0.2; op = 0.96; }
			vec3 k3 = heat < 0.12 ? mix(deep * 0.45, deep, clamp(heat / 0.12, 0.0, 1.0)) : ramp(heat);
			float soft = smoothstep(0.0, 0.03, -dd); if (face == 3) soft = 1.0;
			c = k3 * op * soft + col * halo * 0.25; a = clamp(op * soft + halo * 0.10, 0.0, 1.0);
		}
	} else if (kind == 2) { // light on the ground (flat quad), turn: 0 = splash of a buff, goes round, 2 = rings of the heal that close in
		float r = length(p); float an = atan(p.y, p.x); vec2 dir = vec2(cos(an), sin(an)); float rim = 1.0 - smoothstep(0.88, 1.0, r);
		float off = 1.0 - smoothstep(0.62, 0.97, h); float v = 0.0; float heat = 0.0; float pool = exp(-r * r * 7.0) * on * off;
		if (turn < 0.5) {
			an = atan(p.x, -p.y) * way - spin(h) + r * 1.9; dir = vec2(cos(an), sin(an)); // the same round as the light above it, the outside trails
			float n = vn(dir * 3.5 + seed) * 0.60 + vn(dir * 9.0 + seed) * 0.40;
			float ext = mix(0.20, 0.52 + 0.46 * n, smoothstep(0.0, 0.17, h)) * mix(1.0, 0.75, smoothstep(0.6, 0.97, h));
			v = (1.0 - smoothstep(ext * 0.72, ext, r + (vn(p * 16.0 + seed) - 0.5) * 0.16)) * on * off;
			heat = 1.28 - r / ext * 1.24 + (n - 0.5) * 0.3 - h * 0.12; v *= 0.86;
		} else {
			for (int i = 0; i < 3; i++) { float t = (h - float(i) * 0.10) / 0.30; if (t < 0.0 || t > 1.0) continue;
				float x = 1.0 - smoothstep(0.0, 0.035 + 0.03 * t, abs(r - mix(0.92, 0.10, t * t))); v = max(v, x * smoothstep(0.0, 0.3, t) * 0.8); }
			heat = turn > 2.5 ? mix(0.05, 0.95, smoothstep(0.25, 0.60, v)) : 0.6; pool *= smoothstep(0.22, 0.42, h) * 1.3;
		}
		v *= rim; pool *= rim;
		c = ramp(clamp(heat, 0.0, 1.0)) * v + mix(col, vec3(1.0), 0.35) * pool * 0.8; a = clamp(v * 0.80 + pool * 0.42, 0.0, 1.0);
	} else if (kind == 5) { // round the body: the ring of the heal that climbs
		float H = body.y; float R = body.x; float q = w.x / R;
		if (abs(q) < 1.0) {
			float th = front > 0.5 ? asin(q) : PI - asin(q); float cz = cos(th); float near_ = 0.5 + 0.5 * cz;
			float y = (w.y + 0.24 * body.x * cz) / H; float off = 1.0 - smoothstep(0.80, 0.98, h);
			float yr = mix(0.0, 1.12, smoothstep(0.34, 0.88, h)); float w0 = smoothstep(0.30, 0.40, h); float d = (y - yr) / 0.035; float x = exp(-d * d);
			float under = step(y, yr) * exp(-(yr - y) * 4.2) * (0.35 + 0.65 * vn(vec2(th * 7.0 + seed, y * 2.0 - h * 3.0)));
			float v = x * 0.95 * w0 + under * 0.42 * w0 * smoothstep(0.0, 0.6, abs(cz)); float heat = x * 0.95 + under * 0.45; float glow = exp(-d * d * 0.10) * 0.25 * w0 * smoothstep(0.0, 0.6, abs(cz));
			float foot_ = smoothstep(-0.03, 0.07, y); float far_ = mix(0.72, 1.0, near_);
			c = (ramp(clamp(heat, 0.0, 1.0)) * v + col * glow * 0.8) * off * foot_ * far_; a = clamp(v * 0.84 + glow * 0.34, 0.0, 1.0) * off * foot_ * far_;
			if (turn > 2.5) { float e = exp(-pow((abs(d) - 1.75) / 0.62, 2.0)) * 0.80 * w0 * off * foot_ * far_; c = mix(c, deep, e); a = mix(a, 1.0, e); } // 411zzd: dark edge above and below the ring
		}
	} else if (kind == 10) { // bands of light round the body (thick, round, light from above): an ellipse on the screen that slopes, front > 0.5 = its half before the creature
		float edge_ = smoothstep(0.0, 0.10, UV.x) * smoothstep(0.0, 0.10, 1.0 - UV.x) * smoothstep(0.0, 0.06, UV.y) * smoothstep(0.0, 0.05, 1.0 - UV.y);
		float grow = smoothstep(0.02, 0.26, h) * (1.0 - smoothstep(0.74, 0.99, h)); float thick = sqrt(body.x * body.y) * 0.100;
		for (int k = 0; k < 3; k++) {
			vec4 b = band(k); float R = body.x * b.w; float T = R * 0.27; float yy = w.y - body.y * b.y - b.z * w.x;
			float G = max(length(vec2(w.x / R, yy / T)), 0.02); vec2 gr = vec2(w.x / (R * R) - b.z * yy / (T * T), yy / (T * T)) / G; float gl = max(length(gr), 0.001); float d = (G - 1.0) / gl;
			float cz = -yy / T / G; if ((cz > 0.0) != (front > 0.5)) continue;
			float near_ = 0.5 + 0.5 * cz; float dl = mod(spin(h) + b.x - atan(w.x / R, -yy / T) * way, 6.2831853); float len = 3.5 * smoothstep(0.0, 0.30, h) + 0.01; float sh = dl / len; if (sh > 1.0) continue;
			float nose = sqrt(clamp(1.0 - pow(1.0 - clamp(dl / 0.22, 0.0, 1.0), 2.0), 0.0, 1.0)); float full = thick * mix(0.50, 1.30, near_) * grow; float wv = max(full * pow(1.0 - sh, 0.75) * nose, 0.0005);
			float s = d / wv; float n = vn(vec2(dl * 2.2 + h * 5.0 + float(k) * 9.0, s * 2.6 + seed)) * 0.6 + vn(vec2(dl * 4.5 + h * 9.0, s * 5.5 + seed)) * 0.4; float up_ = s * gr.y / gl;
			float x = (1.0 - smoothstep(0.80, 1.0, abs(s))) * (1.0 - smoothstep(0.50, 0.95, sh + (n - 0.5) * 1.1));
			float heat = 0.30 + 0.52 * sqrt(max(1.0 - s * s, 0.0)) * (1.0 - sh * 0.7) + 0.30 * up_ - (1.0 - near_) * 0.40 + (n - 0.5) * 0.75 * (0.25 + sh) - h * 0.10;
			float g = exp(-pow(d / max(full, 0.001), 2.0) * 0.55) * pow(1.0 - sh, 1.6) * nose * 0.50 * grow; float far_ = mix(0.50, 1.0, near_);
			vec3 cc = (ramp(clamp(heat, 0.0, 1.0)) * x + col * g * 0.8 * (1.0 - x)) * far_ * edge_; float aa = clamp(x * 0.95 + g * 0.35 * (1.0 - x), 0.0, 1.0) * far_ * edge_;
			c = cc + c * (1.0 - aa); a = aa + a * (1.0 - aa);
		}
		c *= on; a *= on;
	} else if (kind == 9 && turn > 0.5) { // on the creature itself: the light of the bands as they pass before it
		float v = 0.0;
		for (int k = 0; k < 3; k++) { vec4 b = band(k); float an = (spin(h) + b.x - 0.35) * way; float R = body.x * b.w; vec2 q = vec2(sin(an) * R, body.y * b.y - 0.27 * R * cos(an) + b.z * sin(an) * R);
			v += exp(-dot((w - q) / body, (w - q) / body) * vec2(5.5).x) * smoothstep(-0.1, 0.6, cos(an)); }
		v = min(v, 1.0) * 0.55 * smoothstep(0.08, 0.26, h) * (1.0 - smoothstep(0.72, 0.95, h)); c = mix(col, vec3(1.0), 0.25) * v; a = v * 0.45;
	} else if (kind == 9) { // on the creature itself: a band of light from the feet to the head, what it has passed keeps a little of it
		float y = w.y / body.y; float yr = mix(0.0, 1.12, smoothstep(0.34, 0.88, h)); float d = (y - yr) / 0.11;
		float v = (exp(-d * d) * 0.72 + step(y, yr) * 0.24) * smoothstep(0.28, 0.38, h) * (1.0 - smoothstep(0.68, 0.90, h)) * (1.0 - smoothstep(0.75, 1.0, abs(p.x)));
		c = mix(col, vec3(1.0), exp(-d * d) * 0.6) * v; a = v * 0.55;
	} else if (kind == 6) { // 411zzk: the plain hit = three thin scratches that spread, torn at the tail, a soft dark copy behind each
		p = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * p; p.y *= flip; p.x *= way;
		vec2 dir = normalize(vec2(0.62, -1.0)); vec2 s = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
		float v = 0.0; float g = 0.0; float dk = 0.0; float heat = 0.0;
		for (int i = 0; i < 3; i++) {
			float k = float(i) - 1.0; float t = h - float(i) * 0.014;
			float x = (s.x + 0.08 * k) / (k == 0.0 ? 0.66 : 0.52); float q = (x + 1.0) * 0.5;
			float y = s.y + 0.05 - k * 0.205 * mix(0.50, 1.45, clamp(q, 0.0, 1.0)) - 0.075 * (1.0 - x * x);
			float head = smoothstep(0.0, 0.055, t) * 1.02; float tail = smoothstep(0.085, 0.235, t) * 1.02;
			float inq = step(tail, q) * step(q, head) * step(0.0, t);
			float w = 0.0805 * pow(clamp(q, 0.0, 1.0), 0.62) * pow(clamp(1.0 - q, 0.0, 1.0), 0.42) * (1.0 - 0.55 * smoothstep(0.09, 0.235, t)) * min(1.0, smoothstep(0.0, 0.30, head - q) + step(1.0, head));
			float tear = (vn(vec2(q * 9.0 + seed, y * 60.0)) - 0.5) * 0.5 * (1.0 - q);
			float one = (1.0 - smoothstep(w * 0.55, w + 0.004, abs(y) + tear * w)) * inq;
			v = max(v, one); heat = max(heat, one * (1.05 - 0.55 * abs(y) / max(w, 0.002) - t * 1.3));
			g = max(g, exp(-pow(y / (w + 0.05), 2.0)) * inq * 0.42 * smoothstep(0.0, 0.2, q) * smoothstep(1.0, 0.8, q));
			dk = max(dk, exp(-pow((y + 0.025) / (w * 1.15 + 0.022), 2.0)) * inq * 0.60 * smoothstep(0.0, 0.15, q) * smoothstep(1.0, 0.9, q));
		}
		c = ramp(clamp(heat, 0.0, 1.0)) * v + col * g * 0.5; a = v * 0.95; c += deep * 0.16 * dk * (1.0 - a); a = a + dk * (1.0 - a);
	}
	else if (kind == 14 || kind == 16) { // 411zzq: the plain hit. 14 = one big slash, 16 = the burst at the hit point; white, a pale second tone, a SOFT dark shade behind
		vec3 edge = vec3(0.66, 0.76, 1.0);
		vec3 dusk = vec3(0.07, 0.06, 0.16);
		float white = 0.0; float cover = 0.0; float shade = 0.0;
		if (kind == 16) { // light thrown out of the hit point: spikes of unequal length that let go of the middle, a hot core at the start
			float r = length(p); float an = atan(p.y, p.x) + turn;
			float go = 1.0 - pow(1.0 - clamp(h / 0.07, 0.0, 1.0), 3.0);
			float n = sink; // how many spikes
			float cell = floor(an / 6.2831853 * n + 0.5);
			for (int j = -1; j <= 1; j++) {
				float id = mod(cell + float(j) + n, n);
				float r1 = hash(vec2(id, seed)); float r2 = hash(vec2(id + 31.0, seed));
				float ca = (cell + float(j)) / n * 6.2831853 + (r1 - 0.5) * 0.75 * 6.2831853 / n;
				float len = (mod(id, 3.0) < 0.5 ? mix(0.80, 0.98, r2) : mix(0.36, 0.58, r2)) * go;
				float u = r * cos(an - ca); float v = r * sin(an - ca);
				float let = smoothstep(0.075 + 0.045 * r2, 0.31, h); float from = len * let * 0.92; float k = clamp((u - from) / max(len - from, 0.001), 0.0, 1.0);
				float wd = mix(0.085, 0.050, r1) * (1.0 - 0.72 * let) * pow(1.0 - k, 0.85) * smoothstep(0.0, 0.05 + 0.4 * let, k + 0.05 * (1.0 - let));
				float one = (1.0 - smoothstep(wd * 0.75, wd + 0.006, abs(v))) * step(from, u) * step(u, len);
				cover = max(cover, one);
				white = max(white, one * (1.0 - 0.75 * k * smoothstep(0.04, 0.2, h)));
				shade = max(shade, exp(-pow(max(abs(v) - wd, 0.0) / 0.060, 2.0)) * smoothstep(from - 0.06, from + 0.08, u) * smoothstep(len + 0.08, len - 0.10, u));
			}
			float core = 0.21 * go * (1.0 - smoothstep(0.045, 0.17, h));
			float rough = core * (1.0 + 0.75 * (vn(vec2(an * 2.6 + seed, 3.0)) - 0.5));
			float cc = 1.0 - smoothstep(rough - 0.012, rough + 0.004, r);
			cover = max(cover, cc); white = max(white, cc);
			shade = max(shade, step(0.01, core) * exp(-pow(max(r - rough, 0.0) / 0.07, 2.0)));
		} else { // whole at 0.045 s, stays to 0.12 s, then the tail goes and the rest tears
			p = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * p; p.y *= flip; p.x *= way;
			vec2 dir = normalize(vec2(0.86, -0.74)); vec2 s = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
			float x = s.x / 0.95; float q = (x + 1.0) * 0.5; float qc = clamp(q, 0.0, 1.0);
			float y = s.y - 0.30 * (0.36 - x * x);
			float head = smoothstep(0.0, 0.045, h) * 1.03; float tail = smoothstep(0.12, 0.35, h);
			float inq = step(tail, q) * step(q, head) * step(0.0, h) * step(0.0, q) * step(q, 1.0);
			float prof = pow(qc, 0.80) * pow(1.0 - qc, 0.48) / 0.437;
			float thin = 1.0 - 0.62 * smoothstep(0.11, 0.33, h);
			float w = 0.132 * prof * thin * (head > 1.0 ? 1.0 : smoothstep(0.0, 0.34, head - q)) * mix(1.0, smoothstep(0.0, 0.26, q - tail), step(0.001, tail));
			float rag = (vn(vec2(q * 11.0 + seed, y * 34.0)) - 0.5) * (0.35 + 1.6 * smoothstep(0.10, 0.30, h)) * mix(1.0, 0.25, qc);
			float lo = w * 0.72; // the inner side is cut a little: a blade, no leaf
			float d = (y > 0.0 ? y / max(w, 0.001) : -y / max(lo, 0.001)) + max(rag, 0.0) * 0.9;
			cover = (1.0 - smoothstep(0.88, 1.0 + 0.012 / max(w, 0.012), d)) * inq;
			float bits = smoothstep(0.14, 0.36, h) * 1.05; cover *= smoothstep(bits - 0.10, bits + 0.10, vn(vec2(q * 16.0 + seed, y * 26.0 + 5.0)) * 0.6 + 0.45);
			float hot = 1.0 - smoothstep(-0.10, 0.75, -y / max(w, 0.001) + 0.55 * (vn(vec2(q * 3.5 + seed, y / max(w, 0.02) * 3.0)) - 0.35));
			white = cover * mix(hot, hot * 0.35, smoothstep(0.16, 0.34, h));
			float out_ = max(abs(y) - (y > 0.0 ? w : lo), 0.0);
			shade = exp(-pow(out_ / 0.082, 2.0)) * inq * pow(clamp(prof, 0.0, 1.0), 0.45) * smoothstep(tail, tail + 0.12, q) * thin;
		}
		c = mix(mix(edge, deep, smoothstep(0.16, 0.34, h)), vec3(1.0), clamp(white, 0.0, 1.0)) * cover; a = cover;
		float sh = shade * 0.74 * (1.0 - smoothstep(0.18, 0.34, h)); c += dusk * sh * (1.0 - a); a = a + sh * (1.0 - a);
	}
	else if (kind == 11) { // 411zi: shaft of light from above; front > 0.5 = the veil before the creature
		float H = size.y - sink; float y = w.y / H;
		float open_ = mix(0.30, 1.0, smoothstep(0.10, 0.36, h)) * (1.0 - 0.80 * smoothstep(0.62, 1.08, h));
		float R = body.x * mix(1.08, 0.74, clamp(y, 0.0, 1.0)) * open_; float x = w.x / R;
		float n = vn(vec2(w.x * 7.0 + seed, w.y * 0.35 + h * 2.2)) * 0.58 + vn(vec2(w.x * 19.0 + seed, w.y * 0.6 + h * 4.0)) * 0.42;
		float core = 1.0 - smoothstep(0.45, 1.05, abs(x) + (n - 0.5) * 0.55);
		float down_ = smoothstep(-0.10, 0.06, y - mix(1.0, -0.12, smoothstep(0.0, 0.17, h))); // it comes down
		float off = 1.0 - smoothstep(0.66, 1.08, h); float ends = (1.0 - smoothstep(0.50, 0.98, y)) * smoothstep(-0.055, 0.010, y + 0.012 * x * x);
		float sides = 1.0 - smoothstep(0.80, 1.0, abs(p.x));
		float v = core * (0.34 + 0.66 * smoothstep(0.25, 0.75, n)); float glow = exp(-x * x * 1.1) * 0.20;
		float heat = 0.20 + 0.55 * core * n + 0.40 * exp(-x * x * 6.0) - 0.22 * smoothstep(0.45, 1.0, h);
		float k = down_ * off * ends * sides * (front > 0.5 ? 0.12 : 0.62);
		c = (ramp(clamp(heat, 0.0, 1.0)) * v + col * glow) * k; a = clamp(v * 0.72 + glow * 0.40, 0.0, 1.0) * k;
	} else if (kind == 12) { // 411zi: a feather in the creature's pixels; body = (pixel, half length), h = its age 0..1
		vec2 l = p * size * 0.5; vec2 id = floor(l / body.x); vec2 g = (id + 0.5) * body.x / body.y;
		vec2 q = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * g; q.y *= flip; q.y += 0.26 * q.x * q.x - 0.09;
		float one_ = body.x / body.y; float wide = 0.43 * pow(clamp((q.x + 0.66) / 0.45, 0.0, 1.0), 0.6) * pow(clamp((1.0 - q.x) / 0.95, 0.0, 1.0), 0.6);
		float vane = step(abs(q.y), wide) * step(-0.66, q.x); float cut_ = step(wide * 0.45, abs(q.y)) * step(fract(q.x * 1.9 + abs(q.y) * 1.3 + seed * 0.13), 0.15); vane *= 1.0 - cut_;
		float quill = step(abs(q.y), one_ * 0.55) * step(-1.0, q.x) * step(q.x, 0.55);
		float sh = q.y < 0.0 ? 1.0 : 0.0; // the lower half lies in the warm shade
		vec3 k3 = mix(vec3(1.0, 0.99, 0.95), mix(col, vec3(1.0), 0.35), sh * 0.75); k3 = mix(k3, mix(col, deep, 0.20), quill);
		float v = max(vane, quill) * step(smoothstep(0.72, 1.0, h), hash(id + seed) * 0.98 + 0.01) * step(0.02, h);
		float glow = exp(-dot(l, l) / (body.y * body.y) * 2.4) * 0.18 * smoothstep(0.0, 0.12, h) * (1.0 - smoothstep(0.70, 1.0, h)) * (1.0 - smoothstep(0.8, 1.0, length(p)));
		c = k3 * v + col * glow * (1.0 - v); a = max(v, glow * 0.45);
	}
	ALBEDO = c * fade; ALPHA = clamp(a, 0.0, 1.0) * fade;
}
"""

# 411zw (owner's video): the first squares of a buff. They start in a ring on the ground round the feet, shoot up and a little outwards like a wall round the creature, slow down, float, get smaller and go.
# One mesh with RISE_N squares, every square finds its own way in vertex(); front > 0.5 = the half of the ring before the creature, else the half behind it (hidden by the creatures).
const RISE_N := 130      # squares of one half in the mesh, a big creature uses all of them
const RISE_END := 0.74   # s: the last square is gone
const RISE := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform vec3 col = vec3(1.0);
uniform vec3 deep = vec3(0.3);
uniform float h = 0.0;     // s since the start
uniform float seed = 0.0;
uniform vec2 body = vec2(0.6, 1.5); // half width, height of the creature
uniform float px = 0.03;   // one pixel of the creature
uniform float many = 120.0;
uniform float front = 0.0;
uniform float fade = 1.0;
uniform float tilt = 0.24;
uniform float top = 1.0;
varying flat vec4 tone;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 ramp(float x) { vec3 c = mix(deep, col, smoothstep(0.05, 0.42, x)); return mix(c, vec3(top), smoothstep(0.50, 0.92, x)); }
void vertex() {
	float i = UV2.x; float s = seed + front * 31.0;
	float n1 = hash(vec2(i, s)); float n2 = hash(vec2(i, s + 3.7)); float n3 = hash(vec2(i, s + 7.1)); float n4 = hash(vec2(i, s + 11.3)); float n5 = hash(vec2(i, s + 17.9));
	float q = (h - 0.06 * n5 * n5) / (0.46 + 0.10 * n3 + 0.12 * n4);
	float side = n1 < 0.5 ? -1.0 : 1.0; float u = abs(n1 * 2.0 - 1.0);
	float th = 1.5708 * side * pow(u, front > 0.5 ? 0.66 : 0.90); // more at the sides: the middle stays open
	float cz = cos(th) * (front > 0.5 ? 1.0 : -1.0);
	float e = 1.0 - pow(1.0 - clamp(q, 0.0, 1.0), 3.0); // fast, then it hangs
	float high = mix(0.08, 1.22, n3) * (cz > 0.0 ? 1.0 - 0.62 * cz * cz : 1.0); // those right before the creature stay low
	float R = body.x * (0.92 + 0.20 * n5) * (1.0 + (0.04 + 0.16 * n4) * e); // 411zx: close to the body, at most 1.35 x its half width
	vec2 at = vec2(sin(th) * R, body.y * (high * e + 0.10 * q * q) - tilt * R * cz);
	float big = floor(n2 * 2.80) + (cz > 0.35 ? 1.0 : (cz < -0.35 ? -1.0 : 0.0)); // 411zx: one step smaller
	big = max(1.0, ceil(big * (1.0 - 0.75 * smoothstep(0.45, 1.0, q)))); // whole pixels
	if (q < 0.0 || q > 1.0 || i >= many) big = 0.0;
	VERTEX = vec3(at + (UV - 0.5) * big * px, 0.0);
	float heat = mix(0.86, 0.50, smoothstep(0.02, 0.45, q)) + (n2 - 0.5) * 0.34 - 0.24 * smoothstep(0.65, 1.0, q);
	tone = vec4(ramp(clamp(heat, 0.0, 1.0)), smoothstep(0.0, 0.05, q) * (1.0 - smoothstep(0.78, 1.0, q)));
}
void fragment() {
	float a = tone.a * fade * 0.96;
	ALBEDO = tone.rgb * a; ALPHA = a;
}
"""

const COOL := [Color(1.0, 0.32, 0.81), Color(0.42, 0.021, 0.237)] # 411zu: the pink was one flat neon tone; the end is a dark wine pink, not violet (= more hits)
const HEALUP := [Color(0.36, 0.86, 0.60), Color(0.05, 0.36, 0.24)] # 411zzk: made brighter like the others its light turned to ice blue
# 415s (owner): a debuff that is the opposite of a buff = the buff's own picture backwards, opposite colour: max HP cut = the heal in dark red,
# slower / stun / cooldown stop / no skills = the cooldown bands in dull grey. [colour, deep, brightest tone instead of white]
const BACK := {"hpcut": [Color(0.86, 0.07, 0.13), Color(0.24, 0.0, 0.03), 1.0], "slow": [Color(0.44, 0.48, 0.58), Color(0.07, 0.08, 0.14), 0.74]}
static func top(kind: String) -> float: return BACK[kind][2] if BACK.has(kind) else 1.0
static func color(kind: String) -> Color:
	if BACK.has(kind): return BACK[kind][0]
	if kind == "healup": return HEALUP[0]
	if kind == "cool": return COOL[0]
	var c: Color = TAG[kind]
	return c if kind in ["shield", "armhit", "burn", "clean"] else Color.from_hsv(c.h, minf(1.0, c.s * 1.45), 1.0)
static func deep(kind: String) -> Color:
	if BACK.has(kind): return BACK[kind][1]
	if kind == "healup": return HEALUP[1]
	if kind == "cool": return COOL[1]
	if kind == "clean": return Color(0.20, 0.27, 0.44) # 411zzd: silver white with a grey-blue edge
	return Color.from_hsv(fposmod(color(kind).h + float(HUE[kind]), 1.0), 0.95, 0.62)
static func speed(rate: float) -> float: # how fast a picture runs through its fight time, so that it stays LEAST
	return minf(1.0, LAST / (LEAST * maxf(rate, 0.01)))
static func left(f: Dictionary) -> float:
	return 1.0 - smoothstep(0.0, CUT, float(f["t"]) - float(f["cut"])) if f.has("cut") else 1.0
# 411zz: how far right of a creature's middle its feet point is (= the middle of its slot, the light on the ground, the HP bar), for things drawn
# 0.5 nearer to the camera: without the second part they slide outwards, the more the further the creature stands from the middle of the screen
static func axis(fx: Node3D, v: Dictionary) -> float:
	var x: float = (v["shadow"] as Node3D).position.x - (v["home"] as Vector3).x
	var cam: Camera3D = fx.get_viewport().get_camera_3d() if fx.is_inside_tree() else null
	if cam == null: return x
	var to: Vector3 = cam.global_position - fx.to_global(v["home"] as Vector3)
	var deep_ := to.dot(cam.global_transform.basis.z)
	return x if deep_ < 2.0 else x + (to.x - x) * 0.5 / deep_

const ST3D := preload("res://scripts/ui/stage3d.gd")
static func stands(v: Dictionary) -> Vector3: # 415z-8 (owner B1): its place, not where it leans to
	return ST3D.stand_at(v)

static func add(fx: Node3D, group: String, id: Variant, kind: String) -> void:
	var v: Variant = fx.stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]) or v.get("down") == true:
		return
	var mine: Array = fx.bufs.filter(func(f: Dictionary) -> bool: return f["to"] == id and f["g"] == group and not f.has("cut"))
	for f in mine:
		if f["kind"] != kind: continue
		if float(f["t"]) < JOIN: return
		f["cut"] = float(f["t"])
		mine.erase(f)
		break
	if mine.size() >= MOST:
		if float(mine[0]["t"]) < LATE: return # the oldest is still bright: only the number of this one is shown
		mine[0]["cut"] = float(mine[0]["t"])
	fx._n += 1
	var b: Rect2 = fx.body(v["spr"])
	fx.bufs.append({"g": group, "to": id, "kind": kind, "t": 0.0, "seed": fx._n * 7919 + 17, "px": (v["spr"] as Sprite3D).pixel_size, "box": b,
		"tall": clampf(b.size.y, 0.9, 6.0), "rx": clampf(b.size.x * 0.5 + 0.14, 0.55, 4.0), "way": (1.0 if int(v["side"]) == 0 else -1.0) * (-1.0 if BACK.has(kind) else 1.0)})

static func step(fx: Node3D, dt: float) -> void:
	for f in fx.bufs: f["t"] = float(f["t"]) + dt * speed(fx.rate)
	fx.bufs = fx.bufs.filter(func(f: Dictionary) -> bool:
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		return float(f["t"]) < LAST and left(f) > 0.0 and v != null and is_instance_valid(v["spr"]) and v.get("down") != true)

static func draw(fx: Node3D) -> void:
	for f in fx.bufs:
		var v: Dictionary = fx.stage.unit(f["g"], f["to"])
		var b: Rect2 = f["box"]
		var rx: float = f["rx"]
		var tall: float = f["tall"]
		var here := stands(v)
		var go: Vector3 = here - (v["home"] as Vector3)
		var at: Vector3 = here + fx._to_cam() * 0.5
		var foot: Vector3 = at + Vector3.RIGHT * axis(fx, v) + fx._up() * b.position.y # 411zz: before: the middle of the picture, tail and all
		var skin: Vector3 = at + Vector3.RIGHT * b.get_center().x + fx._up() * (b.position.y + tall * 0.6) # the light ON the creature covers its picture
		var o := {"col": color(f["kind"]), "deep": deep(f["kind"]), "h": f["t"], "seed": f["seed"], "way": f["way"], "body": Vector2(rx, tall), "fade": left(f), "back": f["kind"] == "slow", "top": top(f["kind"])}
		var ground: Vector3 = (v["shadow"] as Node3D).position + Vector3(go.x, 0.04, go.z)
		if f["kind"] == "shield":
			card(fx, 1, true, 112, Vector2(rx, rx) * 2.75, ground, o, true) # 411zz: ring = 1.10 x rx, as the shields
			_shields(fx, f, foot, o)
			_squares(fx, f, foot, o)
			continue
		var h: float = f["t"]
		var sink := rx * TILT * 1.1 + 0.12
		if f["kind"] == "hpcut":
			h = LAST - h
			o["h"] = h
		if f["kind"] in ["heal", "clean", "hpcut"]: # 411zzd (owner): cleanse = the shape of the heal in silver white
			card(fx, 2, true, 112, Vector2(rx, rx) * 2.25, ground, o.merged({"turn": 3.0 if f["kind"] == "clean" else 2.0}), true)
			var ring := Vector2(rx * 2.1, tall * 1.30 + sink)
			if h > 0.28:
				for near in [0.0, 1.0]:
					card(fx, 5, near < 0.5, 113 if near < 0.5 else 122, ring, foot + fx._up() * (ring.y * 0.5 - sink), o.merged({"front": near, "sink": sink, "turn": 3.0 if f["kind"] == "clean" else 2.0}))
				card(fx, 9, false, 121, Vector2(rx * 2.2, tall * 1.2), skin, o.merged({"on": true}))
			_motes(fx, f, foot, o, true)
			continue
		card(fx, 2, true, 112, Vector2(rx, rx) * 3.3, ground, o, true) # 411zz: as wide as the bands
		var far_down := rx * 0.60 + 0.25 # the bands slope
		var orbit := Vector2(rx * 3.1, tall * 1.25 + far_down + rx * 0.5)
		for near in [0.0, 1.0]:
			card(fx, 10, near < 0.5, 114 if near < 0.5 else 123, orbit, foot + fx._up() * (orbit.y * 0.5 - far_down), o.merged({"front": near, "sink": far_down}))
		card(fx, 9, false, 121, Vector2(rx * 2.2, tall * 1.2), skin, o.merged({"on": true, "turn": 1.0}))
		if h < RISE_END: # 411zw
			_rise(fx, false, 114, foot, o, minf(float(f["px"]), 0.05))
			_rise(fx, true, 123, foot, o, minf(float(f["px"]), 0.05))
		_motes(fx, f, foot, o, false)

# three shields a third of a turn apart: up from the ground while they open out, once round the body, gone
static func _shields(fx: Node3D, f: Dictionary, foot: Vector3, o: Dictionary) -> void:
	var h: float = f["t"]
	var tall: float = f["tall"]
	var up := smoothstep(0.0, 0.26, h)
	var r: float = float(f["rx"]) * lerpf(0.60, 1.10, up)
	var sh := clampf(tall * 0.50, 0.62, 1.35) * lerpf(0.55, 1.0, up) * (1.0 + 0.12 * smoothstep(0.78, 1.0, h))
	var y := tall * (lerpf(-0.10, 0.50, up) + 0.07 * sin(PI * clampf(h / 0.42, 0.0, 1.0)))
	var spin := -0.9 + TAU * (0.95 * h + 0.16 * (1.0 - exp(-5.0 * h))) # quick at first, then steady
	var gone := smoothstep(0.0, 0.07, h) * (1.0 - smoothstep(0.78, 0.99, h))
	var sink := r * TILT * 1.1 + sh
	var tube := Vector2(r * 2.1, y + sink + sh + r * TILT)
	for near in [0.0, 1.0]:
		card(fx, 8, near < 0.5, 113 if near < 0.5 else 122, tube, foot + fx._up() * (tube.y * 0.5 - sink), o.merged({"front": near, "sink": sink, "turn": spin, "flip": y, "body": Vector2(r, sh)}, true))
	for i in 3:
		var a := (spin + i * TAU / 3.0) * float(f["way"])
		var c := cos(a) # 1 = in front, -1 = behind
		var big := sh * (1.0 + 0.10 * c)
		var size := Vector2(big * maxf(absf(c), 0.16), big) * 0.5 * 2.0 * 1.42
		card(fx, 3, c < 0.0, 114 if c < 0.0 else 123, Vector2(big, big) * 1.42, foot + Vector3.RIGHT * r * sin(a) + fx._up() * (y - TILT * r * c),
			o.merged({"turn": wrapf(a, -PI, PI), "flip": lerpf(-1.8, 1.8, fposmod(h * 1.6 + i * 0.33, 1.0)), "fade": float(o["fade"]) * gone * lerpf(0.75, 1.0, c * 0.5 + 0.5)}, true))

static func _rise(fx: Node3D, near: bool, prio: int, foot: Vector3, o: Dictionary, px: float) -> void: # 411zw
	var key := "rise%d" % int(near)
	if not fx.cards.has(key): fx.cards[key] = {"n": 0, "all": []}
	var p: Dictionary = fx.cards[key]
	if p["n"] >= p["all"].size():
		if not fx.has_meta("rise_mesh"):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in RISE_N:
				for c in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
					st.set_uv(c)
					st.set_uv2(Vector2(i, 0))
					st.add_vertex(Vector3(c.x, c.y, 0.0))
			fx.set_meta("rise_mesh", st.commit())
		if not fx.has_meta(key):
			var s := Shader.new()
			s.code = RISE % ("" if near else "stencil_mode read, compare_not_equal, 7;")
			fx.set_meta(key, s)
		var n := MeshInstance3D.new()
		n.mesh = fx.get_meta("rise_mesh")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 100.0
		var m := ShaderMaterial.new()
		m.shader = fx.get_meta(key)
		m.render_priority = prio
		m.set_shader_parameter("front", 1.0 if near else 0.0)
		m.set_shader_parameter("tilt", TILT)
		n.material_override = m
		fx.add_child(n)
		p["all"].append([n, m])
	var it: Array = p["all"][p["n"]]
	p["n"] += 1
	(it[0] as Node3D).visible = true
	(it[0] as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(fx.PITCH)), foot)
	var b: Vector2 = o.get("body", Vector2(0.6, 1.5))
	var c: Color = o["col"]
	var d: Color = o["deep"]
	var set_ := {"col": Vector3(c.r, c.g, c.b), "deep": Vector3(d.r, d.g, d.b), "top": o.get("top", 1.0), "h": RISE_END - float(o["h"]) if o.get("back", false) else o["h"], "seed": float(int(o["seed"]) % 97), "body": b, "px": px,
		"many": clampf(75.0 * sqrt(b.x * b.y / 1.28), 36.0, RISE_N), "fade": o["fade"]}
	for k in set_: (it[1] as ShaderMaterial).set_shader_parameter(k, set_[k])

# squares of light in the size of the creature's own pixels. buff = go round with the light (the first ones: _rise) · heal = come in to the body
static func _motes(fx: Node3D, f: Dictionary, foot: Vector3, o: Dictionary, heal: bool) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"])
	var rx: float = f["rx"]
	var tall: float = f["tall"]
	var h: float = LAST - float(f["t"]) if f["kind"] == "hpcut" else float(f["t"])
	var px := minf(float(f["px"]), 0.05)
	var end_ := float(o["fade"]) * (1.0 - smoothstep(LAST - 0.18, LAST, h))
	for i in (26 if heal else 34):
		var a := r.randf_range(0.0, TAU)
		var k := r.randf()
		var m := r.randf()
		var sz: float = px * float([1, 2, 2, 3][r.randi_range(0, 3)])
		if not heal and i < 18: continue # 411zw: those were the burst, _rise draws it now (the numbers of the others stay)
		var born: float = k * 0.28 if heal else 0.16 + k * 0.45
		var stays: float = 0.24 + m * 0.08 if heal else 0.34 + m * 0.30
		var q := (h - born) / stays
		if q < 0.0 or q > 1.0: continue
		var at := Vector2.ZERO
		if heal:
			var e := 1.0 - q * q
			at = Vector2(sin(a + q * 1.3 * float(f["way"])) * rx * 2.0 * e, tall * 0.48 + cos(a + q * 1.3) * tall * 0.80 * e)
		else:
			var g := (a + (h - born) * 7.0) * float(f["way"])
			if cos(g) < 0.0 and absf(sin(g)) < 0.80: continue # behind the creature
			at = Vector2(sin(g) * rx * (1.10 + 0.25 * m), tall * (0.12 + 0.70 * k + 0.25 * q) - TILT * rx * cos(g))
		var c := (Color.WHITE * float(o["top"])).lerp(o["col"], smoothstep(0.1, 0.5, q)).lerp(o["deep"], smoothstep(0.75, 1.0, q) * (0.0 if heal else 1.0))
		if f["kind"] == "clean" and i % 3 == 0: c = o["deep"].lerp(o["col"], 0.35) # 411zzd: white alone sinks into the light ground
		c.a = end_ * smoothstep(0.0, 0.12, q) * (1.0 - smoothstep(0.80, 1.0, q) * 0.7)
		var p: Vector3 = foot + Vector3.RIGHT * at.x + fx._up() * at.y
		fx._disc(2, p, sz * 0.5, c)

static func _squares(fx: Node3D, f: Dictionary, foot: Vector3, o: Dictionary) -> void: # they go round with the light
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"])
	var rx: float = f["rx"]
	for i in 18:
		var a0 := r.randf_range(0.0, TAU)
		var out_ := r.randf_range(1.0, 1.28)
		var t := float(f["t"]) - r.randf_range(0.02, 0.52)
		var stays := r.randf_range(0.26, 0.46)
		var y := r.randf_range(0.0, 0.75) * float(f["tall"])
		var sz: float = minf(float(f["px"]), 0.05) * float([1, 2, 2, 3][r.randi_range(0, 3)])
		if t < 0.0 or t > stays: continue
		var a := (a0 + t * 5.0) * float(f["way"])
		if cos(a) < 0.0 and absf(sin(a)) * out_ < 0.85: continue # behind the creature
		var q := t / stays
		var c := Color.WHITE.lerp(o["col"], smoothstep(0.1, 0.5, q)).lerp(o["deep"], smoothstep(0.6, 1.0, q))
		fx._disc(2, foot + Vector3.RIGHT * sin(a) * rx * out_ + fx._up() * (y + t * 1.3 - TILT * rx * cos(a)), sz * 0.5, Color(c.r, c.g, c.b, float(o["fade"]) * (1.0 - smoothstep(LAST - 0.2, LAST, float(f["t"])))))

# ---------- quads with the shader above; one Shader for each stencil rule, the quads are used again (no compiling in the fight) ----------
static func _pool(fx: Node3D, below: bool, prio: int, on: bool) -> Dictionary:
	var key := "%s%d" % ["e" if on else ("u" if below else ""), prio]
	if not fx.cards.has(key):
		fx.cards[key] = {"n": 0, "all": []}
	return fx.cards[key]

static func _shader(fx: Node3D, below: bool, on: bool) -> Shader:
	var key := "shader_e" if on else ("shader_u" if below else "shader")
	if not fx.has_meta(key):
		var s := Shader.new()
		s.code = SHADER % ("stencil_mode read, compare_equal, 7;" if on else ("stencil_mode read, compare_not_equal, 7;" if below else ""))
		fx.set_meta(key, s)
	return fx.get_meta(key)

static func begin(fx: Node3D) -> void:
	for k in fx.cards: fx.cards[k]["n"] = 0
static func end(fx: Node3D) -> void:
	for k in fx.cards:
		var p: Dictionary = fx.cards[k]
		for i in range(p["n"], p["all"].size()): (p["all"][i][0] as Node3D).visible = false

static func card(fx: Node3D, kind: int, below: bool, prio: int, size: Vector2, at: Vector3, o: Dictionary, flat_: bool = false) -> void:
	var on: bool = o.get("on", false)
	var p := _pool(fx, below, prio, on)
	if p["n"] >= p["all"].size():
		var n := MeshInstance3D.new()
		if not fx.has_meta("card_mesh"):
			var q := QuadMesh.new()
			q.size = Vector2.ONE
			fx.set_meta("card_mesh", q)
		n.mesh = fx.get_meta("card_mesh")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 100.0
		var m := ShaderMaterial.new()
		m.shader = _shader(fx, below, on)
		m.render_priority = prio
		n.material_override = m
		fx.add_child(n)
		p["all"].append([n, m, {}])
	var it: Array = p["all"][p["n"]]
	p["n"] += 1
	var n: MeshInstance3D = it[0]
	n.visible = true
	n.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2 if flat_ else -deg_to_rad(fx.PITCH)).scaled_local(Vector3(size.x, size.y, 1.0)), at)
	var c: Color = o["col"]
	var d: Color = o["deep"]
	var set_ := {"kind": kind, "top": o.get("top", 1.0), "col": Vector3(c.r, c.g, c.b), "deep": Vector3(d.r, d.g, d.b), "h": o["h"], "seed": float(int(o["seed"]) % 97), "size": size, "body": o.get("body", Vector2(0.6, 1.5)),
		"way": o["way"], "front": o.get("front", 0.0), "fade": o.get("fade", 1.0), "turn": o.get("turn", 0.0), "flip": o.get("flip", 1.0), "sink": o.get("sink", 0.0)}
	var was: Dictionary = it[2]
	for k in set_:
		if was.get(k) == set_[k]: continue
		(it[1] as ShaderMaterial).set_shader_parameter(k, set_[k])
		was[k] = set_[k]

static func warm(fx: Node3D) -> void: # every look is drawn once when the fight opens (strength 0, nothing to see), so that nothing is prepared at the first shield
	begin(fx)
	var o := {"col": Color.WHITE, "deep": Color.WHITE, "h": 0.1, "seed": 0, "way": 1.0, "fade": 0.0}
	for k in [1, 5, 10]: card(fx, k, true, 112 + int(k == 5), Vector2.ONE, Vector3.ZERO, o)
	for k in [3, 5, 6, 10]: card(fx, k, false, 122, Vector2.ONE, Vector3.ZERO, o)
	card(fx, 9, false, 121, Vector2.ONE, Vector3.ZERO, o.merged({"on": true}))
	fx.REV.warm(fx) # 411zi
	fx._disc(2, Vector3.ZERO, 0.01, Color(1.0, 1.0, 1.0, 0.004)) # the squares' material (shared with the big strikes) cost one frame of 0.2-0.3 s at its first use
	fx._put(fx._air, [2])
	_rise(fx, false, 114, Vector3.ZERO, o, 0.03)
	_rise(fx, true, 123, Vector3.ZERO, o, 0.03)
	fx._q = {}
