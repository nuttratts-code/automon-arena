# s342t check: shop card word UPGRADE (silver = Lv2 · gold = 3rd Lv2) + bench level stars (★★ silver · ★★★ gold).
# Run windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342t_shot.gd -- <out>
extends SceneTree
var out := ""
var app: Node
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342t-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var prep: Node = app.prep
	app.P["gold"] = 99
	for i in 4:
		app.do_buy(i, {"at": "bench", "i": float(i)})
		await process_frame
	var lv := [1, 2, 3, 2]
	for i in app.P["bench"].size():
		if app.P["bench"][i] is Dictionary:
			app.P["bench"][i]["level"] = float(lv[i % 4])
	prep.render()
	await create_timer(0.5).timeout
	var k := 0
	for ci in prep.shop_row.get_child_count():
		var sc := prep.shop_row.get_child(ci).get_node_or_null("ShopCard") as Control
		if sc == null or not sc.visible or (sc.get("last_fill") as Array).is_empty():
			continue
		var lf: Array = sc.get("last_fill")
		sc.call("fill", lf[0], lf[1], lf[2], lf[3], true, 2 + (k % 2))
		k += 1
	await create_timer(1.2).timeout
	root.get_texture().get_image().save_png(out + "/full.png")
	for ci in prep.shop_row.get_child_count():
		var sc := prep.shop_row.get_child(ci).get_node_or_null("ShopCard") as Control
		if sc != null and sc.visible and not (sc.get("last_fill") as Array).is_empty():
			var lf: Array = sc.get("last_fill")
			sc.call("fill", lf[0], lf[1], lf[2], lf[3], true, 3)
	await create_timer(1.2).timeout
	root.get_texture().get_image().save_png(out + "/full_gold.png")
	print("S342T shots done")
	quit()
