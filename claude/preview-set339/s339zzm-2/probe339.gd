# set 339zzm-2: films merges frame by frame (picture, seen / hidden, stars, HP chip) + the line behind the stars. Changes nothing in the sample.
#   bash D:/GitHub/automon-scratch/s339zzf/probe339.sh <th|en> <log name> --only board,two-star [--shots <dir>]      needs a window
# Split the parts over several runs at the same time (each log name has its own user:// folder); one part = about 5 s + the start.
extends "res://tests/click339zzm.gd"

func _pages() -> void:
	var a := OS.get_cmdline_user_args()
	var only: PackedStringArray = a[a.find("--only") + 1].split(",") if a.has("--only") else PackedStringArray()
	app.player_name = "ทดสอบ"
	root.focus_exited.connect(func() -> void: print("INFO -- the window lost the focus (Godot drops a running drag then)"))
	var w2 := {"0_0": "WN-2*2", "1_1": "WN-2*2", "2_0": "WN-2*2"}
	var w1 := {"0_0": "WN-2", "1_1": "WN-2", "2_0": "WN-2"}
	root.mouse_exited.connect(func() -> void: print("INFO -- the mouse left the window"))
	root.mouse_entered.connect(func() -> void: print("INFO -- the mouse came into the window"))
	var parts := {
		"stars": _stars,
		"board": _film.bind("board", ["SF-6", "PL-5"], w2, "b_2_0", "b_0_0"),
		"bench-to-board": _film.bind("bench-to-board", ["WN-2*2", "SF-6", "WN-2*2"], {"1_1": "WN-2*2"}, "n_0", "b_1_1"),
		"bench-to-bench": _film.bind("bench-to-bench", ["WN-2*2", "SF-6", "WN-2*2", "WN-2*2"], {"1_1": "HL-1"}, "n_0", "n_2"),
		"two-star": _film.bind("two-star", ["SF-6"], w1, "b_2_0", "b_0_0"),
		"shop": _film.bind("shop", ["SF-6"], {"0_0": "WN-2", "2_0": "WN-2"}, "s_0", "b_0_0", "WN-2"),
		"rest-slot": _film.bind("rest-slot", ["WN-2*2", "SF-6"], {"0_0": "WN-2*2", "x": "WN-2*2"}, "x", "b_0_0"), # out of the rest slot onto a copy (the slot itself takes no drop)
		"shop-card": _shop_card,
		# something else happens while the copies fly / while the light runs
		"render": _film.bind("render", ["SF-6"], w2, "b_2_0", "b_0_0", "", {150: _ev_render, 450: _ev_render, 700: _ev_render, 1000: _ev_render}),
		"redraw": _film.bind("redraw", ["SF-6"], w2, "b_2_0", "b_0_0", "", {150: _ev_redraw, 600: _ev_redraw, 1000: _ev_redraw}),
		"sold": _film.bind("sold", ["SF-6"], w2, "b_2_0", "b_0_0", "", {200: _ev_put.bind("0_0", "", 1.0)}),
		"sold-late": _film.bind("sold-late", ["SF-6"], w2, "b_2_0", "b_0_0", "", {450: _ev_put.bind("0_0", "", 1.0)}),
		"moved": _film.bind("moved", ["SF-6"], w2, "b_2_0", "b_0_0", "", {200: _ev_move}),
		"moved-late": _film.bind("moved-late", ["SF-6"], w2, "b_2_0", "b_0_0", "", {450: _ev_move}),
		"moved-star": _film.bind("moved-star", ["SF-6"], w2, "b_2_0", "b_0_0", "", {1000: _ev_move}),
		"fight": _film.bind("fight", ["SF-6"], w2, "b_2_0", "b_0_0", "", {200: _ev_fight}),
		"fight-late": _film.bind("fight-late", ["SF-6"], w2, "b_2_0", "b_0_0", "", {450: _ev_fight}),
		"new-run": _film.bind("new-run", ["SF-6"], w2, "b_2_0", "b_0_0", "", {200: _ev_again}),
	}
	parts["drops"] = _drops
	for k in parts:
		if only.has(k) or (only.is_empty() and k != "drops"):
			await (parts[k] as Callable).call()

func _stars() -> void:
	await _place(["SF-6", "WN-2*2", "PL-5", "WN-2*2", "WN-2*2"], {"0_0": "HL-1"})
	await _hold(_mid("n_4"), _mid("n_3") + Vector2(0, -10))
	await _shot("stars-bench-3")
	await _press(_bare(), false)
	await create_timer(1.0).timeout
	await _place(["WN-2", "SF-6", "WN-2", "WN-2"], {"0_0": "HL-1"})
	await _hold(_mid("n_3"), _mid("n_2") + Vector2(0, -10))
	await _shot("stars-bench-2")
	await _press(_bare(), false)
	await create_timer(1.0).timeout

func _shop_card() -> void: # the word on the shop card's top edge with the line round it
	await _place(["WN-2", "SF-6", "WN-2"], {"0_0": "HL-1"}, "WN-2")
	await _hold(_mid("s_0"), _mid("n_2") + Vector2(0, -10))
	await _shot("shop-card")
	await _press(_bare(), false)
	await create_timer(1.0).timeout

func _ev_render() -> void:
	app.render()

func _ev_redraw() -> void:
	app.prep.redraw_all()

func _ev_put(cell: String, id: String, lv: float) -> void: # the unit of a board cell is gone / another one stands there
	app.P["board"][int(cell[0])][int(cell[2])] = null if id == "" else _unit(id, lv)
	app.render()

func _ev_move() -> void: # 0_0 → 2_1
	app.P["board"][2][1] = app.P["board"][0][0]
	app.P["board"][0][0] = null
	app.render()

