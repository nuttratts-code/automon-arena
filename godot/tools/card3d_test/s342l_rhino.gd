# s342l J1 check: hover leave frames on shop card 3 with chip_lo off (old) vs on (new). Measuring only.
# Measuring only. Run: <godot> --path <g> --resolution 1600x900 --fixed-fps 60 -s res://tools/card3d_test/s342j_frames.gd -- <outdir>
extends SceneTree
const CARD3D := preload("res://scripts/ui/card3d/card3d.gd")
var out := ""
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
		app.set(k, "user://s342j-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var ctl: Node = app.prep.get_node("ShopCard3D")
	var cell := root.get_child(0).prep.shop_row.get_child(2) as Control if false else app.prep.shop_row.get_child(2) as Control
	var sc := cell.get_node("ShopCard") as Control
	var lf: Array = (sc.get("last_fill") as Array).duplicate()
	var cd: Dictionary = (lf[0] as Dictionary).duplicate()
	cd["id"] = "HL-1"
	sc.call("fill", cd, lf[1], lf[2], lf[3], lf[4])
	print("FILL HL-1")
	var ft := root.get_final_transform()
	print("RECT cell ", ft * cell.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, cell.size))
	print("RECT name ", ft * (sc.get_node("Card/Name") as Control).get_global_transform_with_canvas() * Rect2(Vector2.ZERO, (sc.get_node("Card/Name") as Control).size))
	print("RECT price ", ft * (sc.get_node("Card/Price") as Control).get_global_transform_with_canvas() * Rect2(Vector2.ZERO, (sc.get_node("Card/Price") as Control).size))
	print("RECT shadow ", ft * (sc.get_node("Card/Shadow") as Control).get_global_transform_with_canvas() * Rect2(Vector2.ZERO, (sc.get_node("Card/Shadow") as Control).size))
	for mode in [true]:
		CARD3D.one_step = true
		CARD3D.chip_lo = mode
		var tag := "new" if mode else "old"
		ctl.force_at = Vector2(5, 5)
		for i in 40:
			await process_frame
		root.get_texture().get_image().save_png("%s/%s_rest.png" % [out, tag])
		# hover at the card centre (small tilt, like resting the pointer on the card), then leave
		for i in 60:
			ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.5, 0.55))
			await process_frame
		ctl.force_at = Vector2(5, 5)
		for f in 50:
			await process_frame
			var c3 := cell.get_node_or_null("Card3D")
			var m: ShaderMaterial = null if c3 == null else (c3.get("view") as Control).material
			print("%s F%02d hover=%s c3a=%s still_a=%s hi_mix=%s tilt=%s" % [tag, f, "-" if c3 == null else str(snappedf(c3.hover, 0.001)), "-" if c3 == null else str(snappedf(c3.modulate.a, 0.001)), sc.modulate.a, "-" if m == null else str(m.get_shader_parameter("hi_mix")), "-" if c3 == null else str(c3.tilt)])
			root.get_texture().get_image().save_png("%s/%s_f%02d.png" % [out, tag, f])
		var c3b := cell.get_node_or_null("Card3D")
		if c3b != null:
			c3b.set_process(false)
			var mb: ShaderMaterial = (c3b.get("view") as Control).material
			for hv in [0.0, 1.0]:
				mb.set_shader_parameter("hi_mix", hv)
				for i in 3:
					await process_frame
				root.get_texture().get_image().save_png("%s/%s_hm%d.png" % [out, tag, int(hv)])
			c3b.set_process(true)
	quit()
