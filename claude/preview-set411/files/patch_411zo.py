# set 411zo: bak-411zn/afx_swirl.gd + bak-411zn-demo.gd -> g: look 6 = 4 big twisted sheets of flame on the cone, look 7 = look 5's
# ribbons as the hot root of rising tongues. Both: own light (hot core + foot, dark red edge), smooth edge, clear tones. Looks 0-5 stay.
rd=lambda p:open(p,encoding='utf-8',newline='').read().replace('\r\n','\n')
def wr(p,s): open(p,'w',encoding='utf-8',newline='').write(s)
def once(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:90]); return s.replace(a,b)
s=rd('bak-411zn/afx_swirl.gd')
s=once(s,'"5 กรวยไฟแหลม"]','"5 กรวยไฟแหลม", "6 แผ่นเปลวพันกรวย", "7 ริ้วมีเปลวงอก"]')
s=once(s,'const MANY := [0, 3, 6, 4, 6, 5] # ribbons','const MANY := [0, 3, 6, 4, 6, 5, 4, 5] # ribbons\nconst CODE := {5: 0.5, 6: 0.2, 7: 0.3} # looks 5-7 in the mesh data (5.0 there = the way of the runner)\nconst ROWS := 9 # look 6: a sheet bends round the cone, so it is cut across too')
s=once(s,'const CONE := 0.5 # look 5 in the mesh data (5.0 there = the way of the runner)\n','')
s=once(s,'void vertex() {\n	k0 = CUSTOM0; vis_all();','''vec3 fire(float h) { // looks 6 + 7: a flame gives light itself, few clear tones: dark red edge .. white core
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
void vertex() {
	k0 = CUSTOM0; vis_all();''')
# --- geometry
s=once(s,'// out: x, y (from the foot), side, half width\n','''// look 6: a spot of a sheet, u foot .. tip, q across (-1 .. 1). x, y, side, v. = at() m == 6
vec4 sheet(float i, float n, float u, float q, float hw, float tall, float s, float c) {
	float T = t + 0.36;
	float hd = clamp((T - i * 0.012) / 0.20, 0.0, 1.0); hd = (1.0 - (1.0 - hd) * (1.0 - hd)) * (1.0 - 0.14 * mod(i, 3.0));
	float v = u * hd;
	float R = hw * mix(1.22, 0.80, c) * pow(max(1.0 - 0.97 * v, 0.0), 0.72);
	R *= 1.0 + 0.20 * (vn(vec2(u * 4.0 - t * 7.0, i * 7.0 + q * 0.8)) - 0.4) * (1.0 - c * 0.5); // it bellies out as it rises
	float a = i * 6.2832 / n + s * 6.2832 + v * 4.6 - T * 8.0 - c * 2.0 + q * mix(0.66, 0.50, u);
	return vec4(R * sin(a), v * mix(min(tall * 3.0, 6.2), min(tall * 2.75, 5.8), c) - cos(a) * R * 0.22, cos(a), v);
}
// out: x, y (from the foot), side, half width
''')
s=once(s,'	if (m < 0.75) {\n		c = smoothstep(-0.12','''	if (m < 0.4) { // look 7: look 5's way, a thin hot root
		c = smoothstep(-0.12, -0.02, t); close = c;
		vec4 o = cone(i, n, u, hw, tall, s, c);
		vec4 o2 = cone(i, n, u + 0.015, hw, tall, s, c);
		axis = normalize(o2.xy - o.xy + vec2(0.0, 0.00001)); // here: the way ALONG the ribbon
		x = o.x; y = o.y; side = o.z;
		w = hw * 0.092 * smoothstep(0.0, mix(0.40, 0.16, c), u) * smoothstep(1.0, 0.74, u) * smoothstep(-0.02, mix(0.14, 0.05, c), o.w) * (side < 0.0 ? 1.0 + 0.25 * side : 1.0) * smoothstep(0.0, 0.05, T);
		late = t - max(o.w, 0.0) * 0.06;
	} else if (m < 0.75) {
		c = smoothstep(-0.12''')
