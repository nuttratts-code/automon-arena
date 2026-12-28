extends SceneTree
# 411zzq: frame time of plain hits, the fight stands still: nothing / 6 attackers x 5 hits on 6 creatures again and again. Run alone, old project and new project one after the other, WITHOUT --fixed-fps.
func _med(a: Array) -> String:
	a.sort()
	return "median %.2f p95 %.2f max %.1f n %d" % [a[a.size() / 2], a[int(a.size() * 0.95)], a[-1], a.size()]
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://perf-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": 3.0, "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.confirm_runes = true
	app._on_fight()
	while not app.battle.visible or not app.battle.view.playing: await process_frame
	var view: Node = app.battle.view
	await create_timer(1.2).timeout
	view.playing = false
	await create_timer(1.5).timeout
	view.fx_prepare()
	var L := []
	var R := []
	for id in view.units: (L if int(view.units[id]["side"]) == 0 else R).append(id)
	for what in ["still", "hits", "still", "hits"]:
		var a := []
		var last := Time.get_ticks_usec()
		var from := last
		var next := 0
		while last - from < 5000000:
			if what == "hits" and last - from >= next:
				next += 700000
				for i in mini(L.size(), 6): view.afx.plain("battle", L[i], R[i % R.size()], {R[i % R.size()]: 5})
			await process_frame
			var t := Time.get_ticks_usec()
			a.append((t - last) / 1000.0)
			last = t
		print("INFO ", what, " ms ", _med(a))
		await create_timer(1.2).timeout
	print("DONE")
	quit()
