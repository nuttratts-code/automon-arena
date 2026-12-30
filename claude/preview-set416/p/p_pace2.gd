extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_pace.gd"
# set 416: the same 5 s of the same fight again and again. args: <out> <ways, one letter each>: n = nothing touched · t = V-Sync off and on before it · g = graphics card clock on
func _initialize() -> void:
	if OS.has_environment("NOFOCUS"): DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await _boot("")
	await _pace("shop", 2.0)
	app._on_fight()
	var k := 0
	for w in A[1]:
		if k > 0: app.battle.replay_again()
		k += 1
		if w == "t":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			for i in 5: await process_frame
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		if w == "g": RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
		while not view.playing or view.clock <= 1.0: await process_frame
		await _pace("fight %d (%s)" % [k, w], 4.0)
	print("DONE")
	quit()
