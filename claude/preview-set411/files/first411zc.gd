extends SceneTree
# set 411zc: which first use costs the slow frame. arg = order of the things to show, one per 0.7 s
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
	var fx: Node3D = d.fx
	var id: Variant = d.foes[0]
	var me: Variant = d.uid.values()[0]
	for what in OS.get_cmdline_user_args():
		fx.clear()
		var raw := what in ["squares", "cards"]
		fx.hold = raw
		match what:
			"tick": fx.tick("battle", id, "bolt")
			"burn": fx.tick("battle", id, "fire")
			"hit": fx.plain("battle", me, id, {id: 1})
			"buf": fx.buf("battle", id, "heal")
		var top := 0.0
		var at := 0
		var n := 0
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 700:
			if raw:
				fx._q = {}
				fx.BUF.begin(fx)
				if what == "squares": fx._disc(2, fx.stage.unit("battle", id)["home"], 0.05, Color.WHITE)
				else:
					for k in [0, 3, 6]: fx.BUF.card(fx, k, false, 122, Vector2.ONE, fx.stage.unit("battle", id)["home"], {"col": Color.GREEN, "deep": Color.RED, "h": 0.1, "seed": 1, "way": 1.0})
					fx.BUF.card(fx, 1, true, 112, Vector2.ONE, fx.stage.unit("battle", id)["home"], {"col": Color.GREEN, "deep": Color.RED, "h": 0.1, "seed": 1, "way": 1.0})
				fx.BUF.end(fx)
				fx._put(fx._air, [2])
			var a := Time.get_ticks_usec()
			d.auto = 0.0
			await process_frame
			n += 1
			var ms := (Time.get_ticks_usec() - a) / 1000.0
			if ms > top:
				top = ms
				at = n
		print("INFO ", what, " slowest ", snappedf(top, 0.1), " ms at frame ", at)
	print("DONE")
	quit()
