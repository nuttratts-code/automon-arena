extends Control
# Set 339u (owner: spirit card — H1 the 4 purple wisps flow slowly like the wind card · orbs do NOT float, they BLINK in
# place on their own random times (like bolt b) · D1 bottom dash strip removed · only while hovered). Claude's own code,
# no outside source. 339u b (owner: wisps too faint → J1 rise + fade + come back · blink not pretty → K1 slow breathing
# glow + halo): wisps = spirit_wisp.gdshader, two rising copies; orbs breathe; child "Halo" = soft additive glow per orb.
# Set 339v: moved from tools/card3d_test into the game (shop hover card). Built from wind_rig.gd: wisps = wind_piece.gdshader with
# slower, softer uniforms; child "Orbs" draws the 8 cut orbs (339u e: untouched; orb_blink.gdshader removed). Body shows card_body_spirit_base.png
# (r10 base, rows >= 344 cleared) → at rest = the painted card. Pieces: data/ui_shop/card3d/spirit_rig/ (r17/prep_spirit.py).
# 339u e (owner A1: standard glow recipe, used for every glow from now on): the cut orbs are drawn UNTOUCHED (no shader);
# glow = separate additive sprites ON TOP — 2 layers (small bright core + wide faint halo), Gaussian falloff that reaches
# exactly 0 at the sprite edge (no visible rim), brightness = smooth noise (3 slow sines at unrelated speeds, own phases per
# orb) kept between 55 % and 100 % (never dark), core grows 1.00–1.08 × and turns whiter at the peak.
# 339u f (owner): orbs + glow wander slowly ~10 px around their spot (_wander); orb rings filled out of the base (r18).

const DIR := "res://data/ui_shop/card3d/spirit_rig/"
const SHADER := preload("res://scripts/ui/card3d/spirit_wisp.gdshader")

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var freq := 1.0 # r14b frequency slider: here = how often the orbs blink

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _pieces := [] # {tex, pos, col}
var _mat := ShaderMaterial.new()
var _orb_node := Control.new()
var _orbs := [] # {tex, pos, col, size}
var _halo_node := Control.new()
var _dot: ImageTexture
var rise_px := 34.0 # J1: texture px a wisp rises per life
var life_s := 3.2 # J1: clock seconds per rise
var _t := 0.0
var wander_px := 10.0 # 339u f (owner: orbs float slowly around their spot, ~10 texture px)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat.shader = SHADER
	material = _mat
	_orb_node.name = "Orbs"
	_orb_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_orb_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_orb_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_orb_node.draw.connect(_draw_orbs)
	add_child(_orb_node)
	_halo_node.name = "Glow" # 339u e: additive, drawn after (over) the orbs
	_halo_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_halo_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_halo_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_halo_node.material = add
	_halo_node.draw.connect(_draw_halo)
	add_child(_halo_node)
	_dot = _make_dot()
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
			_orbs.append({"tex": tex, "pos": Vector2(float(p["x"]), float(p["y"])), "col": Color(0, fposmod(n_orb * 0.618, 1.0), fposmod(n_orb * 0.377 + 0.11, 1.0), 1), # g period mix, b phase
				"size": Vector2(float(p.get("w", 8)), float(p.get("h", 8)))})
			continue
		var w := maxf(float(p.get("w", 1)), 1.0)
		var h := maxf(float(p.get("h", 1)), 1.0)
		var piv: Array = p.get("pivot", [0, 0])
		var pv := Vector2(float(piv[0]), float(piv[1]))
		# direction = pivot → the box corner farthest from it (wisps run corner to corner)
		var far := Vector2(w if pv.x < w * 0.5 else 0.0, h if pv.y < h * 0.5 else 0.0) * 0.85 + Vector2(w, h) * 0.075
		var dir_px := (far - pv).normalized()
		var dir_uv := Vector2(dir_px.x / w, dir_px.y / h).normalized()
		var col := Color(0.5 + 0.5 * dir_uv.x, 0.5 + 0.5 * dir_uv.y, pv.x / w, 1.0) # a = fade, set per copy in _draw
		var pos := Vector2(float(p["x"]), float(p["y"]))
		_pieces.append({"tex": tex, "pos": pos, "col": col, "ph": _pieces.size() * 0.29})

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
	# 339u n (owner: fix spirit like fiend n): the clock starts from 0 at every hover start → wisp copies start at the
	# still wisp, orbs start at their painted spots
	if amount <= 0.001:
		_t = 0.0
	_t += dt * clampf(amount, 0.0, 1.5)
	_mat.set_shader_parameter("amount", amount)
	_mat.set_shader_parameter("t", _t)
	queue_redraw()
	_orb_node.queue_redraw()
	_halo_node.queue_redraw()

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
	var w := clampf(amount, 0.0, 1.0)
	for p in _pieces:
		var col: Color = p["col"]
		# 339u n: the still wisp stays at its painted spot while hovered (was: faded out while the copies, already
		# part-way up, faded in → the picture jumped); the copies peel off it after their own delay
		var a0 := col.a
		draw_set_transform_matrix(Transform2D(Vector2(sl.x, 0), Vector2(0, sl.y), _map(p["pos"])))
		draw_texture(p["tex"], Vector2.ZERO, col)
		if w > 0.001: # J1: two copies half a life apart, each rises + fades in/out
			for k in 2:
				var raw := _t / life_s - float(p["ph"]) * 0.5 - k * 0.5
				if raw < 0.0:
					continue
				var c := fmod(raw, 1.0)
				col.a = a0 * w * smoothstep(0.0, 0.3, c) * (1.0 - smoothstep(0.55, 1.0, c))
				var pos: Vector2 = p["pos"] + Vector2(0, -rise_px * c)
				draw_set_transform_matrix(Transform2D(Vector2(sl.x, 0), Vector2(0, sl.y), _map(pos)))
				draw_texture(p["tex"], Vector2.ZERO, col)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_orbs() -> void:
	if body == null:
		return
	var sl := _slope()
	for p in _orbs:
		_orb_node.draw_set_transform_matrix(Transform2D(Vector2(sl.x, 0), Vector2(0, sl.y), _map(p["pos"] + _wander(p))))
		_orb_node.draw_texture(p["tex"], Vector2.ZERO) # untouched = the painted orb
	_orb_node.draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_halo() -> void: # 339u e: core + halo per orb, additive, smooth-noise brightness
	if body == null or amount <= 0.001:
		return
	var sl := _slope()
	var w := minf(amount, 1.0)
	for p in _orbs:
		var oc: Color = p["col"]
		# 339u g (owner: "not random, they all come together"): measured = phases differed but the 55 % floor kept all 8 lit
		# all the time → twinkle: own speed per orb (0.7–1.3 ×), glow only rises when the noise passes 0.55, floor 15 %
		# (owner pick) → ~2 of 8 lit at a time, each on its own times, smooth in and out
		var nraw := glow_noise(_t * freq * (0.7 + 0.6 * oc.b), oc.g * 10.0, oc.b * 10.0)
		var n := smoothstep(0.55, 0.92, nraw)
		var b := 0.15 + 0.85 * n
		var sz: Vector2 = p["size"]
		var ctr: Vector2 = _map(p["pos"] + _wander(p) + sz * 0.5)
		var d := maxf(sz.x, sz.y)
		var rh := d * 1.35 # halo radius (texture px)
		_halo_node.draw_texture_rect(_dot, Rect2(ctr - Vector2(rh * sl.x, rh * sl.y), Vector2(rh * sl.x, rh * sl.y) * 2.0), false,
			Color(0.62, 0.42, 1.0, 0.38 * b * w * smoothstep(0.0, 0.6, _t)))
		var rc := d * 0.5 * (1.0 + 0.08 * n) # core radius
		var cc := Color(0.82, 0.7, 1.0).lerp(Color(1, 1, 1), 0.6 * n)
		cc.a = 0.7 * b * w * smoothstep(0.0, 0.6, _t) # 339u n: halos grow in over the first 0.6 clock s (no pop)
		_halo_node.draw_texture_rect(_dot, Rect2(ctr - Vector2(rc * sl.x, rc * sl.y), Vector2(rc * sl.x, rc * sl.y) * 2.0), false, cc)

