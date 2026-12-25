extends SceneTree
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	root.add_child(d)
	var g := 0
	while d.fx == null and g < 3000:
		await process_frame
		g += 1
	var view: Node = d.app.battle.view
	load("res://scripts/ui/attack_fx.gd").look = A[2] if A.size() > 2 else "code"
	var most := 0
	var want := 0
	for e in view.events:
		if e["k"] == "set" and e.get("target") != null and str(view.cm[view.units[int(e["who"])]["id"]].get("tribe")) == "สายฟ้า": want += 1
	d.app.set_speed(int(A[1]), false)
	view.playing = true
	var idle := []
	var busy := []
	var shot := 0
	var t0 := Time.get_ticks_msec()
	while view.playing and not view.is_ended and Time.get_ticks_msec() - t0 < 25000:
		var a := Time.get_ticks_usec()
		await process_frame
		var ms := (Time.get_ticks_usec() - a) / 1000.0
		if view.nums != null: most = maxi(most, view.nums.live.size())
		var on: bool = view.afx != null and not view.afx.live.is_empty()
		(busy if on else idle).append(ms)
		if on and shot < 3 and float(view.afx.live[0]["t"]) > 0.24:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/live_x%s_%d.png" % [A[0], A[1], shot])
			shot += 1
	idle.sort()
	busy.sort()
	print("INFO x", A[1], " lightning attacks ", want, " shown small/big ", view.afx.count if view.afx != null else null)
	if idle.size() > 10 and busy.size() > 10:
		print("INFO frame ms idle median ", idle[idle.size() / 2], " p95 ", idle[int(idle.size() * 0.95)], " | busy median ", busy[busy.size() / 2], " p95 ", busy[int(busy.size() * 0.95)], " n ", idle.size(), "/", busy.size())
	print("INFO most numbers at once ", most)
	print("DONE")
	quit()
