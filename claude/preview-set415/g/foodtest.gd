extends SceneTree
# set 415g: pause + details panel + result card with the log, and three readings of "only the food icon" for the fight's food plates (looks only, nothing is built)
var O := ""
func _shot(n: String) -> void:
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(O + "/" + n + ".png")

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	O = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(O)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://k3food-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.set_speed(4, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var b: Node = app.battle
	var view: Node = b.view
	while view.clock < 14600.0: await process_frame
	b._on_stop()
	var had: int = view.flog.rows.filter(func(r): return r["out"] < 0.0).size()
	await create_timer(3.8).timeout
	print("INFO paused 3.8 s: rows before ", had, " after ", view.flog.rows.filter(func(r): return r["out"] < 0.0).size())
	print("INFO foods by place ", b.slot_foods, " team ", b.last_runes[1]["team"] if b.last_runes.size() > 1 else null)
	await _shot("0-now")
	var foe := -1
	for id in view.units:
		var u: Dictionary = view.units[id]
		if u["side"] == 1 and not u["down"] and (foe < 0 or b.slot_foods.has("1:%d:%d" % [u["row"], u["lane"]])): foe = id
	view.unit_tapped.emit(foe)
	await _shot("1-panel-foe")
	var own := -1
	for id in view.units:
		if view.units[id]["side"] == 0 and not view.units[id]["down"]: own = id
	view.unit_tapped.emit(own)
	await _shot("2-panel-own")
	b.unpick()
	var two: Array = b.last_runes.duplicate(true)
	two[0]["team"] = two[1]["team"].slice(0, 2)
	b._place_runes(two)
	await _shot("3-both-now")
	for r in [b.rn_l, b.rn_r]:
		(r.get_node("Text") as Label).text = ""
		r.custom_minimum_size = Vector2(33.0, 25.0)
	b.rn_l.size = Vector2(33, 25)
	await _shot("4-icon-in-plate")
	for r in [b.rn_l, b.rn_r]:
		for c in r.get_children():
			if c.name != "Cloche": c.visible = false
		for st in ["normal", "hover", "pressed", "focus", "disabled"]: r.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var ic: TextureRect = r.get_node("Cloche")
		ic.size = Vector2(22, 22)
		ic.position = Vector2(5, 1)
	await _shot("5-icon-alone")
	b._on_stop()
	k = 0
	while not b.result_box.visible and k < 4000:
		await process_frame
		k += 1
	await _shot("6-result")
	print("DONE")
	quit()
