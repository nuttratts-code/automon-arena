# set 411zzq BUILD (owner 28 Dec: H1 big slash + burst, I1 white + soft dark shade, K1 sizes 0.7 / 1 / 1.4, B1 the number 0.1 s later). Changes 4 files only.
# python -I zzq_build.py <folder with the 4 untouched files> <scripts/ui folder to write>
import sys, pathlib
SRC, OUT = map(pathlib.Path, sys.argv[1:3])
def patch(name, subs):
    s = (SRC / name).read_text(encoding='utf-8')
    for a, b in subs:
        assert s.count(a) == 1, (name, s.count(a), a)
        s = s.replace(a, b)
    (OUT / name).write_text(s, encoding='utf-8', newline='\n')

KINDS = '''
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
'''.strip('\n') + '\n'
mark = '\telse if (kind == 11) { // 411zi: shaft of light from above'
patch('afx_buf.gd', [(mark, KINDS + mark)])

hit = (SRC / 'afx_hit.gd').read_text(encoding='utf-8')
old = hit[hit.index('static func _slash('):]
patch('afx_hit.gd', [
    (old, '''static func _slash(fx: Node3D, f: Dictionary, v: Dictionary, h: float, nth: int) -> void: # 411zzq (owner H1 I1): one big slash that reaches past the body + a burst at the hit point
	var at: Vector3 = BUF.stands(v) + fx._to_cam() * 0.5 # where it stands now: it may lean forward for its own attack
	var to: float = f["way"] # the way the blow goes
	var mid: Vector2 = f["mid"]
	var step: int = f["step"]
	var size: float = clampf((float(f["tall"]) + float(f["wide"])) * 0.5, 0.9, 1.9) * SCALE[step]
	var k := nth + int(f["nth"])
	var up := -1.0 if k % 2 == 1 else 1.0
	var turn: float = TURN[k % TURN.size()] * to
	var c: Vector3 = at + Vector3.RIGHT * mid.x + fx._up() * (mid.y + float(f["tall"]) * 0.03)
	var o := {"col": Color(0.66, 0.76, 1.0), "deep": Color(0.22, 0.24, 0.46), "h": h, "seed": int(f["seed"]) + nth * 97, "way": to}
	BUF.card(fx, 14, false, 122, Vector2.ONE * size * 1.90, c, o.merged({"turn": turn, "flip": up}))
	BUF.card(fx, 16, false, 123, Vector2.ONE * size * 1.20, c, o.merged({"turn": float(int(f["seed"]) % 6), "sink": 6.0}))
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 7 + nth * 97
	for i in BITS[step]: # squares thrown the way of the blow
		var an := r.randf_range(-0.9, 1.2)
		var go: float = r.randf_range(3.0, 6.2) * SCALE[step]
		var born := r.randf_range(0.002, 0.030)
		var stays := r.randf_range(0.20, 0.33)
		var sz: float = minf(float(f["px"]), 0.05) * float([2, 2, 3, 3, 4][r.randi_range(0, 4)])
		var t := h - born
		if t < 0.0 or t > stays: continue
		var q := t / stays
		var p := mid + Vector2(cos(an) * to, sin(an)) * go * t * (1.0 - t)
		fx._disc(2, at + Vector3.RIGHT * p.x + fx._up() * p.y, sz * 0.5, Color.WHITE.lerp(o["col"], smoothstep(0.1, 0.5, q)).lerp(o["deep"], smoothstep(0.6, 1.0, q)))
'''),
    ('three thin scratches go through the body (411zzk; before: one blade of light),', 'one big slash + a burst at the hit point (411zzq; before: three thin scratches),'),
    ('# several hits = three scratches after three scratches while', '# several hits = one slash after another while'),
    ('const LAST := 0.26   # s one slash lives\n', '''const LAST := 0.35   # s one slash lives
const SCALE: Array[float] = [0.70, 1.0, 1.40] # 411zzq (owner D1 K1): small, middle, big = the size steps of its number (battle_view.gd _num_size)
const BITS: Array[int] = [6, 9, 13]           # squares that fly out
'''),
])
patch('attack_fx.gd', [
    ('run: bool = true, back: bool = false) -> void:\n	var most := 1', 'run: bool = true, back: bool = false, steps: Dictionary = {}) -> void: # steps (411zzq) = target -> 0 small, 1 middle, 2 big\n	var most := 1'),
    ('"way": -1.0 if int(v["side"]) == 0 else 1.0, "run": null}\n		if run and id == main:', '"way": -1.0 if int(v["side"]) == 0 else 1.0, "run": null, "step": int(steps.get(id, 1))}\n		if run and id == main:'),
])
patch('battle_view.gd', [
    ('if not bare.is_empty(): plain.append([int(e["who"]), int(e["target"]), bare])', 'if not bare.is_empty(): plain.append([int(e["who"]), int(e["target"]), bare, _hit_steps(_fx_i - 1, int(e["who"]), "hit")])'),
    ('back[bk] = [int(e["from"]), int(e["to"]), 0]', 'back[bk] = [int(e["from"]), int(e["to"]), 0, _hit_steps(_fx_i - 1, int(e["from"]), "reflect")]'),
    ('afx.plain("battle", p[0], p[1], p[2])\n', 'afx.plain("battle", p[0], p[1], p[2], true, false, p[3])\n'),
    ('{p[1]: p[2]}, false, true)\n', '{p[1]: p[2]}, false, true, p[3])\n'),
    ('# what the attack of event i does:', '''# 411zzq (owner D1): target -> size of the slash = the step of the number it gets (all hits of this attack on it together)
func _hit_steps(i: int, from: int, why: String) -> Dictionary:
	var sum := {}
	var t := float(events[i]["t"])
	var j := i
	while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
	while j < events.size() and float(events[j]["t"]) <= t + 1.0:
		var x: Dictionary = events[j]
		if x["k"] == "dmg" and str(x.get("why")) == why and x.get("from") != null and int(x["from"]) == from:
			sum[int(x["to"])] = float(sum.get(int(x["to"]), 0.0)) + float(x["amount"])
		j += 1
	for id in sum: sum[id] = clampi(_num_size(id, sum[id], why) - 3, 0, 2)
	return sum

# what the attack of event i does:'''),
    ('func _num(id: int, amount: float, why: String) -> void:', 'func _num(id: int, amount: float, why: String, wait: float = 0.0) -> void:'),
    ('fmt(amount), why, _num_size(id, amount, why))\n	if not', 'fmt(amount), why, _num_size(id, amount, why), wait)\n	if not'),
    ('var _climbed := {}\n', '''const LATER := 0.10 # 411zzq (owner B1): the number of a plain hit (and of a reflect, the same picture) comes this much after the hit, so the slash is seen first
var _climbed := {}
'''),
    ('	var all: Array[float] = []\n	var j := clampi(idx, 0, events.size() - 1)\n', '	var all: Array[float] = []\n	var wait := LATER\n	var j := clampi(idx, 0, events.size() - 1)\n'),
    ('and float(x["amount"]) > 0.0: all.append(float(x["amount"]))\n', '''and float(x["amount"]) > 0.0: all.append(float(x["amount"]))
		if why == "hit" and (x["k"] == "burn" or x["k"] == "shock") and x.get("from") != null and int(x["from"]) == int(e["from"]) and int(x["to"]) == int(e["to"]): wait = 0.0 # a big strike: as before
'''),
    ('		_num(int(e["to"]), float(e["amount"]), why)\n		return\n	_climbed[key] = t\n	_climb(int(e["to"]), all, why)', '		_num(int(e["to"]), float(e["amount"]), why, wait)\n		return\n	_climbed[key] = t\n	_climb(int(e["to"]), all, why, wait)'),
    ('func _climb(id: int, all: Array[float], why: String = "hit") -> void:', 'func _climb(id: int, all: Array[float], why: String = "hit", wait: float = 0.0) -> void:'),
    ('	_num(id, sum, why)\n', '	_num(id, sum, why, wait)\n'),
])
patch('dmg_num.gd', [
    ('why: String, k: int) -> void: # k = px per dot at 1061 px screen height', 'why: String, k: int, wait: float = 0.0) -> void: # k = px per dot at 1061 px screen height, wait (411zzq) = s until it is seen'),
    ('return float(f["age"]) < APART)', 'return float(f["age"]) + float(f["wait"]) < APART)'),
    ('"t": -late, "age": 0.0,', '"t": -late - wait, "wait": wait, "age": 0.0,'),
    ('	grow(live[-1], k)\n	_step(0.0)', '	grow(live[-1], k)\n	live[-1]["age"] = -wait # it starts to climb when it is seen: the same place as without a wait\n	_step(0.0)'),
])
print('built into', OUT)
