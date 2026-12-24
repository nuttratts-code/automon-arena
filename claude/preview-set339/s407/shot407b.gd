# set 407b: base pictures for the bottom-area ideas. args: <out folder (D:/ or C:/)> · needs a window · changes no game file
# prep_pick.png = shop page, own unit picked (where its detail panel stands) · full.png = battle now · ground.png = battle, no cards
# clean.png = battle without cards and marks · dp_<own|foe>_<k|w>.png = the shop's real detail panel for unit 4 / 10 on black / white
# units.json = per unit: HP bar rect (screen px), burn / shock / chips, fallen or not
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
	var prep: Control = app.prep
	var fx := root.get_final_transform()
	prep.sel = {"uid": 500.0}
	prep._refresh_card()
	await create_timer(1.2).timeout
	(await _grab()).save_png(out + "/prep_pick.png")
	var dp: Control = prep.dpanel
	var meta := {"scale": fx.get_scale().x, "dp_shop": _r(fx * dp.get_global_transform_with_canvas() * dp._panel_rect()), "units": []}
	prep.sel = null
	prep.card.visible = false
	app.render()
	app.set_speed(1, false)
	app._on_fight()
	await create_timer(1.5).timeout
	var view: Node = app.battle.view
	view.advance(3000.0)
	view.playing = false
	await create_timer(0.6).timeout
	var tm: Control = app.battle._team
	tm.unpick() if tm.has_method("unpick") else app.battle.unpick()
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
	var xf := fx * tm.get_global_transform_with_canvas()
	for id in tm._rects:
		if not view.units.has(id): continue
		var v: Dictionary = view.units[id]
		var br: Variant = tm._bar_rect(v)
		meta["units"].append({"uid": id, "id": v["id"], "lv": v.get("level", 1), "side": v["side"], "card": _r(xf * (tm._rects[id] as Rect2)),
			"bar": _r(xf * (br as Rect2)) if br is Rect2 else null, "down": v.get("down") == true, "row1": tm._row1(v), "eff": tm._effects(v),
			"mirror": bool(tm.ST.unit_shadow(str(v["id"]))["mirror"])})
	tm._cd_layer.visible = false
	var keep: Dictionary = tm._rects.duplicate()
	tm.visible = false
	await create_timer(0.1).timeout
	(await _grab()).save_png(out + "/clean.png")
	# the real detail panel of the shop page, put over the battle; own unit → right half (as in the shop), foe → left half
	var lay := CanvasLayer.new()
	lay.layer = 90
	root.add_child(lay)
	dp.reparent(lay, false)
	# taken on black and on white so mock407b.py gets the panel as its own layer (colour + alpha)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bl := CanvasLayer.new()
	bl.layer = 89
	root.add_child(bl)
	bl.add_child(bg)
	for k in {"own": 4, "foe": 10}:
		var v: Dictionary = view.units[{"own": 4, "foe": 10}[k]]
		var lv := int(v.get("level", 1))
		var u := {"uid": 900.0 + lv, "id": v["id"], "level": lv, "perm": {}, "paid": 0.0}
		dp.open({"c": app.cm[v["id"]], "level": lv, "perm": {}, "paid": 0, "shop": false, "merge_ok": false, "rb": {}, "u": u}, lv)
		await create_timer(1.0).timeout
		for c in {"k": Color.BLACK, "w": Color.WHITE}:
			bg.color = {"k": Color.BLACK, "w": Color.WHITE}[c]
			await create_timer(0.1).timeout
			(await _grab()).save_png("%s/dp_%s_%s.png" % [out, k, c])
	bl.visible = false
	(await _grab()).save_png(out + "/dp_foe_scene.png")
	var f := FileAccess.open(out + "/units.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, " "))
	f.close()
	print("DONE units ", meta["units"].size(), " rects ", keep.size())
	quit()

func _r(r: Rect2) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]

func _grab() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
