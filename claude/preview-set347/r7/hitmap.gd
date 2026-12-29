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
	# hit map: push a mouse motion at every 4th pixel, read the hovered control
	var sz := full.get_size()
	var f := FileAccess.open(out + "/hitmap.txt", FileAccess.WRITE)
	var step := 4
	for y in range(0, sz.y, step):
		var line := PackedStringArray()
		for x in range(0, sz.x, step):
			var mm := InputEventMouseMotion.new()
			mm.position = Vector2(x, y)
			mm.global_position = mm.position
			root.push_input(mm)
			var h: Control = root.gui_get_hovered_control()
			var name := "-"
			var p: Node = h
			while p != null:
				if inv.has(p):
					name = inv[p]
					break
				p = p.get_parent()
			if name == "-" and h != null:
				name = "#" + str(h.name)
			line.append(name)
		f.store_line(",".join(line))
	f.close()
	print("HM_DONE")
	quit()
