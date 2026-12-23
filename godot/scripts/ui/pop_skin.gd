extends RefCounted
# Set 339zo (plan-set339 8x-e, sample 339zk + owner picks A1 B1): the painted look of every popup — pop.gd and rune_offer.gd.
# Frame = one baked plate per width (gold fade line + soft shadow), 9-slice · buttons = gold L1 plate. Textures: set 339zm bake.
# The plates are dark in both themes, so popup content is built inside TH.as_dark().

const TH := preload("res://scripts/ui/theme.gd")
const NF := preload("res://scripts/ui/nine_frame.gd")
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
		if b.flat or b.has_node("BtnFrame"):
			continue
		var old := b.get_theme_stylebox("normal")
		var e := StyleBoxEmpty.new()
		for s in 4:
			e.set_content_margin(s, old.get_content_margin(s))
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
