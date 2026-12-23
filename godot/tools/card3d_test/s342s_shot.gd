# s342s check: summon light (style 2) on buy → board · merge light (style 3) on a board level-up · bench-card merge light.
# Run windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342s_shot.gd -- <out>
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
		app.set(k, "user://s342s-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var prep: Node = app.prep
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await create_timer(1.0).timeout
	app.P["gold"] = 99
	app.do_buy(1, {"at": "bench", "i": 0.0})
	prep.render()
	await create_timer(0.8).timeout
	app.do_buy(0, {"at": "board", "row": 0.0, "lane": 0.0})
	prep.hide_msg()
	await _frames("a_summon2")
	await create_timer(0.6).timeout
	app.P["board"][0][0]["level"] = float(app.P["board"][0][0]["level"]) + 1.0 # = a merge onto it (uid kept, level +1)
	prep.render()
	await _frames("b_merge3")
	await create_timer(0.6).timeout
	app.P["bench"][0]["level"] = float(app.P["bench"][0]["level"]) + 1.0
	prep.render()
	await _frames("c_bench_merge")
	print("S342S DONE")
	quit()

func _frames(n: String) -> void:
	var st := Time.get_ticks_msec()
	for at in [100, 300, 500, 800]:
		while Time.get_ticks_msec() - st < at:
			await process_frame
		await _shot("%s_%03d" % [n, at])
