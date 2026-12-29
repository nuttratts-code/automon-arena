extends RefCounted
# set 415n SAMPLE (owner D1): the moment a creature falls in the field, like the row of the fight log he picked (415i): it flashes white,
# shakes, turns dark. The end is what it was before: dark and still (stage3d.set_down). The same at every speed. Times (ค่าเสนอ).
const LAST := 0.50    # s at x1
const LEAST := 0.28   # real seconds at x2 and up: a fall must be seen
const WHITE := 0.07   # plain white so long, then the dark body comes through
const TO := 0.32      # no white from here, the shake runs out until LAST
const FAR := 0.24     # world units to each side, whole picture pixels (a hurt = 0.20)
const SHAPE := preload("res://scripts/ui/fall_white.gdshader") # the body itself is dark at once (stage3d.set_down), its white shape lies over it

static func white(s: Sprite3D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHAPE
	if s != null:
		m.set_shader_parameter("tex", s.texture)
		m.set_shader_parameter("near", s.get_meta("near_now", 1.0))
		m.set_shader_parameter("w", 1.0)
		m.render_priority = 1
	return m

static func add(fx: Node3D, group: String, id: Variant, away: float) -> void: # away: -1 = to the left, 1 = to the right
	var v: Variant = fx.stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]): return
	for f in fx.falls:
		if f["to"] == id and f["g"] == group: return
	fx._rest(v["spr"])
	fx.falls.append({"g": group, "to": id, "t": 0.0, "w": 0.0, "px": away * maxf(1.0, roundf(FAR / (v["spr"] as Sprite3D).pixel_size))})
	(v["spr"] as Sprite3D).material_overlay = white(v["spr"])

static func home(fx: Node3D) -> void:
	for f in fx.falls:
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		if v != null and is_instance_valid(v["spr"]):
			(v["spr"] as Sprite3D).offset = fx._rest(v["spr"])
			fx.stage._follow(v)

static func _off(fx: Node3D, f: Dictionary) -> void:
	var v: Variant = fx.stage.unit(f["g"], f["to"])
	if v == null: return
	if is_instance_valid(v["spr"]): (v["spr"] as Sprite3D).material_overlay = null

static func clear(fx: Node3D) -> void:
	home(fx)
	for f in fx.falls: _off(fx, f)
	fx.falls = []

static func step(fx: Node3D, dt: float) -> void: # dt = fight time (real time x the speed, at most x4)
	var r := clampf(fx.rate, 0.01, 4.0)
	home(fx)
	var keep := []
	for f in fx.falls:
		f["t"] = float(f["t"]) + dt * minf(1.0, LAST / (LEAST * r))
		f["w"] = float(f["w"]) + fx.JERK_W * dt / maxf(1.0, r) # never faster on the screen than a hurt
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		if v != null and is_instance_valid(v["spr"]) and v.get("down") == true and float(f["t"]) < LAST: keep.append(f)
		else: _off(fx, f)
	fx.falls = keep

static func draw(fx: Node3D) -> void: # last: the white shape and the place of the body
	for f in fx.falls:
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		if v == null or not is_instance_valid(v["spr"]): continue
		var s: Sprite3D = v["spr"]
		var h: float = f["t"]
		if s.material_overlay is ShaderMaterial: (s.material_overlay as ShaderMaterial).set_shader_parameter("w", 1.0 - smoothstep(WHITE, TO, h))
		s.offset = fx._rest(s) + Vector2(roundf(float(f["px"]) * sin(float(f["w"])) * maxf(0.0, 1.0 - h / LAST)), 0.0)
		fx.stage._follow(v) # 415z-8 (owner A1): its own shadow shakes with it and stays (415u: a copy that faded out)
