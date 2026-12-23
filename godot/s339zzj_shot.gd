extends SceneTree
const TH := preload("res://scripts/ui/theme.gd")
# set 339zze: where does a REAL drag of a board unit onto the bench end? scan over x, bench with 3 / 4 / 5 cards.
var out := ""
var app: Node
var pr: Control
var _last := Vector2.ZERO
const B := ["HL-1", "WY-8", "SF-6", "PL-5", "PT-1"]
func _u(id: String, lv: float) -> Dictionary:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return {"uid": app.P["uid"], "id": id, "level": lv, "perm": {}, "paid": 3.0}
func _mouse(p: Vector2, press := -1) -> void: # p = canvas px
	var w := root.get_final_transform() * p
	var e: InputEventMouse
	if press >= 0:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = press == 1
	else:
		e = InputEventMouseMotion.new()
		e.relative = w - _last
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if press != 0 else 0
	e.position = w
	e.global_position = w
	_last = w
	Input.parse_input_event(e)
	await process_frame
func _rect(c: Control) -> Rect2:
	var t := c.get_global_transform_with_canvas()
	return Rect2(t * Vector2.ZERO, t.get_scale() * c.size)
func _put(n: int) -> void:
	for i in app.P["bench"].size(): app.P["bench"][i] = _u(B[i], 1.0) if i < mini(n, B.size()) else null
	for r in 3:
		for l in 2: app.P["board"][r][l] = null
	app.P["board"][1][0] = _u("WN-2", 1.0)
	app.render()
	for i in 5: await process_frame
func _count() -> int:
	var k := 0
	for x in app.P["bench"]:
		if x != null: k += 1
	return k
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	app.set_meta("force_" + a[2], true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339zzj-%s.json" % k)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10: await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	app.start_new_run(4242)
	pr = app.prep
	await create_timer(1.6).timeout
	var s := root.get_final_transform().get_scale().x
	print("INFO keys ", pr.cells.keys())
	var src: Control = null
	for k in pr.cells:
		var rf: Dictionary = pr.cells[k].ref
		if rf["at"] == "board" and int(rf["row"]) == 1 and int(rf["lane"]) == 0: src = pr.cells[k]
	var d := _rect(pr.bench_drop)
	var mid := func(k: String) -> Vector2: return _rect(pr.cells[k]).get_center()
	var full := a[1]
	var shot := func(nm: String) -> void: root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, full, nm])
	var shop0: Array = (app.P["shop"] as Array).duplicate(true)
	var ground := Vector2(d.get_center().x, d.position.y - 170.0)
	var rest := func() -> void:
		await _mouse(ground, -1)
		Input.parse_input_event(_plain(ground))
		await create_timer(0.7).timeout
		for q in 3: await process_frame
	# tapped card + merge mate (the owner's shot: two of a kind on the bench)
	for st in ["tap", "tap2", "tribe"]:
		await _put(4)
		app.P["bench"][1] = _u("HL-1", 1.0)
		if st == "tap2": app.P["shop"][1] = {"id": "HL-1", "locked": false}
		app.P["gold"] = 20.0
		app.render()
		for q in 6: await process_frame
		if st == "tribe":
			app.set_highlight(app.cm["HL-1"]["tribe"])
		else:
			var k := "n_1" if st == "tap" else "s_1"
			await _mouse(mid.call(k))
			await _mouse(mid.call(k), 1)
			await _mouse(mid.call(k), 0)
		await rest.call()
		shot.call(st)
		print("INFO %s open %s" % [st, pr.card.visible])
		if st == "tribe": # the pointer on a lit card: it lifts and tilts
			var p: Vector2 = mid.call("n_0") + Vector2(28, -22)
			await _mouse(p, -1)
			Input.parse_input_event(_plain(p))
			await create_timer(0.9).timeout
			shot.call("tribe-hover")
			app.set_highlight(null)
		await rest.call()
		pr.card.visible = false
		pr.sel = null
	for st in ["away", "merge", "swap"]:
		await _put(6 if st == "swap" else 3)
		if st == "swap" and app.P["bench"][5] == null:
			app.P["bench"][5] = _u("HL-1", 1.0)
		if st == "merge":
			app.P["bench"][1] = _u("WN-2", 1.0)
			app.P["bench"][2] = _u("WN-2", 1.0)
		app.P["gold"] = 20.0
		app.render()
		for q in 6: await process_frame
		var from: Vector2 = _rect(src).get_center()
		var to: Vector2 = ground if st == "away" else mid.call("n_1")
		await _mouse(from)
		await _mouse(from, 1)
		for q in 10: await _mouse(from.lerp(to, (q + 1) / 10.0))
		await _mouse(to)
		await create_timer(0.6).timeout
		for q in 3: await process_frame
		shot.call(st)
		print("INFO %s drop_ok %s mergeable %s" % [st, pr.cells["n_1"].drop_ok, pr.cells["n_1"].mergeable])
		await _mouse(to, 0)
		await create_timer(0.5).timeout
	print("DONE")
	quit()
func _plain(w: Vector2) -> InputEventMouseMotion: # a move with no button held
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * w
	e.global_position = e.position
	return e
