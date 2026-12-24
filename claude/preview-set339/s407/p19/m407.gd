# set 407m: the owner's fixes in pictures + the tribe columns by real mouse taps. args: <out>
extends SceneTree
var out := ""
var app: Control
var view: Node
var tm: Control
var b: Control

func _wait(s: float) -> void: await create_timer(s).timeout
func _shot(k: String) -> void:
	await _wait(0.35)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, k])
func _tap(at: Vector2) -> void:
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = d
		e.position = at
		e.global_position = at
		root.push_input(e, true)
	await _wait(0.25)
func _say(k: String, ok: bool, t: String = "") -> void: print("INFO ", "ok   " if ok else "BAD  ", k, " ", t)

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	app.zoom_s = 0.0
	app.start_new_run(4244)
	# 2+ steel and 2+ bolt creatures, so both tribes are on
	var pick := {"เหล็กกล้า": [], "สายฟ้า": [], "วายุ": []}
	for id in app.cm:
		var c: Dictionary = app.cm[id]
		if pick.has(c["tribe"]) and pick[c["tribe"]].size() < 2 and (c["extraTribes"] as Array).is_empty(): pick[c["tribe"]].append(id)
	var ids: Array = pick["เหล็กกล้า"] + pick["สายฟ้า"] + pick["วายุ"]
	print("INFO team ", ids)
	for n in 6:
		app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["uid"] = 506.0
	app.P["round"] = 8.0
	app.P["wins"] = 5.0
	app.screen = "prep"
	app.render()
	await _wait(1.0)
	print("INFO shop column y ", app.prep.tribe_btn.global_position.y, " size ", app.prep.tribe_btn.size)
	await _shot("0_shop")
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	await _wait(1.5)
	b = app.battle
	view = b.view
	tm = b._team
	view.advance(1200.0)
	view.playing = false
	await _wait(0.5)
	b.unpick()
	var c0: Button = b._cols[0]
	var c1: Button = b._cols[1]
	print("INFO own ", c0.counts, " ", c0.steps, " y ", c0.global_position, " · foe ", c1.counts, " ", c1.steps, " ", c1.global_position)
	for v in view.units.values():
		if int(v["side"]) != 0: continue
		var st: Dictionary = v["stat"] if v["stat"] is Dictionary else {}
		var ef: Array = tm._effects(v).map(func(q): return q[0] + " " + q[4])
		print("INFO unit ", v["id"], " hitAmp ", st.get("hitAmp"), " shockAmp ", st.get("shockAmp"), " tribe part ", tm._tribe_part(v, "hitAmp"), "/", tm._tribe_part(v, "shockAmp"), " chips ", ef)
	await _shot("1_real")
	var set_ := [{"armor": 8, "shock": 2, "hitAmp": 20}, {"armor": 8, "shock": 8, "burn": 12}, {"armor": 13, "shock": 8, "shockAmp": 9}, {"armor": 125, "burn": 36, "hitAmp": 20, "cdAmp": 5, "dmgTaken": 5}, {"armor": 1250, "burn": 120, "shock": 48, "hitAmp": 9, "burnAmp": 9, "shockAmp": 9, "healAmp": 4, "cdAmp": 5}, {"armor": 70}]
	var i := 0
	for v in view.units.values():
		var c: Dictionary = set_[i % 6]
		i += 1
		for k in ["armor", "burn", "shock"]: v[k] = float(c.get(k, 0))
		if v["stat"] is Dictionary:
			for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: v["stat"][bk[0]] = tm._tribe_part(v, bk[0]) + float(c.get(bk[0], 0))
	await _shot("2_marks")
	# the columns by real taps
	var z := root.get_visible_rect().size
	await _tap(c0.get_global_rect().get_center())
	_say("own column opens", c0.opened and tm.picked == -1)
	await _shot("3_own_open")
	await _tap(c1.get_global_rect().get_center())
	_say("foe column opens, own closes", c1.opened and not c0.opened and tm.picked == -1)
	await _shot("4_foe_open")
	for r in c1._list.get_children():
		if r.get_node_or_null("Steps") == null: continue
		var tr: Rect2 = r.get_global_rect()
		if tr.end.x > z.x + 0.5 or tr.position.x < 0.0: _say("row inside the screen", false, str(tr))
	var row: Control = c1._list.get_child(0)
	await _tap(row.get_global_rect().get_center() - Vector2(12, 0))
	_say("tap a foe row = its table", app.popups.is_open() and app.popups.kind == "tribe", str(app.popups.arg))
	await _shot("5_foe_table")
	app.popups.close()
	await _wait(0.3)
	_say("table closed, shop's own numbers again", app.popups.fight_now == null)
	await _tap(c0.get_global_rect().get_center())
	await _tap(Vector2(z.x * 0.5, z.y * 0.92))
	_say("tap elsewhere closes the column", not c0.opened)
	# panel against column
	for side in 2:
		var u: Dictionary = {}
		for v in view.units.values():
			if int(v["side"]) == side and v["down"] != true and float(v["armor"]) == 1250.0: u = v
		if u.is_empty(): u = view.units.values().filter(func(v): return int(v["side"]) == side)[0]
		await _tap((tm._body407(int(u["uid"])) as Rect2).get_center())
		var fp: Control = b._panel()
		await _wait(0.5)
		_say("panel side %d open" % side, fp.visible and int(view.units[tm.picked]["side"]) == side, "columns own %s foe %s" % [c0.visible, c1.visible])
		await _shot("6_panel%d_p1" % side)
		if fp._hits.has("page") and fp._hits["page"].visible: await _tap(fp._hits["page"].get_global_rect().get_center())
		await _shot("7_panel%d_p2" % side)
		b.unpick()
		await _wait(0.4)
		_say("both columns back", c0.visible and c1.visible)
	print("DONE")
	quit()
