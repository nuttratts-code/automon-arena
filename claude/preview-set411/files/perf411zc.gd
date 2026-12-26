extends SceneTree
# set 411zc: frame time with shells / beams on all 12 creatures in one beat, the fight stands still. Run alone.
func _med(a: Array) -> String:
	a.sort()
	return "median %.1f p95 %.1f max %.1f n %d" % [a[a.size() / 2], a[int(a.size() * 0.95)], a[-1], a.size()]
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	root.add_child(d)
	var g := 0
	while d.fx == null and g < 3000:
		await process_frame
		g += 1
	for i in 60:
		d.auto = 0.0
		await process_frame
	var ids: Array = d.app.battle.view.units.keys()
	var order: Array = [["12 beams", ["heal"]], ["12 shields", ["shield"]]] if OS.get_cmdline_user_args().has("beams") else [["nothing", []], ["12 shields", ["shield"]]]
	if OS.get_cmdline_user_args().has("short"): order = [["12 beams", ["heal"]]]
	for c in order + ([] if OS.get_cmdline_user_args().has("short") else [["nothing", []], ["12 beams", ["heal"]], ["12 shield + beams", ["shield", "atk"]], ["nothing", []]]):
		var ms := []
		var first := 0.0
		for r in 4:
			for k in c[1]:
				for id in ids: d.fx.buf("battle", id, k)
			var t0 := Time.get_ticks_msec()
			while Time.get_ticks_msec() - t0 < 600:
				var a := Time.get_ticks_usec()
				d.auto = 0.0
				await process_frame
				ms.append((Time.get_ticks_usec() - a) / 1000.0)
				if ms.size() == 1: first = ms[0]
				if ms[-1] > 30.0: print("INFO   slow: frame ", ms.size(), " round ", r, " ", snappedf(ms[-1], 0.1), " ms")
			d.fx.clear()
		print("INFO ", c[0], ": first ", snappedf(first, 0.1), " ", _med(ms))
	print("DONE")
	quit()
