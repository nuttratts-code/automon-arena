extends SceneTree
# set 334l apply (owner F2 + E2): chip digits + icons at dot 0.735 (= price digit height), chip Panels -> plain Control. Saves p1_shop.tscn.
const P := "res://scenes/s333_parts/p1_shop.tscn"
func _init() -> void:
	var s: Control = load(P).instantiate()
	root.add_child(s)
	await process_frame
	var rows := []
	_find(s, rows)
	var n := 0
	for row in rows:
		_relayout(row, "F2", 0.735)
		for c in row.get_children():
			if c is Panel and c.get_node_or_null("In/Num"):
				var k := Control.new()
				k.name = c.name
				k.mouse_filter = Control.MOUSE_FILTER_IGNORE
				k.position = c.position
				k.size = c.size
				c.replace_by(k)
				k.owner = s
				c.free()
				n += 1
	await process_frame
	var ps := PackedScene.new()
	var err := ps.pack(s)
	if err == OK:
		err = ResourceSaver.save(ps, P)
	print("S334L rows=%d panels->control=%d save=%d" % [rows.size(), n, err])
	quit()

func _find(n: Node, rows: Array) -> void:
	if n is Control and n.name.begins_with("Row") and n.get_parent().name == "Chips":
		rows.append(n)
	for c in n.get_children():
		_find(c, rows)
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
