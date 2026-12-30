extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416d: is a slow pace real? The same start as p_all.gd, 2 s each: nothing noted · noted · after V-Sync off and on
func _initialize() -> void:
	A = PackedStringArray([A[0], "ctl"])
	app = load("res://scenes/main.tscn").instantiate()
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://all-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	while not app.built: await process_frame
	view = app.battle.view
	print("INFO screen: refresh %.0f, window %s at %s, mode %d" % [DisplayServer.screen_get_refresh_rate(), DisplayServer.window_get_size(), DisplayServer.window_get_position(), DisplayServer.window_get_mode()])
	await _pace("name screen, nothing noted", 2.0)
	app.start_new_run(4244)
	app.name_scr.visible = false
	await _pace("shop, nothing noted", 2.0)
	process_frame.connect(_rec_frame)
	RenderingServer.frame_pre_draw.connect(func(): _b = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func(): _c = Time.get_ticks_usec())
	await _pace("shop, noted", 2.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _pace("shop, V-Sync off", 2.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	await _pace("shop, V-Sync on again", 2.0)
	print("DONE")
	quit()
