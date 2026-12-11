# set 347 r7 find-cause: which control gets a click at each screen point over the prep board (measure only, no game change)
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
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file"]:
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
	var owl := Vector2(330, 420)
	await _click(owl)
	print("T_TAP_OWL sel=", pr.sel)
	await _click(Vector2(560, 440))
	print("T_TAP_PEACOCK_LEG sel=", pr.sel)
	await _click(Vector2(1300, 600))
	# drag the owl (far back) onto the fish (near mid) = swap
	var before_a = str(st["board"][2][0]["id"]); var before_b = str(st["board"][1][1]["id"])
	await _drag(owl, Vector2(680, 600))
	print("T_DRAG_SWAP b20=%s->%s b11=%s->%s" % [before_a, st["board"][2][0]["id"] if st["board"][2][0] != null else null, before_b, st["board"][1][1]["id"] if st["board"][1][1] != null else null])
	# empty one tile (front far = rhino) by moving it to the bench via state, then drag the worm onto that empty tile
	var SH2 = load("res://scripts/shop.gd")
	var rh = st["board"][0][0]
	st["board"][0][0] = null
	st["bench"][0] = rh
	pr.render()
	await _wait(0.6)
	await _drag(Vector2(290, 580), Vector2(850, 330))
	print("T_DRAG_EMPTY b00=", st["board"][0][0]["id"] if st["board"][0][0] != null else null, " b21=", st["board"][2][1])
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
	var u := InputEventMouseButton.new(); u.button_index = MOUSE_BUTTON_LEFT; u.pressed = false; u.position = b; u.global_position = b
	root.push_input(u)
	await _wait(0.8)
