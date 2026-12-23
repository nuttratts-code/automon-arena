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
	for i in app.P["bench"].size(): app.P["bench"][i] = _u(B[i], 1.0) if i < n else null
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
		app.set(k, "user://s339zzg-%s.json" % k)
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
	for st in ["n0", "n1", "n2", "n3", "n4", "n5", "away", "merge", "board"]:
		var n := int(st.substr(1)) if st.length() == 2 else 3
		await _put(n)
		if st == "merge":
			app.P["bench"][1] = _u("WN-2", 1.0)
			app.P["board"][0][0] = _u("WN-2", 1.0)
		app.P["gold"] = 20.0
		app.P["shop"] = shop0.duplicate(true)
		app.render()
		for q in 6: await process_frame
		var from: Vector2 = _rect(src).get_center() if st in ["merge"] else mid.call("s_1")
		var to: Vector2 = d.position + Vector2(d.size.x * 0.5, d.size.y * 0.75)
		if st == "away": to = Vector2(d.get_center().x, d.position.y - 170.0)
		if st == "merge": to = mid.call("n_1")
		if st == "board":
			for k in pr.cells:
				var rf: Dictionary = pr.cells[k].ref
				if rf["at"] == "board" and int(rf["row"]) == 0 and int(rf["lane"]) == 1: to = _rect(pr.cells[k]).get_center()
		await _mouse(from)
		await _mouse(from, 1)
		for q in 10: await _mouse(from.lerp(to, (q + 1) / 10.0))
		await _mouse(to)
		await create_timer(0.6).timeout
		for q in 3: await process_frame
		shot.call(st)
		var bl: Control = pr.bench_hand.get_node("BenchSlots")
		var b0 := _count()
		print("INFO %s: outlines %s free %d shown %d" % [st, bl.visible, 6 - b0, bl.rects.size() if bl.visible else 0])
		await _mouse(to, 0)
		await create_timer(0.5).timeout
		print("INFO %s dropped: bench %d -> %d gold %s outlines %s" % [st, b0, _count(), app.P["gold"], bl.visible])
	await _put(2)
	for h in [["gold", pr.chip_gold.get_parent()], ["food", pr.side_rune], ["boss", pr.side_boss], ["reroll", pr.btn_reroll]]:
		await _mouse(Vector2(d.get_center().x, d.position.y - 170.0), -1)
		await _mouse(_rect(h[1]).get_center())
		Input.parse_input_event(_plain(_rect(h[1]).get_center()))
		await create_timer(0.7).timeout
		var hc := root.gui_get_hovered_control()
		print("INFO hovered ", hc.get_path() if hc != null else "none", " want ", (h[1] as Control).get_path(), " filter ", (h[1] as Control).mouse_filter)
		shot.call("tip-" + h[0])
		var t := root.get_node_or_null("HoverTip") as Control
		print("INFO tip %s: %s" % [h[0], t != null and t.visible])
	pr.show_msg(["รายได้ +13 (รอบละ 13)", "ร้านขึ้นเป็นระดับ 2 (ขึ้นเองตามรอบ)"], false)
	await create_timer(0.4).timeout
	shot.call("msg")
	pr.show_msg([TH.ui_text("m_offer_first")], true)
	await create_timer(0.4).timeout
	shot.call("msg-err")
	print("DONE")
	quit()
func _plain(w: Vector2) -> InputEventMouseMotion: # a move with no button held
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * w
	e.global_position = e.position
	return e
