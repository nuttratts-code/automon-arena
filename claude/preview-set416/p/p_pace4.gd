extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_pace.gd"
# set 416: the same 3.5 s of the same fight, each time with ONE thing taken away (in this run only), to see what holds the pace down.
# n nothing · 3 the 3D picture at half size · b the marks, bars and chips stand still · h what belongs to the hidden shop stands still · e no strikes, hits, buffs drawn · m all MSAA off · v small SubViewports off
func _set_way(w: String) -> void:
	root.scaling_3d_scale = 0.5 if w == "3" else 1.0
	var tm: Node = app.battle._team
	if tm != null: tm.set_process(w != "b" and w != "a")
	for n in app.prep.find_children("*", "", true, false):
		if n.get_script() != null and n.has_method("_process"): n.set_process(w != "h" and w != "a")
	if view.afx != null:
		view.afx.visible = w != "e"
	for v in root.find_children("*", "SubViewport", true, false):
		if not v.has_meta("was"): v.set_meta("was", v.render_target_update_mode)
		v.render_target_update_mode = SubViewport.UPDATE_DISABLED if w == "v" else v.get_meta("was")
func _initialize() -> void:
	await _boot("")
	var on := root.find_children("*", "SubViewport", true, false)
	print("INFO msaa3d %d msaa2d %d, SubViewports %d (always %d), window %s" % [root.msaa_3d, root.msaa_2d, on.size(), on.filter(func(v): return v.render_target_update_mode == SubViewport.UPDATE_ALWAYS).size(), DisplayServer.window_get_size()])
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	await _pace("shop", 1.5)
	app._on_fight()
	var k := 0
	for w in A[1]:
		if k > 0: app.battle.replay_again()
		k += 1
		while not view.playing or view.clock <= 1.0: await process_frame
		_set_way(w)
		await _pace("fight (%s)" % w, 3.5)
		print("INFO      graphics card %.1f ms, drawing on the processor %.1f ms, draw calls %d" % [RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()), RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	print("DONE")
	quit()
