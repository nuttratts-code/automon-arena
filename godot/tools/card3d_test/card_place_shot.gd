# Set 342: hub card tab check — shop cells 0..2 filled with HL-1, PL-1, HL-2 (placed / placed / auto), shot at rest, then the
# pointer on cell 0 (3D hover card keeps the placement + parallax). Arg: out dir.
# Run windowed: <godot> --path godot --resolution 1600x900 -s res://tools/card3d_test/card_place_shot.gd -- <out>
extends SceneTree
var out := ""
func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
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
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var row: Control = app.prep.shop_row
	var ids := ["HL-1", "PL-1", "HL-2"]
	for i in ids.size():
		app.P["shop"][i]["id"] = ids[i]
	app.prep.render()
	for i in 5:
		await process_frame
	for i in ids.size():
		var sc: Control = row.get_child(i).get_node("ShopCard")
		var pic = sc.get_node("Card/ClipMask/Pic")
		print("PLACE ", ids[i], " place=", pic.place, " rect=", pic.pic_rect(), " id=", (sc.get("last_fill") as Array)[0].get("id"))
	var ctl: Node = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	await create_timer(0.3).timeout
	await _shot("a_rest")
	var cell := row.get_child(0) as Control
	ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.78, 0.25))
	await create_timer(0.7).timeout
	await _shot("b_hover0")
	print("PLACE OK")
	quit()
