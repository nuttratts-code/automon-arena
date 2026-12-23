# set 342b scratch (not for commit): hover card 0 at centre → shot (3D), leave → shot (still); also saves the vp texture
extends SceneTree
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var snap: bool = OS.get_cmdline_user_args().size() > 1 and OS.get_cmdline_user_args()[1] == "snap"
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342b-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var cell: Control = app.prep.shop_row.get_child(0)
	var ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(1, 1)
	for i in 30:
		await process_frame
	root.get_texture().get_image().save_png(out + "/still.png")
	ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * 0.5)
	for i in 3:
		await process_frame
	var c3: Control = cell.get_node("Card3D")
	if snap:
		for v in [c3.vp, c3.frame_vp, c3.chip_vp, c3.mask_vp, c3.win_vp, c3.back_vp]:
			v.gui_snap_controls_to_pixels = true
	if OS.get_cmdline_user_args().size() > 2 and OS.get_cmdline_user_args()[2] == "snap":
		for v in [c3.vp, c3.frame_vp, c3.chip_vp, c3.mask_vp, c3.win_vp, c3.back_vp]:
			v.gui_snap_controls_to_pixels = true
		for n in c3.card.find_children("*", "Control", true, false) + c3.chip_vp.find_children("*", "Control", true, false):
			var q: Vector2 = n.position
			n.position = q + Vector2(0.001, 0)
			n.position = q # re-applies the transform so the snap takes effect
	if OS.get_cmdline_user_args().size() > 1 and OS.get_cmdline_user_args()[1] == "fix1":
		var sh := Vector2(179, 158) # whole-unit view position (-36,-33): nothing for the GUI snap to round
		c3.view.size = sh
		c3.view.position = (c3.size - sh) * 0.5
		c3.view.pivot_offset = sh * 0.5
		(c3.view.material as ShaderMaterial).set_shader_parameter("rect_size", sh)
		print("SHOT view pos ", c3.view.position)
	else:
		print("SHOT view pos ", c3.view.position, " (", (c3.size - c3.view.size) * 0.5, " before snap)")
	for i in 90:
		await process_frame
	root.get_texture().get_image().save_png(out + "/hover.png")
	c3.vp.get_texture().get_image().save_png(out + "/vp.png")
	var o: Vector2 = root.get_final_transform() * (c3.get_global_transform_with_canvas() * Vector2(-10, -10))
	print("SHOT plane_tl_screen ", o, " vp ", c3.vp.size, " hover ", c3.hover, " a ", c3.modulate.a, " cell_scr ", root.get_final_transform() * (cell.get_global_transform_with_canvas() * Vector2.ZERO), " cell_size_px ", cell.size * 1.8735)
	quit()
