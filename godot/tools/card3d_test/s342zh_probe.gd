# s342zh PROBE + shots (sample only, measuring): board level stars (N1) + the 3 level-up star styles (board_star_fx.gd),
# and the overflow-slot B2 rule (drag out only). Prints "ZH ..." lines; shots go to <out>.
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zh_probe.gd -- <out> <id>
extends SceneTree
const SH := preload("res://scripts/shop.gd")
const ST3D := preload("res://scripts/ui/stage3d.gd")
const STAR_FX := preload("res://scripts/ui/board_star_fx.gd")
var out := ""
var app: Node
var id := "PT-2"

func _shot(n: String) -> void:
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _new_run() -> void:
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var sh: Array = app.P["shop"]
	for i in 3:
		if sh[i] is Dictionary:
			sh[i]["id"] = id
	app.P["gold"] = 99

func _unit(cid: String, lv: float) -> Dictionary:
	var u := {"uid": app.P["uid"], "id": cid, "level": lv, "perm": {}, "paid": 3.0}
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return u

func _where(key: String, row: int, lane: int) -> void:
	var o: Vector2 = app.prep.board_grid.get_global_rect().position
	var feet: Vector2 = app.stage.on_screen(ST3D.slot_pos(0, row, lane))
	var sr: Variant = app.prep.unit_chips.get_node_or_null("Stars_" + key)
	print("ZH where %s feet=%s stars_rect=%s scale=%s" % [key, str(feet), str(Rect2(sr.position + o, sr.size)) if sr != null else "none", str(float(root.size.x) / 854.0)])

func _timeline(tag: String, key: String) -> void: # shots on the effect's own clock (fx.t, 0 = merge light start), slow motion
	Engine.time_scale = 0.2
	var fx: Node = null
	var guard := 0
	while fx == null and guard < 3000:
		await process_frame
		guard += 1
		for c in app.prep.star_layer.get_children():
			if is_instance_valid(c) and not c.is_queued_for_deletion() and str(c.get("id")) == key:
				fx = c
	var marks := [0.25, 0.35, 0.45, 0.6, 0.75, 0.9, 1.05, 1.25, 1.5]
	var imgs := []
	var mi := 0
	var last := "?"
	while mi < marks.size():
		await process_frame
		var ft: float = float(fx.get("t")) if is_instance_valid(fx) else 99.0
		var sr: Variant = app.prep.unit_chips.get_node_or_null("Stars_" + key)
		var vis := "%s fx=%s" % [str(sr.visible) if sr != null else "none", "on" if is_instance_valid(fx) else "gone"]
		if vis != last:
			print("ZH %s fx_t=%.2f stars row visible / fx: %s" % [tag, ft, vis])
			last = vis
		if ft >= marks[mi]:
			imgs.append(["%s_t%03d" % [tag, int(marks[mi] * 100.0)], root.get_texture().get_image()])
			mi += 1
	Engine.time_scale = 1.0
	for it in imgs:
		(it[1] as Image).save_png("%s/%s.png" % [out, it[0]])
	while app.prep.star_layer.get_child_count() > 0:
		await process_frame

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	id = a[1] if a.size() > 1 else "PT-2"
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zh-%s.json" % k)
	var b0 := {"at": "board", "row": 1.0, "lane": 0.0}
	var n0 := {"at": "bench", "i": 0.0}
	var n1 := {"at": "bench", "i": 1.0}
	# A + B: level-up in place on the board (buy-merge onto a board unit) → Lv2, then Lv3 set directly → ★★★ effect
	for sty in [1, 2, 3]:
		STAR_FX.style = sty
		await _new_run()
		app.do_buy(0, b0)
		app.do_buy(1, n1)
		app.prep.render()
		await create_timer(1.5).timeout
		var r: Variant = app.do_buy_merge(2, b0)
		print("ZH s%d lv2 result %s" % [sty, str(r.get("ref") if r is Dictionary else r)])
		await _timeline("s%d_lv2" % sty, "b_1_0")
		await create_timer(0.5).timeout
		_where("b_1_0", 1, 0)
		var u: Dictionary = SH.get_at(app.P, b0)
		u["level"] = 3.0
		app.prep.render()
		await _timeline("s%d_lv3" % sty, "b_1_0")
	# C: bench-target buy-merge → the result goes to the board (hidden until the copies arrive), style 1
	STAR_FX.style = 1
	await _new_run()
	app.do_buy(0, n0)
	app.do_buy(1, n1)
	app.prep.render()
	await create_timer(1.5).timeout
	var rc: Variant = app.do_buy_merge(2, n0)
	var rf: Dictionary = rc.get("ref") if rc is Dictionary and rc.get("ref") is Dictionary else {}
	var key := "x" if rf.get("at") == "xslot" else "b_%d_%d" % [int(rf.get("row", 0)), int(rf.get("lane", 0))]
	print("ZH benchpath result %s key %s" % [str(rf), key])
	await _timeline("s1_benchpath", key)
	# D: full board (Lv1 / Lv2 / Lv3 mix) + an overflow unit, normal look, then the B2 rule checks
	await _new_run()
	var ids: Array = app.cm.keys().filter(func(k): return str(k) != id)
	var lv := [1.0, 2.0, 3.0, 2.0, 1.0, 3.0]
	var k := 0
	for row in 3:
		for lane in 2:
			SH.put(app.P, {"at": "board", "row": float(row), "lane": float(lane)}, _unit(str(ids[k]), lv[k]))
			k += 1
	app.P["xs"] = _unit(id, 2.0)
	SH.put(app.P, {"at": "bench", "i": 2.0}, _unit(str(ids[7]), 2.0))
	app.prep.render()
	await create_timer(1.8).timeout
	_shot("normal_full")
	var x := {"at": "xslot"}
	var b00 := {"at": "board", "row": 0.0, "lane": 0.0}
	var bn2 := {"at": "bench", "i": 2.0}
	print("ZH can_drop board->x %s · bench->x %s · shop->x %s · x->empty bench %s · x->board(other) %s · x->bench(other) %s · x->shop(sell) %s" % [
		app.prep.can_drop(b00, x), app.prep.can_drop(bn2, x), app.prep.can_drop({"at": "shop", "i": 0.0}, x),
		app.prep.can_drop(x, n0), app.prep.can_drop(x, b00), app.prep.can_drop(x, bn2), app.prep.can_drop(x, {"at": "shop", "i": 0.0})])
	var r1: Variant = app.do_move(b00, x)
	print("ZH move board->x %s xs=%s" % [str(r1), str(app.P["xs"]["id"]) if app.P["xs"] != null else "null"])
	var r2: Variant = app.do_move(x, b00)
	print("ZH move x->board(other) %s xs=%s" % [str(r2), str(app.P["xs"]["id"]) if app.P["xs"] != null else "null"])
	var r3: Variant = app.do_buy_merge(0, x)
	print("ZH buy_merge ->x %s" % str(r3))
	var r4: Variant = app.do_move(x, n0)
	print("ZH move x->empty bench %s xs=%s bench0=%s" % [str(r4), str(app.P["xs"]), str(app.P["bench"][0]["id"]) if app.P["bench"][0] != null else "null"])
	app.prep.render()
	await create_timer(0.8).timeout
	_shot("after_out")
	print("S342ZH done")
	quit()
