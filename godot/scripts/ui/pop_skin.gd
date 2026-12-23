extends RefCounted
# Set 339zo (plan-set339 8x-e, sample 339zk + owner picks A1 B1): the painted look of every popup — pop.gd and rune_offer.gd.
# Frame = one baked plate per width (gold fade line + soft shadow), 9-slice · buttons = gold L1 plate. Textures: set 339zm bake.
# The plates are dark in both themes, so popup content is built inside TH.as_dark().

const TH := preload("res://scripts/ui/theme.gd")
const NF := preload("res://scripts/ui/nine_frame.gd")
const PB := preload("res://scripts/ui/plate_bake.gd")
const POP_560 := preload("res://data/ui_shop/s339zm_pop_560.png")
const POP_780 := preload("res://data/ui_shop/s339zm_pop_780.png")
const BTN := preload("res://data/ui_shop/s339zm_btn.png")
const BTN_S := preload("res://data/ui_shop/s339zm_btn_s.png") # 44 UI wide: the 120-wide plate squeezed to ~40 blurs its middle line
const PX := 4.5 # texture px per UI unit
const PAD := 34.44 # soft shadow around the plate (UI units)
const NARROW := 80.0
static var INK: Color = TH.as_dark(func() -> Color: return TH.c("ink"))
const Z := RenderingServer.CANVAS_ITEM_Z_MAX - 1 # over the 3D shop / bench cards (shop_card3d.gd z 1–2)

# frame behind the panel's content; pad = the content margins (left/right, top/bottom)
static func frame(panel: PanelContainer, pad_x: float, pad_y: float) -> Control:
	var e := StyleBoxEmpty.new()
	e.content_margin_left = pad_x
	e.content_margin_right = pad_x
	e.content_margin_top = pad_y
	e.content_margin_bottom = pad_y
	panel.add_theme_stylebox_override("panel", e)
	var f: Control = NF.new()
	f.name = "PopFrame"
	f.texture = POP_560
	f.margin_px = 225.0 # shadow pad + cut corner + line
	f.corner_scale = 1.0 / PX
	f.grow_left = PAD + pad_x
	f.grow_right = PAD + pad_x
	f.grow_top = PAD + pad_y
	f.grow_bottom = PAD + pad_y
	f.show_behind_parent = true # last child, drawn first: get_child(0) of the panel stays its scroll box
	panel.add_child(f)
	return f

# 339zw (owner R2): a card with something to press inside = the same gold plate as the buttons (frame rule 339ze). pad = content margin
static func card(panel: PanelContainer, pad: float) -> Control:
	var e := StyleBoxEmpty.new()
	for s in 4:
		e.set_content_margin(s, pad)
	panel.add_theme_stylebox_override("panel", e)
	var f: Control = NF.new()
	f.name = "CardFrame"
	f.texture = BTN
	f.margin_px = 60.0
	f.corner_scale = 1.0 / PX
	f.grow_left = pad
	f.grow_right = pad
	f.grow_top = pad
	f.grow_bottom = pad
	f.open_seams = true # 339zr: no dark dots at the seams
	f.show_behind_parent = true
	panel.add_child(f)
	return f

# every normal button under root (call again after new content is added)
static func buttons(root: Node) -> void:
	for n in root.find_children("*", "Button", true, false):
		var b := n as Button
		if b.flat or b.has_node("BtnFrame") or b.has_node("MainFrame"):
			continue
		var old := b.get_theme_stylebox("normal")
		var e := StyleBoxEmpty.new()
		for s in 4:
			e.set_content_margin(s, maxf(old.get_content_margin(s), 12.0 if s % 2 == 0 else 6.0)) # not in the tree yet = Godot default box with no room
		for s in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(s, e)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, INK) # accent buttons (Log copy) carry dark text for their old bright fill
		var f: Control = NF.new()
		f.name = "BtnFrame"
		f.texture = BTN
		f.margin_px = 60.0
		f.corner_scale = 1.0 / PX
		f.hover_gain = 1.12
		f.pressed_gain = 0.9
		f.disabled_tint = Color(0.6, 0.6, 0.6)
		f.open_seams = true # 339zr: no dark dots at the seams
		f.toggle_off = 0.55 # tabs: the picked one is lit
		f.show_behind_parent = true
		f.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(f)
		var pick := func() -> void: f.texture = BTN_S if maxf(b.size.x, b.get_combined_minimum_size().x) < NARROW else BTN
		pick.call() # the button may already have its final size: no resized signal then
		b.resized.connect(pick)