# 339u f: slow wander around the painted spot (texture px) — two slow sines per axis at unrelated speeds, own phases per
# orb, so each orb drifts its own never-repeating loop; × hover so the orb sits at its painted spot at rest
func _wander(p: Dictionary) -> Vector2:
	var oc: Color = p["col"]
	var a := oc.g * 13.0
	var b := oc.b * 17.0
	var t := _t
	var x := sin(t * 0.31 + a) * 0.65 + sin(t * 0.53 + b * 1.3) * 0.35
	var y := sin(t * 0.27 + b) * 0.65 + sin(t * 0.47 + a * 1.7) * 0.35
	return Vector2(x, y) * wander_px * clampf(amount, 0.0, 1.0)

# smooth noise 0..1: three slow sines at unrelated speeds (1 · 1.618 · 2.718 ratio), own phases → no repeat, no jumps
static func glow_noise(t: float, ph1: float, ph2: float) -> float:
	var v := sin(t * 0.9 + ph1) * 0.5 + sin(t * 1.456 + ph2) * 0.3 + sin(t * 2.446 + ph1 * 1.7 + ph2) * 0.2
	var n := clampf(v * 0.5 + 0.5, 0.0, 1.0)
	return n * n * (3.0 - 2.0 * n)

# Gaussian dot: exp(-4.6 r²) shifted + rescaled so it is exactly 0 at the edge (r = 1) → no rim
static func _make_dot_raw() -> ImageTexture:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var e := exp(-4.6)
	for y in n:
		for x in n:
			var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
			var a := maxf((exp(-4.6 * r * r) - e) / (1.0 - e), 0.0) if r < 1.0 else 0.0
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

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
