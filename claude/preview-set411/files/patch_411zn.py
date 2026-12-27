# set 411zn: bak-411zm/afx_swirl.gd + bak-411zm-demo.gd -> g: look 5 = the pointed cone of F2, ribbons shaded as round bodies,
# only pixel sparks along the way of the runner. Looks 0-4 stay as they were.
import shutil
rd=lambda p:open(p,encoding='utf-8',newline='').read().replace('\r\n','\n')
def wr(p,s): open(p,'w',encoding='utf-8',newline='').write(s)
def once(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:90]); return s.replace(a,b)
s=rd('bak-411zm/afx_swirl.gd')
s=once(s,'"4 ห่วงไฟรัดทีละวง"]','"4 ห่วงไฟรัดทีละวง", "5 กรวยไฟแหลม"]')
s=once(s,'const MANY := [0, 3, 6, 4, 6] # ribbons','const MANY := [0, 3, 6, 4, 6, 5] # ribbons\nconst CONE := 0.5 # look 5 in the mesh data (5.0 there = the way of the runner)')
s=once(s,'varying float shut; //','varying vec2 axv; // look 5: the way across the ribbon on the screen\nvarying float shut; //')
s=once(s,'void vertex() {\n	k0 = CUSTOM0; vis_all();','''vec3 tones5(float h) { // look 5: as above, with a dark side
	vec3 c = mix(vec3(0.34, 0.02, 0.02), vec3(0.74, 0.09, 0.02), smoothstep(0.02, 0.20, h));
	c = mix(c, vec3(1.0, 0.36, 0.03), smoothstep(0.18, 0.40, h));
	c = mix(c, vec3(1.0, 0.70, 0.13), smoothstep(0.42, 0.66, h));
	return mix(c, vec3(1.0, 0.97, 0.80), smoothstep(0.72, 0.98, h));
}
void vertex() {
	k0 = CUSTOM0; vis_all();''')
s=once(s,'// out: x, y (from the foot), side, half width\n','''// look 5, F2's cone: wide at the foot, a point 3 bodies up. x, y, side, v (0 foot .. 1 point). = at() m == 5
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
''')
s=once(s,'	if (m < 1.5) {\n','''	if (m < 0.75) {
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
''')
s=once(s,'(m > 2.5 ? 0.0 : 0.6 * b)','((m > 2.5 || m < 0.75) ? 0.0 : 0.6 * b)')
s=once(s,'	return vec4(x, y, side, w * (0.78 + 0.22 * side));','	return vec4(x, y, side, w * (m < 0.75 ? 1.0 : 0.78 + 0.22 * side));')
s=once(s,'px = 0.04; sd = 0.0; wp = vec2(0.0);','px = 0.04; sd = 0.0; wp = vec2(0.0); axv = vec2(0.0, 1.0);')
s=once(s,'shut = cl; wp = q;\n','shut = cl; wp = q; axv = ax;\n')
s=once(s,'		g = vec4(c2 * 2.0, 0.0, 0.0); sd = k0.y;\n','		if (k0.x > 13.5) p += up_v * c2.y * (CUSTOM1.w - CUSTOM1.z) * 2.0; // 14 = the light inside the cone: half height in w\n		g = vec4(c2 * 2.0, 0.0, 0.0); sd = k0.y;\n')
s=once(s,'	if (k0.x < 5.5) {\n		bool near','''	if (k0.x < 0.75) { // look 5: the ribbon as a round body, lit from above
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
		bool near''')
