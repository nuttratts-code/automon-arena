# s342i find-cause: frame dump of a hover LEAVE on shop card 3 (default card values, like F5). Measuring only.
extends SceneTree
var out := ""
var ctl: Node
var row: Control
var _t0 := 0
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342i-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	row = app.prep.shop_row
	ctl = app.prep.get_node("ShopCard3D")
	var cell := row.get_child(2) as Control
	print("CELL2 ", root.get_final_transform() * cell.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, cell.size))
	ctl.force_at = Vector2(5, 5)
	for i in 30:
		await process_frame
	root.get_texture().get_image().save_png("%s/rest.png" % out)
	for i in 60:
		ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.92, 0.9))
		await process_frame
	ctl.force_at = Vector2(5, 5)
	for f in 45:
		await process_frame
		var c3 := cell.get_node_or_null("Card3D")
		var sc := cell.get_node("ShopCard") as Control
		var m: ShaderMaterial = null if c3 == null else (c3.get("view") as Control).material
		print("F%02d hover=%s tilt=%s c3a=%s still_a=%s hi_mix=%s snap=%s" % [f, "-" if c3 == null else str(snappedf(c3.hover, 0.001)), "-" if c3 == null else str(c3.tilt), "-" if c3 == null else str(snappedf(c3.modulate.a, 0.001)), sc.modulate.a, "-" if m == null else str(m.get_shader_parameter("hi_mix")), "-" if m == null else str(m.get_shader_parameter("snap_shift"))])
		var t := Time.get_ticks_usec(); print("DT %d" % (t - _t0)); _t0 = t
	quit()
