extends Control
# s342zh SAMPLE (owner ②, 7 Dec): level stars on the board units + the level-up star effect.
# Normal look (N1) = the bench card's star row (shop_card.gd STAR_FS 13 · ★★ STAR_SILVER silver-blue (s342zk) · ★★★ STAR_GOLD · dark
# outline 6 + shadow · star_shine.gdshader left → right shine), centred just above the unit's stat-chip row. Lv1 = no stars.
# Effect = "big over the head" (owner s342zi A2; styles 1 orb → stars + 3 stamp removed set 339l, owner 8 Dec): one by one 3×
# over the head with a glow, hold ~0.5 s, then shrink + glide down (~1.1 s after the burst). prep.gd F3 / F4 = play again.
# One node per level-up (a child of prep's star layer, same space as the stat chips); it frees itself and calls `done`
# (prep shows the real row). Claude's own code, no outside source.

const SC := preload("res://scripts/ui/shop_card.gd")
const SHINE := preload("res://scripts/ui/star_shine.gdshader")
const FONT := preload("res://data/fonts/IBMPlexSansThai-SemiBold.ttf") # the card's font (shop_theme.tres default_font)
const BURST_T := 0.3 # summon_fx style 2: the orb bursts 0.3 s after the merge light starts
const ROW_LIFT := 3.0 # the star row sits this many px into the chip row's top edge (label padding)

var id := ""
var n := 2
var col := Color.WHITE
var burst := Vector2.ZERO
var head := Vector2.ZERO
var done: Callable
var t := 0.0
var stars: Array = [] # Label per star
var last_dst: Array = [] # final centres (from the real row, read every frame)
var glow := 0.0 # 0..1
var glow_c := Vector2.ZERO
var glow_r := 0.0
var _gl: Texture2D

static func star_col(level: int) -> Color:
	return SC.star_col(level) # s342zk C1: one source

static func style_label(l: Label, fs: int) -> void:
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.06, 1))
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 7)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE

# the always-on row: prep places it centred on the feet point, bottom edge ROW_LIFT px into the chip row
static func make_row(level: int) -> Label:
	var l := Label.new()
	l.text = "★".repeat(clampi(level, 1, 3))
	style_label(l, SC.STAR_FS)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER # s342zi A1: glyphs centred in the box (Godot draws left; box is wider than the glyphs)
	l.add_theme_color_override("font_color", star_col(level))
	var sm := ShaderMaterial.new()
	sm.shader = SHINE
	l.material = sm
	l.size = l.get_combined_minimum_size()
	(sm as ShaderMaterial).set_shader_parameter("width_px", l.size.x)
	return l

static func star_w() -> float:
	return FONT.get_string_size("★", HORIZONTAL_ALIGNMENT_LEFT, -1, SC.STAR_FS).x

static func play(layer: Control, unit_id: String, level: int, burst_at: Vector2, head_at: Vector2, on_done: Callable, t0 := 0.0) -> void: # t0: 339zzm-2 starts it at the burst
	var fx: Control = load("res://scripts/ui/board_star_fx.gd").new()
	fx.id = unit_id
	fx.n = clampi(level, 2, 3)
	fx.col = star_col(level)
	fx.burst = burst_at
	fx.head = head_at
	fx.done = on_done
	fx.t = t0
	fx.name = "StarFx_" + unit_id
	layer.add_child(fx)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cm := CanvasItemMaterial.new()
	cm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = cm # the glow adds light; the star labels keep their own (normal) blend
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.35, Color(1, 1, 1, 0.35))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	_gl = gt
	for i in n:
		var l := Label.new()
		l.text = "★"
		style_label(l, SC.STAR_FS)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER # s342zi A1: lands on the real row's glyphs (was 1 px right → jump left)
		l.add_theme_color_override("font_color", col)
		l.size = l.get_combined_minimum_size()
		l.pivot_offset = l.size / 2.0
		l.visible = false
		add_child(l)
		stars.append(l)

func _dst() -> Array: # final star centres = the glyph centres of the real row (it may be re-made by a re-render)
	var row := get_parent().get_parent().get_node_or_null("UnitChips/Stars_" + id) as Control if get_parent() != null else null
	if row != null:
		var w := star_w()
		var x0 := row.position.x + (row.size.x - w * float(n)) / 2.0
		var out := []
		for i in n:
			out.append(Vector2(x0 + w * (float(i) + 0.5), row.position.y + row.size.y / 2.0))
		last_dst = out
	elif last_dst.is_empty():
		var w := star_w()
		for i in n:
			last_dst.append(burst + Vector2(w * (float(i) - float(n - 1) / 2.0), 40.0))
	return last_dst

func _put(l: Label, c: Vector2, s: float, a := 1.0, flash := 0.0) -> void:
	l.visible = a > 0.0 and s > 0.01
	l.position = c - l.size / 2.0
	l.scale = Vector2(s, s)
	l.modulate = Color(1.0 + flash, 1.0 + flash, 1.0 + flash, a)

static func _back(x: float) -> float: # ease-out with a small overshoot
	var c1 := 1.70158
	var y := x - 1.0
	return 1.0 + (c1 + 1.0) * y * y * y + c1 * y * y

static func _k(x: float) -> float:
	return clampf(x, 0.0, 1.0)

func _process(dt: float) -> void:
	t += dt
	var dst := _dst()
	var w := star_w()
	var end := 0.0
	end = _s2(dst, w)
	queue_redraw()
	if t >= end:
		if done.is_valid():
			done.call()
		queue_free()

func _s2(dst: Array, w: float) -> float: # big over the head
	var t0 := BURST_T + 0.05
	var big := 3.0
	var top := Vector2((dst[0].x + dst[n - 1].x) / 2.0, head.y - 20.0) # s342zj A1: x = the real row's centre (= feet = chips), was the picture centre
	var hold_end := t0 + float(n - 1) * 0.08 + 0.15 + 0.5
	var g := _k((t - hold_end) / 0.35)
	var e := g * g * (3.0 - 2.0 * g) # smoothstep glide
	glow_c = top.lerp((dst[0] + dst[n - 1]) / 2.0, e)
	glow_r = lerpf(w * big * float(n) * 0.6, w * float(n) * 0.6, e)
	glow = _k((t - t0) / 0.15) * (1.0 - e)
	for i in n:
		var l: Label = stars[i]
		var over: Vector2 = top + Vector2(w * big * 0.9 * (float(i) - float(n - 1) / 2.0), 0.0)
		var p0 := t0 + float(i) * 0.08
		var a := _k((t - p0) / 0.15)
		if t < p0:
			_put(l, over, 0.0, 0.0)
		elif g <= 0.0:
			_put(l, over, big * _back(a), 1.0, 0.9 * (1.0 - a))
		else:
			_put(l, over.lerp(dst[i], e), lerpf(big, 1.0, e))
	return hold_end + 0.35 + 0.05

func _draw() -> void:
	if glow > 0.0 and _gl != null:
		var r := glow_r
		draw_texture_rect(_gl, Rect2(glow_c - Vector2(r, r * 0.6), Vector2(r * 2.0, r * 1.2)), false, Color(col.r, col.g, col.b, 0.55 * glow))
