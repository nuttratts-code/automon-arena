# set 417: shots of the run end page with its code message, both themes. Run: see notes.md
#   ... -s <this file> -- --out <dir> [--light | --dark]
extends SceneTree

var out := "."
var tag := ""
var app: Control

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var args := OS.get_cmdline_user_args()
	out = args[args.find("--out") + 1]
	DirAccess.make_dir_recursive_absolute(out)
	tag = "light" if args.has("--light") else "dark"
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	app.set_meta("force_" + tag, true)
	root.add_child(app)
	app.zoom_s = 0.0
	await _frames()
	app.name_scr.visible = false
	app.player_name = "ทดสอบ"
	for k in ["save", "log", "replays", "history", "runcodes", "forms", "prefs"]:
		app.set(k + "_file", "user://s417-%s.json" % k)
	app.start_new_run(4242)
	var ids: Array = app.cm.keys()
	var u := 300.0
	for row in 3:
		for lane in 2:
			app.P["board"][row][lane] = {"uid": u, "id": ids[int(u) * 7 % ids.size()], "level": float(1 + int(u) % 3), "perm": {}, "paid": 3.0}
			u += 1.0
	app.P["wins"] = float(load("res://scripts/rules.gd").RULES()["shop"]["winsToFinish"])
	app.P["round"] = 14.0
	app.P["over"] = true
	app.stats["matches"] = 14.0
	app.stats["w"] = 10.0
	app.stats["l"] = 3.0
	app.stats["d"] = 1.0
	app.stats["best"] = 5.0
	app.stats["timeMs"] = 301000.0
	app.stats["dmg"] = {ids[3]: 18234.0, ids[9]: 9120.0, ids[14]: 4410.0}
	app.screen = "runEnd"
	app.render()
	var th: Script = load("res://scripts/ui/theme.gd")
	await _shot("plain")
	app._say_code(th.ui_text("code_done"), false)
	await _shot("ok")
	app._say_code(th.ui_text("code_none"), true)
	await _shot("err")
	print("S417 done ", tag, " theme dark = ", th.dark)
	quit()

func _frames() -> void:
	for k in 6:
		await process_frame
	await RenderingServer.frame_post_draw

func _shot(nm: String) -> void:
	await _frames()
	root.get_texture().get_image().save_png(out.path_join("%s-%s.png" % [tag, nm]))
	var m: Label = app.run_end.code_msg
	print("S417 ", tag, " ", nm, " visible ", m.is_visible_in_tree(), " colour #", m.get_theme_color("font_color").to_html(false), " rect ", m.get_global_rect(), " text ", m.text)
