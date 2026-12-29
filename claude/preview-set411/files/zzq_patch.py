# set 411zzq: plain hit, 3 shapes x 2 colours for STILLS. Reads <copy>/../bak-start, writes <copy>/scripts. Run again as often as needed.
# python -I zzq_patch.py D:/GitHub/automon-scratch/s411zzq      (never s339zzf)
import sys, pathlib
S = pathlib.Path(sys.argv[1])
assert 's339' not in str(S), 'copy only'
SRC, OUT = S / 'bak-start' / 'ui', S / 'g' / 'scripts' / 'ui'

# --- shader: kind 14 = one big slash, 15 = three thick scratches, 16 = burst. front 0 = C1 (white + soft dark shade), 1 = C2 (white + red edge)
KINDS = '''
	else if (kind >= 14 && kind <= 16) { // 411zzq
		bool red = front > 0.5;
		vec3 edge = red ? vec3(0.93, 0.10, 0.08) : vec3(0.66, 0.76, 1.0);
		vec3 dusk = red ? vec3(0.30, 0.01, 0.02) : vec3(0.07, 0.06, 0.16);
		float dim = red ? 0.42 : 0.74; // strength of the shade behind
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
				float in_ = step(from, u) * step(u, len);
				float one = (1.0 - smoothstep(wd * 0.75, wd + 0.006, abs(v))) * in_;
				cover = max(cover, one);
				white = max(white, one * (red ? 1.0 - smoothstep(0.34, 0.74, abs(v) / max(wd, 0.001)) : 1.0 - 0.75 * k * smoothstep(0.04, 0.2, h)));
				shade = max(shade, exp(-pow(max(abs(v) - wd, 0.0) / 0.060, 2.0)) * smoothstep(from - 0.06, from + 0.08, u) * smoothstep(len + 0.08, len - 0.10, u));
			}
			float core = 0.21 * go * (1.0 - smoothstep(0.045, 0.17, h));
			float rough = core * (1.0 + 0.75 * (vn(vec2(an * 2.6 + seed, 3.0)) - 0.5));
			float cc = 1.0 - smoothstep(rough - 0.012, rough + 0.004, r);
			cover = max(cover, cc); white = max(white, red ? cc * (1.0 - smoothstep(rough * 0.72, rough * 0.92, r)) : cc);
			shade = max(shade, step(0.01, core) * exp(-pow(max(r - rough, 0.0) / 0.07, 2.0)));
		} else {
			p = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * p; p.y *= flip; p.x *= way;
			vec2 dir = normalize(kind == 14 ? vec2(0.86, -0.74) : vec2(0.62, -1.0)); vec2 s = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
			int n = kind == 14 ? 1 : 3;
			for (int i = 0; i < n; i++) {
				float k = float(i) - 1.0; float t = h - (kind == 14 ? 0.0 : float(i) * 0.012);
				float half_ = kind == 14 ? 0.95 : (k == 0.0 ? 0.95 : 0.80);
				float x = (s.x + (kind == 14 ? 0.0 : 0.10 * k)) / half_; float q = (x + 1.0) * 0.5; float qc = clamp(q, 0.0, 1.0);
				float bow = kind == 14 ? 0.30 : 0.13;
				float y = s.y - bow * ((kind == 14 ? 0.36 : 0.62) - x * x) - (kind == 14 ? 0.0 : k * 0.34 * mix(0.72, 1.16, qc));
				float head = smoothstep(0.0, 0.045, t) * 1.03; float tail = smoothstep(0.12, 0.35, t) * 1.0;
				float inq = step(tail, q) * step(q, head) * step(0.0, t) * step(0.0, q) * step(q, 1.0);
				float prof = pow(qc, 0.80) * pow(1.0 - qc, 0.48) / 0.437;
				float thin = 1.0 - 0.62 * smoothstep(0.11, 0.33, t);
				float w = (kind == 14 ? 0.132 : 0.082) * prof * thin * (head > 1.0 ? 1.0 : smoothstep(0.0, 0.34, head - q)) * mix(1.0, smoothstep(0.0, 0.26, q - tail), step(0.001, tail));
				float rag = (vn(vec2(q * 11.0 + seed + float(i) * 7.0, y * 34.0)) - 0.5) * (0.35 + 1.6 * smoothstep(0.10, 0.30, t)) * mix(1.0, 0.25, qc);
				float lo = kind == 14 ? w * 0.72 : w; // the inner side of the big one is cut a little: a blade, no leaf
				float d = (y > 0.0 ? y / max(w, 0.001) : -y / max(lo, 0.001)) + max(rag, 0.0) * 0.9;
				float one = (1.0 - smoothstep(0.88, 1.0 + 0.012 / max(w, 0.012), d)) * inq;
				float bits = smoothstep(0.14, 0.36, t) * 1.05; one *= smoothstep(bits - 0.10, bits + 0.10, vn(vec2(q * 16.0 + seed, y * 26.0 + 5.0)) * 0.6 + 0.45);
				cover = max(cover, one);
				float hot = red ? 1.0 - smoothstep(0.42, 0.72, d) : 1.0 - smoothstep(-0.10, 0.75, -y / max(w, 0.001) + 0.55 * (vn(vec2(q * 3.5 + seed, y / max(w, 0.02) * 3.0)) - 0.35));
				white = max(white, one * mix(hot, hot * 0.35, smoothstep(0.16, 0.34, t)));
				float out_ = max(abs(y) - (y > 0.0 ? w : lo), 0.0);
				shade = max(shade, exp(-pow(out_ / (kind == 14 ? 0.082 : 0.056), 2.0)) * inq * pow(clamp(prof, 0.0, 1.0), 0.45) * smoothstep(tail, tail + 0.12, q) * thin);
			}
		}
		vec3 late = mix(edge, deep, smoothstep(0.16, 0.34, h));
		c = mix(late, vec3(1.0), clamp(white, 0.0, 1.0)) * cover; a = cover;
		float sh = shade * dim * (1.0 - smoothstep(0.18, 0.34, h)); c += dusk * sh * (1.0 - a); a = a + sh * (1.0 - a);
	}
'''
buf = (SRC / 'afx_buf.gd').read_text(encoding='utf-8')
mark = '\telse if (kind == 11) { // 411zi: shaft of light from above'
assert buf.count(mark) == 1
buf = buf.replace(mark, KINDS.strip('\n') + '\n' + mark)
(OUT / 'afx_buf.gd').write_text(buf, encoding='utf-8', newline='\n')

