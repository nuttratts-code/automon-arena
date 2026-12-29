# patch_411zq.py <from> <to> : look 8 of patch_411zp.py alone (the owner's pick): fire form 3 round from the start, turns ONE way, pulls tight into a ball the size of the target, bursts
import sys
s=open(sys.argv[1],encoding='utf-8',newline='').read(); crlf='\r\n' in s; s=s.replace('\r\n','\n')
def once(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:80]); s=s.replace(a,b)
once('"7 ริ้วมีเปลวงอก"]','"7 ริ้วมีเปลวงอก", "8 วงไฟรัดเป็นลูก"]')
once('6, 5, 4, 5] # ribbons','6, 5, 4, 5, 5] # ribbons')
once('varying float shut;','varying vec2 ll; // look 8: rad behind the head of its flame · how high on the ball (rad)\nvarying float shut;')
ORB='''
// look 8 (set 411zq). bits: 8 = attack from the right (turns the other way)
float bit(float b, float n) { return step(0.5, mod(floor(b / n + 0.01), 2.0)); }
float turned(float T) { float x = max(T, 0.0) / 0.36; return 9.4248 * (0.55 * x + 0.45 * x * x); } // 1.5 turns to the hit, always forward, faster and faster
float tight(float T) { return smoothstep(-0.25, -0.05, T - 0.36); }
float heart_y(float R, float R1, float tall, float c) { return mix(max(tall * 0.52, R * 0.80), max(tall * 0.52, R1 * 0.88), c); }
// u tail .. head, q across (up = the tongues). x, y, near (1 = towards us, -1 = far). l = rad behind the head, height on the ball
vec3 orb(float i, float n, float u, float q, float R1, float tall, float s, float b, out vec2 l) {
	float T = t + 0.36; float c = tight(T); float up = max(q, 0.0);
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
'''
i=s.index('// out: x, y (from the foot), side, half width'); s=s[:i]+ORB.lstrip('\n')+s[i:]
once('axv = vec2(0.0, 1.0);\n	if (k0.x < 0.25)','''axv = vec2(0.0, 1.0); ll = vec2(0.0);
	if (k0.x > 39.5) { // the ball itself: 40 + bits | radius · height · seed
		float r = CUSTOM1.x * 1.8;
		p += R * c2.x * r + up_v * (heart_y(CUSTOM1.x, CUSTOM1.x, CUSTOM1.y, 1.0) + c2.y * r);
		g = vec4(c2 * 1.8, 1.0, t); sd = CUSTOM1.z;
	} else if (k0.x > 19.5) { // 20 + bits | radius · body · seed · how many | room left · right · pixel · row
		float u = mix(k0.z, k0.w, UV.x);
		float q = mix(-1.3, 3.9, (CUSTOM2.w + UV.y) / 9.0);
		vec3 o = orb(k0.y, CUSTOM1.w, u, q, CUSTOM1.x, CUSTOM1.y, CUSTOM1.z, k0.x - 20.0, ll);
		p += R * o.x + up_v * o.y;
		g = vec4(u, q, o.z, t); shut = tight(t + 0.36); wp = o.xy;
		lim = CUSTOM2.xy; px = CUSTOM2.z; sd = CUSTOM1.z;
	} else if (k0.x < 0.25)''')
