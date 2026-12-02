extends SceneTree
# set 334h: shop shot with the stat chips hidden + chip positions (for PIL readability samples)
func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s334h"))
	var s: Control = load("res://scenes/s333_parts/p1_shop.tscn").instantiate()
	root.add_child(s)
	for i in 4: await process_frame
	var k := float(root.get_visible_rect().size.x)
	var out := []
	for n in s.find_children("Chip_*", "", true, false):
		var ic: Control = n.get_node("In/IconBox/Icon")
		var nm: Control = n.get_node("In/Num")
		var card := str(n.get_path()).get_slice("/Shop/", 1).get_slice("/", 0)
		out.append({"card": card, "kind": str(n.name).trim_prefix("Chip_"), "icon": [ic.get_global_rect().position.x, ic.get_global_rect().position.y], "num": [nm.get_global_rect().position.x, nm.get_global_rect().position.y, nm.get_global_rect().size.y], "text": nm.text})
	for c in s.find_children("Chips", "", true, false):
		c.visible = false
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://out/s334h/bg.png"))
	var f := FileAccess.open("res://out/s334h/chips.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"vw": k, "img": [img.get_width(), img.get_height()], "chips": out}))
	quit()
