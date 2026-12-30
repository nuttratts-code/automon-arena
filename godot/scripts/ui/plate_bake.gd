extends RefCounted
# set 347 r8k (owner A1 B1, 12 Dec): the shop's painted plates on the battle screen (m338_lock / m338_info / fight_btn).
# Same bake as sys_menu._baked (r4b): fill + border 9-sliced at the drawn size × 4.5 (corners kept, edges stretched,
# LANCZOS) = no mipmap blur on the thin gold edge; here both parts go into ONE picture. Cached per size.
# skin(c, …) draws it behind a Control's own children (its draw signal); the Control needs no stylebox.
const UI := "res://data/ui_shop/"
const D := 4.5 # bake density (the m338 source: 908 px = Lock 201.81 UI)
# the Fight plate: its cut corner (outer edge 67 × 91 px, inner line to 85 × 101) must fit in the corner cell, or the stretched middle bends the lines (339zzh; was 70)
const FIGHT_M := 104
const FIGHT_CS := 13.9 / 70.0
static var _cache := {}
# set 416c (speed, same px): a plate can be painted beside the game (WorkerThreadPool) before it is needed; tex() then only hands it to the card
static var _src := {}   # part -> its picture, read once
static var _jobs := {}  # key -> [task, [the finished picture]]
static var unseen: Control = null # the plates under this node are only asked for, not drawn (battle.gd _card_ahead, app.gd end_ahead)
static var last_only := false # unseen: only the size after the layout has settled is asked for (ask_last), not the ones on the way (a sheet 10,431 px high)
static var _want := {} # plate node -> [parts, margin, cs]
static var _took := -1 # the picture in which the last finished plate went to the card

## parts = picture names under data/ui_shop without ".png" (drawn in order) · margin = corner in the source (px) ·
## cs = corner on screen per source px (UI) — the shop's 0.222222 for m338_*
static func tex(parts: Array, w: float, h: float, margin := 40, cs := 0.222222) -> Texture2D:
	var tw := maxi(roundi(w * D), 8)
	var th := maxi(roundi(h * D), 8)
	var key := _key(parts, tw, th, margin, cs)
	if _cache.has(key):
		return _cache[key]
	if _jobs.has(key):
		return _take(key)
	var r := []
	_paint(parts.map(source), tw, th, margin, cs, r)
	var t := ImageTexture.create_from_image(r[0])
	_cache[key] = t
	return t

static func _key(parts: Array, tw: int, th: int, margin: int, cs: float) -> String:
	return "%s|%d|%d|%d|%.4f" % [",".join(PackedStringArray(parts)), tw, th, margin, cs]

static func source(part: String) -> Image:
	if not _src.has(part):
		var src := (load(UI + part + ".png") as Texture2D).get_image()
		if src.is_compressed():
			src.decompress()
		src.clear_mipmaps()
		src.convert(Image.FORMAT_RGBA8)
		_src[part] = src
	return _src[part]

## the same plate as tex(), painted beside the game
static func ahead(parts: Array, w: float, h: float, margin := 40, cs := 0.222222) -> void:
	var tw := maxi(roundi(w * D), 8)
	var th := maxi(roundi(h * D), 8)
	var key := _key(parts, tw, th, margin, cs)
	if _cache.has(key) or _jobs.has(key):
		return
	var r := []
	_jobs[key] = [WorkerThreadPool.add_task(_paint.bind(parts.map(source), tw, th, margin, cs, r)), r]

static func ask_last() -> void:
	last_only = false
	for c in _want:
		if is_instance_valid(c): ahead(_want[c][0], c.size.x, c.size.y, _want[c][1], _want[c][2])
	_want.clear()

## one finished plate goes to the card; called once per picture while a fight plays
static func take_one() -> void:
	if _took == Engine.get_process_frames(): # two callers (the fight, app.gd end_ahead): still one a picture
		return
	for key in _jobs:
		if WorkerThreadPool.is_task_completed(_jobs[key][0]):
			_took = Engine.get_process_frames()
			_take(key)
			return

