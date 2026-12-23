extends Control
# Set 339t r13 (owner: steel tribe = armour/toughness, not machines → GPT background pick 2 "rock cliffs + iron-ore
# crystals" · J1 crystals glint + dust floats · only while hovered). Claude's own code, no outside source. Set 339v:
# in the game (shop hover card). Child of the steel card's Body (NineFrame), same placement as fire_rig.gd / gear_rig.gd:
# Body shows card_body_steel_ore.png (the whole new painting, crystals included); this node only ADDS light on top:
#  · 7 crystal pieces (white, alpha = facet brightness) drawn with ore_glint.gdshader → a light band sweeps across each
#    cluster in turn (own phase), additive, so at rest nothing is drawn = the painted card
#  · child "Dust": small soft silver motes rise slowly and sway, fade in/out
# Pieces + rig data: data/ui_shop/card3d/ore_rig/ (copied from claude/preview-set339/s339t/r13/, cut_ore.py).

const DIR := "res://data/ui_shop/card3d/ore_rig/"
const GLINT := preload("res://scripts/ui/card3d/ore_glint.gdshader")

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var freq := 1.0 # r14b (owner: frequency slider, all tribes): how often the events happen, 1 = as before (card3d.gd sets it)
var dust_count := 16
var rise_px := 46.0 # texture px a mote climbs per life

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _pieces := [] # {tex, pos, ph}
var _mat := ShaderMaterial.new()
var _dust_node := Control.new()
var _dust := [] # {pos, period, ph, size, drift}
var _dot: ImageTexture
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat.shader = GLINT
	material = _mat
	_dust_node.name = "Dust"
	_dust_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dust_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dust_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_dust_node.use_parent_material = false
	_dust_node.draw.connect(_draw_dust)
	add_child(_dust_node)
	_dot = _make_dot()
	var f := FileAccess.open(DIR + "ore_rig.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if not data is Dictionary or not (data as Dictionary).get("pieces") is Array:
		push_warning("ore_rig.json missing or bad")
		return
	_tw = float(data["size"][0])
	_th = float(data["size"][1])
	base_tex = _load(DIR + str(data.get("base", "card_body_steel_ore.png")))
	var i := 0
	for p in data["pieces"]:
		if not p is Dictionary or str(p.get("kind")) != "crystal":
			continue
		var tex := _load(DIR + str(p.get("file", "")))
		if tex == null:
			continue
		# phases spread so the clusters glint one after another (left/right alternating)
		_pieces.append({"tex": tex, "pos": Vector2(float(p["x"]), float(p["y"])), "ph": fmod(i * 0.37, 1.0)})
		i += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 339013
	for k in dust_count:
		var left := k % 2 == 0
		_dust.append({"pos": Vector2(rng.randf_range(20, 130) if left else rng.randf_range(330, 440), rng.randf_range(150, 330)),
			"period": rng.randf_range(3.0, 5.0), "ph": rng.randf(), "size": rng.randf_range(1.0, 2.2),
			"drift": rng.randf_range(-10, 10)})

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
	_mat.set_shader_parameter("freq", freq)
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
	if body == null or amount <= 0.001:
		return
	var sl := _slope()
	for p in _pieces:
		var o: Vector2 = p["pos"]
		draw_set_transform_matrix(Transform2D(Vector2(sl.x, 0), Vector2(0, sl.y), _map(o)))
		draw_texture(p["tex"], Vector2.ZERO, Color(float(p["ph"]), 1, 1, 1))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_dust() -> void:
	if body == null or amount <= 0.001:
		return
	var sl := _slope()
	var w := minf(amount, 1.0)
	for e in _dust:
		var c := fmod(_t / float(e["period"]) + float(e["ph"]), 1.0)
		var tp := (e["pos"] as Vector2) + Vector2(float(e["drift"]) * c + sin((c + float(e["ph"])) * TAU) * 3.0, -rise_px * c)
		var al := smoothstep(0.0, 0.2, c) * (1.0 - smoothstep(0.6, 1.0, c)) * 0.6 * w
		var s := float(e["size"])
		var at := _map(tp)
		var hs := Vector2(s * sl.x, s * sl.y) * 2.0
		_dust_node.draw_texture_rect(_dot, Rect2(at - hs, hs * 2.0), false, Color(0.85, 0.9, 1.0, al))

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