hit = (SRC / 'afx_hit.gd').read_text(encoding='utf-8')
def sub(a, b):
    global hit
    assert hit.count(a) == 1, a
    hit = hit.replace(a, b)
sub('const LEAST := 0.16', '''static var LOOK := 0     # 411zzq STILLS: 0 = today, 1 = big slash + burst, 2 = three thick scratches, 3 = burst only
static var RED := false  # false = C1 white + soft dark shade, true = C2 white + red edge
static var STEP := 1     # size: 0 small, 1 middle, 2 big hit
const SCALE: Array[float] = [0.80, 1.0, 1.24]
const NEW := 0.35        # s one hit of the new looks lives
const LEAST := 0.16''')
sub('maxf(LAST, LEAST * float(f["rate"]))\n', 'maxf(NEW, LEAST * float(f["rate"]))\n')
sub('if a >= 0.0 and a < LAST: _slash(fx, f, v, a, i)', '''if LOOK == 0:
			if a >= 0.0 and a < LAST: _slash(fx, f, v, a, i)
		elif a >= 0.0 and a < NEW: _new(fx, f, v, a, i)''')
hit = hit.rstrip('\n') + '''

static func _new(fx: Node3D, f: Dictionary, v: Dictionary, h: float, nth: int) -> void: # 411zzq
	var at: Vector3 = BUF.stands(v) + fx._to_cam() * 0.5 # where it stands now: it may lean forward for its own attack
	var to: float = f["way"]
	var mid: Vector2 = f["mid"]
	var size: float = clampf((float(f["tall"]) + float(f["wide"])) * 0.5, 0.9, 1.9) * SCALE[STEP]
	var k := nth + int(f["nth"])
	var up := -1.0 if k % 2 == 1 else 1.0
	var turn: float = TURN[k % TURN.size()] * to
	var c: Vector3 = at + Vector3.RIGHT * mid.x + fx._up() * (mid.y + float(f["tall"]) * 0.03)
	var side := Color(0.93, 0.10, 0.08) if RED else Color(0.66, 0.76, 1.0)
	var deep := Color(0.36, 0.02, 0.03) if RED else Color(0.22, 0.24, 0.46)
	var o := {"col": side, "deep": deep, "h": h, "seed": int(f["seed"]) + nth * 97, "way": to, "front": 1.0 if RED else 0.0}
	if LOOK == 1: BUF.card(fx, 14, false, 122, Vector2.ONE * size * 1.90, c, o.merged({"turn": turn, "flip": up}))
	if LOOK == 2: BUF.card(fx, 15, false, 122, Vector2.ONE * size * 1.80, c, o.merged({"turn": turn, "flip": up}))
	if LOOK != 2: BUF.card(fx, 16, false, 123, Vector2.ONE * size * (1.20 if LOOK == 1 else 1.66), c, o.merged({"turn": float(int(f["seed"]) % 6), "sink": 6.0 if LOOK == 1 else 8.0}))
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 7 + nth * 97
	for i in int([6, 9, 13][STEP]):
		var an := r.randf_range(-0.9, 1.2) if LOOK != 3 else r.randf_range(-PI, PI)
		var go: float = r.randf_range(3.0, 6.2) * SCALE[STEP]
		var born := r.randf_range(0.002, 0.030)
		var stays := r.randf_range(0.20, 0.33)
		var sz: float = minf(float(f["px"]), 0.05) * float([2, 2, 3, 3, 4][r.randi_range(0, 4)])
		var t := h - born
		if t < 0.0 or t > stays: continue
		var q := t / stays
		var p := mid + Vector2(cos(an) * to, sin(an)) * go * t * (1.0 - t)
		fx._disc(2, at + Vector3.RIGHT * p.x + fx._up() * p.y, sz * 0.5, Color.WHITE.lerp(side, smoothstep(0.1, 0.5, q)).lerp(deep, smoothstep(0.6, 1.0, q)))
'''
(OUT / 'afx_hit.gd').write_text(hit, encoding='utf-8', newline='\n')
print('patched', OUT)
