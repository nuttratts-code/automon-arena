extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416g: one late fight (R19, the same foes and dice in old and new game) up to SECS of the match clock, V-Sync off: the slowest pictures by the match clock. args: <out>
func _initialize() -> void:
	part = "tick"
	OS.set_environment("FREE", "1")
	await _launch()
	app.start_new_run(416)
	await _wait(0.4)
	_go_round(19, 14)
	if OS.has_environment("BOSS"): # the next boss round from BOSS on
		app.P["round"] = float(OS.get_environment("BOSS"))
		while app.run_boss_at() == null and app.P["round"] < 60.0: app.P["round"] += 1.0
		app.render()
		print("INFO boss of round %d: %s" % [app.P["round"], app.run_boss_at()["boss"]["id"] if app.run_boss_at() != null else "none"])
	if OS.has_environment("FULL"): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	await _wait(0.8)
	print("INFO window %s" % DisplayServer.window_get_size())
	seed(416)
	app.next_foe()
	seed(417)
	app.confirm_runes = true
	for i in 3:
		if app.screen == "battle": break
		_on("press")
		pr.btn_fight.pressed.emit()
		for k in 6: await process_frame
		while app.get("counting") == true: await process_frame
		for k in 3: await process_frame
	_on("camera move")
	while not view.playing: await process_frame
	_on("opening")
	while view.clock < 1.0: await process_frame
	_on("fight")
	var end := float(OS.get_environment("SECS")) * 1000.0 if OS.has_environment("SECS") else 19000.0
	while view.clock < end and not view.is_ended: await process_frame
	print("INFO fight of %.0f s, %d events, first foe %s" % [float(view.result["timeMs"]) / 1000.0, view.events.size(), view.units.values().map(func(u): return u["id"]).slice(6, 12)])
	for t in ["press", "camera move", "opening", "fight"]:
		var l := recs.filter(func(r): return r[0] == t)
		var m := l.map(func(r): return r[1])
		m.sort()
		if m.is_empty(): continue
		print("INFO %s: %d pictures, middle %.1f, 95%% %.1f, over 25 ms: %d" % [t, m.size(), m[m.size() / 2], m[int(m.size() * 0.95)], m.filter(func(x): return x > 25.0).size()])
		l.sort_custom(func(a, b): return a[1] > b[1])
		print("INFO    slowest (ms script/draw/rest @clock): " + "  ".join(l.slice(0, 7).map(func(r): return "%.0f (%.0f/%.0f/%.0f)@%.1f" % [r[1], r[2], r[3], r[4], r[6] / 1000.0])))
	if OS.has_environment("KEYS"): print("INFO cut icons: %s" % ", ".join(PackedStringArray(load("res://scripts/ui/battle_team.gd")._baked407.keys())))
	print("DONE")
	quit()
