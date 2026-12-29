# set 411zzc: lightning form 1 = pixel tail + pixel burst, form 3 = every line thin, one shape that flickers and breaks up, start 0.90 s before the hit,
# x8 -> x4 no longer starts all skipped strikes at once. bak-411zzb (+ bak-411zzb-demo.gd) -> g, can be run again. Form 2 is not touched.
import re
S = 'D:/GitHub/automon-scratch/s411fx/'
def load(n): return open(S + n, encoding='utf-8', newline='').read().replace('\r\n', '\n')
def save(n, s): open(S + n, 'w', encoding='utf-8', newline='\n').write(s); print('wrote', n)
def rep(s, a, b, n=1):
    assert s.count(a) == n, (s.count(a), a[:90]); return s.replace(a, b)
def func(s, name, new): # one whole static func (up to the next func / comment / const at column 0)
    m = re.search(r'^static func ' + name + r'\(.*?(?=^\S|\Z)', s, re.S | re.M); assert m, name
    return s[:m.start()] + new + s[m.end():]

# ---------------------------------------------------------------- afx_bolt.gd
b = load('bak-411zzb/afx_bolt.gd')
b = b[b.index('\nconst GROW'):]
b = '''extends RefCounted
# set 411zzc (after moving references, timing table = claude/preview-set411/notes.md Round 55). Form 1 = a hollow ball of lightning, thrown from the
# attacker into the target in an arc, a tail of pixel grains behind it; it breaks into pixel grains, no lines. Form 2 = the strike from the sky as before
# 411zza (attack_fx.gd _strike_big). Form 3 = three balls go round the target, thin lightning between them, close in, rest as one ball, then ONE thin bolt.
# A line keeps ONE shape as long as it lives: it flickers, then pieces break out of it and leave grains (before: a new shape every 0.034-0.05 s).
# Built from seed + time only, as everything else. h = seconds after the hit.''' + b
b = rep(b, 'const COME := [-0.70, -0.56] # form 3: the balls light up (-0.70 = LEAD3 in attack_fx.gd)', 'const COME := [-0.90, -0.76] # form 3: the balls light up (-0.90 = LEAD3 in attack_fx.gd)')
b = rep(b, 'const SHUT := [-0.26, -0.08] # form 3: they close in', 'const SHUT := [-0.38, -0.20] # form 3: they close in, then one ball rests until the hit')
b = re.sub(r"const SKY := .*\n", "const SKY := -0.12          # form 3: a hair-thin first line leaves the sky, it is down at the hit\nconst BEAT := 0.17          # form 3: a link keeps its shape this long: bright, dim, bright, breaks\n", b, count=1)
b = re.sub(r"static var lines := .*\n", "", b, count=1)

# the balls of form 3 carry thinner arcs that jump less often
b = rep(b, 'seed_: int, h: float, al: float = 1.0) -> void:', 'seed_: int, h: float, al: float = 1.0, fine: bool = false) -> void:')
b = rep(b, 'int((h + 2.0) / HOLD + i * 0.25) * 131', 'int((h + 2.0) / (0.09 if fine else HOLD) + i * 0.25) * 131')
b = rep(b, 'w.append(r * (0.16 if i == 0 else 0.10) * sin(PI * (0.12 + 0.76 * q)) * al)', 'w.append(r * (0.16 if i == 0 else 0.10) * (0.6 if fine else 1.0) * sin(PI * (0.12 + 0.76 * q)) * al)')

