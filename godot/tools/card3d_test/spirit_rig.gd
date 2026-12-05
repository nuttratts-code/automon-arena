extends Control
# Set 339u (owner: spirit card — H1 the 4 purple wisps flow slowly like the wind card · orbs do NOT float, they BLINK in
# place on their own random times (like bolt b) · D1 bottom dash strip removed · only while hovered). Claude's own code,
# no outside source. TEST ONLY (godot/tools/, never exported). Built from wind_rig.gd: wisps = wind_piece.gdshader with
# slower, softer uniforms; child "Orbs" draws the 8 cut orbs with orb_blink.gdshader. Body shows card_body_spirit_base.png
# (r10 base, rows >= 344 cleared) → at rest = the painted card. Pieces: tools/card3d_test/spirit_rig/ (r17/prep_spirit.py).

const DIR := "res://tools/card3d_test/spirit_rig/"
const SHADER := preload("res://tools/card3d_test/wind_piece.gdshader")
const ORB := preload("res://tools/card3d_test/orb_blink.gdshader")

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var freq := 1.0 # r14b frequency slider: here = how often the orbs blink

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _pieces := [] # {tex, pos, col}
var _mat := ShaderMaterial.new()
var _orb_node := Control.new()
var _orb_mat := ShaderMaterial.new()
var _orbs := [] # {tex, pos, col}
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat.shader = SHADER
	material = _mat
	_mat.set_shader_parameter("speed", 0.35) # H1: slower + softer than the wind card
	_mat.set_shader_parameter("flow", 0.15)
	_mat.set_shader_parameter("bend", 0.035)
	_orb_node.name = "Orbs"
	_orb_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_orb_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_orb_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_orb_mat.shader = ORB
	_orb_node.material = _orb_mat
	_orb_node.draw.connect(_draw_orbs)
	add_child(_orb_node)
	var f := FileAccess.open(DIR + "spirit_rig.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if not data is Dictionary or not (data as Dictionary).get("pieces") is Array:
		push_warning("spirit_rig.json missing or bad")
		return
	_tw = float(data["size"][0])
	_th = float(data["size"][1])
	base_tex = _load(DIR + str(data.get("base", "card_body_spirit_base.png")))
	var n_orb := 0
	for p in data["pieces"]:
		if not p is Dictionary:
			continue
		var tex := _load(DIR + str(p.get("file", "")))
		if tex == null:
			continue
		if str(p.get("kind")) == "orb":
			n_orb += 1
			_orbs.append({"tex": tex, "pos": Vector2(float(p["x"]), float(p["y"])), "col": Color(n_orb * 0.113, 1, 1, 1)})
			continue
		var w := maxf(float(p.get("w", 1)), 1.0)
		var h := maxf(float(p.get("h", 1)), 1.0)
		var piv: Array = p.get("pivot", [0, 0])
		var pv := Vector2(float(piv[0]), float(piv[1]))
		# direction = pivot → the box corner farthest from it (wisps run corner to corner)
		var far := Vector2(w if pv.x < w * 0.5 else 0.0, h if pv.y < h * 0.5 else 0.0) * 0.85 + Vector2(w, h) * 0.075
		var dir_px := (far - pv).normalized()
		var dir_uv := Vector2(dir_px.x / w, dir_px.y / h).normalized()
		var col := Color(0.5 + 0.5 * dir_uv.x, 0.5 + 0.5 * dir_uv.y, pv.x / w, pv.y / h)
		var pos := Vector2(float(p["x"]), float(p["y"]))
		_pieces.append({"tex": tex, "pos": pos, "col": col})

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

func _process(dt: float) -> void:
	if body == null:
		return
	_t += dt * clampf(amount, 0.0, 1.5)
	_mat.set_shader_parameter("amount", amount)
	_mat.set_shader_parameter("t", _t)
	_orb_mat.set_shader_parameter("amount", amount)
	_orb_mat.set_shader_parameter("t", _t)
	_orb_mat.set_shader_parameter("freq", freq)
	queue_redraw()
	_orb_node.queue_redraw()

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
	for p in _pieces:
		draw_set_transform_matrix(Transform2D(Vector2(sl.x, 0), Vector2(0, sl.y), _map(p["pos"])))
		draw_texture(p["tex"], Vector2.ZERO, p["col"])
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_orbs() -> void:
	if body == null:
		return
	var sl := _slope()
	for p in _orbs:
		_orb_node.draw_set_transform_matrix(Transform2D(Vector2(sl.x, 0), Vector2(0, sl.y), _map(p["pos"])))
		_orb_node.draw_texture(p["tex"], Vector2.ZERO, p["col"])
	_orb_node.draw_set_transform_matrix(Transform2D.IDENTITY)
