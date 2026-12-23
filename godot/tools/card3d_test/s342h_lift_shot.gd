# s342h sample: hover lift + shake on shop card 3. Run: <godot> --path g --resolution 1600x900 --fixed-fps 30 -s res://tools/card3d_test/s342h_lift_shot.gd -- <out>
extends SceneTree
var out := ""
var ctl: Node
var row: Control

func _shot(n: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _c3() -> Node:
	return row.get_child(2).get_node_or_null("Card3D")

func _setp(v: Dictionary) -> void:
	var c3 := _c3()
	for k in v:
		c3.set(k, v[k])

func _hover_pt() -> Vector2:
	var cell := row.get_child(2) as Control
	return cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.5, 0.42))

func _away() -> void:
	ctl.force_at = Vector2(5, 5)
	for i in 40:
		await process_frame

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
		app.set(k, "user://s342h-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	row = app.prep.shop_row
	ctl = app.prep.get_node("ShopCard3D")
	var cell := row.get_child(2) as Control
	var ft := root.get_final_transform() * cell.get_global_transform_with_canvas()
	var r0 := row.get_child(0) as Control
	var r7 := row.get_child(row.get_child_count() - 1) as Control
	print("CELL2 ", ft * Rect2(Vector2.ZERO, cell.size))
	print("ROW ", root.get_final_transform() * r0.get_global_transform_with_canvas() * Vector2.ZERO, " ", root.get_final_transform() * r7.get_global_transform_with_canvas() * r7.size)
	await _away()
	await _shot("s0_rest")
	ctl.force_at = _hover_pt()
	for i in 5:
		await process_frame
	var levels := [[0, 0.0, 0.0], [4, 0.03, 0.55], [5, 0.04, 0.55], [6, 0.05, 0.55]]
	for lv in levels:
		ctl.force_at = _hover_pt()
		await process_frame
		await process_frame
		_setp({"lift_px": float(lv[0]), "lift": lv[1], "drop_alpha": lv[2], "shake_mode": 0})
		for i in 30:
			await process_frame
		await _shot("s1_lift%d" % lv[0])
		await _away()
	# clips: lift 5 / 4 %, then 0 none, 1 sway, 2 settle
	for sm in [0, 1, 2]:
		ctl.force_at = _hover_pt()
		await process_frame
		await process_frame
		_setp({"lift_px": 5.0, "lift": 0.04, "drop_alpha": 0.55, "shake_mode": sm})
		await _away()
		for f in 15:
			await _shot("c%d_%03d" % [sm, f])
		ctl.force_at = _hover_pt()
		for f in 15:
			await _shot("c%d_%03d" % [sm, 15 + f])
		ctl.force_at = _hover_pt()
		for f in 75:
			await _shot("c%d_%03d" % [sm, 30 + f])
		await _away()
	print("S342H OK")
	quit()
