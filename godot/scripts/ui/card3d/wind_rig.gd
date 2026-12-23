extends Control
# Set 339u (owner: wind card — NO leaves (pieces and painting) · A1 colour flows along each wisp + slight bend · B1 dust
# blows along the nearest wisp · C1 soft light-green motes · D1 bottom dash strip removed · only while hovered).
# Claude's own code, no outside source. Set 339v: moved from tools/card3d_test into the game (shop hover card). Child of the wind card's Body
# (NineFrame), same placement as fire_rig.gd / bolt_rig.gd: Body shows card_body_wind_base.png (wisps + leaves taken out,
# holes filled, rows >= 344 cleared) and this node draws the 5 wisps back on top with wind_piece.gdshader — at rest = the
# painted card without leaves. Child "Dust" = soft motes travelling along their wisp's direction, fading in/out.
# Pieces + rig data: data/ui_shop/card3d/wind_rig/ (from claude/preview-set339/s339t/r10/wind/, r16/prep_wind.py).

const DIR := "res://data/ui_shop/card3d/wind_rig/"
const SHADER := preload("res://scripts/ui/card3d/wind_piece.gdshader")

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var freq := 1.0 # r14b frequency slider: here = how often dust motes pass (life ÷ freq)
var dust_count := 18
var travel_px := 90.0 # texture px a mote travels per life

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _pieces := [] # {tex, pos, col}
var _wisps := [] # {start, dir, len} in texture px, for the dust
var _mat := ShaderMaterial.new()
var _dust_node := Control.new()
var _dust := [] # {wisp, off, period, ph, size, side}
var _dot: ImageTexture
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat.shader = SHADER
	material = _mat
	_dust_node.name = "Dust"
	_dust_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dust_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dust_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_dust_node.use_parent_material = false
	_dust_node.draw.connect(_draw_dust)
	add_child(_dust_node)
	_dot = _make_dot()
	var f := FileAccess.open(DIR + "wind_rig.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if not data is Dictionary or not (data as Dictionary).get("pieces") is Array:
		push_warning("wind_rig.json missing or bad")
		return
	_tw = float(data["size"][0])
	_th = float(data["size"][1])
	base_tex = _load(DIR + str(data.get("base", "card_body_wind_base.png")))
	for p in data["pieces"]:
		if not p is Dictionary or str(p.get("kind")) != "wisp": # owner: no leaves
			continue
		var tex := _load(DIR + str(p.get("file", "")))
		if tex == null:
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
		_wisps.append({"start": pos + pv, "dir": dir_px, "len": (far - pv).length()})
	var rng := RandomNumberGenerator.new()
	rng.seed = 339016
	for k in dust_count:
		_dust.append({"wisp": k % maxi(_wisps.size(), 1), "off": rng.randf_range(-0.1, 0.7), "period": rng.randf_range(1.6, 2.6),
			"ph": rng.randf(), "size": rng.randf_range(1.0, 2.0), "side": rng.randf_range(-14.0, 14.0)})

static func _make_dot_raw() -> ImageTexture:
	var n := 16
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
			var a := clampf(1.0 - r, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	return ImageTexture.create_from_image(img)

static func _load_raw(path: String) -> Texture2D:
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
	queue_redraw()
	_dust_node.queue_redraw()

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

func _draw_dust() -> void:
	if body == null or amount <= 0.001 or _wisps.is_empty():
		return
	var sl := _slope()
	var w := minf(amount, 1.0)
	var fq := clampf(freq, 0.25, 3.0)
	for e in _dust:
		var ws: Dictionary = _wisps[int(e["wisp"])]
		var c := fmod(_t * fq / float(e["period"]) + float(e["ph"]), 1.0)
		var dir: Vector2 = ws["dir"]
		var nrm := Vector2(-dir.y, dir.x)
		var along := float(ws["len"]) * float(e["off"]) + travel_px * c
		var wave := sin((c * 2.0 + float(e["ph"])) * TAU) * 4.0
		var tp: Vector2 = (ws["start"] as Vector2) + dir * along + nrm * (float(e["side"]) + wave)
		if tp.x < 16.0 or tp.x > _tw - 16.0 or tp.y < 10.0 or tp.y > 330.0:
			continue
		var al := smoothstep(0.0, 0.2, c) * (1.0 - smoothstep(0.55, 1.0, c)) * 0.65 * w
		var s := float(e["size"])
		var at := _map(tp)
		var hs := Vector2(s * sl.x, s * sl.y) * 2.0
		_dust_node.draw_texture_rect(_dot, Rect2(at - hs, hs * 2.0), false, Color(0.78, 1.0, 0.88, al))

# s342n (owner A1, 6 Dec): reroll hitch = every card that changed tribe rebuilt this rig's pictures in one frame
# (fiend 115 ms, fire 37 ms ...). The slow helpers now keep their result in one cache shared by every card (same files +
# fixed seeds = same pictures); shop_card3d.gd builds each rig once at start so a reroll only reuses them.
static var _cache := {}
static func _load(path: String) -> Texture2D:
	var k = ["_load", path]
	if not _cache.has(k):
		_cache[k] = _load_raw(path)
	return _cache[k]

static func _make_dot() -> ImageTexture:
	var k = ["_make_dot", 0]
	if not _cache.has(k):
		_cache[k] = _make_dot_raw()
	return _cache[k]
