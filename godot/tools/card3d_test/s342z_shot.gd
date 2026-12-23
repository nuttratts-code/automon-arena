# s342z check: A2 B3 red dye (PT-2 = darkest) · A1 sell text word → coin → +N (TH / EN via env AM_LANG) · A3 plate border
# above the veil · A4 plate width per text (+3 / +10). Run windowed:
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342z_shot.gd -- <out> <id>
extends SceneTree
var out := ""
var app: Node
var dc: Control
func _at(p: Vector2, frames: int) -> void:
	for i in frames:
		dc.position = p
		Input.warp_mouse(root.get_final_transform() * p)
		await process_frame
func _shot(n: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var uid: String = a[1] if a.size() > 1 else "PT-2"
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342z-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var prep: Node = app.prep
	print("DIAG shop=", app.P["shop"])
	var sh: Variant = app.P["shop"]
	if sh is Array and sh.size() > 0:
		if sh[0] is Dictionary:
			sh[0]["id"] = uid
		else:
			sh[0] = uid
	app.P["gold"] = 99
	app.do_buy(0, {"at": "board", "row": 1.0, "lane": 0.0})
	prep.render()
	await create_timer(0.6).timeout
	var ref := {"at": "board", "row": 1.0, "lane": 0.0}
	print("DIAG unit=", prep.unit_at(ref))
	var dk: Vector2 = prep.dock.get_global_rect().get_center()
	dc = prep.drag_preview(ref, null, Vector2.ZERO)
	root.add_child(dc)
	prep.drag_started(ref)
	await _at(Vector2(430, 250), 20)
	await _shot("z1_board")
	await _at(dk, 25)
	await _shot("z2_red")
	print("DIAG sell_now=", dc.sell_now, " plate=", prep._sell_plate.get_global_rect(), " lbl=", prep._sell_lbl.text, "|", prep._sell_lbl2.text)
	prep._sell_hint({"paid": 10.0})
	prep.sell_over(true)
	await _at(dk, 4)
	await _shot("z3_red_p10")
	print("DIAG p10 plate=", prep._sell_plate.get_global_rect(), " lbl=", prep._sell_lbl.text, "|", prep._sell_lbl2.text)
	print("S342Z done")
	quit()