func _ev_fight() -> void:
	app.prep.btn_fight.pressed.emit()

func _ev_again() -> void: # another run while the copies fly
	_new()
	app.P["board"][0][0] = _unit("WN-2", 3.0)
	app.render()

# every unit of the stage at this moment: name, picture, seen or not · stars and first chip number under it
func _state() -> String:
	var out := []
	var uc: Control = app.prep.unit_chips
	for r in 3:
		for l in 2:
			var id := "b_%d_%d" % [r, l]
			var v: Variant = app.stage.unit("prep", id)
			if v is Dictionary and is_instance_valid(v.get("spr")):
				var s: Sprite3D = v["spr"]
				var sr := uc.get_node_or_null("Stars_" + id) as Label
				var ch := uc.get_node_or_null("Chips_" + id) as Control
				var num := ""
				if ch != null:
					var nn := ch.find_child("Num", true, false)
					num = str(nn.get("text")) if nn != null else ""
				out.append("%s %s %s · stars %s%s · shadow %s · chip %s%s" % [id, s.texture.resource_path.get_file().get_basename(), "SEEN" if s.visible else "hidden",
					str(sr.text.length()) if sr != null else "-", "" if sr == null or sr.visible else "(hidden)", "on" if v["shadow"].visible else "off", num, "" if ch == null or ch.visible else "(hidden)"])
	var stray := 0 # unit sprites on the stage that belong to no unit of any group
	var own := []
	for g in app.stage.groups.values():
		for u in g.values():
			own.append(u["spr"])
	for n in app.stage.get_children():
		if n is Sprite3D and not own.has(n) and not n.is_queued_for_deletion() and str(n.name).contains("b_"):
			stray += 1
	return "[%s] %s%s" % [app.stage.shown, " | ".join(out), " STRAY %d" % stray if stray > 0 else ""]

func _where() -> String:
	var st: Node = app.stage
	return "b_0_0 %s b_2_0 %s · grid %s size %s · feet %s · k %s moving %s · window %s" % [_mid("b_0_0"), _mid("b_2_0"), app.prep.board_grid.get_global_rect().position, app.prep.board_grid.size,
		st.on_screen(st.slot_pos(0, 0, 0)), st.k, app.world.moving, root.size]

func _drops() -> void: # how often a release over a copy does not merge (several windows at the same time)
	var miss := 0
	for i in 10:
		await _place(["SF-6"], {"0_0": "WN-2", "1_1": "WN-2", "2_0": "WN-2"})
		var g0 := _where()
		await _hold(_mid("b_2_0"), _mid("b_0_0"))
		if _where() != g0:
			print("INFO drop %d: before the hold %s · after %s" % [i, g0, _where()])
		elif i == 0:
			print("INFO drop %d: %s" % [i, g0])
		var n0 := _count()
		var pr: Node = app.prep
		var was := "test pointer %s, game saw %s · dragging %s · hover %s · aim %s · focus %s · hovered %s" % [_mid("b_0_0"), pr._drag_at, root.gui_is_dragging(), pr._hover.ref if is_instance_valid(pr._hover) else null, pr.merge_aim(), root.has_focus(), root.gui_get_hovered_control()]
		await _press(_mid("b_0_0"), false)
		if _count() == n0:
			miss += 1
			print("INFO drop %d missed: %s · ok %s" % [i, was, root.gui_is_drag_successful()])
		await create_timer(0.3).timeout
	print("INFO drops: %d of 10 missed" % miss)

func _count() -> int:
	return SH.all_units(app.P).size() + (app.P["shop"] as Array).filter(func(x: Dictionary) -> bool: return x.get("id") != null).size()

func _film(tag: String, bench: Array, board: Dictionary, from: String, to: String, shop := "", events := {}, again := 2) -> void:
	await _place(bench, board, shop)
	if board.has("x"):
		app.P["xs"] = _unit(str(board["x"]).split("*")[0], float(str(board["x"]).split("*")[1]))
		app.render()
		await create_timer(0.9).timeout
	var at := _mid(to)
	await _hold(_mid(from), at)
	print("INFO %s before: %s" % [tag, _state()])
	var n0 := _count()
	await _press(at, false)
	if _count() == n0: # another test window took the focus while this one held a unit
		print("INFO %s: the drop did not arrive, %s" % [tag, "filmed again" if again > 0 else "gave up"])
		if again == 0:
			return
		await create_timer(1.0).timeout
		await _film(tag, bench, board, from, to, shop, events, again - 1)
		return
	var t0 := Time.get_ticks_msec()
	var last := ""
	var pics := []
	var gone := {}
	var prev := t0
	var slow := []
	while true:
		var now := Time.get_ticks_msec()
		var ms := now - t0
		if shots == "" and now - prev > 50:
			slow.append("%d ms at %d" % [now - prev, ms])
		prev = now
		var s := _state()
		if s != last:
			print("INFO %s %d ms: %s" % [tag, ms, s])
			last = s
		if ms > 2400:
			break
		for e in events:
			if ms >= int(e) and not gone.has(e):
				gone[e] = true
				print("INFO %s %d ms: -- %s" % [tag, ms, (events[e] as Callable).get_method()])
				(events[e] as Callable).call()
		await RenderingServer.frame_post_draw
		if shots != "" and (pics.is_empty() or ms - int(pics[-1][0]) >= 60):
			var im := root.get_texture().get_image()
			pics.append([ms, im.get_region(Rect2i(480, 180, 960, 640))]) # the board
		await process_frame
	if not slow.is_empty():
		print("INFO %s slow frames: %s" % [tag, ", ".join(slow)])
	for p in pics:
		(p[1] as Image).save_png("%s/film-%s-%04d.png" % [shots, tag, p[0]])
