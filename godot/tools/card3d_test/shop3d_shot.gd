# Set 339v: the real shop with the 3D hover card — pointer on shop card N (fake mouse motion), shots while hovered, then
# moving off. Arg: out dir. Run windowed: <godot> --path godot --resolution 1600x900 -s res://tools/card3d_test/shop3d_shot.gd -- <out>
extends SceneTree
var out := ""
func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
var ctl: Node
func _move(p: Vector2) -> void:
	ctl.force_at = p
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339v-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var row: Control = app.prep.shop_row
	ctl = app.prep.get_node("ShopCard3D")
	_move(Vector2(5, 5))
	await create_timer(0.3).timeout
	await _shot("a_rest")
	for idx in [0, 2, 4]:
		var cell := row.get_child(idx) as Control
		var r := cell.get_global_transform_with_canvas()
		var p := r * (cell.size * Vector2(0.78, 0.25))
		_move(p)
		await create_timer(0.7).timeout
		await _shot("b_hover%d" % idx)
		print("cell ", idx, " card3d=", cell.get_node_or_null("Card3D") != null, " tribe=", (cell.get_node("ShopCard").get("last_fill") as Array)[0].get("tribe"))
	_move(Vector2(5, 5))
	await create_timer(0.15).timeout
	await _shot("c_leave015")
	await create_timer(0.8).timeout
	await _shot("d_left")
	var n := 0
	for cell in row.get_children():
		if (cell as Node).get_node_or_null("Card3D") != null:
			n += 1
	print("card3d left in cells after leave: ", n)
	print("SHOP3D OK")
	quit()
