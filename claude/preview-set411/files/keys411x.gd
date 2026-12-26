extends SceneTree
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	root.add_child(d)
	var g := 0
	while d.fx == null and g < 3000:
		await process_frame
		g += 1
	await create_timer(0.3).timeout
	for k in [KEY_9, KEY_7, KEY_8, KEY_1, KEY_2, KEY_3]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.pressed = true
		root.push_input(e)
		var far := 0.0
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t < 1100:
			await process_frame
			for v in d.app.stage.groups["battle"].values(): far = maxf(far, absf(v["spr"].offset.x))
		var left := 0
		for v in d.app.stage.groups["battle"].values(): left += 1 if v["spr"].offset != Vector2.ZERO else 0
		print("INFO key ", OS.get_keycode_string(k), " farthest px ", far, " left ", left)
	print("DONE")
	quit()
