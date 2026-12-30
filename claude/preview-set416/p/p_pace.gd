extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_perf.gd"
# set 416: is the slow pace (24 pictures a second with V-Sync) the game or the measuring? The game's own start, no flag and no V-Sync touched until asked.
func _boot(_out: String) -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://pace-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	view = app.battle.view
	view.fx_prepare()
	if app.battle.has_method("make_cols"): app.battle.make_cols() # as app.gd boot() does since 416b
	app.start_new_run(4244)
	app.P["rn"]["offer"] = null
	app.P["round"] = 12.0
	app.P["op"] = true
	app.confirm_runes = true
	_board(["PL-7", "SF-7", "WN-7", "HL-7", "PT-4", "WY-7"], 3.0)
	app.render()
func _pace(n: String, secs := 2.0) -> void:
	for i in 20: await process_frame
	var l := []
	var was := Time.get_ticks_usec()
	var t0 := was
	while was - t0 < secs * 1.0e6:
		await process_frame
		var now := Time.get_ticks_usec()
		l.append((now - was) / 1000.0)
		was = now
	l.sort()
	print("INFO %s: %.0f pictures a second, middle %.1f ms, 95%% %.1f, worst %.0f, over 20 ms: %d of %d (vsync %d, focus %s)" % [n, l.size() / secs, l[l.size() / 2], l[int(l.size() * 0.95)], l[-1], l.filter(func(x): return x > 20.0).size(), l.size(), DisplayServer.window_get_vsync_mode(), DisplayServer.window_is_focused()])
func _initialize() -> void:
	await _boot("")
	await _pace("shop, nothing touched", 3.0)
	app._on_fight()
	while not view.playing or view.clock <= 1.0: await process_frame
	await _pace("fight x1, nothing touched", 5.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _pace("fight, vsync off", 2.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	await _pace("fight, vsync off and on again", 3.0)
	print("DONE")
	quit()