# form 1: tail
i = b.index('\t# the broken bolt behind it'); j = b.index('static func burst1')
b = b[:i] + '''\t# the tail: pixel grains that stay where the ball has passed, big and close at the ball, small and few at the end
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var px := minf(float(f["px"]), 0.05) # a placeholder boss has huge pixels
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 700
	var many := clampi(int(a.distance_to(b) * 46.0), 130, 300)
	for i in many:
		var s := (float(i) + g.randf()) / many
		var o := Vector2.from_angle(g.randf_range(0.0, TAU)) * sqrt(g.randf()) * r * 0.95
		var life := lerpf(0.045, 0.21, pow(g.randf(), 1.5))
		var big: int = [2, 3, 3, 4, 4, 5][g.randi_range(0, 5)]
		var go := Vector2(g.randf_range(-0.5, 0.5), g.randf_range(-0.8, 0.4))
		var c := g.randf()
		var age := h - LEAVES * (1.0 - s)
		if age < 0.0 or age > life: continue
		var k := age / life
		var p := o * (1.0 - 0.6 * k) + go * age
		var to: Vector3 = _fly(fx, a, b, s) + Vector3.RIGHT * p.x + fx._up() * p.y
		if h < 0.0 and Vector2(to.x - at.x, (to - at).dot(fx._up())).length() < r * 0.92: continue # the ball stays clear
		_grain(fx, to, maxi(1, roundi(big * (1.0 - 0.8 * k))), px, sp[0] if k < 0.35 and c < 0.6 else (sp[2] if k > 0.6 and c > 0.55 else sp[1]))

# one square on the creatures' own pixel grid, n pixels wide
static func _grain(fx: Node3D, at: Vector3, n: int, px: float, c: Color, al: float = 1.0) -> void:
	var up: Vector3 = fx._up()
	var y := at.dot(up)
	fx._disc(2, at + Vector3.RIGHT * (roundf(at.x / px) * px - at.x) + up * (roundf(y / px) * px - y), px * n * 0.5, Color(c.r, c.g, c.b, al))

''' + b[j:]
b = rep(b, '\telif h < 0.08: _orb(fx, false, at, r * (1.0 + 1.1 * h / 0.08), 0.3, h, 1.0, 1.0 - h / 0.08) # it breaks open on the body\n', '')

b = func(b, 'burst1', '''static func burst1(fx: Node3D, f: Dictionary, at: Vector3, star: Vector2, low: Vector2, h: float) -> void: # where it lands: a white flash, the ball flies apart as grains
	var c: Color = fx.COL
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var px := minf(float(f["px"]), 0.05) # a placeholder boss has huge pixels
	var r := _r(f)
	var o: Vector3 = at + Vector3.RIGHT * star.x + fx._up() * star.y
	var far := clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.85, 0.85, 1.9)
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 77
	for i in 96:
		var d := Vector2.from_angle((float(i) + g.randf()) / 96.0 * TAU)
		var from := r * 1.15 * sqrt(g.randf())
		var reach := far * lerpf(0.05, 1.25, g.randf())
		var life := g.randf_range(0.18, 0.46)
		var big: int = [2, 3, 3, 4, 4, 5][g.randi_range(0, 5)]
		var cc := g.randf()
		if h > life: continue
		var q := h / life
		var p := d * (from + reach * (1.0 - pow(1.0 - minf(h / 0.32, 1.0), 3.0))) - Vector2(0.0, 2.4 * h * h) # fast, then slower, and it sinks a little
		var col: Color = sp[0] if q < 0.22 or (q < 0.5 and cc < 0.35) else (sp[2] if q > 0.5 and cc > 0.62 else sp[1])
		_grain(fx, o + Vector3.RIGHT * p.x + fx._up() * p.y, maxi(1, roundi(big * (1.0 - 0.8 * q))), px, col)
	var fl := exp(-h * 26.0)
	fx._disc(1, o, 0.95 * (0.7 + 0.3 * fl), Color(c.r, c.g, c.b, minf(1.0, fl * 1.2)))
	fx._flat("b1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 1.4, Color(c.r, c.g, c.b, 0.55 * exp(-h * 9.0)))

# ---------- form 3 ----------
# thin lightning: a shape between two points (0 .. 1 along, fine and coarse bends), laid between a and b on the screen
static func _lay(fx: Node3D, shape: Array, a: Vector3, b: Vector3, swing: float = 1.0) -> Array:
	var s := _side(fx, a, b) * a.distance_to(b) * swing
	var out := []
	for p: Vector2 in shape: out.append(a.lerp(b, p.x) + s * p.y)
	return out

# draws it; die 0 -> 1.3: piece after piece breaks out for good, every one leaves a grain. mid_z: what is farther away goes behind the creature
static func _thin(fx: Node3D, back: bool, pts: Array, w: Array, die: float, g: RandomNumberGenerator, px: float, mid_z: float = INF) -> void:
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var run := []
	var rw := []
	for i in pts.size():
		var when := g.randf()
		var go := Vector2(g.randf_range(-0.35, 0.35), g.randf_range(-0.5, 0.25))
		var kind := g.randf()
		var last := i == pts.size() - 1
		var gone := last or when < die
		if not gone:
			if run.is_empty():
				run.append(pts[i])
				rw.append(w[i])
			run.append(pts[i + 1])
			rw.append(w[i + 1])
			continue
		if run.size() > 1:
			if die > 0.0: # broken ends are pointed
				if (run[0] as Vector3) != (pts[0] as Vector3): rw[0] = float(rw[0]) * 0.3
				rw[-1] = float(rw[-1]) * 0.3
			if mid_z == INF: _line(fx, back, run, rw)
			else: _round(fx, run, rw, mid_z)
		run = []
		rw = []
		var since := die - when
		if last or since > 0.30: continue
		var at: Vector3 = ((pts[i] as Vector3) + (pts[i + 1] as Vector3)) * 0.5 + Vector3.RIGHT * go.x * since + fx._up() * go.y * since
		_grain(fx, at, 2 if since < 0.14 and kind < 0.6 else 1, px, sp[0] if kind < 0.3 else (sp[2] if kind > 0.75 else sp[1]))

''')

