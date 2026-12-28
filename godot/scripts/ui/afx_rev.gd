extends RefCounted
# set 411zi SAMPLE (owner C1 D1 E1 F2 G1): a creature gets up again. A shaft of light comes down on the dark body, a ring opens on the ground,
# feathers in the creature's own pixel size float down, the body turns bright and then has its colours back. Falling has no picture (owner A).
# Two ways in the fight, one picture: it lay there dark, or its HP was gone and it gets up at once (then it goes dark first).
# Claude's own drawing; cards and squares = afx_buf.gd / attack_fx.gd. All times and sizes (ค่าเสนอ).
const BUF := preload("res://scripts/ui/afx_buf.gd")
const LAST := 1.5     # s of fight time at x1
const LEAST := 0.75   # real seconds on screen up to x4
const FLASH := 0.30   # x8 x16 (owner F2): real seconds of the short one: light + ring + bright body, no feathers
const FROM := 0.16    # the short one starts here, the light is already down
const TO := 0.95
const COL := Color(1.0, 0.76, 0.46)   # warm gold; the shock is a colder yellow, the burn a deeper orange
const DEEP := Color(0.84, 0.43, 0.15)
const DARK := Color(0.32, 0.32, 0.36) # = stage3d.set_down
const BRIGHT := Color(2.5, 2.3, 1.95)
const FEATHERS := 4 # 411zj (owner): was 8; three behind the body, one may pass in front of it

static func add(fx: Node3D, group: String, id: Variant, quick: bool) -> void:
	var v: Variant = fx.stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]): return
	for f in fx.revs:
		if f["to"] == id and f["g"] == group:
			f["t"] = FROM if f["quick"] else 0.0
			return
	if v.get("flash") is Tween: # a skill flash still running would write the colour too
		(v["flash"] as Tween).kill()
		v.erase("flash")
	fx._n += 1
	var b: Rect2 = fx.body(v["spr"])
	v["rev"] = true
	fx.revs.append({"g": group, "to": id, "t": FROM if quick else 0.0, "quick": quick, "seed": fx._n * 7919 + 17, "px": minf((v["spr"] as Sprite3D).pixel_size, 0.05), "box": b,
		"tall": clampf(b.size.y, 0.9, 6.0), "rx": clampf(b.size.x * 0.5 + 0.10, 0.50, 4.0), "way": 1.0 if int(v["side"]) == 0 else -1.0, "was": v["spr"].modulate})

static func _off(fx: Node3D, f: Dictionary) -> void: # its own colours again, unless it fell in the meantime or someone else has coloured it
	var v: Variant = fx.stage.unit(f["g"], f["to"])
	if v == null: return
	v.erase("rev")
	if is_instance_valid(v["spr"]) and v.get("down") != true: (v["spr"] as Sprite3D).modulate = fx.stage.LIT

static func clear(fx: Node3D) -> void:
	for f in fx.revs: _off(fx, f)
	fx.revs = []

static func step(fx: Node3D, dt: float) -> void:
	var r := clampf(fx.rate, 0.01, 4.0) # dt is already fight time
	for f in fx.revs:
		f["t"] = float(f["t"]) + (dt / r * (TO - FROM) / FLASH if f["quick"] else dt * minf(1.0, LAST / (LEAST * r)))
	var keep := []
	for f in fx.revs:
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		if v != null and is_instance_valid(v["spr"]) and v.get("down") != true and float(f["t"]) < (TO if f["quick"] else LAST): keep.append(f)
		else: _off(fx, f)
	fx.revs = keep

static func light(fx: Node3D) -> void: # the body: dark, bright as the light reaches it, then its own colours
	for f in fx.revs:
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		if v == null or not is_instance_valid(v["spr"]): continue
		var h: float = f["t"]
		var c: Color = (f["was"] as Color).lerp(DARK, smoothstep(0.0, 0.07, h))
		c = c.lerp(BRIGHT, smoothstep(0.24, 0.42, h)).lerp(fx.stage.LIT, smoothstep(0.46, 0.92, h))
		(v["spr"] as Sprite3D).modulate = Color(c.r, c.g, c.b, 1.0)