once('	if (k0.x < 0.4) { // looks 6 + 7: e = how deep','''	if (k0.x > 39.5) { // the ball: a hot heart, a dark red rim, its skin turns with the flames. No light from above
		float b = k0.x - 40.0; float dir = 1.0 - 2.0 * bit(b, 8.0);
		float k = smoothstep(-0.19, -0.07, t);
		vec2 q = vec2(g.x * dir, g.y) / mix(0.45, 0.94, k);
		float an = atan(q.y, q.x); float r = length(q);
		r *= 1.0 - 0.13 * (vn(vec2(an * 2.6 + t * 20.0, sd * 9.0)) - 0.35);
		float z = sqrt(max(1.0 - r * r, 0.0));
		float lon = atan(q.x, z + 0.001) - turned(t + 0.36); float lat = asin(clamp(q.y, -1.0, 1.0));
		float n = vn(vec2(lon * 1.5 + lat * 1.3, lat * 3.4 + sd * 7.0)) * 0.65 + vn(vec2(lon * 3.2 + lat * 2.0, lat * 7.0 + sd * 3.0)) * 0.35;
		float body = smoothstep(0.0, 0.05, 1.0 - r);
		float heat = 0.06 + 0.70 * z * z + (n - 0.5) * 0.85 * (0.35 + 0.65 * z) + 0.45 * smoothstep(-0.03, 0.0, t);
		float ha = max(exp(-r * r * 1.5) - 0.03, 0.0) * (1.0 - body) * 0.75 * smoothstep(1.8, 1.4, max(abs(g.x), abs(g.y)));
		float on = smoothstep(-0.19, -0.12, t) * (1.0 - smoothstep(0.0, 0.05, t));
		c = (fire(heat) * body * (1.0 + 0.40 * smoothstep(0.75, 1.0, heat)) + vec3(1.0, 0.34, 0.06) * ha) * on; al = (body + ha * 0.25) * on;
	} else if (k0.x > 19.5) { // the flames round it: e = how deep inside the flame, tones as looks 6 + 7
		bool near = g.z >= 0.0 && wp.x > lim.x && wp.x < lim.y;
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
	} else if (k0.x < 0.4) { // looks 6 + 7: e = how deep''')
once('	var many: int = MANY[m]\n	var rib := []\n','''	var many: int = MANY[m]
	var rib := []
	var ball := clampf(maxf(tall, float(f["wide"])) * 0.62, 0.72, 1.25) # look 8
	var bits := 0.0
	if m >= 8:
		var right: bool = (f["run"]["to"] as Vector3).x > 0.0 if f["run"] != null else int(fx.stage.unit(f["g"], f["to"])["side"]) == 1
		bits = 0.0 if right else 8.0
''')
once('	for i in many:\n		for k in seg:\n','''	if m >= 8:
		for i in many:
			for k in 36:
				for r in ROWS:
					rib.append([foot, Color(20.0 + bits, i, k / 36.0, (k + 1) / 36.0), Color(ball, tall, sd, many), Color(lo, hi, px, r), Color(1, 1, 1, 1)])
	else: for i in many:
		for k in seg:
''')
once('	var heart := Vector2(0, tall * 0.52)\n','''	var heart := Vector2(0, tall * 0.52)
	if m >= 8:
		heart.y = maxf(heart.y, ball * 0.88)
		front.push_front([foot, Color(40.0 + bits, 0, 0, 0), Color(ball, tall, sd, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
''')
once('for i in [0, 9, 14, 6, 10, 11, 11, 11][m]:','for i in [0, 9, 14, 6, 10, 11, 11, 11, 14][m]:')
once('/ [0, 9, 14, 1, 1, 11, 11, 11][m]','/ [0, 9, 14, 1, 1, 11, 11, 11, 14][m]')
once('for i in [0, 170, 190, 230, 170, 230, 230, 230][m]:','for i in [0, 170, 190, 230, 170, 230, 230, 230, 220][m]:')
once('			5, 6, 7: # the whole cone','''			8: # the ball bursts to all sides
				var a := s.randf_range(0.0, TAU)
				o = heart + Vector2.from_angle(a) * ball * sqrt(s.randf_range(0.05, 1.0))
				v = Vector2.from_angle(a + s.randf_range(-0.25, 0.25)) * speed * 1.5 + Vector2(0, 0.9)
				drag = 4.6
				born *= 0.5
				if s.randf() < 0.20: weight = -1.2
			5, 6, 7: # the whole cone''')
once('0.95, 1.0, 1.15, 1.15, 1.15][m]','0.95, 1.0, 1.15, 1.15, 1.15, 1.15][m]')
once('if m >= 5: rib.push_front(','if m >= 5 and m < 8: rib.push_front(')
d=open(sys.argv[3],encoding='utf-8',newline='').read(); assert d.count('SWIRL.pick = 6')==1
open(sys.argv[4],'w',encoding='utf-8',newline='').write(d.replace('SWIRL.pick = 6','SWIRL.pick = 8'))
open(sys.argv[2],'w',encoding='utf-8',newline='').write(s.replace('\n','\r\n') if crlf else s)
