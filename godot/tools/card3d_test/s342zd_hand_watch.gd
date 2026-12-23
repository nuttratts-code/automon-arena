# s342zd watcher (read-only measurement, sample only): sets up ONE merge case like s342zc_drag_probe.gd, then waits for a
# REAL mouse drag (no scripted drag). Each frame it logs the pointer + the drag preview form; at the drop it logs _drop_r,
# every flying copy's start rect / aim point, the drag preview's last picture/card rect, frames before + after the drop.
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zd_hand_watch.gd -- <out> <case> [id]
extends SceneTree
const SH := preload("res://scripts/shop.gd")
var out := ""
var app: Node
func B(r, l) -> Dictionary: return {"at": "board", "row": float(r), "lane": float(l)}
func N(i) -> Dictionary: return {"at": "bench", "i": float(i)}
func S(i) -> Dictionary: return {"at": "shop", "i": float(i)}
func _find_drag(n: Node) -> Node:
	if n.has_method("pic_rect") and n.get("c3") != null:
		return n
	for ch in n.get_children():
		var f := _find_drag(ch)
		if f != null:
			return f
	return null
func _r(r: Rect2) -> String: return "%.1f %.1f %.1f %.1f" % [r.position.x, r.position.y, r.size.x, r.size.y]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var cname: String = a[1]
	var uid: String = a[2] if a.size() > 2 else "PT-2"
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zd-%s.json" % k)
	var cases := {
		"c3_board_to_bench": [B(0, 1), B(2, 0), N(3)],
		"c4_shop_to_bench": [B(1, 1), N(4)],
		"c6_bench_to_bench": [N(0), N(4), B(1, 1)],
	}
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
	for ref in cases[cname]:
		SH.put(st, ref, {"uid": float(u), "id": uid, "level": 1.0, "perm": {}, "paid": 3.0})
		u += 1
	app.prep.render()
	await create_timer(1.0).timeout
	var lg := FileAccess.open("%s/%s_log.txt" % [out, cname], FileAccess.WRITE)
	lg.store_line("K canvas->screen " + str(root.get_final_transform()))
	for k in app.prep.cells:
		if str(k).begins_with("n_") and (app.prep.cells[k] as Control).is_visible_in_tree():
			lg.store_line("BENCH %s pic_rect %s" % [k, _r(app.prep._pic_rect(N(int(str(k).substr(2)))))])
	root.get_texture().get_image().save_png("%s/%s_0before.png" % [out, cname])
	var ft: Array = {"c3_board_to_bench": [B(0, 1), N(3)], "c4_shop_to_bench": [S(0), N(4)], "c6_bench_to_bench": [N(0), N(4)]}[cname]
	var K: Transform2D = root.get_final_transform()
	var fr0: Rect2 = app.prep._pic_rect(ft[0])
	if ft[0]["at"] != "board":
		fr0 = (app.prep.cells[("n_%d" if ft[0]["at"] == "bench" else "s_%d") % int(ft[0]["i"])] as Control).get_global_rect()
	var p0: Vector2 = K * fr0.get_center()
	var p1: Vector2 = K * app.prep._pic_rect(ft[1]).get_center()
	var fp := FileAccess.open("%s/%s_pos.txt" % [out, cname], FileAccess.WRITE)
	fp.store_line("%d %d %d %d" % [int(p0.x), int(p0.y), int(p1.x), int(p1.y)])
	fp.close()
	print("S342ZD READY ", cname)
	var prev_img: Image = null
	var last_drag := ""
	var seen := {}
	var fly_f := -1
	var f := 0
	while f < 60 * 120:
		await process_frame
		f += 1
		var d := _find_drag(root)
		if d != null:
			var c3: Control = d.get("c3")
			var c3r := Rect2(c3.get_global_transform_with_canvas() * Vector2.ZERO, c3.size * c3.get_global_transform_with_canvas().get_scale())
			last_drag = "mouse %s form_t %.2f pic_rect %s card_rect %s card_alpha %.2f" % [str(root.get_mouse_position()), float(d.get("_t")), _r(d.pic_rect()), _r(c3r), c3.modulate.a]
			prev_img = root.get_texture().get_image()
		if app.prep._fly_layer != null and is_instance_valid(app.prep._fly_layer):
			for n in app.prep._fly_layer.get_children():
				if not seen.has(n) and n.get("_from") != null:
					seen[n] = true
					if fly_f < 0:
						fly_f = f
						lg.store_line("LAST_DRAG_FRAME " + last_drag)
						lg.store_line("DROP_R " + _r(app.prep._drop_r))
						if prev_img != null:
							prev_img.save_png("%s/%s_1lastdrag.png" % [out, cname])
					lg.store_line("FLY from %s centre %s to %s" % [_r(n._from), str(n._from.get_center()), str(n._to)])
		if fly_f > 0 and f == fly_f + 3:
			root.get_texture().get_image().save_png("%s/%s_2fly.png" % [out, cname])
		if fly_f > 0 and (f - fly_f) in [0, 1, 2, 4, 6, 8, 10, 13, 16, 20]: # s342ze: frame strip of the fly
			root.get_texture().get_image().save_png("%s/%s_f%02d.png" % [out, cname, f - fly_f])
		if fly_f > 0 and f == fly_f + 90:
			for k in app.prep.cells:
				if str(k).begins_with("n_") and (app.prep.cells[k] as Control).is_visible_in_tree():
					var ref := N(int(str(k).substr(2)))
					var uu: Variant = app.prep.unit_at(ref)
					lg.store_line("SETTLED %s lv %s pic_rect %s" % [k, str(uu.get("level")) if uu != null else "-", _r(app.prep._pic_rect(ref))])
			root.get_texture().get_image().save_png("%s/%s_3end.png" % [out, cname])
			break
	lg.close()
	print("S342ZD done ", cname)
	quit()
