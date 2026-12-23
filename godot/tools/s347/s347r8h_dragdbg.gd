# s347 r8h DEBUG copy of r8g taptest (drag hover prints)
# set 347 r7 (r7b: zone corners) find-cause: which control gets a click at each screen point over the prep board (measure only, no game change)
# Run: <godot console> --path <s342h/g> --resolution 1600x900 -s <this file> -- <out dir>
extends SceneTree

var out := ""
var app: Node

func _wait(s: float) -> void:
	await create_timer(s).timeout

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
		app.set(k, "user://s347r7-%s.json" % k)
	app.start_new_run(4242)
	await _wait(1.5)
	var pr: Control = app.prep
	await process_frame
	var empty := root.get_texture().get_image()
	empty.save_png(out + "/empty.png")
	# 6 units on the board (first 6 character ids)
	var st: Dictionary = app.P
	var ids: Array = app.cm.keys()
	ids.sort()
	var SH = load("res://scripts/shop.gd")
	var n := 0
	for row in 3:
		for lane in 2:
			var id: String = ids[(n * 7) % ids.size()]
			SH.put(st, {"at": "board", "row": float(row), "lane": float(lane)}, {"uid": st["uid"], "id": id, "level": 1.0, "perm": {}, "paid": 1.0})
			st["uid"] = float(st["uid"]) + 1.0
			print("HM_UNIT b_%d_%d %s" % [row, lane, id])
			n += 1
	pr.render()
	await _wait(1.5)
	var full := root.get_texture().get_image()
	full.save_png(out + "/full.png")
	var ft := root.get_final_transform()
	# cell rects + sprite rects
	var inv := {}
	for k in pr.cells:
		inv[pr.cells[k]] = k
	for row in 3:
		for lane in 2:
			var k := "b_%d_%d" % [row, lane]
			var c: Control = pr.cells[k]
			var r := c.get_global_rect()
			var a := ft * r.position
			var b := ft * r.end
			var s: Rect2 = pr._pic_rect({"at": "board", "row": float(row), "lane": float(lane)})
			print("HM_CELL %s %.1f %.1f %.1f %.1f  SPR %.1f %.1f %.1f %.1f" % [k, a.x, a.y, b.x, b.y, s.position.x, s.position.y, s.end.x, s.end.y])
	# tap + drag checks with pushed mouse events (window px)
	# r7b: every zone, 5 points (centre + 4 corners 8 % in) → that slot's unit is picked
	var ok := 0
	var tot := 0
	var zr := {}
	for row in 3:
		for lane in 2:
			var k := "b_%d_%d" % [row, lane]
			var c: Control = pr.cells[k]
			var r := Rect2(ft * c.get_global_rect().position, ft * c.get_global_rect().size)
			zr[k] = r
			var uid = st["board"][row][lane]["uid"]
			for q in [Vector2(0.5, 0.5), Vector2(0.08, 0.08), Vector2(0.92, 0.08), Vector2(0.08, 0.92), Vector2(0.92, 0.92)]:
				await _click(Vector2(1450, 420)) # tap off the board first (clears the pick)
				await _click(r.position + r.size * q)
				tot += 1
				if pr.sel is Dictionary and pr.sel.has("uid") and float(pr.sel["uid"]) == float(uid):
					ok += 1
				else:
					print("T_MISS %s at %s sel=%s" % [k, str(q), str(pr.sel)])
	print("T_TAP_ZONES %d/%d" % [ok, tot])
	await _click(Vector2(1450, 420))
	var A := "b_2_0"
	var B := "b_1_1"
	var before_a = str(st["board"][2][0]["id"]); var before_b = str(st["board"][1][1]["id"])
	await _drag(zr[A].position + zr[A].size * Vector2(0.1, 0.1), zr[B].position + zr[B].size * Vector2(0.9, 0.85))
	print("T_DRAG_SWAP_CORNERS b20=%s->%s b11=%s->%s" % [before_a, st["board"][2][0]["id"] if st["board"][2][0] != null else null, before_b, st["board"][1][1]["id"] if st["board"][1][1] != null else null])
	var mv = st["board"][0][0]
	st["board"][0][0] = null
	st["board"][2][1] = null
	pr.render()
	await _wait(0.6)
	for kk in pr.cells:
		if str(kk).begins_with("b_"):
			print("DBG_CELL %s %s" % [kk, Rect2(ft * (pr.cells[kk] as Control).get_global_rect().position, (pr.cells[kk] as Control).get_global_rect().size * ft.get_scale())])
	var fr: Rect2 = zr["b_1_0"]
	await _drag(fr.get_center(), zr["b_0_0"].position + zr["b_0_0"].size * Vector2(0.9, 0.5)) # r7b G1: the top strip sells (kept rule)
	print("T_DRAG_EMPTY_CORNER b00=", st["board"][0][0]["id"] if st["board"][0][0] != null else null, " b10=", st["board"][1][0])
	await process_frame
	root.get_texture().get_image().save_png(out + "/after_drag.png")
	print("HM_DONE")
	quit()

func _click(p: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = p; mm.global_position = p; root.push_input(mm)
	await process_frame
	var d := InputEventMouseButton.new(); d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = p; d.global_position = p
	root.push_input(d)
	await process_frame
	var u := d.duplicate() as InputEventMouseButton; u.pressed = false; root.push_input(u)
	await _wait(0.3)

func _drag(a: Vector2, b: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = a; mm.global_position = a; root.push_input(mm)
	await process_frame
	var d := InputEventMouseButton.new(); d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = a; d.global_position = a; d.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(d)
	await process_frame
	for k in range(1, 21):
		var m := InputEventMouseMotion.new(); m.position = a.lerp(b, k / 20.0); m.global_position = m.position; m.button_mask = MOUSE_BUTTON_MASK_LEFT; m.relative = (b - a) / 20.0
		root.push_input(m)
		await process_frame
	var hc := root.gui_get_hovered_control()
	print("DBG_DRAG a=%s b=%s hovered=%s drag=%s" % [a, b, hc.get_path() if hc else null, root.gui_is_dragging()])
	var u := InputEventMouseButton.new(); u.button_index = MOUSE_BUTTON_LEFT; u.pressed = false; u.position = b; u.global_position = b
	root.push_input(u)
	await _wait(0.8)
