extends SceneTree
# set 415h: every fall = one row? args: <out> <speed> <round> <last game second> <shots at game ms>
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
	var made := []
	var seen := {}
	var worst := 0.0
	var own := 0.0
	flog.set_process(false)
	var most := 0
	var shots := 0
	var wait := 0.0
	while wait < 6.0 and (view.playing or not flog._new.is_empty() or not flog.rows.is_empty()):
		await process_frame
		var u0 := Time.get_ticks_usec()
		flog._step(root.get_process_delta_time())
		if view.clock > 500.0: own = maxf(own, (Time.get_ticks_usec() - u0) / 1000.0)
		if not view.playing: wait += root.get_process_delta_time()
		for r in flog.rows:
			if not seen.has(r["n"]):
				seen[r["n"]] = true
				made.append([int(r["from"]), int(r["to"]), r["burn"]])
		most = maxi(most, flog.rows.size())
		if view.clock > 500.0: worst = maxf(worst, root.get_process_delta_time())
		if not flog.rows.is_empty() and flog.rows[0]["age"] > 0.6 and shots < made.size() and shots < 6 and A[4] != "none":
			shots = made.size()
			await _shot(A[0] + "/s%s_%02d.png" % [A[1], shots])
	var want := []
	var last := {}
	var kinds := {}
	for e in view.events:
		if e["k"] == "dmg" and float(e["amount"]) > 0.0: last[int(e["to"])] = e
		elif e["k"] == "down":
			var b: Dictionary = last.get(int(e["who"]), {})
			var f := -1
			if b.get("from") != null and view.units[int(b["from"])]["side"] != view.units[int(e["who"])]["side"]: f = int(b["from"])
			want.append([f, int(e["who"]), f < 0 and str(b.get("why", "")) == "burn"])
			var w := str(b.get("why", "none")) + ("" if f >= 0 else " (no striker)")
			kinds[w] = int(kinds.get(w, 0)) + 1
	print("INFO x", A[1], " round ", A[2], " falls ", want.size(), " rows ", made.size(), " same ", str(want) == str(made), " kinds ", kinds, " most ", most, " worst ms ", snappedf(worst * 1000.0, 0.1), " log itself worst ms ", snappedf(own, 0.1), " ended ", view.is_ended, " left ", flog.rows.size())
	var t0 := Time.get_ticks_usec()
	flog._bands()
	print("INFO bands ms ", (Time.get_ticks_usec() - t0) / 1000.0)
	print("DONE")
	quit()