# 339zzg: a thin light thumb without a track (the grey default bar was the widest thing in a window)
static func scrollbar(sc: ScrollContainer) -> void:
	var bar := sc.get_v_scroll_bar()
	bar.custom_minimum_size.x = 4
	for k in ["scroll", "scroll_focus"]:
		bar.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	for k in [["grabber", 0.28], ["grabber_highlight", 0.5], ["grabber_pressed", 0.6]]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color(INK, k[1])
		st.content_margin_left = 2
		st.content_margin_right = 2
		bar.add_theme_stylebox_override(k[0], st)

# 339zzg: full pages (name, continue, run end) = our arena behind, a dark fade over it, one painted plate, one Fight-plate button
static func fade(parent: Control, edge: float = 0.35, mid: float = 0.72) -> TextureRect:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	g.colors = PackedColorArray([Color(0.02, 0.05, 0.08, edge), Color(0.02, 0.05, 0.08, mid), Color(0.02, 0.05, 0.08, mid), Color(0.02, 0.05, 0.08, edge)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 4
	var r := TextureRect.new()
	r.name = "Fade"
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(r)
	return r

static func no_box(b: Control, x: float, y: float, states: Array) -> void:
	var e := StyleBoxEmpty.new()
	e.content_margin_left = x
	e.content_margin_right = x
	e.content_margin_top = y
	e.content_margin_bottom = y
	for st in states:
		b.add_theme_stylebox_override(st, e)

const BTN_STATES := ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]

# the one main button of a page: the Fight plate behind the button's own text
static func main_btn(b: Button, h: float = 52.0) -> void:
	un_skin(b)
	no_box(b, 22, 6, BTN_STATES)
	b.custom_minimum_size.y = h
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, INK)
	b.add_theme_font_override("font", TH.font("display_b"))
	b.add_theme_font_size_override("font_size", 18)
	var f := Control.new()
	f.name = "MainFrame"
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.show_behind_parent = true
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	PB.skin(f, ["fight_btn"], PB.FIGHT_M, PB.FIGHT_CS)
	b.add_child(f)
	if not b.has_meta("main_hover"): # 339zzh: once per button; the frame is looked up, a re-render replaces it
		b.set_meta("main_hover", true)
		b.mouse_entered.connect(func() -> void: _glow(b, 1.12))
		b.mouse_exited.connect(func() -> void: _glow(b, 1.0))

static func _glow(b: Button, k: float) -> void:
	var f := b.get_node_or_null("MainFrame") as Control
	if f != null:
		f.modulate = Color(k, k, k)

static func un_skin(b: Button) -> void:
	for nm in ["BtnFrame", "MainFrame"]:
		var o := b.get_node_or_null(nm)
		if o != null:
			b.remove_child(o)
			o.queue_free()
	for st in BTN_STATES:
		b.remove_theme_stylebox_override(st)
	b.remove_theme_font_override("font")
	b.remove_theme_font_size_override("font_size")

# a text field: the button plate, quiet until it has the focus
static func field(e: LineEdit) -> void:
	no_box(e, 14, 6, ["normal", "focus", "read_only"])
	var f: Control = NF.new()
	f.name = "FieldFrame"
	f.texture = BTN
	f.margin_px = 60.0
	f.corner_scale = 1.0 / PX
	f.open_seams = true
	f.show_behind_parent = true
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	e.add_child(f)

# title + tagline of the name and continue pages
static func hero() -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	for x in [["title", TH.SIZE["title"], "ink", "display_b"], ["tagline", 17, "ink", "body"]]:
		var l := TH.label(TH.ui_text(x[0]), x[1], x[2], x[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.06, 0.8))
		l.add_theme_constant_override("shadow_offset_x", 0)
		l.add_theme_constant_override("shadow_offset_y", 2)
		v.add_child(l)
	return v
