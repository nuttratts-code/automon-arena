extends RefCounted
# Set 411za SAMPLE (owner 26 Dec): the plain hit. The attacker runs to its target (x1 x2 x4), a blade of light with a torn tail goes through the body (411zc; before: white with a black edge),
# several hits = one slash after another while the attacker stays there, then it runs home. No night, no light on the others, one white flash of the body only.
# Kept apart from the big strikes (attack_fx.gd live): those are locked. h = fight seconds after the first hit.
const MOST := 5      # slashes shown for one attack, however many hits it has
const GAP := 0.12    # s between two slashes (at x4 twice that, so that it stays 0.06 real s)
const LATE := 0.07   # s: several attackers on one target slash one after another, not all on top of each other
const LAST := 0.26   # s one slash lives
const LEAST := 0.16  # … but at least this many real seconds
const BLADE := 2.5    # width of the blade's picture, in body sizes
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

static func _slash(fx: Node3D, f: Dictionary, v: Dictionary, h: float, nth: int) -> void:
	var mid: Vector2 = f["mid"]
	var at: Vector3 = v["home"] + fx._to_cam() * 0.5
	var to: float = f["way"] # the way the blow goes
	var size: float = clampf((float(f["tall"]) + float(f["wide"])) * 0.5, 0.9, 1.9)
	var k := nth + int(f["nth"])
	var up := -1.0 if k % 2 == 1 else 1.0
	var turn: float = TURN[k % TURN.size()] * to
	var full: float = size * BLADE
	var low := 0.0
	for i in 9: # the outer edge of the blade as the shader draws it (afx_buf.gd kind 6)
		var p := (Vector2(-0.80, -0.52) + Vector2.from_angle(1.75 - 2.15 * i / 8.0) * 1.02).rotated(0.35)
		low = minf(low, Vector2(p.x * to, p.y * up).rotated(turn).y * full * 0.5)
	var reach: float = float(f["tall"]) * 0.80 # it ends at the feet, never on the HP bar: first a smaller blade, then a lift, so that it still goes through a low body
	var small := clampf(reach / maxf(-low, 0.01), 0.72, 1.0)
	full *= small
	var lift := maxf(0.0, -float(f["tall"]) * 0.5 - low * small)
	var o := {"col": Color(0.80, 0.87, 1.0), "deep": Color(0.24, 0.26, 0.46), "h": h, "seed": int(f["seed"]) + nth * 97, "way": to}
	var c: Vector3 = at + Vector3.RIGHT * mid.x + fx._up() * mid.y
	BUF.card(fx, 7, false, 121, Vector2(full, full) * 0.62, c, o.merged({"front": 1.0 if nth == 0 else 0.0}))
	BUF.card(fx, 6, false, 122, Vector2(full, full) * 1.25, c + fx._up() * lift, o.merged({"turn": turn, "flip": up}))
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 7 + nth * 97
	for i in 12: # squares thrown the way of the blow
		var an := r.randf_range(-0.9, 1.2)
		var go := r.randf_range(2.6, 5.4)
		var born := r.randf_range(0.002, 0.030)
		var stays := r.randf_range(0.156, 0.25)
		var sz: float = minf(float(f["px"]), 0.05) * float([1, 2, 2, 3][r.randi_range(0, 3)])
		var t := h - born
		if t < 0.0 or t > stays: continue
		var q := t / stays
		var p := mid + Vector2(cos(an) * to, sin(an)) * go * t * (1.0 - t)
		fx._disc(2, at + Vector3.RIGHT * p.x + fx._up() * p.y, sz * 0.5, Color.WHITE.lerp(o["col"], smoothstep(0.1, 0.5, q)).lerp(o["deep"], smoothstep(0.6, 1.0, q)))