static func draw(fx: Node3D) -> void:
	for f in fx.revs:
		var v: Dictionary = fx.stage.unit(f["g"], f["to"])
		var b: Rect2 = f["box"]
		var rx: float = f["rx"]
		var tall: float = f["tall"]
		var h: float = f["t"]
		var here: Vector3 = BUF.stands(v)
		var go: Vector3 = here - (v["home"] as Vector3)
		var foot: Vector3 = here + fx._to_cam() * 0.5 + Vector3.RIGHT * BUF.axis(fx, v) + fx._up() * b.position.y
		var ground: Vector3 = (v["shadow"] as Node3D).position + Vector3(go.x, 0.04, go.z)
		var fade := 1.0 if not f["quick"] else 1.0 - smoothstep(TO - 0.18, TO, h)
		var o := {"col": COL, "deep": DEEP, "h": h, "seed": f["seed"], "way": f["way"], "body": Vector2(rx, tall), "fade": fade}
		BUF.card(fx, 1, true, 112, Vector2(rx, rx) * 2.75, ground, o.merged({"h": maxf(0.0, h - 0.20), "fade": fade * 0.75}, true), true)
		if h < 1.10: # behind the creature in full, before it only a veil, so that the body stays readable
			var size := Vector2(rx * 3.4, tall + 3.4)
			for near in [0.0, 1.0]:
				BUF.card(fx, 11, near < 0.5, 113 if near < 0.5 else 122, size, foot + fx._up() * (size.y * 0.5 - 0.30), o.merged({"front": near, "sink": 0.30}, true))
		if f["quick"]: continue
		_feathers(fx, f, foot, o)
		_sparks(fx, f, foot)

static func _feathers(fx: Node3D, f: Dictionary, foot: Vector3, o: Dictionary) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"])
	var px: float = f["px"]
	for i in FEATHERS:
		var born := 0.10 + 0.40 * float(i) / FEATHERS + r.randf_range(0.0, 0.06)
		var stays := r.randf_range(0.80, 1.00)
		var side := (float((i * 3) % FEATHERS) + r.randf()) / FEATHERS * 2.0 - 1.0 # spread evenly over the width
		var top := r.randf_range(0.95, 1.55)
		var fall := r.randf_range(0.60, 0.95)
		var ph := r.randf_range(0.0, TAU)
		var half := px * r.randf_range(7.0, 9.0)
		var q := (float(f["t"]) - born) / stays
		if q < 0.0 or q > 1.0: continue
		var sway := sin(ph + q * 6.0)
		var at := Vector2(side * float(f["rx"]) * 1.55 + sway * 0.16, float(f["tall"]) * (top - fall * (q * 0.75 + 0.25 * q * q)) + absf(sway) * 0.05)
		var behind := i != 2 + int(f["seed"]) % 2 # the one in front starts near the middle
		var turn := (0.55 if i % 2 == 0 else PI - 0.55) + cos(ph + q * 6.0) * 0.55
		BUF.card(fx, 12, behind, 113 if behind else 123, Vector2(half, half) * 3.2, foot + Vector3.RIGHT * at.x + fx._up() * at.y,
			o.merged({"h": q, "seed": int(f["seed"]) + i * 13, "body": Vector2(px, half), "turn": turn, "flip": 1.0 if i % 4 < 2 else -1.0}, true))

static func _sparks(fx: Node3D, f: Dictionary, foot: Vector3) -> void: # squares of light that rise in the shaft
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 5
	for i in 22:
		var born := r.randf_range(0.22, 0.80)
		var stays := r.randf_range(0.34, 0.60)
		var x := r.randf_range(-1.15, 1.15) * float(f["rx"])
		var y := r.randf_range(0.0, 0.85) * float(f["tall"])
		var sz: float = float(f["px"]) * float([1, 2, 2, 3][r.randi_range(0, 3)])
		var q := (float(f["t"]) - born) / stays
		if q < 0.0 or q > 1.0: continue
		var c := Color.WHITE.lerp(COL, smoothstep(0.15, 0.55, q)).lerp(DEEP, smoothstep(0.75, 1.0, q))
		c.a = smoothstep(0.0, 0.12, q) * (1.0 - smoothstep(0.75, 1.0, q))
		fx._disc(2, foot + Vector3.RIGHT * x + fx._up() * (y + q * 0.55), sz * 0.5, c)

static func warm(fx: Node3D) -> void: # inside BUF.warm(): drawn once with strength 0
	var o := {"col": COL, "deep": DEEP, "h": 0.1, "seed": 0, "way": 1.0, "fade": 0.0}
	for k in [11, 12]:
		BUF.card(fx, k, true, 113, Vector2.ONE, Vector3.ZERO, o)
		BUF.card(fx, k, false, 122, Vector2.ONE, Vector3.ZERO, o)
