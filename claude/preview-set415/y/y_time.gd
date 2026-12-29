extends "D:/GitHub/automon-arena/claude/preview-set415/w/w_time.gd"
# set 415y: is the first-time stop in the game too? run ALONE, WITHOUT --fixed-fps. args: <out> <test|game> <full|open>
# test = as w_time.gd (meta no_boot: app.boot() is skipped, so fx_prepare() never runs) · game = fx_prepare() first, as app.boot() does while loading
# full = everything at once by hand · open = a real fight from its first moment (fire 6, then lightning 6)
func _worst(n: String, secs: float) -> void: # splits every picture: scripts (process_frame -> before drawing) and drawing (-> after drawing)
	var t0 := Time.get_ticks_usec()
	var was := t0
	var l := []
	while was - t0 < secs * 1.0e6 and not view.is_ended:
		var fx: Node = view.afx
		var had := "clock %d, strikes %s hits %s buffs %s" % [view.clock, fx.live.size() if fx else -1, fx.hits.size() if fx else -1, fx.bufs.size() if fx else -1]
		await RenderingServer.frame_pre_draw
		var mid := Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var end := Time.get_ticks_usec()
		await process_frame
		var now := Time.get_ticks_usec()
		l.append([(now - was) / 1000.0, (was - t0) / 1000.0, (mid - was) / 1000.0, (end - mid) / 1000.0, (now - end) / 1000.0, had])
		was = now
	l.sort_custom(func(x, y): return x[0] > y[0])
	print("INFO %s %s: %d pictures, middle %.1f ms" % [A[1], n, l.size(), l[l.size() / 2][0]])
	for x in l.slice(0, 4): print("INFO    %.0f ms @ %.0f = scripts %.0f + drawing %.0f + rest %.0f (%s)" % x)

func _fight(ids: Array) -> Dictionary:
	var l := [3, 3, 3, 3, 3, 3]
	return _sim(_team(ids, l), _team(["PT-1", "WY-1", "SF-1", "PL-1", "WN-1", "HL-1"], l), {"seed": 77.0})

func _initialize() -> void:
	await _boot(A[0])
	if A[1] == "game":
		var t := Time.get_ticks_usec()
		view.fx_prepare()
		for i in 5: await process_frame
		print("INFO game: fx_prepare took %.0f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	for i in 60: await process_frame
	app.set_speed(1, false)
	var ff := ["PL-1", "PL-2", "PL-3", "PL-4", "PL-5", "PL-6"]
	if A[2] == "full":
		app._show_battle(_sim(_team(ff, [3, 3, 3, 3, 3, 3]), _team(["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"], [3, 3, 3, 3, 3, 3]), {"seed": 77.0}), app.cm, "x", [], true)
		while not view.playing: await process_frame
		view._fx_make()
		view.playing = false
		view.afx.rate = 1.0
		for i in 60: await process_frame
		for k in 2:
			_full()
			await _worst("full, time %d" % (k + 1), 2.0)
	else:
		for k in 3:
			app._show_battle(_fight(ff if (k == 0) != (A.size() > 3) else ["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"]), app.cm, "x", [], true)
			while not view.playing: await process_frame
			await _worst("real fight %s" % ["fire", "lightning", "lightning again"][k] if A.size() < 4 else ["lightning first", "fire", "fire again"][k], 4.0)
	print("DONE")
	quit()
