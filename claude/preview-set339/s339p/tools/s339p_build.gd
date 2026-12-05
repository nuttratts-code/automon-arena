extends SceneTree
# set 339p: add the r6 round box (RoundBox + round_box.gd + liquid_fill shader) to scenes/s339o_shop_one.tscn.
# Old p6 Info row = hidden, not deleted. Bench hand now measures the Lives icon. Backup: .tscn.bak-s339p
const U := 1.0 / 2.2104   # 1920x1061 px -> scene units
func lbl(name: String, txt: String, fs: int, col: Color, r: Rect2) -> Label:
	var l := Label.new(); l.name = name; l.text = txt
	l.theme_type_variation = &"HudBig"
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color8(6, 8, 10))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	l.add_theme_constant_override("outline_size", 1)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = r.position; l.size = r.size; l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
func div(name: String, x: float) -> ColorRect:
	var d := ColorRect.new(); d.name = name; d.color = Color8(6, 8, 10)
	d.position = Vector2(x, 6.6); d.size = Vector2(1, 36.2); d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return d
func icon(name: String, tex: Texture2D, h_px: float, x_px: float, tint: Color) -> TextureRect:
	var pad := 0.03
	var h := h_px * U; var w := h * tex.get_width() / tex.get_height()
	var t := TextureRect.new(); t.name = name; t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var W := w / (1.0 - 2.0 * pad); var H := h / (1.0 - 2.0 * pad)
	t.size = Vector2(W, H); t.position = Vector2(x_px * U - (W - w) / 2.0, 26.5 - H / 2.0)
	var m := ShaderMaterial.new(); m.shader = load("res://data/ui_shop/s339p/liquid_fill.gdshader")
	m.set_shader_parameter("tint", tint); m.set_shader_parameter("pad", pad)
	t.material = m; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
func _init() -> void:
	var s: Control = load("res://scenes/s339o_shop_one.tscn").instantiate()
	var layout := s.get_node("p6_info_fight/Layout") as Control
	s.get_node("p6_info_fight/Layout/Tray/Info").visible = false
	var b := Control.new(); b.name = "RoundBox"; b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.anchor_top = 1.0; b.anchor_bottom = 1.0; b.offset_left = 0; b.offset_right = 160; b.offset_top = -60; b.offset_bottom = -12
	b.set_script(load("res://scripts/ui/round_box.gd"))
	layout.add_child(b)
	var kids: Array[Node] = [
		lbl("RoundLabel", "รอบ", 10, Color8(205, 210, 216), Rect2(15, 3, 51, 14)),
		lbl("RoundNum", "12", 23, Color8(240, 242, 244), Rect2(10, 21, 61, 26)),
		div("Div1", 63.3),
		icon("Wins", load("res://data/ui_shop/icon_trophy_s336t.png"), 66, 160, Color8(249, 207, 120)),
		div("Div2", 112.2),
		icon("Lives", load("res://data/ui_shop/icon_heart_s336t.png"), 60, 266, Color.WHITE)]
	for k in kids: b.add_child(k)
	var tip := PanelContainer.new(); tip.name = "Tip"; tip.visible = false; tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new(); sb.bg_color = Color8(14, 18, 24, 235); sb.border_color = Color8(201, 164, 92)
	sb.set_border_width_all(1); sb.set_corner_radius_all(2); sb.content_margin_left = 5; sb.content_margin_right = 5
	sb.content_margin_top = 1; sb.content_margin_bottom = 1
	tip.add_theme_stylebox_override("panel", sb)
	var tt := lbl("TipText", "ชนะ 3/10", 10, Color8(249, 207, 120), Rect2(0, 0, 10, 10))
	tip.add_child(tt); b.add_child(tip)
	for n in [b] + kids + [tip, tt]: n.owner = s
	var bench := s.get_node("BenchHand")
	bench.set("info_path", NodePath("../p6_info_fight/Layout/RoundBox/Lives"))
	var ps := PackedScene.new(); var e := ps.pack(s)
	print("pack ", e, " save ", ResourceSaver.save(ps, "res://scenes/s339o_shop_one.tscn"))
	quit()
