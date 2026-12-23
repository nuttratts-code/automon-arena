# s342x measure only: sell plate rect / scale / fractional position, off vs red, + crops
extends SceneTree
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342xm-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var prep: Node = app.prep
	app.P["gold"] = 99
	app.do_buy(0, {"at": "board", "row": 1.0, "lane": 0.0})
	prep.render()
	await create_timer(0.5).timeout
	prep._sell_hint(prep.unit_at({"at": "board", "row": 1.0, "lane": 0.0}))
	for st in [false, true]:
		prep.sell_over(st)
		await create_timer(0.4).timeout
		var p: Control = prep._sell_plate
		var t := p.get_global_transform_with_canvas()
		print("PLATE red=", st, " canvas_xform=", t, " size=", p.size, " hint_pos=", prep.sell_hint.global_position, " hint_scale=", prep.sell_hint.scale, " final=", root.get_final_transform().get_scale())
		var r := Rect2(t.origin, p.size * t.get_scale()).grow(14)
		var fr := root.get_final_transform()
		var img := root.get_texture().get_image()
		var rr := Rect2i(Rect2(fr * r.position, r.size * fr.get_scale()))
		img.get_region(rr).save_png("%s/plate_%s.png" % [out, "red" if st else "off"])
	var inf := prep.find_child("Info", true, false) as Control
	if inf != null:
		print("INFO size=", inf.size, " xform=", inf.get_global_transform_with_canvas())
	quit()
