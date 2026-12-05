extends SceneTree
# set 339o (owner): ONE scene with every shop part p1–p6 as local, editable nodes (no instances) -> scenes/s339o_shop_one.tscn
# + bench = card hand of round 15 (339n, owner OK by picking it): 6 real p1 cards, curve 3.5, A2 band between the round
# text and Fight, cards x0.926 (= the r15 mock: 219 px at 1920x1061) + E4 round text (set 339l: no frame, corner fade,
# black outline, black dividers, 2nd divider after the wins, yellow trophy). Old p5 tray/sockets kept but HIDDEN.
# Built off-tree (no _ready runs, so no code-made children get saved). Run:
#   Godot_console --headless --path gui327 -s res://tests/s339o_one.gd
const K := 1061.0 / 480.0            # native 1920x1061 px per scene unit
const OUT := "res://scenes/s339o_shop_one.tscn"

func _own(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		if c.scene_file_path != "":
			c.scene_file_path = ""
		_own(c, root)

func _init() -> void:
	var root: Control = load("res://scenes/s333_shop_all.tscn").instantiate()
	root.name = "ShopOne"
	# parts -> plain nodes; drop each part's own ArenaBg (the root keeps one)
	for p in ["p1_shop", "p2_hud", "p3_board_popups", "p4_tribes", "p5_bench", "p6_info_fight"]:
		var part: Node = root.get_node(p)
		var bg := part.get_node_or_null("ArenaBg")
		if bg:
			part.remove_child(bg); bg.free()
	# --- bench: hide old tray, add the card hand (r15 numbers, native px -> units)
	var tray: Node = root.get_node("p5_bench/Layout/Tray")
	for nm in ["BenchTrayFill", "BenchTray", "Bench"]:
		var t := tray.get_node_or_null(nm)
		if t: t.visible = false
	var band := TextureRect.new()
	band.name = "BottomBand"
	band.texture = load("res://data/ui_shop/s339o/bottom_band.png")
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band.stretch_mode = TextureRect.STRETCH_SCALE
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.anchor_top = 1.0; band.anchor_right = 1.0; band.anchor_bottom = 1.0
	band.offset_top = -250.0 / K
	var hand := Control.new()
	hand.name = "BenchHand"
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand.set_anchors_preset(Control.PRESET_FULL_RECT)
	hand.set_script(load("res://scripts/ui/bench_hand.gd"))   # 339o A1: live layout between round text + Fight
	var shop: Node = root.get_node("p1_shop/Layout/Top/Dock/Shop")
	var n := 6
	var CW := 219.0; var CH := 188.0; var LH := 1061.0
	var lo := 444.0; var hi := 1522.0; var hcx := (lo + hi) / 2.0
	var pitch := float(round(205.0 * 1061.0 / 960.0))
	var step := pitch if (n - 1) * pitch + CW <= hi - lo else (hi - lo - CW) / (n - 1)
	var c := (n - 1) / 2.0
	var base := LH - 40.0 - CH
	var src := [0, 1, 2, 3, 4, 1]          # only 5 distinct shop cards -> card 6 = Volcanmole again (as r15)
	var box_w := 107.0                     # ShopCard box incl. its drop shadow (units)
	var s := (CW / K) / box_w
	for i in n:
		var w := Control.new()
		w.name = "b_%d" % i
		w.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var cx := hcx + (i - c) * step
		var y := base - 3.5 * (c * c - (i - c) * (i - c))
		w.position = Vector2((cx - CW / 2.0) / K, y / K)
		w.scale = Vector2(s, s)
		var org: Control = shop.get_node("s_%d/ShopCard" % src[i])
		var sz := org.size if org.size.x > 1.0 else Vector2(box_w, CH / CW * box_w)
		var card: Control = org.duplicate()
		card.set_anchors_preset(Control.PRESET_TOP_LEFT)
		card.position = Vector2.ZERO
		card.size = sz
		w.add_child(card)
		hand.add_child(w)
	var cnt := Label.new()
	cnt.name = "BenchCount"
	cnt.text = "ม้านั่ง %d/6" % n
	cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cnt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cnt.position = Vector2((hcx - 100.0) / K, (LH - 40.0) / K)
	cnt.size = Vector2(200.0 / K, 40.0 / K)
	cnt.add_theme_font_size_override("font_size", 12)
	cnt.add_theme_color_override("font_color", Color8(236, 238, 240))
	cnt.add_theme_color_override("font_outline_color", Color8(6, 8, 10))
	cnt.add_theme_constant_override("outline_size", 2)
	cnt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	hand.add_child(cnt)
	root.add_child(band)
	root.move_child(band, root.get_node("p5_bench").get_index() + 1)
	root.add_child(hand)
	root.move_child(hand, band.get_index() + 1)
	# --- E4 round text (p6 Info)
	var info: Node = root.get_node("p6_info_fight/Layout/Tray/Info")
	info.get_node("FrameFill").visible = false
	info.get_node("Frame").visible = false
	var fade := TextureRect.new()
	fade.name = "E4Fade"
	fade.texture = load("res://data/ui_shop/s339o/e4_fade.png")
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.stretch_mode = TextureRect.STRETCH_SCALE
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.anchor_top = 1.0; fade.anchor_bottom = 1.0
	fade.offset_top = -75.0; fade.offset_right = 235.0   # 470x150 at 1708x960 = 235x75 units
	var p6l: Node = root.get_node("p6_info_fight/Layout")
	p6l.add_child(fade); p6l.move_child(fade, 0)
	var row: Node = info.get_node("Row")
	for lp in ["HudTitle", "ChipWins/Value", "ChipHearts/Value"]:
		var l: Label = row.get_node(lp)
		l.add_theme_color_override("font_outline_color", Color8(6, 8, 10))
		l.add_theme_constant_override("outline_size", 2)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	var div: ColorRect = row.get_node("Div")
	div.color = Color8(6, 8, 10)
	row.get_node("ChipWins/Icon").self_modulate = Color8(249, 207, 120)
	var g3: Control = row.get_node("Gap3")
	var half: float = (g3.custom_minimum_size.x - 1.0) / 2.0
	g3.custom_minimum_size.x = half
	var div2: ColorRect = div.duplicate()
	div2.name = "Div2"
	var g3b: Control = g3.duplicate()
	g3b.name = "Gap3b"
	row.add_child(div2); row.move_child(div2, g3.get_index() + 1)
	row.add_child(g3b); row.move_child(g3b, div2.get_index() + 1)
	# --- everything local + owned by the root, then save
	_own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	print("PACK ", err)
	err = ResourceSaver.save(ps, OUT)
	print("SAVE ", err, " ", OUT, " step ", step, " scale ", s)
	root.free()
	quit()
