extends SceneTree
# set 335 (owner A1 B1 D1): stat chips under the feet of the 6 board units in p3_board_popups.tscn, same look as the rhino shop card
# (pixel icons 12x12 at dot 0.735, px_num digits shade H1, no drop shadow). Values = real card_vals of the units in s333_bg.png
# (dumped by tests/shots.gd S328U lines, S333=1 G3COL=deep6s). Feet spots read off the background picture (board coords).
# Backup: p3_board_popups.tscn.bak-s335. env S335_DRY=1 → only shot, no save.
const P3 := "res://scenes/s333_parts/p3_board_popups.tscn"
const P1 := "res://scenes/s333_parts/p1_shop.tscn"
const DOT0 := 0.735
const GAP0 := 4.0
# set 335c: env S335_SCALE (owner: bigger digits to suit the characters; samples x1.5 / x2 / x2.5) scales dot, icon, gaps
var K := float(OS.get_environment("S335_SCALE")) if OS.get_environment("S335_SCALE") != "" else 1.0
var DOT := DOT0 * K
var GAP := GAP0 * K
const TONES := {
	"hp": [Color(0.3294, 0.7686, 0.3843), Color8(150, 232, 140), Color8(38, 120, 56)],
	"atk": [Color(0.9098, 0.2902, 0.3137), Color8(255, 170, 160), Color8(140, 30, 44)],
	"armor": [Color8(110, 168, 226), Color8(190, 225, 255), Color8(48, 90, 150)],
	"heal": [Color8(70, 190, 150), Color8(150, 240, 205), Color8(30, 110, 90)],
	"burn": [Color8(240, 120, 40), Color(0, 0, 0, 0), Color(0, 0, 0, 0)],
	"shock": [Color8(240, 200, 50), Color(0, 0, 0, 0), Color(0, 0, 0, 0)],
	"multi": [Color8(185, 155, 255), Color(0, 0, 0, 0), Color(0, 0, 0, 0)],
}
# cell: [foot centre x, chip top y, pills in shop order hp atk multi burn shock armor heal]
const UNITS := {
	"b_0_0": [436.0, 196.0, [["hp", "80"], ["atk", "3"]]], # SF-6 Pufferbomb L1
	"b_1_0": [323.0, 196.0, [["hp", "360"], ["atk", "16"]]], # PT-4 Craler L3
	"b_2_0": [174.0, 196.0, [["hp", "200"], ["atk", "8"]]], # HL-2 Shieldoat L2
	"b_0_1": [513.0, 308.0, [["hp", "200"], ["atk", "10"], ["multi", "×2"]]], # WY-5 Boarserker L2
	"b_1_1": [341.0, 308.0, [["hp", "100"], ["atk", "3"], ["heal", "10"]]], # WN-3 Hipplood L1
	"b_2_1": [160.0, 308.0, [["hp", "280"], ["atk", "16"], ["burn", "12"]]], # PL-1 Firasheep L3
}

func _own(n: Node, o: Node) -> void:
	for c in n.get_children():
		c.owner = o
		_own(c, o)

func _init() -> void:
	var p1: Control = load(P1).instantiate()
	var tpl: Control = p1.get_node("Layout/Top/Dock/Shop/s_0/ShopCard/Card/Chips/Row0/Chip_hp")
	var s: Control = load(P3).instantiate()
	root.add_child(s)
	var board: Control = s.get_node("Layout/Field/Board")
	var old := board.get_node_or_null("UnitChips")
	if old != null:
		board.remove_child(old)
		old.free()
	var hold := Control.new()
	hold.name = "UnitChips"
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(hold)
	hold.owner = s
	for cell in UNITS:
		var u: Array = UNITS[cell]
		if cell == "b_2_0" and OS.get_environment("S335_LONG") != "": # set 335d: longest row case (HL-8 L3)
			u = [174.0, 196.0, [["hp", "1200"], ["atk", "16"], ["armor", "80"]]]
		var row := Control.new()
		row.name = "Chips_" + cell
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hold.add_child(row)
		row.owner = s
		var x := 0.0
		for pl in u[2]:
			var kind: String = pl[0]
			var c: Control = tpl.duplicate()
			c.name = "Chip_" + kind
			row.add_child(c)
			c.owner = s
			_own(c, s)
			for sub in ["In/IconBox", "In/IconBox/Icon", "In/Num"]:
				var sn: Control = c.get_node(sub)
				sn.position *= K
				sn.size *= K
			var icon: TextureRect = c.get_node("In/IconBox/Icon")
			icon.texture = load("res://data/ui_icons/px12s_%s.png" % kind) # set 335b owner A1: soft drop shadow on the arena (shadowed 13x13 icons)
			icon.size = Vector2(13, 13) * DOT
			var num: Control = c.get_node("In/Num")
			num.set("text", pl[1])
			num.set("shadow", true) # set 335b owner A1
			num.set("dot", DOT)
			num.set("color", TONES[kind][0])
			num.set("light", TONES[kind][1])
			num.set("dark", TONES[kind][2])
			num.call("_rebuild")
			var nw: float = num.custom_minimum_size.x - DOT # drop the shadow column (no shadow)
			num.size.x = nw
			var w: float = num.position.x + nw
			c.get_node("In").size.x = w
			c.position = Vector2(x, 0)
			c.size = Vector2(w, 9 * K)
			x += w + GAP
		var tw := x - GAP
		row.position = Vector2(u[0] - tw * 0.5, u[1])
		row.size = Vector2(tw, 9.6 * K)
		print("S335ROW ", cell, " ", row.position.x + 16.0, " ", row.position.y + 48.0, " ", tw, " ", 9.6 * K)
	await process_frame
	var bg: CanvasItem = s.get_node("ArenaBg")
	var bgv := bg.visible
	bg.visible = true # part_bg.gd hides it when run as a script (no current_scene)
	if OS.get_environment("S335_ALPHA") != "": # set 335d: chips only on a see-through picture (for PIL plate samples)
		bg.visible = false
		root.transparent_bg = true
	await process_frame
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s335"))
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s335/p3_x%s%s.png" % [str(K), "_alpha" if OS.get_environment("S335_ALPHA") != "" else ""]))
	bg.visible = true # saved default (part_bg.gd decides at run time)
	if OS.get_environment("S335_DRY") == "":
		var ps := PackedScene.new()
		var err := ps.pack(s)
		if err == OK:
			err = ResourceSaver.save(ps, P3)
		print("S335 save=%d" % err)
	p1.free()
	quit()