# form 3: links
i = b.index('\t\tvar step := int((h + 1.0) / HOLD)\n\t\tvar tie'); j = b.index('\t\tfor i in 3:\n\t\t\tvar tail := []')
b = b[:i] + '''\t\tvar tie := smoothstep(-0.78, -0.68, h) * (1.0 - smoothstep(-0.27, -0.22, h))
		if tie > 0.01: # from ball to ball: one line and a hair beside it, fixed to the edge of the balls
			for e in 3:
				var d: Vector3 = ((at[(e + 1) % 3] as Vector3) - (at[e] as Vector3)).normalized() * r * 0.75
				var t := (h - COME[0]) / BEAT + e * 0.37 # they do not all break at once
				var q := t - floorf(t)
				var power := 1.0 if q < 0.30 else (0.5 if q < 0.46 else 0.85)
				for j in 2:
					g.seed = int(f["seed"]) + 900 + int(t) * 77 + e * 311 + j * 1009
					var pts := _lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.10 if j == 0 else 0.15, 4), (at[e] as Vector3) + d, (at[(e + 1) % 3] as Vector3) - d, 1.0 - 0.5 * shut)
					var w := []
					for k in pts.size(): w.append((0.050 if j == 0 else 0.024) * tie * power * (0.30 + 0.70 * sin(PI * float(k) / (pts.size() - 1))))
					_thin(fx, false, pts, w, maxf(0.0, (q - 0.70) / 0.30) * 0.75, g, minf(float(f["px"]), 0.05), m.z)
''' + b[j:]
b = rep(b, 'tw.append(r * 0.20 * sin(', 'tw.append(r * 0.08 * sin(')
b = rep(b, 'int(f["seed"]) + i * 17, h, minf(1.0, on * 1.5) * (1.0 - gone))', 'int(f["seed"]) + i * 17, h, minf(1.0, on * 1.5) * (1.0 - gone), true)')
b = rep(b, 'var gone := smoothstep(-0.115, -0.075, h) # the three are one', 'var gone := smoothstep(-0.235, -0.195, h) # the three are one')
b = rep(b, 'var one := smoothstep(-0.135, -0.05, h) # pressed into one ball full of light, it breaks open at the hit', 'var one := smoothstep(-0.255, -0.17, h) # pressed into one ball full of light, it rests, it breaks open at the hit')

