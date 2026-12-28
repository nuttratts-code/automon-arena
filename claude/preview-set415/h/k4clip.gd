extends SceneTree
# set 415h: frames of the entrances, 60 per second, own clock. args: <out> <speed> <round> <game second to stand at>
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://k4%s-%s-%s-%s.json" % [A[1], A[2], OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var who := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": who[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = float(A[2])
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
	var flog: Node = view.flog
	while view.playing and view.clock < float(A[3]) * 1000.0: await process_frame
	view.pause()
	flog.set_process(false)
	await create_timer(1.5).timeout
	var both := [[], []]
	for id in view.units: both[view.units[id]["side"]].append(id)
	var falls := {18: {"from": both[0][0], "to": both[1][0], "us": true, "burn": false}, 84: {"from": both[1][1], "to": both[0][1], "us": false, "burn": false}, 150: {"from": both[0][2], "to": both[1][3], "us": true, "burn": false}, 151: {"from": -1, "to": both[1][2], "us": true, "burn": true}}
	for how in Array(A[5].split(",")).map(func(x): return int(x)):
		flog.clear()
		flog.prepare()
		flog._quiet = 0.0
		flog.how = how
		for n in 40: flog._step(1.0 / 60.0)
		flog._next = 0.0
		for n in 252:
			if falls.has(n): flog._new.append(falls[n].duplicate())
			flog._step(1.0 / 60.0)
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			im.get_region(Rect2i((im.get_width() - 520) / 2, 0, 520, 216)).save_png(A[0] + "/h%d_%03d.png" % [how, n])
	flog.clear()
	flog.how = 1
	flog._new.append({"from": -1, "to": both[1][0], "us": true, "burn": false})
	for n in 60: flog._step(1.0 / 60.0)
	await _shot(A[0] + "/storm%s.png" % A[5][0])
	print("DONE")
	quit()
