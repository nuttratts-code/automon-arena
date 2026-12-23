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

## parts = picture names under data/ui_shop without ".png" (drawn in order) · margin = corner in the source (px) ·
## cs = corner on screen per source px (UI) — the shop's 0.222222 for m338_*
static func tex(parts: Array, w: float, h: float, margin := 40, cs := 0.222222) -> Texture2D:
	var tw := maxi(roundi(w * D), 8)
	var th := maxi(roundi(h * D), 8)
	var key := "%s|%d|%d|%d|%.4f" % [",".join(PackedStringArray(parts)), tw, th, margin, cs]
	if _cache.has(key):
		return _cache[key]
	var md := mini(roundi(float(margin) * cs * D), mini(tw / 2 - 1, th / 2 - 1))
	var out := Image.create(tw, th, false, Image.FORMAT_RGBA8)
	for part in parts:
		var src := (load(UI + String(part) + ".png") as Texture2D).get_image()
		if src.is_compressed():
			src.decompress()
		src.clear_mipmaps()
		src.convert(Image.FORMAT_RGBA8)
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
	var t := ImageTexture.create_from_image(out)
	_cache[key] = t
	return t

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
