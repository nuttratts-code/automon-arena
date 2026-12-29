extends SceneTree
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	var arg: String = A[2] if A.size() > 2 else "" # all3 = worst case, six fire creatures at form 3 · mix = fire and lightning at form 3 · swap = key 6 first
	if arg == "all3": d.team = ["PL-2", "PL-3", "PL-4", "PL-5", "PL-7", "PL-8"]
	if arg == "mix": d.team = ["SF-1", "SF-7", "SF-8", "PL-5", "PL-7", "PL-8"]
	if arg in ["all3", "mix"]:
		for id in d.team: d.forms[id] = 3.0
	root.add_child(d)
	var g := 0
	while d.fx == null and g < 3000:
		await process_frame
		g += 1
	if arg == "swap":
		await create_timer(0.5).timeout
		await d.swap()
		print("INFO swapped to ", d.kind, " strikers ", d.uid.size())
	var view: Node = d.app.battle.view
	var most := 0
	var want := 0
	for e in view.events:
		if e["k"] == "set" and e.get("target") != null and view.units.has(int(e["who"])) and view.AFX_KIND.has(str(view.cm[view.units[int(e["who"])]["id"]].get("tribe"))): want += 1
	d.app.set_speed(int(A[1]), false)
	view.playing = true
	var idle := []
	var busy := []
	var shot := 0
	var dark_ms := 0.0
	var run_ms := 0.0
	var longest := 0.0
	var now := 0.0
	var t0 := Time.get_ticks_msec()
	while view.playing and not view.is_ended and Time.get_ticks_msec() - t0 < 25000:
		var a := Time.get_ticks_usec()
		await process_frame
		var ms := (Time.get_ticks_usec() - a) / 1000.0
		if view.nums != null: most = maxi(most, view.nums.live.size())
		var nt: bool = view.afx != null and view.afx._night.visible
		run_ms += ms
		dark_ms += ms if nt else 0.0
		now = now + ms if nt else 0.0
		longest = maxf(longest, now)
		var on: bool = view.afx != null and not view.afx.live.is_empty()
		(busy if on else idle).append(ms)
		if on and shot < 3 and float(view.afx.live[0]["t"]) > 0.385:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/live_x%s%s_%d.png" % [A[0], A[1], "_" + arg if arg != "" else "", shot])
			shot += 1
	idle.sort()
	busy.sort()
	print("INFO x", A[1], " fire + lightning attacks ", want, " shown as form 1/2/3 ", view.afx.count if view.afx != null else null)
	if idle.size() > 10 and busy.size() > 10:
		print("INFO frame ms idle median ", idle[idle.size() / 2], " p95 ", idle[int(idle.size() * 0.95)], " | busy median ", busy[busy.size() / 2], " p95 ", busy[int(busy.size() * 0.95)], " n ", idle.size(), "/", busy.size())
	for i in 90: await process_frame
	var stray := 0
	for v in d.app.stage.groups["battle"].values():
		if v.get("down") != true and not (v["spr"] as Sprite3D).position.is_equal_approx(v["home"]): stray += 1
	print("INFO away from home after the fight ", stray, " | still coloured ", view.afx.tinted.size() if view.afx != null else -1, " | ended ", view.is_ended, " | night on ", view.afx._night.visible if view.afx != null else null, " | warm ", d.app.post.material.get_shader_parameter("warm"))
	print("INFO real ms ", int(run_ms), " dark ", int(dark_ms), " longest dark ", int(longest), " | fight ms ", int(view.result["timeMs"]), " clock ", int(view.clock))
	print("INFO most numbers at once ", most)
	print("DONE")
	quit()
