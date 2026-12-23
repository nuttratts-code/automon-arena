# s339q: L4 find-cause probe — paths where a lock may look lost after reroll (read only).
extends SceneTree
var app: Node
func _st(t: String) -> void:
	var p = app.prep
	var ids := []
	for s in app.P["shop"]:
		ids.append("%s%s" % [s.get("id"), "*" if s.get("locked", false) else ""])
	print("STATE ", t, " gold=", app.P["gold"], " free=", app.P["rn"]["free"], " shop=", ids, " btn=", p.btn_lock.get_node("LockText").text, " all_on=", p.lock_all_on())
func _fresh() -> void:
	app.start_new_run(4242)
	for i in 5:
		await process_frame
	app.P["gold"] = 30
	app.P["rn"]["free"] = 0
	app.prep.render()
func _initialize() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339q-%s.json" % k)
	print("RR ", app.prep.btn_reroll.get_global_rect(), " LK ", app.prep.btn_lock.get_global_rect(), " stretch=", root.content_scale_size, " win=", root.size)
	print("--- A: lock all -> buy locked 0 -> reroll")
	await _fresh(); _st("A0")
	app.prep._lock_all(); _st("A1 lockall")
	app.do_buy(0, {"at": "bench", "i": 0.0}); _st("A2 buy0")
	app.do_reroll(); _st("A3 reroll")
	print("--- B: lock all -> new round (begin_round path)")
	await _fresh(); app.prep._lock_all(); _st("B1 lockall")
	app.P["op"] = false
	app.push_msgs(app.J("st", [], func() -> Variant: return app.SH.start_round(app.P, app.chars))); app.render(); _st("B2 newround")
	print("--- C: lock all -> free reroll x2")
	await _fresh(); app.P["rn"]["free"] = 2; app.prep.render(); app.prep._lock_all(); _st("C1 lockall")
	app.do_reroll(); _st("C2 free1"); app.do_reroll(); _st("C3 free2")
	print("--- E: owner order: buy 0 -> lock all -> reroll")
	await _fresh(); app.do_buy(0, {"at": "bench", "i": 0.0}); _st("E1 buy0")
	app.prep._lock_all(); _st("E2 lockall")
	app.do_reroll(); _st("E3 reroll")
	print("--- D: lock all via real mouse clicks (Lock then Reroll)")
	await _fresh(); _st("D0")
	await _click(app.prep.btn_lock); _st("D1 click lock")
	await _click(app.prep.btn_reroll); _st("D2 click reroll")
	await _click(app.prep.btn_reroll); _st("D3 click reroll 2")
	print("DONE")
	quit()
func _click(b: Control) -> void:
	var c: Vector2 = root.get_final_transform() * b.get_global_rect().get_center()
	var m := InputEventMouseMotion.new(); m.position = c; m.global_position = c
	Input.parse_input_event(m)
	await process_frame
	await process_frame
	var h: Control = root.gui_get_hovered_control()
	print("CLICK ", b.name, " rect=", b.get_global_rect(), " vp=", root.get_visible_rect().size, " c=", c, " hovered=", h.get_path() if h else "none")
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = c; e.global_position = c
		Input.parse_input_event(e)
		for i in 3:
			await process_frame
