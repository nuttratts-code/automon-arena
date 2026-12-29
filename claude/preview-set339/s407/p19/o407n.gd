# set 407n: the owner's team, same frame, several values of the trial switches. args: <out>
extends SceneTree
var out := ""
var app: Control
func _wait(s: float) -> void: await create_timer(s).timeout
func _shot(k: String) -> void:
	await _wait(0.4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, k])
func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var t := [["SF-1", 0, 0], ["PT-2", 1, 0], ["HL-1", 2, 0], ["PL-1", 0, 1], ["HL-4", 1, 1], ["PT-1", 2, 1]]
	var n := 0
	for e in t:
		app.P["board"][e[1]][e[2]] = {"uid": 500.0 + n, "id": e[0], "level": 1.0, "perm": {}, "paid": 3.0}
		n += 1
	app.P["uid"] = 506.0
	app.P["round"] = 6.0
	app.screen = "prep"
	app.render()
	await _wait(1.0)
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	await _wait(1.5)
	var b: Control = app.battle
	var view: Node = b.view
	var tm: Control = b._team
	view.advance(300.0)
	view.playing = false
	await _wait(0.6)
	b.unpick()
	var ar := {"HL-1": 30, "PT-2": 10, "SF-1": 7, "HL-4": 7, "PL-1": 7, "PT-1": 0}
	var bs := {"HL-1": [4, 2], "SF-1": [0, 3], "PL-1": [6, 5], "HL-4": [12, 8]}
	var i := 0
	for v in view.units.values():
		if int(v["side"]) == 0:
			v["armor"] = float(ar.get(v["id"], 0))
			v["burn"] = float(bs.get(v["id"], [0, 0])[0])
			v["shock"] = float(bs.get(v["id"], [0, 0])[1])
		else:
			v["armor"] = [1250.0, 70.0, 125.0, 7.0, 12.0, 0.0][i % 6]
			v["burn"] = [36.0, 0.0, 8.0][i % 3]
			v["shock"] = [5.0, 9.0, 0.0][i % 3]
			i += 1
	tm.queue_redraw()
	await _shot("new")
	print("DONE")
	quit()
