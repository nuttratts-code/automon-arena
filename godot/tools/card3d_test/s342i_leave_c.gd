# s342i find-cause: frame dump of a hover LEAVE on shop card 3 (default card values, like F5). Measuring only.
extends SceneTree
var out := ""
var ctl: Node
var row: Control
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
		ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(float(OS.get_cmdline_user_args()[1]), 0.5))
		await process_frame
	ctl.force_at = Vector2(5, 5)
	for f in 45:
		await process_frame
		var c3 := cell.get_node_or_null("Card3D")
		var sc := cell.get_node("ShopCard") as Control
		var m: ShaderMaterial = null if c3 == null else (c3.get("view") as Control).material
		if c3 != null: print("F%02d h=%.3f tx=%.3f snap=%s pos=%s sc=%s" % [f, c3.hover, c3.tilt.x, (c3.get("view") as Control).material.get_shader_parameter("snap_shift"), (c3.get("view") as Control).position, (c3.get("view") as Control).scale.x])
		root.get_texture().get_image().save_png("%s/f%02d.png" % [out, f])
	quit()
