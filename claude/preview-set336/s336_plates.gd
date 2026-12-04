extends SceneTree
# set 336 (owner S335g–j, A1 B1): stat-chip plates in p3 (board, plate shadow) and p1 (shop, no plate shadow).
# Per chip: a `Plate` (scripts/ui/px_plate.gd) as the first child, width = content + 2 dots each side, height = content (pad 0),
# gap 2 dots between plates, each row re-centred on its old content centre. Digits white (3c), digit + icon shadow on (px12s icons).
# Shop rows move up so the plate outline clears the name band (y 205 px at 1920x1061) by 2 dots.
# Backups p1_shop.tscn.bak-s336 / p3_board_popups.tscn.bak-s336 (made by hand before the run). env S336_DRY=1 → shots only.
# Run: Godot console --rendering-driver opengl3 --audio-driver Dummy --path gui327 --resolution 1920x1061 -s res://tests/tools/s336_plates.gd
const P3 := "res://scenes/s333_parts/p3_board_popups.tscn"
const P1 := "res://scenes/s333_parts/p1_shop.tscn"
const PLATE := preload("res://scripts/ui/px_plate.gd")
const S := 1920.0 / 868.0 # screen px per scene unit on a 1920x1061 shot
const D := 2.0 / S # plate dot = 2 px
const PX := 1.0 / S
const BAND := 205.0 # shop name band top (px)
const WHITE := [Color(1, 1, 1), Color(1, 1, 1), Color(0.70, 0.74, 0.80)] # 3c: white digits (same as the S335e white layer)

func _all(n: Node, out: Array) -> void:
	out.append(n)
	for c in n.get_children():
		_all(c, out)

func _rows(s: Node) -> Array:
	var all := []
	_all(s, all)
	var rows := []
	for n in all:
		if n is Control and String(n.name).begins_with("Chip_") and n.get_node_or_null("In/Num") != null:
			if not rows.has(n.get_parent()):
				rows.append(n.get_parent())
	return rows

# content box of a chip (icon left/top → number end/bottom) in the chip's own coords
func _content(c: Control) -> Rect2:
	var inn: Control = c.get_node("In")
	var icon: Control = c.get_node("In/IconBox/Icon")
	var box: Control = c.get_node("In/IconBox")
	var num: Control = c.get_node("In/Num")
	var ir := Rect2(inn.position + box.position + icon.position, icon.size)
	var nw: float = num.custom_minimum_size.x - float(num.get("dot")) # no shadow column
	var nr := Rect2(inn.position + num.position, Vector2(nw, num.size.y))
	var top := minf(ir.position.y, nr.position.y)
	var bot := maxf(ir.end.y, nr.end.y)
	return Rect2(ir.position.x, top, nr.end.x - ir.position.x, bot - top)

func _do(s: Control, board: bool) -> Array:
	var chips_all := []
	for row in _rows(s):
		var chips: Array = []
		for c in row.get_children():
			if String(c.name).begins_with("Chip_") and c.get_node_or_null("In/Num") != null:
				chips.append(c)
		chips.sort_custom(func(a, b): return a.position.x < b.position.x)
		var old := []
		for c in chips:
			var kind := String(c.name).trim_prefix("Chip_")
			var num: Control = c.get_node("In/Num")
			var ndot := float(num.get("dot"))
			var icon: TextureRect = c.get_node("In/IconBox/Icon")
			icon.texture = load("res://data/ui_icons/px12s_%s.png" % kind)
			icon.size = Vector2(13, 13) * ndot
			var pl0: Node = c.get_node_or_null("Plate")
			var col: Color = pl0.get("color") if pl0 != null else num.get("color") # stat colour (kept from the first run)
			if pl0 != null:
				c.remove_child(pl0)
				pl0.free()
			num.set("shadow", true)
			num.set("color", WHITE[0]); num.set("light", WHITE[1]); num.set("dark", WHITE[2])
			num.call("_rebuild")
			var r := _content(c)
			old.append([c, col, Rect2(r.position + c.position, r.size)])
		var x0: float = old[0][2].position.x
		var x1: float = old[-1][2].end.x
		var ws := []
		var total := 0.0
		for o in old:
			var w: float = (roundf(o[2].size.x * S) + 8.0) * PX # content + 2 dots each side
			ws.append(w)
			total += w
		total += D * float(old.size() - 1)
		var x := roundf(((x0 + x1) * 0.5 - total * 0.5) * S) * PX
		for i in old.size():
			var c: Control = old[i][0]
			var rr: Rect2 = old[i][2]
			var inn: Control = c.get_node("In")
			var cr := _content(c)
			inn.position += Vector2(2.0 * D - cr.position.x, -cr.position.y)
			c.position = Vector2(x, rr.position.y)
			c.size = Vector2(ws[i], rr.size.y)
			var p := Control.new()
			p.name = "Plate"
			p.set_script(PLATE)
			p.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.add_child(p)
			c.move_child(p, 0)
			p.owner = s
			p.position = Vector2.ZERO
			p.size = c.size
			p.set("color", old[i][1])
			p.set("dot", D)
			p.set("line", PX)
			p.set("shadow", board)
			chips_all.append(c)
			x += ws[i] + D
	return chips_all

func _save(s: Node, path: String) -> void:
	if OS.get_environment("S336_DRY") != "":
		return
	var ps := PackedScene.new()
	var err := ps.pack(s)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print("S336 save %s = %d" % [path, err])

func _shot(name: String) -> void:
	for i in 3:
		await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s336"))
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s336/%s.png" % name))

func _init() -> void:
	# board
	var b: Control = load(P3).instantiate()
	root.add_child(b)
	await process_frame
	_do(b, true)
	var bg: CanvasItem = b.get_node("ArenaBg")
	bg.visible = true # part_bg.gd hides it when run as a script
	await _shot("p3")
	_save(b, P3)
	root.remove_child(b)
	b.free()
	# shop
	var s: Control = load(P1).instantiate()
	root.add_child(s)
	await process_frame
	var chips := _do(s, false)
	await process_frame
	var ybot := 0.0
	for c in chips:
		ybot = maxf(ybot, (c as Control).get_global_rect().end.y)
	var up := (roundf(ybot * S) - BAND + 2.0 * 2.0 + 1.0) * PX # +1 px = outline ring
	print("S336 shop up px ", up * S)
	for c in chips:
		(c as Control).position.y -= up
	s.get_node("ArenaBg").visible = true
	await _shot("p1")
	_save(s, P1)
	quit()
