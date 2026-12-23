# Set 342c: still shop card vs flat 3D hover card (pointer at card 0 centre) + tilted; prints screen phase numbers, dumps the card viewport. Optional 2nd arg = runtime nearest-read test. Run windowed: <godot> --path godot --resolution 1600x900 -s res://tools/card3d_test/blur_shot.gd -- <outdir> [exp]
extends SceneTree
var out := ""
var ctl: Node
func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	Engine.max_fps = 60
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342e-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var row: Control = app.prep.shop_row
	ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	await create_timer(0.4).timeout
	await _shot("a_still")
	var cell := row.get_child(0) as Control
	var t := cell.get_global_transform_with_canvas()
	var c3: Node = null
	for f in [0.0, 0.025, 0.05, 0.075, 0.1, 0.15, 0.25]:
		ctl.force_at = t * (cell.size * Vector2(0.5 + f, 0.5 + f * 0.6))
		await create_timer(1.2).timeout
		c3 = cell.get_node_or_null("Card3D")
		print("f ", f, " tilt ", c3.get("tilt") if c3 else null)
		await _shot("m_%03d" % int(f * 1000))
	quit()
