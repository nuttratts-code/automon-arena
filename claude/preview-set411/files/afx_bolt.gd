extends RefCounted
# set 411zza (owner D1): each lightning form comes from its own direction. Form 1 = a zigzag bolt shot from the attacker into the target,
# form 2 = lightning that rises out of the ground round the target, a cage that closes on it. Form 3 = the sky bolts in attack_fx.gd, not here.
# Built from seed + time only, as everything else. h = seconds after the hit.
const LEAVES := -0.10       # form 1: the bolt leaves the attacker, its head arrives at 0
const CHARGE := -0.32       # form 1: light gathers at the attacker
const RISE := [-0.33, -0.12] # form 2: the bars grow out of the ground
const SHUT := [-0.10, 0.0]  # form 2: the cage closes
const BARS := 7
const TURN := 2.2           # rad per s, the cage turns a little: near and far bars pass each other

static func _side(fx: Node3D, a: Vector3, b: Vector3) -> Vector3: # across the line from a to b, on the screen
	var d := b - a
	var up: Vector3 = fx._up()
	var s := Vector2(d.x, d.dot(up)).normalized().orthogonal()
	return Vector3.RIGHT * s.x + up * s.y

# a bolt through points in the world, w = half width at each point. Three layers, each over ALL bolts (rim, yellow, white middle): where strokes
# meet or cross they melt into one shape, no seams. back = behind the creature. It fades by getting thinner, not by turning see-through
static func _line(fx: Node3D, back: bool, pts: Array, w: Array, gaps: float = 0.0, rng: RandomNumberGenerator = null) -> void:
	var n := pts.size()
	if n < 2: return
	var p: Dictionary = fx.LOOKS[fx.look]
	var lay := [[1.9, Color(p["rim"], 0.62)], [0.74, p["main"]], [0.30, p["core"]]] # the rim is a soft glow
	for i in n - 1:
		if gaps > 0.0 and rng.randf() < gaps: continue
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var side := _side(fx, a, b)
		var d := (b - a).normalized()
		for k in 3:
			var wa: float = float(w[i]) * float(lay[k][0])
			var wb: float = float(w[i + 1]) * float(lay[k][0])
			var a1 := a - d * wa * (0.55 if i > 0 else 0.0)
			var b1 := b + d * wb * (0.55 if i < n - 2 else 0.0)
			fx._quad(("y%d" if back else "z%d") % (k + 1), a1 - side * wa, a1 + side * wa, b1 + side * wb, b1 - side * wb, lay[k][1])

# the zigzag of the lightning sign: long strokes forward, short ones back
static func _zig(fx: Node3D, r: RandomNumberGenerator, a: Vector3, b: Vector3, m: int, amp: float) -> Array:
	var s := _side(fx, a, b) * (1.0 if r.randf() < 0.5 else -1.0)
	var pts := [a]
	for i in m:
		var q := (float(i) + r.randf_range(0.36, 0.64)) / float(m)
		var back := r.randf_range(0.08, 0.20) / float(m)
		var am := amp * r.randf_range(0.65, 1.15)
		pts.append(a.lerp(b, q + back) + s * am)
		pts.append(a.lerp(b, q - back) - s * am)
	pts.append(b)
	return pts

static func _cut(pts: Array, from: float, to: float) -> Array: # the part of a line between two shares of its length
	var n := pts.size() - 1
	var out := []
	var a := clampf(from, 0.0, 1.0) * n
	var b := clampf(to, 0.0, 1.0) * n
	if b - a < 0.02: return out
	out.append((pts[int(a)] as Vector3).lerp(pts[mini(int(a) + 1, n)], a - floorf(a)))
	for i in range(int(a) + 1, int(ceilf(b))): out.append(pts[i])
	out.append((pts[mini(int(b), n)] as Vector3).lerp(pts[mini(int(b) + 1, n)], b - floorf(b)))
	return out

static func _mid(fx: Node3D, f: Dictionary, v: Dictionary) -> Vector3:
	var m: Vector2 = f["mid"]
	return (v["home"] as Vector3) + fx._to_cam() * 0.5 + Vector3.RIGHT * m.x + fx._up() * m.y

