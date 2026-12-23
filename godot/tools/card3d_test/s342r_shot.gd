# s342r check: ④ bench 3D cards (rest + pointer on one) · ② drag card (moving right / down) · ⑤ summon styles 1–3 frames.
# Run windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342r_shot.gd -- <out>
extends SceneTree
var out := ""
var app: Node
func _shot(n: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _fps() -> float:
	var t0 := Time.get_ticks_usec()
	var fr := 0
	while Time.get_ticks_usec() - t0 < 2000000:
		await process_frame
		fr += 1
	return fr / 2.0

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342r-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var prep: Node = app.prep
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await create_timer(1.0).timeout
	print("S342R fps shop only (bench empty) ", await _fps())
	app.P["gold"] = 99
	# bench: 3 cards (buy shop 0,1,2 to bench), + a twin of shop 0 so it glows
	var ids := []
	for i in 4:
		ids.append(app.P["shop"][i]["id"])
	app.P["shop"][3]["id"] = ids[0]
	for i in 4:
		app.do_buy(i, {"at": "bench", "i": float(i)})
		await process_frame
	prep.render()
	await create_timer(1.0).timeout
	print("S342R fps shop + 4 bench cards (2 glowing/swaying) ", await _fps())
	await _shot("a_bench_rest")
	for k in ["n_0", "n_1", "n_2", "n_3"]: # compare: same bench without glow / sway (meta forced off for this measure only)
		var cc: Control = prep.cells[k]
		for c3 in cc.get_children():
			if c3.is_in_group(&"card3d"):
				c3.set("_glow_kind", 0)
				c3.set("_sway_on", false)
	await create_timer(1.0).timeout
	print("S342R fps shop + 4 bench cards, glow/sway OFF ", await _fps())
	prep.render()
	await create_timer(0.6).timeout
	var ctl: Node = prep.get_node("ShopCard3D")
	var c1: Control = prep.cells["n_1"]
	ctl.force_at = c1.get_global_transform_with_canvas() * (c1.size * Vector2(0.8, 0.3))
	await create_timer(0.5).timeout
	print("S342R fps bench card hovered ", await _fps())
	await _shot("b_bench_hover")
	ctl.force_at = Vector2(-1, -1)
	# ② drag card made directly, moved right then down
	var dc: Control = prep.drag_preview({"at": "bench", "i": 0.0}, prep.cells["n_0"], Vector2(40, 30))
	root.add_child(dc)
	dc.position = Vector2(300, 250)
	for i in 12:
		dc.position += Vector2(18, 0)
		await process_frame
	print("S342R drag tilt ", dc.c3.tilt, " drive ", dc.c3.drive_tilt, " scale ", dc.c3.scale)
	await _shot("c_drag_right")
	for i in 12:
		dc.position += Vector2(0, 14)
		await process_frame
	await _shot("d_drag_down")
	for i in 40:
		await process_frame
	await _shot("e_drag_still")
	dc.queue_free()
	# ⑤ summon: bench 0 → board, each style, frames
	for s in [1, 2, 3]:
		prep.SUMMON.style = s
		var u0: Variant = prep.unit_at({"at": "board", "row": 0.0, "lane": 0.0})
		if u0 != null:
			app.do_sell({"at": "board", "row": 0.0, "lane": 0.0})
			await process_frame
		app.P["shop"][0]["id"] = ids[s % 3]
		prep.render()
		await process_frame
		app.do_buy(0, {"at": "board", "row": 0.0, "lane": 0.0})
		prep.hide_msg()
		var st := Time.get_ticks_msec()
		for at in [80, 250, 400, 650]:
			while Time.get_ticks_msec() - st < at:
				await process_frame
			await _shot("f_summon%d_%03d" % [s, at])
		await create_timer(0.8).timeout
	print("S342R DONE")
	quit()
