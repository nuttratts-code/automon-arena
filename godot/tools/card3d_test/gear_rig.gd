extends Control
# Set 339t r11 (owner: "show the steel gears turning first" · A1 in the card test scene · B1 the two gears turn opposite ways
# · C3 one tooth at a time, like a clock · D1 only while hovered). Claude's own code, no outside source. TEST ONLY
# (godot/tools/, never exported). Child of the steel card's Body (NineFrame), same placement as fire_rig.gd: Body shows
# card_body_steel_base.png (no gears) and this node draws the 2 gears (cut + rebuilt to full 12-tooth rings, r10) on top,
# drawn round (owner E1: the body is squeezed sideways on the card, a squeezed gear bent its teeth while turning). Hovered: each gear clicks one tooth (30°) forward, with a small
# overshoot, then waits; gear 1 clockwise, gear 2 the other way. Unhovered: the running click finishes, then the gears stay
# at a whole tooth (looks the same as the start) and go back to 0 when the hover has fully faded.
# Pieces + rig data: tools/card3d_test/steel_rig/ (copied from claude/preview-set339/s339t/r10/steel/).

const DIR := "res://tools/card3d_test/steel_rig/"

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var tick_every := 1.5 # seconds between clicks at amount 1 (strength 1.5 → 1.0 s)
var tick_time := 0.22 # one click's duration

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _gears := [] # {tex, pos, pivot, step(rad), dir, from, to, t, wait}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var f := FileAccess.open(DIR + "steel_rig.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if not data is Dictionary or not (data as Dictionary).get("pieces") is Array:
		push_warning("steel_rig.json missing or bad")
		return
	_tw = float(data["size"][0])
	_th = float(data["size"][1])
	base_tex = _load(DIR + "card_body_steel_base.png")
	var i := 0
	for p in data["pieces"]:
		if not p is Dictionary or str(p.get("kind")) != "gear":
			continue
		var tex := _load(DIR + str(p.get("file", "")))
		if tex == null:
			continue
		var teeth := maxi(int(p.get("teeth", 12)), 1)
		_gears.append({"tex": tex, "pos": Vector2(float(p["x"]), float(p["y"])),
			"pivot": Vector2(float(p["pivot"][0]), float(p["pivot"][1])), "step": TAU / teeth,
			"dir": 1.0 if i % 2 == 0 else -1.0, "from": 0.0, "to": 0.0, "t": 1.0, "wait": 0.15 + 0.35 * i})
		i += 1

static func _load(path: String) -> Texture2D:
	var t := load(path) as Texture2D if ResourceLoader.exists(path) else null
	var img: Image = t.get_image() if t != null else null
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

# click curve: fast start, slight overshoot, settles on the next tooth
static func _click(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	var c := 2.2
	var u := k - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u

func _angle(g: Dictionary) -> float:
	return lerpf(float(g["from"]), float(g["to"]), _click(float(g["t"])))

func _process(dt: float) -> void:
	if body == null or _gears.is_empty():
		return
	var moving := false
	for g in _gears:
		if float(g["t"]) < 1.0:
			g["t"] = minf(float(g["t"]) + dt / tick_time, 1.0)
			moving = true
		elif amount > 0.05:
			g["wait"] = float(g["wait"]) - dt * amount
			if float(g["wait"]) <= 0.0:
				g["wait"] = tick_every
				g["from"] = g["to"]
				g["to"] = float(g["to"]) + float(g["step"]) * float(g["dir"])
				g["t"] = 0.0
				moving = true
		elif amount <= 0.001 and float(g["to"]) != 0.0:
			g["from"] = 0.0 # whole teeth look the same: back to the painted pose
			g["to"] = 0.0
			g["wait"] = 0.15 + 0.35 * _gears.find(g)
			moving = true
	if moving:
		queue_redraw()

# texture px → Body-local units (same split as NineFrame.paint_nine, as in fire_rig.gd)
func _map(p: Vector2) -> Vector2:
	var r := body.frame_rect()
	var m := body.margin_px
	var d := minf(m * body.corner_scale, minf(r.size.x, r.size.y) * 0.5)
	return Vector2(_axis(p.x, m, d, _tw, r.position.x, r.size.x), _axis(p.y, m, d, _th, r.position.y, r.size.y))

static func _axis(v: float, m: float, d: float, t: float, o: float, s: float) -> float:
	if v < m:
		return o + v / m * d
	if v > t - m:
		return o + s - d + (v - (t - m)) / m * d
	return o + d + (v - m) / (t - 2.0 * m) * (s - 2.0 * d)

func _slope() -> Vector2:
	var r := body.frame_rect()
	var d := minf(body.margin_px * body.corner_scale, minf(r.size.x, r.size.y) * 0.5)
	return Vector2((r.size.x - 2.0 * d) / (_tw - 2.0 * body.margin_px), (r.size.y - 2.0 * d) / (_th - 2.0 * body.margin_px))

func _draw() -> void:
	if body == null:
		return
	var sl := _slope()
	for g in _gears:
		var piv: Vector2 = g["pivot"]
		# r11 owner E1: the body is squeezed ~21 % sideways on the card, so a gear rotated in texture px would bend its teeth
		# while turning → draw it ROUND (one scale = geometric mean of the two slopes) and rotate it on screen
		var k := sqrt(sl.x * sl.y)
		var screen := Transform2D(_angle(g), Vector2(k, k), 0.0, _map((g["pos"] as Vector2) + piv))
		draw_set_transform_matrix(screen * Transform2D.IDENTITY.translated(-piv))
		draw_texture(g["tex"], Vector2.ZERO)
	draw_set_transform_matrix(Transform2D.IDENTITY)