# form 3: strike + burst
b = rep(b, '''		_orb(fx, false, m, r * (0.5 + 1.0 * one + 3.2 * (1.0 - pow(1.0 - out, 2.0))), 0.3, h, 1.0, one * (1.0 - out))
''', '''		_orb(fx, false, m, r * (0.45 + 0.75 * one + 1.1 * (1.0 - pow(1.0 - out, 2.0))), 0.3, h, 1.0, one * (1.0 - out))
		if h < 0.0: # thin arcs crawl on it while it rests
			var ga := RandomNumberGenerator.new()
			for i in 5:
				ga.seed = int(f["seed"]) + 1500 + i * 53 + int((h + 2.0) / 0.09 + i * 0.2) * 131
				var an := ga.randf_range(0.0, TAU)
				var p0 := Vector2.from_angle(an) * r * 1.05
				var p1 := Vector2.from_angle(an + ga.randf_range(0.7, 1.3) * (1.0 if i % 2 == 0 else -1.0)) * r * ga.randf_range(1.3, 1.9)
				var arc := _lay(fx, fx._path(ga, Vector2.ZERO, Vector2.RIGHT, 0.20, 3), m + Vector3.RIGHT * p0.x + fx._up() * p0.y, m + Vector3.RIGHT * p1.x + fx._up() * p1.y)
				var aw := []
				for k in arc.size(): aw.append(0.036 * one * (1.0 - 0.8 * float(k) / (arc.size() - 1)))
				_line(fx, false, arc, aw)
''')
b = rep(b, 'var out := clampf(h / 0.10, 0.0, 1.0)', 'var out := clampf(h / 0.07, 0.0, 1.0)')
i = b.index('# a wide bolt with mild corners'); j = b.index('static func sky'); b = b[:i] + b[j:]
b = func(b, 'sky', '''static func _rough(g: RandomNumberGenerator, wild: float, splits: int) -> Array: # as _path of attack_fx.gd, with stronger small corners
	var pts := [Vector2.ZERO, Vector2.RIGHT]
	for k in splits:
		var out := [pts[0]]
		for i in pts.size() - 1:
			var p: Vector2 = pts[i]
			var q: Vector2 = pts[i + 1]
			out.append(p.lerp(q, g.randf_range(0.36, 0.64)) + (q - p).normalized().orthogonal() * wild * g.randf_range(0.35, 1.0) * (1.0 if g.randf() < 0.5 else -1.0))
			out.append(q)
		pts = out
		wild *= 0.60
	return pts

# ONE thin bolt from the sky into the ball: a hair comes down first, at the hit the same line is bright, flickers once, the twigs go, then it breaks up
static func sky(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if h < SKY or h > 0.46: return
	var m := _mid(fx, f, v)
	var up: Vector3 = fx._up()
	var px := minf(float(f["px"]), 0.05) # a placeholder boss has huge pixels
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 40
	var top := m + Vector3.RIGHT * g.randf_range(0.5, 1.6) * (1.0 if g.randf() < 0.5 else -1.0) + up * 10.5
	var pts := _lay(fx, _rough(g, 0.062, 5), top, m)
	pts.append_array(_lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.14, 2), m, m - up * float(f["tall"]) * 0.5).slice(1))
	if h < 0.0:
		var hair := _cut(pts, 0.0, pow((h - SKY) / -SKY, 0.8))
		var hw := []
		for i in hair.size(): hw.append(0.026 * minf(1.0, float(hair.size() - 1 - i) / 3.0))
		if hair.size() > 1: _line(fx, false, hair, hw)
		return
	var w := 0.100 if h < 0.045 else (0.040 if h < 0.075 else (0.070 if h < 0.13 else lerpf(0.050, 0.024, minf(1.0, (h - 0.13) / 0.22))))
	for i in 4: # twigs, pointed, they are gone long before the trunk
		var on := 9 + i * 5 + g.randi_range(0, 3)
		var dir := ((pts[on + 2] as Vector3) - (pts[on] as Vector3)).normalized().rotated(fx._to_cam(), g.randf_range(0.45, 0.95) * (1.0 if i % 2 == 0 else -1.0))
		var twig := _lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.13, 3), pts[on], (pts[on] as Vector3) + dir * g.randf_range(0.9, 2.3))
		var tw := []
		for k in twig.size(): tw.append(w * 0.55 * (1.0 - float(k) / (twig.size() - 1)))
		var gt := RandomNumberGenerator.new()
		gt.seed = int(f["seed"]) + 60 + i * 13
		if h < 0.24: _thin(fx, false, twig, tw, maxf(0.0, (h - 0.045) / 0.14), gt, px)
	var ws := []
	for i in pts.size(): ws.append(w * g.randf_range(0.85, 1.15))
	_thin(fx, false, pts, ws, maxf(0.0, (h - 0.12) / 0.25), g, px)

''')
b = func(b, 'burst3', '''static func burst3(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void: # the ball breaks open: thin lines to all sides, more run off over the ground
	if h < 0.38:
		var o := _mid(fx, f, v)
		var g := RandomNumberGenerator.new()
		for i in 8:
			g.seed = int(f["seed"]) + 77 + i * 29
			var an := (float(i) + g.randf_range(-0.3, 0.3)) / 8.0 * TAU
			var pts := _lay(fx, fx._path(g, Vector2.ZERO, Vector2.RIGHT, 0.13, 4), o, o + (Vector3.RIGHT * cos(an) + fx._up() * sin(an)) * g.randf_range(1.1, 2.1))
			var n := pts.size()
			var w := []
			for k in n: w.append((0.055 if h < 0.05 else 0.038) * (1.0 - 0.85 * float(k) / (n - 1)))
			var out := 1.0 - pow(1.0 - minf(1.0, h / 0.05), 2.0)
			if out < 1.0:
				pts = _cut(pts, 0.0, maxf(0.1, out))
				w = w.slice(0, pts.size())
			_thin(fx, false, pts, w, maxf(0.0, (h - 0.09) / 0.20), g, minf(float(f["px"]), 0.05))
	burst2(fx, f, v, h)

''')
b = func(b, 'burst2', '''static func burst2(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void: # thin lightning runs off over the ground, the same rules
	if h > 0.46: return
	var foot := _foot(fx, f, v) + Vector3(0, 0.06, 0)
	var sz := _size(f)
	var g := RandomNumberGenerator.new()
	for i in 8:
		g.seed = int(f["seed"]) + 40 + i * 71
		var an := (float(i) + g.randf_range(-0.3, 0.3)) / 8.0 * TAU
		var ln := sz.x * g.randf_range(1.3, 2.1)
		var d := Vector3(cos(an), 0.0, sin(an)) * ln
		var s := Vector3(-sin(an), 0.0, cos(an)) * ln
		var pts := []
		for p: Vector2 in fx._path(g, Vector2(0.10, 0.0), Vector2.RIGHT, 0.13, 4): pts.append(foot + d * p.x + s * p.y)
		var n := pts.size()
		var w := []
		for k in n: w.append(lerpf(0.050, 0.012, float(k) / (n - 1)) * (1.0 if h < 0.06 else 0.75))
		var out := 1.0 - pow(1.0 - minf(1.0, h / 0.09), 2.0)
		if out < 1.0:
			pts = _cut(pts, 0.0, maxf(0.1, out))
			w = w.slice(0, pts.size())
		_thin(fx, true, pts, w, maxf(0.0, (h - 0.15) / 0.23), g, minf(float(f["px"]), 0.05))
''')
for name in ['_zig', '_jag']: # nobody draws them any more
    b = func(b, name, ''); assert name + '(' not in b, name
