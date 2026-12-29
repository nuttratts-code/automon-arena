extends SceneTree
# log mock (28 Dec): one real fight of the main sample; a picture every STEP game seconds + where every creature stands, then all events of the fight.
# args: <out> <speed> <last game second> <step>
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://logshot%s-%s.json" % [A[1], k])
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
	app.set_speed(int(A[1]), false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	var shots := []
	var next := 2.0
	while view.playing and not view.is_ended and view.clock < float(A[2]) * 1000.0:
		await process_frame
		if view.clock < next * 1000.0: continue
		var pos := {}
		for id in app.stage.groups["battle"]:
			var u: Dictionary = app.stage.groups["battle"][id]
			if is_instance_valid(u.get("spr")): pos[str(id)] = [app.stage.on_screen(u["spr"].global_position).x, app.stage.on_screen(u["spr"].global_position).y, u.get("down") == true]
		var f := "s%05d.png" % int(view.clock)
		shots.append({"t": view.clock, "f": f, "idx": view.idx, "pos": pos})
		await _shot(A[0] + "/" + f)
		next = view.clock / 1000.0 + float(A[3])
	var us := {}
	for id in view.units:
		var u: Dictionary = view.units[id]
		us[str(id)] = {"side": u.get("side"), "id": u.get("id", u.get("c", {}).get("id") if u.get("c") is Dictionary else null), "level": u.get("level")}
	var fa := FileAccess.open(A[0] + "/fight.json", FileAccess.WRITE)
	fa.store_string(JSON.stringify({"shots": shots, "units": us, "events": view.events, "keys": view.units.values()[0].keys()}))
	fa.close()
	print("INFO shots ", shots.size(), " events ", view.events.size(), " size ", root.size)
	print("DONE")
	quit()
