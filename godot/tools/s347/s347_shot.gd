# set 347 r1 (10 Dec): fresh base shot of the shop screen for the system-menu PIL mocks (outside only).
# Rest state after a new run (seed 4242), pointer away, the floating "⋯" MenuBtn hidden (owner B1: it goes away).
# Prints the screen rects the mock places by (S347_RECT name x y w h, screen px).
# Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347_shot.gd -- <out dir>
extends SceneTree

var out := ""
var app: Node

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _rect(n: String, c: Control) -> void:
	if c == null:
		print("S347_RECT %s missing" % n)
		return
	var ft := root.get_final_transform()
	var r := c.get_global_rect()
	var p := ft * r.position
	var e := ft * r.end
	print("S347_RECT %s %.1f %.1f %.1f %.1f vis=%s" % [n, p.x, p.y, e.x - p.x, e.y - p.y, c.is_visible_in_tree()])

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s347-%s.json" % k)
	app.start_new_run(4242)
	await _wait(1.5)
	var ctl: Node = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	app.prep.btn_menu.visible = false
	await _wait(0.8)
	print("S347_SIZE root=%s final=%s" % [root.size, root.get_final_transform()])
	for n in ["ShopPlate", "Reroll", "Lock", "Fight", "HudButtons", "RuneBtn", "DiffBtn", "LegendBtn", "MenuBtn"]:
		_rect(n, app.prep.find_child(n, true, false) as Control)
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/s347_base_1600.png" % out)
	print("S347_DONE")
	quit()