save('g/scripts/ui/afx_bolt.gd', b)

# ---------------------------------------------------------------- attack_fx.gd
a = load('bak-411zzb/attack_fx.gd')
a = rep(a, 'const LEAD3 := 0.70         # 411zzb (owner d): lightning form 3 starts this long before the hit, its balls go round first',
        'const LEAD3 := 0.90         # 411zzc (owner D1; 411zzb: 0.70): lightning form 3 starts this long before the hit, its balls go round and rest first')
a = rep(a, 'PRE * smoothstep(-LEAD3, -0.34, h)', 'PRE * smoothstep(-LEAD3, -0.54, h)')
a = rep(a, 'smoothstep(-LEAD3, -0.40, h)', 'smoothstep(-LEAD3, -0.60, h)')
a = rep(a, '\trng.seed = int(f["seed"]) + 900 + int((h + LEAD3) / STEP)\n',
        '\tvar fine: bool = f["lv"] == 3 # 411zzc: thin, and a shape stays longer\n\trng.seed = int(f["seed"]) + 900 + (int((h + LEAD3) / 0.09) if fine else int((h + 0.70) / STEP))\n')
a = rep(a, '_curl(rng, at, b.get_center(), b.size * 0.56, 0.09, k)', '_curl(rng, at, b.get_center(), b.size * 0.56, 0.045 if fine else 0.09, k)')
a = rep(a, '(not full or BOLT.lines == 4)', 'not full')
a = rep(a, 'blue.call(0.60 * exp(-h * (3.0 if lv == 3 else 5.0)))', 'blue.call(0.32 * exp(-h * 4.0) if lv == 3 else 0.60 * exp(-h * 5.0))')
# the rays of form 3 are lines too (owner B1: all thin); its crown of spikes at the feet is gone, thin lines on the ground stand there now
a = rep(a, 'for i in (26 if full else 16):', 'for i in (14 if full else 16):')
a = rep(a, '\t\tfor i in 13:\n\t\t\tvar an := lerpf(0.10, PI - 0.10', '\t\tfor i in (0 if full else 13):\n\t\t\tvar an := lerpf(0.10, PI - 0.10')
a = rep(a, 'var full := z > 0.9\n', 'var full := z > 0.9\n\tvar thin := 0.35 if full else 1.0 # 411zzc (owner B1): every line of form 3 is thin\n')
a = rep(a, 'rng.randf_range(0.10, 0.19) * (1.0 - q / life * 0.75), 1.0)', 'rng.randf_range(0.10, 0.19) * thin * (1.0 - q / life * 0.75), 1.0)')
a = rep(a, 'rng.randf_range(0.9, 1.1) * (0.80 + 0.20 * cl) * z\n', 'rng.randf_range(0.9, 1.1) * (0.80 + 0.20 * cl) * z * (0.6 if full else 1.0)\n')
a = rep(a, '\tif h > arc_from and h < arc_to:\n', '\tif lv > 1 and h > arc_from and h < arc_to: # 411zzc (owner A1): no lines at all in the burst of form 1\n')
a = rep(a, 'rng.seed = int(f["seed"]) + 500 + int(h / 0.055)', 'rng.seed = int(f["seed"]) + 500 + int(h / (0.09 if lv == 3 else 0.055))')
a = rep(a, '* 0.52, 0.11 if big else 0.08, 0.55 + 0.45 * k)', '* 0.52, 0.045 if lv == 3 else 0.11, 0.55 + 0.45 * k)')
a = rep(a, 'var cl := 1.0 - smoothstep(0.045, 0.12, h)', 'var cl := 1.0 - (smoothstep(0.015, 0.06, h) if full else smoothstep(0.045, 0.12, h)) # form 3: short, its lines must be seen')
a = rep(a, 'low + Vector2(x * 1.25 * z, 0.30', 'low + Vector2(x * 1.25 * z * (0.6 if full else 1.0), 0.30')
a = rep(a, '\tvar px: float = f["px"]\n', '\tvar px: float = f["px"] if lv == 2 else minf(float(f["px"]), 0.05) # 411zzc: a placeholder boss has huge pixels (creatures 0.029-0.048); form 2 stays as it was\n')
save('g/scripts/ui/attack_fx.gd', a)

