# s339p: lock button walk — states + shots (read only).
extends SceneTree
var app: Node
func _shot(out: String, name: String) -> void:
	for i in 3:
		await process_frame
	await create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
func _st(t: String) -> void:
	var p = app.prep
	var ids := []
	for s in app.P["shop"]:
		ids.append("%s%s" % [s.get("id"), "*" if s.get("locked", false) else ""])
	print("STATE ", t, " gold=", app.P["gold"], " shop=", ids, " btn=", p.btn_lock.get_node("LockText").text, " all_on=", p.lock_all_on())
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339p-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	app.P["gold"] = 30
	app.P["rn"]["free"] = 0
	app.prep.render()
	_st("0 start"); await _shot(out, "L0_start")
	app.prep._lock_all(); _st("1 lockall"); await _shot(out, "L1_lockall")
	app.do_reroll(); _st("2 reroll_locked"); await _shot(out, "L2_reroll")
	app.do_buy(0, {"at": "bench", "i": 0.0}); _st("3 buy_locked0"); await _shot(out, "L3_buy")
	app.prep._lock_all(); _st("4 press_again"); await _shot(out, "L4_press2")
	app.do_lock(1); _st("5 lock_one"); await _shot(out, "L5_lockone")
	print("DONE")
	quit()
