extends SceneTree
# log mock (28 Dec), part 2: the same fight stopped at one moment with one creature tapped + the silver plates baked by the game itself.
# args: <out> <stop at game second> <uid tapped>
const PB := preload("res://scripts/ui/plate_bake.gd")

func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	for s in [[124, 28], [150, 48]]:
		PB.tex(PB.still_parts(), s[0], s[1]).get_image().save_png("%s/plate_%dx%d.png" % [A[0], s[0], s[1]])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://pickshot-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	while view.playing and view.clock < float(A[1]) * 1000.0: await process_frame
	view.playing = false
	app.battle._on_unit_tapped(int(A[2]))
	await create_timer(0.8).timeout
	await _shot(A[0] + "/picked.png")
	var pos := {}
	for id in app.stage.groups["battle"]:
		var u: Dictionary = app.stage.groups["battle"][id]
		if is_instance_valid(u.get("spr")): pos[str(id)] = [app.stage.on_screen(u["spr"].global_position).x, app.stage.on_screen(u["spr"].global_position).y, u.get("down") == true]
	var fa := FileAccess.open(A[0] + "/picked.json", FileAccess.WRITE)
	fa.store_string(JSON.stringify({"t": view.clock, "pos": pos}))
	fa.close()
	print("INFO stopped at ", view.clock, " idx ", view.idx)
	print("DONE")
	quit()
