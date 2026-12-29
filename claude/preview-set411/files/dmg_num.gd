extends Control
# Set 411b SAMPLE (owner 25 Dec: D1): the damage number of a hit, on the creature that was hit. Shown only, changes no result.
# Timing measured on the look reference: it comes up right after the flash, stands still 0.17 s after the hit, then fades.
# Digits = dmg_digits.gd (the game's own px_num digits, thicker edge). Every move is a whole dot, so the digits stay sharp.
# Place: the creature's own centre line, middle of its body (above the head they land on the HP bar of the lane behind); more hits at once stack upwards (3 at most).
const PXN := preload("res://scripts/ui/dmg_digits.gd")
const AFX := preload("res://scripts/ui/attack_fx.gd")
const MOST := 3
const T_IN := 0.10
const T_REST := 0.17
const T_OUT := 0.62
const T_END := 0.86
const COLS := {"burn": Color8(255, 158, 74), "shock": Color8(255, 226, 92), "storm": Color8(150, 232, 255)} # others = white

var stage: Node3D
var hold := false # shots: time moves only by seek()
var rate := 1.0
var live: Array = []

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func clear() -> void:
	for f in live: (f["n"] as Node).queue_free()
	live = []

func pop(group: String, id: Variant, text: String, why: String, big: bool) -> void:
	if stage == null or stage.unit(group, id) == null:
		return
	var mine := live.filter(func(f): return f["g"] == group and f["id"] == id)
	if mine.size() >= MOST:
		(mine[0]["n"] as Node).queue_free()
		live.erase(mine[0])
		mine.remove_at(0)
	var used := mine.map(func(f): return f["slot"])
	var slot := 0
	while slot in used: slot += 1
	var n: Control = PXN.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.text = text
	n.color = COLS.get(why, Color(1, 1, 1))
	n.shade = 1
	n.shadow = false
	n.light = Color(1, 1, 1)
	n.dark = (n.color as Color).lerp(Color8(92, 170, 235), 0.55) if big else Color(0, 0, 0, 0)
	n.modulate.a = 0.0
	add_child(n)
	live.append({"n": n, "g": group, "id": id, "t": -0.05 * slot, "slot": slot, "px": 4 if big else (3 if why == "hit" else 2)})
	_step(0.0)

func seek(dt: float) -> void:
	_step(dt)

func _process(delta: float) -> void:
	if not hold and not live.is_empty():
		_step(delta * clampf(rate, 0.0, 2.0))

func _step(dt: float) -> void:
	var one := get_viewport().get_final_transform().get_scale().x # screen px per unit here
	var tall := float(get_viewport().get_visible_rect().size.y) * one
	var inv := get_global_transform().affine_inverse()
	var keep := []
	for f in live:
		f["t"] = float(f["t"]) + dt
		var v: Variant = stage.unit(f["g"], f["id"])
		var n: Control = f["n"]
		if v == null or float(f["t"]) >= T_END or not is_instance_valid(v["spr"]):
			n.queue_free()
			continue
		keep.append(f)
		var t: float = maxf(0.0, f["t"])
		var dot := maxf(1.0, roundf(float(f["px"]) * tall / 1061.0)) / one
		if not is_equal_approx(n.dot, dot): n.dot = dot
		n.size = n.custom_minimum_size
		var b: Rect2 = AFX.body(v["spr"])
		var p: Vector2 = stage.on_screen(v["home"] + Vector3.RIGHT * b.get_center().x + AFX._up() * b.get_center().y)
		# rises 5 dots, 2 dots too far, back, stands; drifts up while it fades
		var up := lerpf(-5.0, 2.0, t / T_IN) if t < T_IN else (lerpf(2.0, 0.0, (t - T_IN) / (T_REST - T_IN)) if t < T_REST else (0.0 if t < T_OUT else 4.0 * (t - T_OUT) / (T_END - T_OUT)))
		var at := inv * p - Vector2(n.size.x * 0.5, n.size.y * 0.5 + (roundf(up) + 11.0 * float(f["slot"])) * dot)
		n.position = (at * one).round() / one
		n.modulate.a = 0.0 if float(f["t"]) < 0.0 else minf(smoothstep(0.0, T_IN, t), 1.0 - smoothstep(T_OUT, T_END, t))
	live = keep
