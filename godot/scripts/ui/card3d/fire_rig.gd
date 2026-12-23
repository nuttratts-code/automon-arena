extends Control
# Set 339t round 4 (owner: rig the cut fire pieces · A1 bits = the cut embers, small · B1 rig only, r2 flow shader removed).
# Claude's own code, no outside source. Set 339v: moved from tools/card3d_test into the game (shop hover card).
# Child of the fire card's Body (NineFrame): Body shows card_body_fire_base.png (no flames, no embers) and this node draws
# the 7 flame pieces + 8 embers on top, placed through the same nine-slice mapping as Body, so at rest the card looks exactly
# like the painted original. While hovered (amount > 0):
#  · flames sway + stretch from their pivot (lowest point), each with its own phase, and throw small bits off their tips
#  · round 5 (owner A1 "blinks, doesn't burn"): no brightness blinking; the fire inside each flame flows up and its outline
#    licks (flame_piece.gdshader on this node) · embers + bits are drawn by the child "Sparks" (no shader), on top
#  · embers rise smoothly, fade at the top and come back at their own spot
# Pieces + rig data: data/ui_shop/card3d/fire_rig/ (copied from claude/preview-set339/s339t/r3/, positions on the 460×364 texture).

const DIR := "res://data/ui_shop/card3d/fire_rig/"
const FLAME := preload("res://scripts/ui/card3d/flame_piece.gdshader")

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var freq := 1.0 # r14b (owner: frequency slider, all tribes): how often the events happen, 1 = as before (card3d.gd sets it)
var sway_deg := 7.0 # flame lean at amount 1 ("ชัดเจน")
var stretch := 0.14 # flame height change at amount 1
var rise_px := 90.0 # how far an ember climbs per cycle (texture px)

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _flames := [] # {tex, pos, pivot, tip, ph, sp, next}
var _embers := [] # {tex, pos(centre), ph, period, drift}
var _bits := [] # {tex, pos, vel, age, life, size}
var _ember_tex := []
var _t := 0.0
var _rng := RandomNumberGenerator.new()
var _mat: ShaderMaterial
var _sparks: Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat = ShaderMaterial.new()
	_mat.shader = FLAME
	material = _mat
	_sparks = Control.new()
	_sparks.name = "Sparks"
	_sparks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sparks.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sparks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sparks.draw.connect(_draw_sparks)
	add_child(_sparks)
	_rng.seed = 339
	var f := FileAccess.open(DIR + "fire_rig.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if not data is Dictionary or not (data as Dictionary).get("pieces") is Array:
		push_warning("fire_rig.json missing or bad")
		return
	_tw = float(data["size"][0])
	_th = float(data["size"][1])
	base_tex = _load(DIR + "card_body_fire_base.png")
	var i := 0
	for p in data["pieces"]:
		if not p is Dictionary:
			continue
		var img := _img(DIR + str(p.get("file", "")))
		if img == null:
			continue
		var tex := _tex(img)
		var pos := Vector2(float(p["x"]), float(p["y"]))
		var piv := Vector2(float(p["pivot"][0]), float(p["pivot"][1]))
		if str(p.get("kind")) == "ember":
			_ember_tex.append(tex)
			_embers.append({"tex": tex, "pos": pos + piv, "piv": piv, "ph": _rng.randf(), "period": _rng.randf_range(1.7, 2.6),
				"drift": _rng.randf_range(-12.0, 12.0)})
		else:
			_flames.append({"tex": tex, "pos": pos, "pivot": piv, "tip": _tip(img), "ph": float(i) * 1.7 + _rng.randf() * 2.0,
				"sp": _rng.randf_range(0.85, 1.2), "next": _rng.randf_range(0.1, 0.6), "big": img.get_width() * img.get_height() > 4000})
		i += 1

static func _tex_raw(img: Image) -> ImageTexture:
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _load(path: String) -> Texture2D:
	var img := _img(path)
	return null if img == null else _tex(img)

# imported texture → its image (own pieces in res://, never player files)
static func _img_raw(path: String) -> Image:
	var t := load(path) as Texture2D if ResourceLoader.exists(path) else null
	var img: Image = t.get_image() if t != null else null
	return null if img == null or img.is_empty() else img

# top of the flame (mean x of the highest mostly-opaque row), piece-local px
static func _tip_raw(img: Image) -> Vector2:
	for y in img.get_height():
		var sx := 0.0
		var n := 0
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				sx += x
				n += 1
		if n > 0:
			return Vector2(sx / n, y + 2.0)
	return Vector2(img.get_width() * 0.5, 0.0)

# texture px → Body-local units (same split as NineFrame.paint_nine)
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

func _slope() -> Vector2: # units per texture px in the stretched middle
	var r := body.frame_rect()
	var d := minf(body.margin_px * body.corner_scale, minf(r.size.x, r.size.y) * 0.5)
	return Vector2((r.size.x - 2.0 * d) / (_tw - 2.0 * body.margin_px), (r.size.y - 2.0 * d) / (_th - 2.0 * body.margin_px))

# flame pose in texture space (pivot stays put): lean + vertical stretch, narrower when taller
func _pose(fl: Dictionary, a: float) -> Transform2D:
	var t: float = _t * float(fl["sp"]) + float(fl["ph"])
	var lean := deg_to_rad(sway_deg) * a * (sin(t * 1.6) * 0.7 + sin(t * 2.7 + 0.8) * 0.3)
	var ky := 1.0 + stretch * a * (sin(t * 2.1 + 1.3) * 0.65 + sin(t * 3.9) * 0.35)
	var kx := 1.0 - (ky - 1.0) * 0.45
	return Transform2D.IDENTITY.translated(-fl["pivot"]).scaled(Vector2(kx, ky)).rotated(lean).translated(fl["pos"] + fl["pivot"])

func _process(dt: float) -> void:
	if body == null:
		return
	if amount > 0.001 or not _bits.is_empty():
		_t += dt
		if amount > 0.3:
			for fl in _flames:
				fl["next"] = float(fl["next"]) - dt
				if fl["next"] <= 0.0:
					fl["next"] = (_rng.randf_range(0.25, 0.55) if fl["big"] else _rng.randf_range(0.6, 1.2)) / maxf(freq, 0.05)
					var tip: Vector2 = _pose(fl, amount) * (fl["tip"] as Vector2)
					_bits.append({"tex": _ember_tex[_rng.randi() % _ember_tex.size()] if not _ember_tex.is_empty() else null,
						"pos": tip, "vel": Vector2(_rng.randf_range(-14.0, 14.0), -_rng.randf_range(45.0, 80.0)), "age": 0.0,
						"life": _rng.randf_range(0.8, 1.4), "size": _rng.randf_range(0.4, 0.6), "w": _rng.randf() * TAU})
		var keep := []
		for b in _bits:
			b["age"] = float(b["age"]) + dt
			if b["age"] < b["life"] and b["tex"] != null:
				b["pos"] = (b["pos"] as Vector2) + (b["vel"] as Vector2) * dt + Vector2(sin(_t * 5.0 + float(b["w"])) * 9.0 * dt, 0.0)
				keep.append(b)
		_bits = keep
		_redraw()
	elif _t != 0.0:
		_t = 0.0 # back to the painted pose
		_redraw()

func _redraw() -> void:
	_mat.set_shader_parameter("amount", amount)
	queue_redraw()
	_sparks.queue_redraw()

func _draw() -> void:
	if body == null:
		return
	var sl := _slope()
	var a := clampf(amount, 0.0, 1.5)
	for fl in _flames:
		var xf := _pose(fl, a)
		_put(self, fl["tex"], xf, fl["pivot"], sl, Color.WHITE)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_sparks() -> void:
	if body == null:
		return
	var sl := _slope()
	var a := clampf(amount, 0.0, 1.5)
	for e in _embers:
		var piv: Vector2 = e["piv"]
		var off := Vector2.ZERO
		var alpha := 1.0
		if a > 0.0:
			var c := fmod(_t / float(e["period"]) + float(e["ph"]), 1.0)
			var mv := Vector2(float(e["drift"]) * c + sin((c + float(e["ph"])) * TAU * 1.5) * 4.0, -rise_px * c)
			var ca := smoothstep(0.0, 0.12, c) * (1.0 - smoothstep(0.7, 1.0, c))
			var w := minf(a, 1.0)
			off = mv * w
			alpha = lerpf(1.0, ca, w)
		var xf := Transform2D.IDENTITY.translated((e["pos"] as Vector2) - piv + off)
		_put(_sparks, e["tex"], xf, piv, sl, Color(1, 1, 1, alpha))
	for b in _bits:
		var tex: Texture2D = b["tex"]
		var k := float(b["age"]) / float(b["life"])
		var al := smoothstep(0.0, 0.1, k) * (1.0 - smoothstep(0.55, 1.0, k))
		var s := float(b["size"]) * (1.0 - 0.4 * k)
		var hs := Vector2(tex.get_width(), tex.get_height()) * 0.5
		var xf := Transform2D.IDENTITY.translated(-hs).scaled(Vector2(s, s)).translated(b["pos"])
		_put(_sparks, tex, xf, hs, sl, Color(1.15, 1.05, 0.9, al))
	_sparks.draw_set_transform_matrix(Transform2D.IDENTITY)

# draw a texture whose piece-local px go through xf into texture space, then into Body units (local nine-slice slope
# around the piece's own origin so pieces near the rim still land on their spot)
func _put(ci: CanvasItem, tex: Texture2D, xf: Transform2D, at: Vector2, sl: Vector2, mod: Color) -> void:
	var o: Vector2 = xf * at
	var screen := Transform2D(Vector2(xf.x.x * sl.x, xf.x.y * sl.y), Vector2(xf.y.x * sl.x, xf.y.y * sl.y), _map(o))
	ci.draw_set_transform_matrix(screen * Transform2D.IDENTITY.translated(-at))
	ci.draw_texture(tex, Vector2.ZERO, mod)

# s342n (owner A1, 6 Dec): reroll hitch = every card that changed tribe rebuilt this rig's pictures in one frame
# (fiend 115 ms, fire 37 ms ...). The slow helpers now keep their result in one cache shared by every card (same files +
# fixed seeds = same pictures); shop_card3d.gd builds each rig once at start so a reroll only reuses them.
static var _cache := {}
static func _img(path: String) -> Image:
	var k = ["_img", path]
	if not _cache.has(k):
		_cache[k] = _img_raw(path)
	return _cache[k]

static func _tex(img: Image) -> ImageTexture:
	var k = ["_tex", img.get_instance_id()]
	if not _cache.has(k):
		_cache[k] = _tex_raw(img)
	return _cache[k]

static func _tip(img: Image) -> Vector2:
	var k = ["_tip", img.get_instance_id()]
	if not _cache.has(k):
		_cache[k] = _tip_raw(img)
	return _cache[k]
