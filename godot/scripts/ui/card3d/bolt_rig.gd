extends Control
# Set 339t r14 (owner: r10 bolt cut OK · C1 light runs along the bolts now and then + the small bits flicker · only while
# hovered · strength like fire). Claude's own code, no outside source. Set 339v: moved from tools/card3d_test into the game (shop hover card).
# Child of the bolt card's Body (NineFrame), same placement as fire_rig.gd / ore_rig.gd: Body shows card_body_bolt_base.png
# (bolts + bits taken out, holes filled) and this node draws the 4 cut pieces back on top with bolt_piece.gdshader —
# at rest = the painted card. Pieces + rig data: data/ui_shop/card3d/bolt_rig/ (copied from claude/preview-set339/s339t/r15/bolt/).
# Set 339u (owner: EVERY line flashes · E1 each line on its own time · F2 faint lines flash softer): re-cut = 9 lines
# (trunks + faint branches, one piece per connected line), each with its own phase + strength from bolt_rig.json.

const DIR := "res://data/ui_shop/card3d/bolt_rig/"
const SHADER := preload("res://scripts/ui/card3d/bolt_piece.gdshader")

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var freq := 1.0 # r14b (owner: frequency slider, all tribes): how often the events happen, 1 = as before (card3d.gd sets it)

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _pieces := [] # {tex, pos, col}
var _mat := ShaderMaterial.new()
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat.shader = SHADER
	material = _mat
	var f := FileAccess.open(DIR + "bolt_rig.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if not data is Dictionary or not (data as Dictionary).get("pieces") is Array:
		push_warning("bolt_rig.json missing or bad")
		return
	_tw = float(data["size"][0])
	_th = float(data["size"][1])
	base_tex = _load(DIR + "card_body_bolt_base.png")
	for p in data["pieces"]:
		if not p is Dictionary:
			continue
		var file := str(p.get("file", ""))
		var tex := _load(DIR + file)
		if tex == null:
			continue
		var w := maxf(float(p.get("w", 1)), 1.0)
		var h := maxf(float(p.get("h", 1)), 1.0)
		var piv: Array = p.get("pivot", [0, 0])
		# modulate carries data, not colour: r phase (own time per line), g/b pivot UV, a strength (F2)
		var col := Color(clampf(float(p.get("phase", 0.0)), 0.0, 1.0), float(piv[0]) / w, float(piv[1]) / h,
			clampf(float(p.get("strength", 1.0)), 0.05, 1.0))
		_pieces.append({"tex": tex, "pos": Vector2(float(p["x"]), float(p["y"])), "col": col})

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

# texture px → Body-local units (same split as NineFrame.paint_nine, as in fire_rig.gd / ore_rig.gd)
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

# s342n (owner A1, 6 Dec): reroll hitch = every card that changed tribe rebuilt this rig's pictures in one frame
# (fiend 115 ms, fire 37 ms ...). The slow helpers now keep their result in one cache shared by every card (same files +
# fixed seeds = same pictures); shop_card3d.gd builds each rig once at start so a reroll only reuses them.
static var _cache := {}
static func _load(path: String) -> Texture2D:
	var k = ["_load", path]
	if not _cache.has(k):
		_cache[k] = _load_raw(path)
	return _cache[k]