s=once(s,'	} else { // the ball the ribbons are pressed into\n','''	} else if (k0.x > 13.5) { // look 5: warm light inside the cone, behind the creature
		float k = smoothstep(-0.30, -0.10, t) * (1.0 - smoothstep(0.0, 0.10, t)) * (0.75 + 0.45 * smoothstep(-0.12, 0.0, t));
		float ha = max(exp(-dot(g.xy, g.xy) * 1.5) - 0.0025, 0.0) * smoothstep(2.0, 1.6, abs(g.x)) * smoothstep(2.0, 1.6, abs(g.y)) * k;
		c = vec3(1.0, 0.36, 0.07) * ha * 0.62 + vec3(1.0, 0.80, 0.42) * ha * ha * 0.45; al = ha * 0.22;
	} else { // the ball the ribbons are pressed into
''')
# --- the way of the runner: look 5 = sparks only, born where the runner passes
s=once(s,'	var out := []\n	for i in 3:\n		for k in 40:\n','''	if pick == 5: # owner 411zn: no ribbons on the way, only pixel sparks
		var sp := []
		for i in 95:
			var q := (i + s.randf()) / 95.0
			var up_ := s.randf() < 0.30 # some float up with the heat, most hop and fall
			_square(sp, foot + to * q, Vector2(s.randf_range(-0.12, 0.12), s.randf_range(0.02, 0.42)), Vector2(s.randf_range(-0.8, 0.8), s.randf_range(0.6, 2.6)), px, [1, 1, 1, 2, 2, 3][s.randi_range(0, 5)], -0.31 + 0.22 * q + s.randf_range(0.0, 0.06), s.randf_range(0.26, 0.62), 3.2, -0.8 if up_ else 7.0, s.randf_range(-0.05, 0.03), s.randf())
		return [["xu9", sp]]
	var out := []
	for i in 3:
		for k in 40:
''')
# --- at()
s=once(s,'	return [0.0, tall * 0.52, 0.0, u]\n','''	if m == 5: # = cone() at t = 0, closed
		var v := 1.0 - 0.17 * (i % 3) - (1.0 - u) * 1.02
		var ra := hw * 0.74 * pow(maxf(1.0 - 0.96 * v, 0.0), 0.80)
		var a := ph + v * 6.0 - PRE * 9.0 - 2.2
		return [ra * sin(a), v * minf(tall * 2.75, 5.8) - cos(a) * ra * 0.22, cos(a), v]
	return [0.0, tall * 0.52, 0.0, u]
''')
# --- the mesh
s=once(s,'		for k in SEG:\n','		for k in seg:\n')
s=once(s,'	var rib := []\n','	var rib := []\n	var seg := 96 if m == 5 else SEG # broad bent ribbons show a saw edge inside with 30\n')
s=once(s,'Color(m, i, float(k) / SEG, float(k + 1) / SEG)','Color(m, i, float(k) / seg, float(k + 1) / seg)')
s=once(s,'rib.append([foot, Color(m, i,','rib.append([foot, Color(m if m != 5 else CONE, i,')
s=once(s,'	var front := rib.duplicate()\n','	var front := rib.duplicate()\n	if m == 5: rib.push_front([foot, Color(14, sd, 0, 0), Color(0, tall * 0.95, hw * 1.05, tall * 1.45), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])\n')
s=once(s,'	for i in [0, 9, 14, 6, 10][m]:','	for i in [0, 9, 14, 6, 10, 11][m]:')
s=once(s,'if m == 1 or m == 2: a = -0.3 + (PI + 0.6) * (i + s.randf_range(0.2, 0.8)) / [0, 9, 14][m]','if m == 1 or m == 2 or m == 5: a = -0.3 + (PI + 0.6) * (i + s.randf_range(0.2, 0.8)) / [0, 9, 14, 1, 1, 11][m]')
s=once(s,'	for i in [0, 170, 190, 230, 170][m]:','	for i in [0, 170, 190, 230, 170, 230][m]:')
s=once(s,'			4: # each ring flies','''			5: # the whole cone flies apart, low squares fast and wide, the point throws its own up
				if float(p[3]) < 0.0: o.y = tall * s.randf_range(0.02, 0.5)
				born = maxf(float(p[3]), 0.0) * 0.06 + s.randf_range(0.0, 0.04)
				v = (o - Vector2(0, tall * lerpf(0.35, 1.5, clampf(p[3], 0.0, 1.0)))).normalized().rotated(s.randf_range(-0.6, 0.6)) * speed + Vector2(signf(p[0]) * 0.8, 1.2)
				if s.randf() < 0.20: weight = -1.2
			4: # each ring flies''')
s=once(s,'[0.0, 1.10, 1.25, 0.95, 1.0][m] * hw','[0.0, 1.10, 1.25, 0.95, 1.0, 1.15][m] * hw')
wr('g/scripts/ui/afx_swirl.gd',s); shutil.copy('g/scripts/ui/afx_swirl.gd','afx_swirl.src.gd')
d=rd('bak-411zm-demo.gd'); d=once(d,'	SWIRL.pick = 1\n','	SWIRL.pick = 5\n'); wr('g/scripts/fx411_demo.gd',d)
z=rd('zmsheet.py')
if 'แบบ 5' not in z: wr('zmsheet.py',once(z,"'แบบ 4 ห่วงไฟรัดทีละวง']","'แบบ 4 ห่วงไฟรัดทีละวง','แบบ 5 กรวยไฟแหลม']"))
print('ok')
