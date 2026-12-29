extends SceneTree
# set 415g: the fight log in one real fight of a sample, one run = one speed.
# args: <out> <speed> <round> <last game second> <shots at game ms, comma> <boss id or ->
# Writes shots + log.json: every row the log made, and what the events say it should have made.
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://k3%s-%s-%s.json" % [A[1], A[2], k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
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
	var want: Array = Array(A[4].split(",")).map(func(x): return float(x))
	var made := []
	var seen := {}
	var most := 0
	var worst := 0.0
	while view.playing and not view.is_ended and view.clock < float(A[3]) * 1000.0:
		await process_frame
		for r in flog.rows:
			if not seen.has(r["n"]):
				seen[r["n"]] = true
				made.append({"t": view.clock, "us": r["us"], "w": r["n"].texture.get_size().x})
		most = maxi(most, flog.rows.size())
		worst = maxf(worst, root.get_process_delta_time())
		if not want.is_empty() and view.clock >= want[0]:
			want.pop_front()
			view.pause()
			await create_timer(0.3).timeout
			await _shot(A[0] + "/s%05d.png" % int(view.clock))
			view.play()
	var us := {}
	for id in view.units:
		var u: Dictionary = view.units[id]
		us[str(id)] = {"side": u["side"], "id": u["id"], "level": u["level"], "full": u["barHp"] if u["bars"] > 1 and u["barHp"] > 0.0 else u["maxHp"]}
	var fa := FileAccess.open(A[0] + "/log.json", FileAccess.WRITE)
	fa.store_string(JSON.stringify({"made": made, "units": us, "events": view.events, "until": view.clock}))
	fa.close()
	print("INFO speed ", A[1], " rows ", made.size(), " most at once ", most, " worst frame ms ", snappedf(worst * 1000.0, 0.1), " ended ", view.is_ended, " size ", root.size)
	var ids2: Array = view.units.keys()
	var t0 := Time.get_ticks_usec()
	for n in 20: flog._bake({"from": ids2[0], "side": 0, "hit": {ids2[-1]: {"atk": 9999.0, "shock": 88.0}}, "dead": -1})
	var t1 := Time.get_ticks_usec()
	flog._bar = null
	flog._fit()
	var t2 := Time.get_ticks_usec()
	for id in ids2.slice(0, 5):
		for dead in [false, true]: flog._pic(id, true, dead)
	print("INFO ms one row ", (t1 - t0) / 20000.0, " · band once per window size ", (t2 - t1) / 1000.0, " · pictures per frame ", (Time.get_ticks_usec() - t2) / 5000.0)
	await create_timer(3.6).timeout
	print("INFO rows left 3.6 s later: ", flog.rows.size())
	print("DONE")
	quit()