static func _take(key: String) -> Texture2D: # waits if it is not finished yet
	var j: Array = _jobs[key]
	WorkerThreadPool.wait_for_task_completion(j[0])
	_jobs.erase(key)
	var t := ImageTexture.create_from_image(j[1][0])
	_cache[key] = t
	return t

static func _paint(srcs: Array, tw: int, th: int, margin: int, cs: float, r: Array) -> void: # px work only, no node, no texture: also runs in a thread
	var md := mini(roundi(float(margin) * cs * D), mini(tw / 2 - 1, th / 2 - 1))
	var out := Image.create(tw, th, false, Image.FORMAT_RGBA8)
	for src: Image in srcs:
		var m := margin
		var sw := src.get_width()
		var sh := src.get_height()
		var lay := Image.create(tw, th, false, Image.FORMAT_RGBA8)
		for X in [[0, m, 0, md], [m, sw - m, md, tw - 2 * md], [sw - m, sw, tw - md, md]]:
			for Y in [[0, m, 0, md], [m, sh - m, md, th - 2 * md], [sh - m, sh, th - md, md]]:
				if X[3] > 0 and Y[3] > 0:
					var piece := src.get_region(Rect2i(X[0], Y[0], X[1] - X[0], Y[1] - Y[0]))
					piece.resize(X[3], Y[3], Image.INTERPOLATE_LANCZOS)
					lay.blit_rect(piece, Rect2i(0, 0, X[3], Y[3]), Vector2i(X[2], Y[2]))
		out.blend_rect(lay, Rect2i(0, 0, tw, th), Vector2i.ZERO)
	out.generate_mipmaps()
	r.append(out)

static func lock_parts() -> Array:
	return ["m338_lock_fill", "m338_lock_border"]

# 339zzg: the same plate with a silver line = nothing to press (frame rule 339ze)
static func still_parts() -> Array:
	return ["m338_lock_fill", "s339zzg_lock_silver"]

static func info_parts() -> Array:
	return ["m338_info_fill", "m338_info_border"]

## the plate under every child of c, always at c's current size (redrawn on resize by Control itself)
static func skin(c: Control, parts: Array, margin := 40, cs := 0.222222) -> void:
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	c.draw.connect(func() -> void:
		if c.size.x >= 2.0 and c.size.y >= 2.0:
			if unseen != null and is_instance_valid(unseen) and unseen.is_ancestor_of(c):
				if last_only: _want[c] = [parts, margin, cs]
				else: ahead(parts, c.size.x, c.size.y, margin, cs)
				return
			c.draw_texture_rect(tex(parts, c.size.x, c.size.y, margin, cs), Rect2(Vector2.ZERO, c.size), false))

## a Control laid out by containers with the plate behind its content: PanelContainer, no stylebox, given padding
static func panel(parts: Array, pad: Vector4, margin := 40, cs := 0.222222) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxEmpty.new()
	sb.content_margin_left = pad.x
	sb.content_margin_top = pad.y
	sb.content_margin_right = pad.z
	sb.content_margin_bottom = pad.w
	p.add_theme_stylebox_override("panel", sb)
	skin(p, parts, margin, cs)
	return p

## a plate button: no stylebox, the plate + a centred label child (a Button's own text would sit under the plate)
static func button(parts: Array, t: String, fs: int, font: Font, col: Color, margin := 40, cs := 0.222222) -> Button:
	var b := Button.new()
	var none := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, none)
	skin(b, parts, margin, cs)
	var l := Label.new()
	l.name = "Text"
	l.text = t
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", fs)
	text_look(l, col)
	b.add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.mouse_entered.connect(func() -> void: b.modulate = Color(1.12, 1.12, 1.12))
	b.mouse_exited.connect(func() -> void: b.modulate = Color(1, 1, 1))
	return b

## the r8b mock's text: colour + a soft dark drop under it (mock text(): 2 px @1600 ≈ 1 UI)
static func text_look(l: Label, col: Color) -> void:
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color8(0, 5, 15, 200))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 1)
