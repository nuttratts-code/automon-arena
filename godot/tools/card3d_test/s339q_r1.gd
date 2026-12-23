# s339q: R1 check — reroll off when every slot holds a locked card (sample prep.gd) + shots.
extends SceneTree
var app: Node
func _shot(out: String, name: String) -> void:
	for i in 3:
		await process_frame
	await create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
func _st(t: String) -> void:
	var ids := []
	for s in app.P["shop"]:
		ids.append("%s%s" % [s.get("id"), "*" if s.get("locked", false) else ""])
	print("STATE ", t, " gold=", app.P["gold"], " free=", app.P["rn"]["free"], " shop=", ids, " reroll_off=", app.prep.btn_reroll.disabled)
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var tag: String = OS.get_cmdline_user_args()[1]
	DirAccess.make_dir_recursive_absolute(out)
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
	_st("0 start"); await _shot(out, "r1_%s_0start" % tag)
	app.prep._lock_all(); _st("1 lockall"); await _shot(out, "r1_%s_1alllocked" % tag)
	var g0 = app.P["gold"]; app.do_reroll(); print("REROLL_WHILE_OFF gold ", g0, " -> ", app.P["gold"], " (UI button off; command itself not blocked)")
	app.P["rn"]["free"] = 1; app.prep.render(); _st("2 free1 alllocked")
	app.P["rn"]["free"] = 0; app.prep.render()
	app.do_buy(0, {"at": "bench", "i": 0.0}); _st("3 buy0 (empty slot)"); await _shot(out, "r1_%s_2buy" % tag)
	app.do_reroll(); _st("4 reroll fills")
	app.prep._lock_all(); _st("5 lockall again")
	app.prep._lock_all(); _st("6 unlock all")
	print("DONE")
	quit()
