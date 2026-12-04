extends SceneTree
# set 334l sample: chip digits as tall as the price digits. env S334L_MODE = base | F1 (digits only) | F2 (digits + icons), S334L_DOT = new dot.
func _init() -> void:
	var mode := OS.get_environment("S334L_MODE")
	var nd := float(OS.get_environment("S334L_DOT")) if OS.get_environment("S334L_DOT") != "" else 0.583333
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s334l"))
	var s: Control = load("res://scenes/s333_parts/p1_shop.tscn").instantiate()
	root.add_child(s)
	await process_frame
	var info := {"prices": [], "scale": 0.0}
	var rows := []
	_walk(s, rows, info)
	if mode != "base":
		for row in rows:
			_relayout(row, mode, nd)
	for i in 4: await process_frame
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s334l/%s.png" % mode))
	var f := FileAccess.open(ProjectSettings.globalize_path("res://out/s334l/%s.json" % mode), FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	quit()

func _walk(n: Node, rows: Array, info: Dictionary) -> void:
	if n is Label and n.name == "Price":
		var r: Rect2 = (n as Control).get_global_rect()
		var t: Transform2D = n.get_global_transform_with_canvas()
		info.prices.append([t.origin.x, t.origin.y, r.size.x * t.get_scale().x, r.size.y * t.get_scale().y, n.text])
	if n is Control and n.name.begins_with("Row") and n.get_parent().name == "Chips":
		rows.append(n)
		for c in n.get_children():
			var num = c.get_node_or_null("In/Num")
			if num and info.scale == 0.0:
				info.scale = num.get_global_transform_with_canvas().get_scale().x
	for c in n.get_children():
		_walk(c, rows, info)

func _relayout(row: Control, mode: String, nd: float) -> void:
	var chips := []
	for c in row.get_children():
		if c is Control and c.visible and c.get_node_or_null("In/Num"):
			chips.append(c)
	if chips.is_empty():
		return
	chips.sort_custom(func(a, b): return a.position.x < b.position.x)
	var lo: float = chips[0].position.x
	var hi: float = chips[-1].position.x + chips[-1].size.x
	var gaps := []
	for i in range(1, chips.size()):
		gaps.append(chips[i].position.x - (chips[i - 1].position.x + chips[i - 1].size.x))
	var od := 0.583333
	var k := nd / od
	var x := 0.0
	var widths := []
	for c in chips:
		var icon: Control = c.get_node("In/IconBox/Icon")
		var box: Control = c.get_node("In/IconBox")
		var num: Control = c.get_node("In/Num")
		var ic_c := icon.position.y + icon.size.y * 0.5
		var num_c := num.position.y + (num.size.y - 11 * od) * 0.5 + 5 * od
		var off := num_c - ic_c
		if mode == "F2":
			icon.position *= k
			icon.size *= k
			box.custom_minimum_size = Vector2(7 * k, 0)
			box.size = Vector2(7 * k, max(9.0, icon.size.y))
		var nl := 8.0 * (k if mode == "F2" else 1.0)
		num.set("dot", nd)
		var nsz := Vector2(num.custom_minimum_size.x, 11 * nd)
		num.custom_minimum_size = nsz
		num.size = nsz
		ic_c = icon.position.y + icon.size.y * 0.5
		num.position = Vector2(nl, ic_c + off - 5 * nd)
		var w := nl + nsz.x
		c.get_node("In").size = Vector2(w, c.size.y)
		c.size = Vector2(w, c.size.y)
		widths.append(w)
	var total := 0.0
	for w in widths: total += w
	for g in gaps: total += g
	x = (lo + hi) * 0.5 - total * 0.5
	for i in chips.size():
		chips[i].position.x = x
		x += widths[i] + (gaps[i] if i < gaps.size() else 0.0)
