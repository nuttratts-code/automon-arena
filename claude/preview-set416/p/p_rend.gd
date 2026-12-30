extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416e item 1: the run end alone (about 25 s): last fight (skipped after 4 s, or in its first pictures: "fast") → card → next → details; or "giveup": menu → give up? → yes. args: <out> <slow|fast|giveup>
func _initialize() -> void:
	part = A[1]
	await _launch()
	await _go_round(19, 14)
	if part == "giveup":
		await _click("menu", pr.btn_menu, 0.6)
		await _click("give up?", app.sysm.find_child("GiveUp", true, false), 1.2)
		await _click("give up: yes", app.sysm.find_child("Yes", true, false), 1.5)
	else:
		app.P["round"] = 4.0
		app.P["wins"] = float(load("res://scripts/rules.gd").RULES()["shop"]["winsToFinish"]) - 1.0
		app.render()
		await _wait(0.5)
		await _click("press on fight", pr.btn_fight, 0.0)
		_on("camera move")
		while app.screen == "battle" and not view.playing: await process_frame
		_on("fight")
		if part == "slow" and app.has_method("end_ahead"):
			await _wait(1.0)
			var t0 := Time.get_ticks_usec()
			app.run_end.render()
			notes.append("run_end.render alone: %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
		await _wait(0.1 if part == "fast" else 4.0)
		_on("skip")
		bt.skip_now()
		await _wait(0.3 if part == "fast" else 1.5)
		await _click("next: run end", bt.btn_next, 1.5)
	notes.append("screen at the end: " + str(app.screen) + ", over " + str(app.P["over"]))
	await _click("run end: details", app.run_end.btn_more, 1.0)
	notes.append("plates: %s" % [PBK._cache.keys()])
	var fo := FileAccess.open("%s/%s.csv" % [A[0], part], FileAccess.WRITE)
	for r in recs: fo.store_line(";".join(PackedStringArray(r.map(func(x): return str(x)))))
	fo.close()
	for n in notes: print("INFO note: " + n)
	print("DONE")
	quit()
