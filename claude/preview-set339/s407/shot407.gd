# set 407: base pictures for the team-card mocks. args: <out folder (D:/ or C:/)> · needs a window
# full.png = now · ground.png = no team layer · plate.png = one empty card plate · cards.json = every card (screen px) + what is on the unit
extends SceneTree
var out := ""
var app: Control

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	out = OS.get_cmdline_user_args()[0]
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	await create_timer(0.5).timeout
	app.start_new_run(4244)
	var team := [["HL-1", 3.0], ["PL-5", 1.0], ["SF-3", 1.0], ["HL-8", 3.0], ["WN-8", 3.0], ["PL-4", 2.0]]
	var uid := 500.0
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": uid, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
		uid += 1.0
	app.P["uid"] = uid
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.screen = "prep"
	app.render()
	await create_timer(1.0).timeout
	app.set_speed(1, false)
	app._on_fight()
	await create_timer(1.5).timeout
	var view: Node = app.battle.view
	view.advance(3000.0)
	view.playing = false
	await create_timer(0.6).timeout
	var tm: Control = app.battle._team
	tm.unpick() if tm.has_method("unpick") else app.battle.unpick()
	# typical + full cases, the same on both sides
	var cases := [
		{"armor": 1250.0, "burn": 120.0, "shock": 48.0, "stat": {"hitAmp": 20.0, "burnAmp": 15.0, "cdAmp": 10.0, "burnTaken": 25.0}, "stun": true},
		{"armor": 42.0},
		{"burn": 18.0, "stat": {"healAmp": 20.0}},
		{},
		{"armor": 70.0, "shock": 8.0, "stat": {"dmgTaken": 15.0, "armorAmp": 20.0}},
		{"down": true}]
	var i := {0: 0, 1: 0}
	for v in view.units.values():
		var s := int(v["side"])
		var c: Dictionary = cases[(i[s] + s * 2) % 6]
		i[s] += 1
		for k in ["armor", "burn", "shock"]: v[k] = float(c.get(k, 0.0))
		if v.get("stat") is Dictionary:
			for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: v["stat"][bk[0]] = 0.0
			for k in c.get("stat", {}): v["stat"][k] = c["stat"][k]
		if c.has("down"): v["down"] = true; v["hp"] = 0.0
		else: v["down"] = false; v["hp"] = maxf(float(v["hp"]), 0.4 * float(v["maxHp"]))
	tm.queue_redraw()
	await create_timer(0.3).timeout
	(await _grab()).save_png(out + "/full.png")
	var xf := tm.get_global_transform_with_canvas()
	var fx := root.get_final_transform()
	var L := []
	for id in tm._rects:
		if not view.units.has(id): continue
		var v: Dictionary = view.units[id]
		var r: Rect2 = fx * (xf * (tm._rects[id] as Rect2))
		L.append({"uid": id, "id": v["id"], "lv": v.get("level", 1), "side": v["side"], "r": [r.position.x, r.position.y, r.size.x, r.size.y],
			"down": v.get("down") == true, "row1": tm._row1(v), "eff": tm._effects(v), "stat_keys": v["stat"].keys() if v.get("stat") is Dictionary else [],
			"mirror": bool(tm.ST.unit_shadow(str(v["id"]))["mirror"])})
	var PB: GDScript = load("res://scripts/ui/plate_bake.gd")
	var im: Image = PB.tex(PB.lock_parts(), 76.0, 26.0).get_image()
	im.save_png(out + "/plate.png")
	tm.visible = false
	await create_timer(0.1).timeout
	(await _grab()).save_png(out + "/ground.png")
	# the inside the owner had picked in set 299 (IN299 off) against the one drawn now, nothing picked / one unit picked
	tm.visible = true
	var pk: int = tm._rects.keys()[4]
	for on in [true, false]:
		tm.IN299 = on
		for p in [-1, pk]:
			tm.picked = p
			tm.queue_redraw()
			await create_timer(0.25).timeout
			(await _grab()).save_png("%s/in%d_%s.png" % [out, int(on), "pick" if p >= 0 else "none"])
	var f := FileAccess.open(out + "/cards.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"scale": fx.get_scale().x, "cards": L}, " "))
	f.close()
	print("DONE cards ", L.size())
	quit()

func _grab() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