# ---------- form 1 ----------
static func shot(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if f["src"] == null or h < CHARGE or h > 0.17: return
	var a: Vector3 = f["src"]
	var b := _mid(fx, f, v)
	var c: Color = fx.COL
	var r := RandomNumberGenerator.new()
	var step := int((h + 1.0) / fx.STEP)
	# the light it is shot from: grows, gone once the bolt has left
	var k := smoothstep(CHARGE, LEAVES, h) * (1.0 - smoothstep(0.0, 0.08, h))
	if k > 0.01:
		fx._disc(1, a, 0.20 + 0.34 * k, Color(c.r, c.g, c.b, k))
		r.seed = int(f["seed"]) + 700 + step * 17
		for i in 4: # little sparks that jump round it
			var an := r.randf_range(0.0, TAU)
			var o: Vector3 = a + (Vector3.RIGHT * cos(an) + fx._up() * sin(an)) * r.randf_range(0.35, 0.62) * (0.5 + 0.5 * k)
			_line(fx, false, _zig(fx, r, a, o, 1, 0.10), [0.06 * k, 0.06 * k, 0.05 * k, 0.0])
	if h < LEAVES: return
	var head := clampf((h - LEAVES) / -LEAVES, 0.0, 1.0)
	var tail := smoothstep(0.03, 0.17, h) # it runs into the target
	var thin := 1.0 - 0.55 * smoothstep(0.02, 0.17, h)
	var far := (b - a).length()
	var m := clampi(int(roundf(far / 1.7)), 2, 6) # strokes: as long on every distance
	r.seed = int(f["seed"]) + step * 131
	var all := _zig(fx, r, a, b, m, 0.34)
	var pts := _cut(all, tail, head)
	var w := []
	for i in pts.size():
		var q := float(i) / maxf(1.0, float(pts.size() - 1))
		w.append(0.20 * thin * (0.45 + 0.55 * q) * r.randf_range(0.88, 1.12))
	if head < 1.0 and not w.is_empty(): w[-1] *= 0.3 # pointed while it flies
	_line(fx, false, pts, w)
	for i in range(1, all.size() - 2, 2): # short twigs off the outer corners
		var q := float(i) / float(all.size() - 1)
		if q > head or q < tail or r.randf() < 0.35: continue
		var on: Vector3 = all[i]
		var dir := ((on - (all[i + 1] as Vector3)).normalized() + (b - a).normalized() * 0.9).normalized()
		var end := on + dir * r.randf_range(0.45, 0.85)
		_line(fx, false, [on, on.lerp(end, 0.5) + _side(fx, on, end) * r.randf_range(-0.12, 0.12), end], [0.085 * thin, 0.065 * thin, 0.0])
	if head < 1.0 and not pts.is_empty(): fx._disc(1, pts[-1], 0.55, Color(c.r, c.g, c.b, 1.0)) # its head

static func burst1(fx: Node3D, f: Dictionary, at: Vector3, star: Vector2, low: Vector2, h: float) -> void: # where it lands
	var c: Color = fx.COL
	var r := RandomNumberGenerator.new()
	var o: Vector3 = at + Vector3.RIGHT * star.x + fx._up() * star.y
	if h < 0.15:
		var q := h / 0.15
		r.seed = int(f["seed"]) + 77 + int(h / 0.05) * 9
		for i in 7: # short zigzags thrown out to all sides
			var an := (float(i) + r.randf_range(-0.3, 0.3)) / 7.0 * TAU
			var d: Vector3 = Vector3.RIGHT * cos(an) + fx._up() * sin(an)
			var ln := r.randf_range(0.95, 1.55) * (0.75 + 0.35 * q)
			var w := 0.12 * (1.0 - q * 0.75)
			_line(fx, false, _zig(fx, r, o + d * (0.15 + 0.5 * q), o + d * ln, 1, 0.13), [w, w, w * 0.8, 0.0])
	var fl := exp(-h * 20.0)
	fx._disc(1, o, 0.95 * (0.7 + 0.3 * fl), Color(c.r, c.g, c.b, minf(1.0, fl * 1.2)))
	fx._flat("b1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 1.4, Color(c.r, c.g, c.b, 0.55 * exp(-h * 9.0)))

# ---------- form 2 ----------
static func _size(f: Dictionary) -> Vector2: # half width, height of the cage
	return Vector2(clampf(float(f["wide"]) * 0.5 + 0.55, 1.15, 2.6), clampf(float(f["tall"]) * 1.25 + 0.55, 1.9, 5.0))

static func _foot(fx: Node3D, f: Dictionary, v: Dictionary) -> Vector3: # on the ground, on the one middle of 411zz
	var p: Vector3 = f["feet"]
	return Vector3((v["home"] as Vector3).x + (f["mid"] as Vector2).x, p.y, p.z)

static func _at(foot: Vector3, sz: Vector2, an: float, u: float, shut: float) -> Vector3: # a point of the cage: u = 0 ground, 1 top
	var rad := sz.x * (1.0 + 0.20 * sin(PI * minf(u * 1.15, 1.0))) * sqrt(maxf(0.0, 1.0 - pow(u, 3.2)))
	rad *= 1.0 - 0.80 * shut * (0.35 + 0.65 * sin(PI * clampf(u * 0.9 + 0.05, 0.0, 1.0))) # the middle closes first
	return foot + Vector3(cos(an) * rad, sz.y * u * (1.0 - 0.12 * shut), sin(an) * rad)

static func cage(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if h < RISE[0] or h > 0.045: return
	var foot := _foot(fx, f, v)
	var sz := _size(f)
	var c: Color = fx.COL
	var shut := pow(smoothstep(SHUT[0], SHUT[1], h), 1.5)
	var up_all := smoothstep(RISE[0], RISE[1], h)
	var turn := h * TURN + float(int(f["seed"]) % 100) * 0.063
	var step := int((h + 1.0) / 0.05) # a bar keeps its shape for three pictures
	var r := RandomNumberGenerator.new()
	fx._flat("b1", foot + Vector3(0, 0.05, 0), sz.x * 1.9, Color(c.r, c.g, c.b, 0.55 * up_all))
	for i in BARS:
		r.seed = int(f["seed"]) + i * 311
		var an := (float(i) + r.randf_range(-0.22, 0.22)) / BARS * TAU + turn
		var late := r.randf_range(0.0, 0.05)
		var top := smoothstep(RISE[0] + late, RISE[1] + late, h)
		if top < 0.03: continue
		r.seed = int(f["seed"]) + i * 311 + step * 131
		var pts := []
		var w := []
		var n := 8
		for j in n + 1:
			var u := float(j) / n * top
			var z := (0.15 if j % 2 == 0 else -0.15) * (0.0 if j == 0 else 1.0) * r.randf_range(0.5, 1.2) * (1.0 - 0.5 * shut)
			pts.append(_at(foot, sz, an + z / sz.x, clampf(u + (0.02 if j % 2 == 0 else -0.02) * minf(1.0, j), 0.0, 1.0), shut))
			w.append((0.135 if i % 3 != 0 else 0.095) * (1.0 - 0.45 * float(j) / n) * r.randf_range(0.85, 1.15))
		var front := sin(an) > 0.0 # nearer to the camera than the creature
		_line(fx, not front, pts, w)
		if top < 1.0: fx._disc(1 if front else "b1a", pts[-1], 0.26, Color(c.r, c.g, c.b, 0.9)) # its tip while it grows
	for e in [[0.0, 0.095], [0.52, 0.06]]: # rings that tie the bars together: on the ground, half way
		var on := smoothstep(float(e[0]) * 0.8, float(e[0]) * 0.8 + 0.2, up_all)
		if on < 0.02: continue
		_ring(fx, r, int(f["seed"]) + 900 + step * 77 + int(float(e[0]) * 100.0), foot, sz, float(e[0]), shut, turn, float(e[1]) * on)

static func _ring(fx: Node3D, r: RandomNumberGenerator, seed_: int, foot: Vector3, sz: Vector2, u: float, shut: float, turn: float, w: float) -> void:
	r.seed = seed_
	var n := 18
	var pts := []
	for j in n:
		var up := (0.10 if j % 2 == 0 else -0.10) * r.randf_range(0.3, 1.3)
		pts.append(_at(foot, sz, float(j) / n * TAU + turn, clampf(u + (absf(up) if u == 0.0 else up) / sz.y, 0.0, 1.0), shut))
	for j in n:
		var a: Vector3 = pts[j]
		var b: Vector3 = pts[(j + 1) % n]
		_line(fx, (a.z + b.z) * 0.5 <= foot.z, [a - (b - a) * 0.08, b + (b - a) * 0.08], [w * r.randf_range(0.8, 1.15), w * r.randf_range(0.8, 1.15)])

static func burst2(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void: # the closed cage runs off over the ground
	if h > 0.34: return
	var foot := _foot(fx, f, v) + Vector3(0, 0.06, 0)
	var sz := _size(f)
	var r := RandomNumberGenerator.new()
	var head := 1.0 - pow(1.0 - clampf(h / 0.16, 0.0, 1.0), 2.0)
	var tail := smoothstep(0.06, 0.34, h)
	for i in 9:
		r.seed = int(f["seed"]) + 40 + i * 71
		var an := (float(i) + r.randf_range(-0.3, 0.3)) / 9.0 * TAU
		var ln := sz.x * r.randf_range(1.7, 2.5)
		r.seed += int(h / 0.05) * 131
		var pts := []
		var w := []
		for j in 8:
			var q := float(j) / 7.0
			var a := an + (0.16 if j % 2 == 0 else -0.16) * r.randf_range(0.4, 1.3) * minf(1.0, j)
			var d := lerpf(0.25, ln, q)
			pts.append(foot + Vector3(cos(a) * d, 0.0, sin(a) * d))
			w.append(lerpf(0.11, 0.03, q) * (1.0 - 0.7 * tail))
		pts = _cut(pts, tail, head)
		if pts.is_empty(): continue
		_line(fx, true, pts, w.slice(0, pts.size()), 0.0 if h < 0.2 else 0.2, r)