# ---------------------------------------------------------------- battle_view.gd
v = load('bak-411zzb/battle_view.gd')
v = rep(v, '\tif speed >= 8.0: # x8 / x16: no attack effects\n\t\treturn\n', '''\tif speed >= 8.0: # x8 / x16: no attack effects. 411zzc (owner E1): what passes meanwhile is over, it must not start all at once when the speed goes down
		while _fx_i < events.size() and float(events[_fx_i]["t"]) <= clock + AFX.LEAD * 1000.0: _fx_i += 1
		_fx_j = maxi(_fx_j, _fx_i)
		return
''')
save('g/scripts/ui/battle_view.gd', v)

# ---------------------------------------------------------------- owner page + test scripts
d = load('bak-411zzb-demo.gd')
i = d.index('\tif kind == "bolt": lab.text = "สายฟ้าร่าง 3'); j = d.index('\n', i)
d = d[:i] + '\tif kind == "bolt": lab.text = "สายฟ้า (411zzc)   ·   V ยิงร่าง 3 · C ยิงแบบเดิมซ้ำ\\n" + lab.text.get_slice("\\n", 1)' + d[j:]
d = rep(d, '\t\tif step > 0: AFX.BOLT.lines = 5 - AFX.BOLT.lines\n', '')
d = rep(d, '# 411zzb: form 3 with one bolt from the sky / with four', '# 411zzc: form 3 again')
save('g/scripts/fx411_demo.gd', d)
c = load('g/out/chk411zzb.gd'); c = rep(c, '\tAFX.BOLT.lines = int(A[3])\n', ''); save('g/out/chk411zzc.gd', c)
l = load('g/out/live411zzb.gd'); l = rep(l, '\tview.AFX.BOLT.lines = int(A[2])\n', ''); save('g/out/live411zzc.gd', l)
