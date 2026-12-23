# s342zc probe (read-only measurement): drag-merges from several places, logs where each flying copy starts / aims
# vs where the merged unit really is after it settles. Run windowed:
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zc_drag_probe.gd -- <out> <id>
extends SceneTree
const MFLY := preload("res://scripts/ui/merge_fly_fx.gd")
const SH := preload("res://scripts/shop.gd")
var out := ""
var app: Node
func B(r, l) -> Dictionary: return {"at": "board", "row": float(r), "lane": float(l)}
func N(i) -> Dictionary: return {"at": "bench", "i": float(i)}
func S(i) -> Dictionary: return {"at": "shop", "i": float(i)}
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
		app.set(k, "user://s342zc-%s.json" % k)
	print("DIAG final_xform ", root.get_final_transform(), " canvas ", root.get_canvas_transform(), " vis ", root.get_visible_rect())
	# [name, copies placed, drag from, drop to]
	var cases := [
		["c1_bench_to_board", [B(0, 0), B(2, 1), N(0)], N(0), B(0, 0)],
		["c2_board_to_board", [B(0, 0), B(2, 1), N(0)], B(2, 1), B(0, 0)],
		["c3_board_to_bench", [B(0, 1), B(2, 0), N(3)], B(0, 1), N(3)],
		["c4_shop_to_bench", [B(1, 1), N(4)], S(0), N(4)],
		["c5_shop_to_board", [B(2, 0), B(0, 1)], S(0), B(2, 0)],
		["c6_bench_to_bench", [N(0), N(4), B(1, 1)], N(0), N(4)],
	]
	for cs in cases:
		app.start_new_run(4242)
		for i in 10:
			await process_frame
		var st: Dictionary = app.P
		var sh: Array = st["shop"]
		for i in 3:
			if sh[i] is Dictionary:
				sh[i]["id"] = uid
		st["gold"] = 99
		var u := 100
		for ref in cs[1]:
			SH.put(st, ref, {"uid": float(u), "id": uid, "level": 1.0, "perm": {}, "paid": 3.0})
			u += 1
		app.prep.render()
		await create_timer(1.5).timeout
		root.get_texture().get_image().save_png("%s/%s_before.png" % [out, cs[0]])
		var fb := FileAccess.open("%s/%s_before.txt" % [out, cs[0]], FileAccess.WRITE)
		for k in app.prep._pos_uid:
			var rr: Rect2 = app.prep._pos_uid[k]["r"]
			fb.store_line("%f %f %f %f" % [rr.position.x, rr.position.y, rr.size.x, rr.size.y])
		var fr: Dictionary = cs[2]
		var to: Dictionary = cs[3]
		var tr: Rect2 = app.prep._pic_rect(to)
		var drop := tr.get_center() + Vector2(0, tr.size.y * 0.2)
		app.prep.drag_started(fr)
		for i in 3:
			await process_frame
		Input.warp_mouse(root.get_final_transform() * drop)
		for i in 3:
			await process_frame
		print("DIAG ", cs[0], " mouse ", root.get_mouse_position(), " want ", drop)
		app.prep.drop_on(fr, to)
		app.prep.drag_ended()
		var seen := {}
		var lines := []
		for f in 40:
			await process_frame
			if app.prep._fly_layer != null:
				for n in app.prep._fly_layer.get_children():
					if not seen.has(n):
						seen[n] = true
						lines.append([n._from.get_center(), n._to])
						print("DIAG ", cs[0], " fly from=", n._from, " to=", n._to)
			if f == 4:
				root.get_texture().get_image().save_png("%s/%s_mid.png" % [out, cs[0]])
		await create_timer(1.0).timeout
		var real: Rect2 = app.prep._pic_rect(to)
		print("DIAG ", cs[0], " settled dest rect=", real, " centre=", real.get_center(), " lv=", app.prep.unit_at(to).get("level") if app.prep.unit_at(to) != null else "none")
		root.get_texture().get_image().save_png("%s/%s_end.png" % [out, cs[0]])
		var fl := FileAccess.open("%s/%s.txt" % [out, cs[0]], FileAccess.WRITE)
		for l in lines:
			fl.store_line("%f %f %f %f" % [l[0].x, l[0].y, l[1].x, l[1].y])
		fl.store_line("R %f %f %f %f" % [real.position.x, real.position.y, real.size.x, real.size.y])
	print("S342ZC_PROBE done")
	quit()
