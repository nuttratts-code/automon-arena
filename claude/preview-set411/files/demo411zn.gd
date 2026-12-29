# set 411zm: the owner's scene itself: V steps through the looks, frame time per look, then a real fight at x2 with one look. args: <out> <looks|fight> [look]
extends SceneTree
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	await process_frame
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	root.add_child(d)
	while d.fx == null or d.lab == null or not d.lab.is_inside_tree(): await process_frame
	await create_timer(1.0).timeout
	var sw: GDScript = load("res://scripts/ui/afx_swirl.gd")
	if A[1] == "looks":
		for want in A[2].split(","): # 411zn: the looks in this order
			sw.pick = posmod(int(want) - 1, sw.NAMES.size())
			d.auto = -99.0
			var ev := InputEventKey.new()
			ev.physical_keycode = KEY_V
			ev.pressed = true
			d._unhandled_key_input(ev)
			d.auto = -99.0
			var ts := []
			var t0 := Time.get_ticks_usec()
			var last := t0
			var shot := false
			while Time.get_ticks_usec() - t0 < 1500000:
				await process_frame
				var now := Time.get_ticks_usec()
				ts.append((now - last) / 1000.0)
				last = now
				if not shot and now - t0 > 330000:
					shot = true
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("%s/demo_%d.png" % [A[0], sw.pick])
					last = Time.get_ticks_usec()
			ts.sort()
			print("INFO look ", sw.pick, " frames ", ts.size(), " middle ", snappedf(ts[ts.size() / 2], 0.1), " p95 ", snappedf(ts[int(ts.size() * 0.95)], 0.1), " worst ", snappedf(ts[-1], 0.1), " ms")
			await create_timer(0.4).timeout
	else:
		sw.pick = int(A[2])
		var view: Node = d.app.battle.view
		d.app.set_speed(2, false)
		view.playing = true
		var t0 := Time.get_ticks_msec()
		var most := 0
		var big := 0
		var seen := {}
		while Time.get_ticks_msec() - t0 < 14000 and is_instance_valid(d.fx) and view.playing:
			await process_frame
			var now := 0
			for f in d.fx.live:
				if f["kind"] == "fire" and f["lv"] == 3:
					now += 1
					seen[f["seed"]] = true
			most = maxi(most, now)
		print("INFO fight look ", sw.pick, " form 3 fires ", seen.size(), " most at once ", most, " s ", (Time.get_ticks_msec() - t0) / 1000.0)
		view.playing = false
		await create_timer(1.6).timeout
		var left := 0
		var k: Node = d.fx.get_node_or_null("Look7")
		if k != null:
			for w in k.rows: left += int(w["node"].visible)
		print("INFO left after the end: live ", d.fx.live.size(), " meshes seen ", left)
	print("DONE")
	quit()