s=once(s,'	if (k0.x < 4.5) { // ribbon:','''	if (k0.x < 0.25) { // look 6: as a ribbon, the row across in CUSTOM2.w
		float u = mix(k0.z, k0.w, UV.x);
		float q = mix(1.15, -2.7, (CUSTOM2.w + UV.y) / 9.0); // below .. up the tongues
		float c = smoothstep(-0.12, -0.02, t);
		vec4 o = sheet(k0.y, CUSTOM1.w, u, q, CUSTOM1.x, CUSTOM1.y, CUSTOM1.z, c);
		float la = t - o.w * 0.06;
		o.x *= 1.0 + 0.85 * (1.0 - exp(-max(la, 0.0) * 15.0));
		p += R * o.x + up_v * o.y;
		g = vec4(u, q, o.z, la); shut = c; wp = o.xy;
		lim = CUSTOM2.xy; px = CUSTOM2.z; sd = CUSTOM1.z;
	} else if (k0.x < 0.4) { // look 7: across -1.6 (below) .. 7 (up the tongues)
		float u = mix(k0.z, k0.w, UV.x);
		vec2 al_; float late; float cl;
		vec4 o = path(k0.x, k0.y, CUSTOM1.w, u, CUSTOM1.x, CUSTOM1.y, CUSTOM1.z, al_, late, cl);
		float q = mix(-1.6, 7.0, UV.y);
		vec2 ax = vec2(-al_.y, al_.x) * clamp(al_.x * 2.0, -1.0, 1.0); // the upper side, turns over softly at the side of the cone
		vec2 rise = ax * 0.50 + vec2(-0.55 * o.x / CUSTOM1.x, 0.85) - al_ * 0.35; // tongues stand up, lean back and in to the point
		vec2 q2 = o.xy + (q < 1.0 ? ax * q : ax + rise * (q - 1.0)) * o.w;
		p += R * q2.x + up_v * q2.y;
		g = vec4(u, q, o.z, late); shut = cl; wp = q2;
		lim = CUSTOM2.xy; px = CUSTOM2.z; sd = CUSTOM1.z;
	} else if (k0.x < 4.5) { // ribbon:''')
# --- colour
s=once(s,'	if (k0.x < 0.75) { // look 5','''	if (k0.x < 0.4) { // looks 6 + 7: e = how deep inside the flame (0 = its edge)
		bool near = g.z >= 0.0 && wp.x > lim.x && wp.x < lim.y;
		if (near != FRONT) discard;
		float back = smoothstep(0.30, -0.45, g.z);
		float e; float e2; float hot; float ha; // e2 = the darker row of flames behind
		if (k0.x < 0.25) {
			float u = g.x; float s0 = floor(sd * 40.0) + k0.y * 5.0;
			float th = u * 4.6 + g.y * mix(0.66, 0.50, u); // the angle round the cone: flames stand straight up on it
			float y = -g.y; // 0 = middle of the hot band, up
			float room = smoothstep(0.0, 0.16, u) * mix(1.0, 0.45, u);
			float low = -0.72 * mix(1.0, 0.55, u) + (vn(vec2(th * 2.2 + t * 3.0, s0)) - 0.5) * 0.5;
			float a1 = lick(th * 0.95 + t * 2.0 + s0, max(y, 0.0), s0, 0.16) * 2.5 * room + 0.10;
			float a2 = lick(th * 1.25 + t * 3.0 + s0 * 1.7 + 0.4, max(y, 0.0), s0 + 11.0, 0.10) * 3.0 * room - 0.05;
			float ends = min((u - 0.02) * 14.0 + (vn(vec2(g.y * 2.0, s0)) - 0.5), (1.0 - u) * 9.0);
			e = min(min((a1 - y) * 0.75, (y - low) * 1.5), ends);
			e2 = min(min((a2 - y) * 0.75, (y - low) * 1.5), ends);
			float edge = (1.0 - smoothstep(0.0, 0.34, abs(g.z))) * 0.42; // seen from its edge: no wire along the side of the cone
			e -= edge; e2 -= edge * 1.6;
			hot = min(e, 1.0) * 0.62 + smoothstep(1.5, -0.2, y) * 0.34 + (1.0 - u) * 0.10 - 0.06;
			ha = smoothstep(-0.8, 0.0, max(e, e2)) * smoothstep(-2.7, -1.7, g.y) * smoothstep(1.15, 0.8, g.y) * 0.26;
		} else {
			float q = g.y; float s0 = floor(sd * 40.0) + k0.y * 5.0;
			float room = smoothstep(0.03, 0.30, g.x) * smoothstep(1.0, 0.82, g.x) * mix(1.12, 0.50, g.x); // lower towards the point: the cone stays a cone
			float low = -0.95 + (vn(vec2(g.x * 9.0 - t * 5.0, s0)) - 0.5) * 0.5;
			float y = max(q, 0.0) / 3.0;
			float a1 = lick(g.x * 5.0 + t * 2.4 + s0, y, s0, 0.10) * 6.4 * room + 0.75;
			float a2 = lick(g.x * 6.6 + t * 3.4 + s0 * 1.7 + 0.4, y, s0 + 11.0, 0.06) * 7.0 * room + 0.4;
			e = min((a1 - q) * 0.38, (q - low) * 0.9);
			e2 = min((a2 - q) * 0.38, (q - low) * 0.9);
			hot = min(e, 1.0) * 0.55 + smoothstep(3.6, 0.2, q) * 0.42 - 0.06;
			ha = smoothstep(-0.8, 0.0, max(e, e2)) * smoothstep(-1.6, -0.9, q) * smoothstep(7.0, 5.0, q) * room * 0.26;
		}
		float aa = clamp(fwidth(e), 0.02, 0.12);
		float first = smoothstep(0.0, aa, e);
		float body = max(first, smoothstep(0.0, aa, e2));
		hot = mix(min(e2 * 0.30 + 0.02, 0.30), hot, first);
		hot += shut * 0.08 - back * 0.24 + 0.35 * smoothstep(-0.04, 0.0, g.w);
		ha *= (1.0 - body) * (1.0 - 0.5 * back);
		if (g.w > 0.0) {
			float gone = g.w / 0.12;
			body *= step(gone, hash(floor(wp / (px * 3.0)) + sd));
			ha *= max(1.0 - gone, 0.0);
		}
		c = fire(hot) * body * (1.0 - 0.15 * back) * (1.0 + 0.40 * smoothstep(0.75, 1.0, hot)) + vec3(1.0, 0.32, 0.05) * ha;
		al = body * 0.98 + ha * 0.20;
	} else if (k0.x < 0.75) { // look 5''')
