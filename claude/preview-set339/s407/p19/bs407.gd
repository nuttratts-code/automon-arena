extends SceneTree
func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	await create_timer(0.4).timeout
	for rd in [5.0, 10.0, 15.0]:
		app.start_new_run(4244)
		app.P["board"][0][0] = {"uid": 500.0, "id": "HL-1", "level": 3.0, "perm": {}, "paid": 3.0}
		app.P["uid"] = 501.0
		app.P["round"] = rd
		app.screen = "prep"
		app.render()
		await create_timer(0.6).timeout
		var rb: Variant = load("res://scripts/runboss.gd").run_boss_at(app.P)
		var bc: Dictionary = load("res://scripts/runboss.gd").run_boss_char(rb["boss"], float(rb["k"]), null, false)
		app.prep.dpanel.open({"c": bc, "level": 1, "perm": {}, "paid": 0, "shop": false, "gold": 0, "boss": {"b": rb["boss"], "k": rb["k"]}}, 1)
		await create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		var rt: Array = app.prep.dpanel.find_children("*", "RichTextLabel", true, false)
		for r in rt: print("INFO round ", rd, " font ", r.get_theme_font_size("normal_font_size"), " h ", r.get_content_height(), " text ", str(r.get_parsed_text()).length())
		root.get_texture().get_image().save_png("%s/s%d.png" % [out, rd])
		app.prep.dpanel.close()
	print("DONE")
	quit()
