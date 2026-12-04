extends SceneTree
# set 335e (owner: plate style 3 = stat-colour plate per chip, 6 sub-variants, board + shop, shadow on both C3).
# Dry: renders layers for PIL (claude/preview-set335/tools/s335e_plates.py), saves no scene.
#   out/s335e/board_{stat,white}.png  chips only, see-through (p3 UnitChips)
#   out/s335e/shop_base.png           shop screen with the chips hidden · shop_{stat,white}.png chips only (shadow on, px12s icons)
#   prints S335C <where> <kind> <x> <y> <w> <h> (In box of each chip, scene units)
const DOT := 0.735
const WHITE := [Color(1, 1, 1), Color(1, 1, 1), Color(0.70, 0.74, 0.80)]

func _all(n: Node, out: Array) -> void:
	out.append(n)
	for c in n.get_children():
		_all(c, out)

func _chips(s: Node) -> Array:
	var out := []
	var all := []
	_all(s, all)
	for n in all:
		if n is Control and String(n.name).begins_with("Chip_") and n.get_node_or_null("In/Num") != null and n.is_visible_in_tree():
			out.append(n)
	return out

func _only_chips(s: Node, chips: Array) -> void: # hide every drawing that is not a chip
	var keep := {}
	var anc := {}
	for c in chips:
		var a: Array = []
		_all(c, a)
		for x in a: keep[x] = true
		var p: Node = c.get_parent()
		while p != null and p != s.get_parent():
			anc[p] = true
			p = p.get_parent()
	var all := []
	_all(s, all)
	for n in all:
		if not (n is CanvasItem) or keep.has(n):
			continue
		if anc.has(n):
			(n as CanvasItem).self_modulate = Color(1, 1, 1, 0)
		else:
			(n as CanvasItem).visible = false

func _colour(chips: Array, white: bool, keep: Dictionary) -> void:
	for c in chips:
		var num: Control = c.get_node("In/Num")
		if not keep.has(num):
			keep[num] = [num.get("color"), num.get("light"), num.get("dark")]
		var v: Array = WHITE if white else keep[num]
		num.set("color", v[0]); num.set("light", v[1]); num.set("dark", v[2])

func _shot(name: String) -> void:
	for i in 3: await process_frame
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s335e/%s.png" % name))

func _print(where: String, chips: Array, s: Control) -> void:
	for c in chips:
		var inn: Control = c.get_node("In")
		var r := inn.get_global_rect()
		var num: Control = c.get_node("In/Num")
		var nw: float = num.custom_minimum_size.x - DOT
		var icon: Control = c.get_node("In/IconBox/Icon")
		var ir := icon.get_global_rect()
		var nr := num.get_global_rect()
		print("S335C %s %s %.2f %.2f %.2f %.2f %.2f" % [where, String(c.name).trim_prefix("Chip_"), ir.position.x, minf(ir.position.y, nr.position.y), nr.position.x + nw - ir.position.x, maxf(ir.end.y, nr.end.y) - minf(ir.position.y, nr.position.y), nr.position.x])

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s335e"))
	# board
	var b: Control = load("res://scenes/s333_parts/p3_board_popups.tscn").instantiate()
	root.add_child(b)
	await process_frame
	if OS.get_environment("S335_LONG") != "": # set 335g: one 4-digit value to show the overflow past the plate
		var ln: Control = b.get_node("Layout/Field/Board/UnitChips/Chips_b_2_0/Chip_hp/In/Num")
		ln.set("text", "1.2K") # set 335h owner A1: values >= 1000 shown as 1.2K
		ln.call("_rebuild")
	var bc := _chips(b)
	_print("board", bc, b)
	_only_chips(b, bc)
	root.transparent_bg = true
	var kb := {}
	await _shot("board_stat")
	_colour(bc, true, kb)
	await _shot("board_white")
	b.queue_free()
	await process_frame
	# shop
	var s: Control = load("res://scenes/s333_parts/p1_shop.tscn").instantiate()
	root.add_child(s)
	s.get_node("ArenaBg").visible = true
	await process_frame
	var sc := _chips(s)
	for c in sc:
		var kind := String(c.name).trim_prefix("Chip_")
		var icon: TextureRect = c.get_node("In/IconBox/Icon")
		icon.texture = load("res://data/ui_icons/px12s_%s.png" % kind)
		icon.size = Vector2(13, 13) * DOT
		c.get_node("In/Num").set("shadow", true)
	_print("shop", sc, s)
	root.transparent_bg = false
	for c in sc: c.visible = false
	await _shot("shop_base")
	for c in sc: c.visible = true
	_only_chips(s, sc)
	root.transparent_bg = true
	var ks := {}
	await _shot("shop_stat")
	_colour(sc, true, ks)
	await _shot("shop_white")
	quit()