# --- mesh + squares
s=once(s,'	if pick == 5: #','	if pick >= 5: #')
s=once(s,'	if m == 5: # = cone() at t = 0, closed','''	if m == 6: # = sheet() at t = 0, closed (without the belly)
		var v := u * (1.0 - 0.14 * (i % 3))
		var ra := hw * 0.80 * pow(maxf(1.0 - 0.97 * v, 0.0), 0.72)
		var a := ph + v * 4.6 - PRE * 8.0 - 2.0
		return [ra * sin(a), v * minf(tall * 2.75, 5.8) - cos(a) * ra * 0.22, cos(a), v]
	if m == 5 or m == 7: # = cone() at t = 0, closed''')
s=once(s,'	var seg := 96 if m == 5 else SEG','	var seg: int = {5: 96, 7: 160}.get(m, SEG)')
s=once(s,'''		for k in seg:
			rib.append([foot, Color(m if m != 5 else CONE, i, float(k) / seg, float(k + 1) / seg), Color(hw, tall, sd, many), Color(lo, hi, px, 0), Color(1, 1, 1, 1)])''','''		for k in seg:
			for r in (ROWS if m == 6 else 1):
				rib.append([foot, Color(CODE.get(m, m), i, float(k) / seg, float(k + 1) / seg), Color(hw, tall, sd, many), Color(lo, hi, px, r), Color(1, 1, 1, 1)])''')
s=once(s,'	if m == 5: rib.push_front','	if m >= 5: rib.push_front')
s=once(s,'	for i in [0, 9, 14, 6, 10, 11][m]:','	for i in [0, 9, 14, 6, 10, 11, 11, 11][m]:')
s=once(s,'if m == 1 or m == 2 or m == 5: a =','if m == 1 or m == 2 or m >= 5: a =')
s=once(s,'/ [0, 9, 14, 1, 1, 11][m]','/ [0, 9, 14, 1, 1, 11, 11, 11][m]')
s=once(s,'	for i in [0, 170, 190, 230, 170, 230][m]:','	for i in [0, 170, 190, 230, 170, 230, 230, 230][m]:')
s=once(s,'s.randf_range(0.10, 0.97), hw, tall, sd)\n','s.randf_range(0.10, 0.97), hw, tall, sd if m != 6 else sd + s.randf_range(-0.09, 0.09))\n')
s=once(s,'			5: # the whole','			5, 6, 7: # the whole')
s=once(s,'[0.0, 1.10, 1.25, 0.95, 1.0, 1.15][m]','[0.0, 1.10, 1.25, 0.95, 1.0, 1.15, 1.15, 1.15][m]')
wr('g/scripts/ui/afx_swirl.gd',s)
d=rd('bak-411zn-demo.gd'); d=once(d,'	SWIRL.pick = 5\n','	SWIRL.pick = 6\n'); wr('g/scripts/fx411_demo.gd',d)
