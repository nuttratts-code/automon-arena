extends SceneTree
func _initialize() -> void:
	var c := ColorRect.new()
	c.size = Vector2(200, 200)
	root.add_child(c)
	for m in [1, 0, 1]:
		DisplayServer.window_set_vsync_mode(m)
		for i in 20: await process_frame
		var l := []
		var t0 := Time.get_ticks_usec()
		var was := t0
		while was - t0 < 2000000:
			c.position.x = fmod(c.position.x + 5.0, 800.0)
			await process_frame
			var n := Time.get_ticks_usec()
			l.append((n - was) / 1000.0)
			was = n
		l.sort()
		print("INFO empty project, V-Sync %d: %d pictures a second, middle %.1f ms, worst %.1f" % [m, l.size() / 2, l[l.size() / 2], l[-1]])
	quit()
