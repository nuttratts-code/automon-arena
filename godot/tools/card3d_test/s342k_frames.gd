# s342k measure (owner A1, 6 Dec): every frame of a hover LEAVE on shop card 3 with the r3 sample code, plus per-frame state.
# Measuring only. args: <outdir> <lift> (lift -1 = keep the card's own value)
extends SceneTree
var out := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var lift_o := float(a[1]) if a.size() > 1 else -1.0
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
		app.set(k, "user://s342k-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var ctl: Node = app.prep.get_node("ShopCard3D")
	var cell := app.prep.shop_row.get_child(2) as Control
	ctl.force_at = Vector2(5, 5)
	for i in 40:
		await process_frame
	var c3 := cell.get_node_or_null("Card3D")
	if lift_o >= 0.0:
		for c in app.prep.shop_row.get_children():
			var x := (c as Node).get_node_or_null("Card3D")
			if x != null: x.set("lift", lift_o)
	root.get_texture().get_image().save_png("%s/rest.png" % out)
	for i in 60:
		ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.5, 0.55))
		await process_frame
	ctl.force_at = Vector2(5, 5)
	c3 = cell.get_node_or_null("Card3D")
	for f in 50:
		await process_frame
		var v := c3.get("view") as Control
		print("F%02d hover=%.4f scale=%.5f posy=%.3f hm=%.3f tilt=%s" % [f, c3.hover, v.scale.x, v.position.y, c3.get("_hm"), str(c3.tilt)])
		root.get_texture().get_image().save_png("%s/f%02d.png" % [out, f])
	quit()
