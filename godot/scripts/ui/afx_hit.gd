extends RefCounted
# Set 411za SAMPLE (owner 26 Dec): the plain hit. The attacker runs to its target (x1 x2 x4), one big slash + a burst at the hit point (411zzq; before: three thin scratches),
# several hits = one slash after another while the attacker stays there, then it runs home. No night, no light on the others, one white flash of the body only.
# Kept apart from the big strikes (attack_fx.gd live): those are locked. h = fight seconds after the first hit.
const MOST := 5      # slashes shown for one attack, however many hits it has
const GAP := 0.12    # s between two slashes (at x4 twice that, so that it stays 0.06 real s)
const LATE := 0.07   # s: several attackers on one target slash one after another, not all on top of each other
const LAST := 0.35   # s one slash lives
const SCALE: Array[float] = [0.70, 1.0, 1.40] # 411zzq (owner D1 K1): small, middle, big = the size steps of its number (battle_view.gd _num_size)
const BITS: Array[int] = [6, 9, 13]           # squares that fly out
const LEAST := 0.16  # … but at least this many real seconds
const BUF := preload("res://scripts/ui/afx_buf.gd")
const SPOTS := [Vector2(0, 0), Vector2(0.35, -0.70), Vector2(0.30, 0.55), Vector2(1.0, -0.35), Vector2(1.0, 0.45), Vector2(1.7, 0.0)] # several attackers at one target: away from it, towards the camera
const TURN := [0.0, 0.0, -0.20, 0.35, -0.10] # each further slash lies another way (every second one goes upwards)

static func gap(rate: float) -> float: return GAP * maxf(1.0, rate / 2.0)
static func shown(n: int) -> int: return clampi(n, 1, MOST)
static func life(f: Dictionary) -> float: # until everything of it is over
	var marks: float = float(f["stay"]) + float(f["late"]) + maxf(LAST, LEAST * float(f["rate"]))
	return maxf(marks, float(f["stay"]) + 0.55) if f["run"] != null else marks

static func bump(h: float) -> float: return smoothstep(-0.05, 0.0, h) * (1.0 - smoothstep(0.03, 0.10, h))

static func off(fx: Node3D, f: Dictionary, h: float) -> Vector3: # where the attacker is, from its home
	var r: Dictionary = f["run"]
	if r.has("lean"): # 411zs: one lean per attack, a small push for each further slash
		var p := 0.0
		for i in range(1, int(f["most"])): p = maxf(p, bump(h - float(f["gap"]) * i))
		return fx._lean_off(r, h, float(f["stay"])) + (r["to"] as Vector3) * 0.25 * p
	if h <= 0.0: return fx._run_off(r, h)
	if h < float(f["stay"]) + 0.14: # it stands at the target and pushes once per slash
		var b := 0.0
		for i in int(f["most"]): b = maxf(b, bump(h - float(f["gap"]) * i))
		return (r["to"] as Vector3) - Vector3(float(r["side"]) * 0.28 * b, 0, 0)
	return fx._run_off(r, h - float(f["stay"]))

static func draw(fx: Node3D, f: Dictionary, v: Dictionary, h: float, tint: Dictionary) -> void:
	if h < 0.0: return
	var key := [f["g"], f["to"]]
	var t: Array = tint.get(key, [0.0, 0.0, 0.0, 0.0])
	t[0] = maxf(t[0], 0.60 * (1.0 - smoothstep(0.02, 0.12, h))) # once per attack, never repeated (no strobe)
	tint[key] = t
	var slow := minf(1.0, LAST / (LEAST * maxf(float(f["rate"]), 0.01)))
	for i in int(f["n"]):
		var a := (h - float(f["late"]) - float(f["gap"]) * i) * slow
		if a >= 0.0 and a < LAST: _slash(fx, f, v, a, i)

static func _slash(fx: Node3D, f: Dictionary, v: Dictionary, h: float, nth: int) -> void: # 411zzq (owner H1 I1): one big slash that reaches past the body + a burst at the hit point
	var at: Vector3 = BUF.stands(v) + fx._to_cam() * 0.5 # 415z-8 (owner B1): its place, a lean does not move the slash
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
