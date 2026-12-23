# s339q: does the reroll frame dim when the button turns off? A = as rendered · B = after a forced queue_redraw on its NineFrames.
extends SceneTree
var app: Node
func _shot(out: String, name: String) -> void:
	for i in 3:
		await process_frame
	await create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
func _frames(n: Node, acc: Array) -> void:
	for c in n.get_children():
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("nine_frame.gd"):
			acc.append(c)
		_frames(c, acc)
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339q-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	app.P["gold"] = 30
	app.P["rn"]["free"] = 0
	app.prep.render()
	var fr := []
	_frames(app.prep.btn_reroll, fr)
	print("FRAMES under Reroll: ", fr.map(func(f): return "%s parent=%s colour_now=%s" % [f.name, f.get_parent().name, f.colour_now()]))
	app.prep._lock_all()
	print("disabled=", app.prep.btn_reroll.disabled, " colour_now=", fr.map(func(f): return f.colour_now()))
	await _shot(out, "dim_A_as_is")
	for f in fr:
		f.queue_redraw()
	await _shot(out, "dim_B_redrawn")
	print("DONE")
	quit()
