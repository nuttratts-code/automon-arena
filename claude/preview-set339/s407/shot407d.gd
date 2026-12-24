# set 407d: base pictures for burn / shock words + chips on the units, no team cards. = shot407c.gd with fuller cases (own side = worst case,
# back unit loaded behind a loaded front unit) + per unit "box" (picture on the screen) and spr_<uid>.png. args: <out folder> · run with --resolution 1920x1061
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
	var dp: Control = prep.dpanel
	var meta := {"scale": fx.get_scale().x, "units": []}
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
	var full4 := {"hitAmp": 20.0, "burnAmp": 15.0, "cdAmp": 10.0, "burnTaken": 25.0}
	var cases := {0: {"armor": 1250.0, "burn": 120.0, "shock": 48.0, "stat": full4}, 1: {"armor": 42.0, "shock": 12.0, "stat": {"healAmp": 20.0}},
		2: {"burn": 18.0, "stat": {"healAmp": 20.0}}, 3: {"burn": 36.0, "shock": 8.0, "stat": {"dmgTaken": 15.0, "armorAmp": 20.0}},
		4: {"armor": 70.0, "burn": 120.0, "shock": 48.0, "stat": full4}, 5: {"down": true},
		6: {"burn": 18.0, "stat": {"healAmp": 20.0}}, 7: {}, 8: {"armor": 70.0, "shock": 8.0, "stat": {"dmgTaken": 15.0, "armorAmp": 20.0}},
		9: {"burn": 36.0, "stat": {"hitAmp": 20.0}}, 10: {"armor": 1250.0, "burn": 120.0, "shock": 48.0, "stat": full4}, 11: {"armor": 42.0}}
	for v in view.units.values():
		var c: Dictionary = cases[int(v["uid"])]
		for k in ["armor", "burn", "shock"]: v[k] = float(c.get(k, 0.0))
		if v.get("stat") is Dictionary:
			for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: v["stat"][bk[0]] = 0.0
			for k in c.get("stat", {}): v["stat"][k] = c["stat"][k]
		if c.has("down"): v["down"] = true; v["hp"] = 0.0
		else: v["down"] = false; v["hp"] = maxf(float(v["hp"]), 0.4 * float(v["maxHp"]))
	for q in {4: 0.6, 10: 0.45}: view.units[q]["hp"] = roundf(float(view.units[q]["maxHp"]) * {4: 0.6, 10: 0.45}[q])
	tm.queue_redraw()
	await create_timer(0.3).timeout
	(await _grab()).save_png(out + "/full.png")
	var xf := fx * tm.get_global_transform_with_canvas()
	for id in tm._rects:
		if not view.units.has(id): continue
		var v: Dictionary = view.units[id]
		var br: Variant = tm._bar_rect(v)
		meta["units"].append({"uid": id, "id": v["id"], "lv": v.get("level", 1), "side": v["side"], "card": _r(xf * (tm._rects[id] as Rect2)), "box": _box(tm._spr(id), id, view, fx),
			"bar": _r(xf * (br as Rect2)) if br is Rect2 else null, "down": v.get("down") == true, "row1": tm._row1(v), "eff": tm._effects(v), "short": tm._effects(v).map(func(e: Array) -> String: return tm._short4(e)), "slots": tm._slots(v),
			"hp": v["hp"], "maxHp": v["maxHp"], "armor": v.get("armor", 0.0), "cd": float(v["stat"].get("cd", 0.0)) / 1000.0, "cdf": tm._cd_frac(v), "name": v.get("name", ""),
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
		var pm := {"hp": 61.0} if k == "own" else {}   # so 800 (+61) = the 861 max HP of this fight
		var u := {"uid": 900.0 + lv, "id": v["id"], "level": lv, "perm": pm, "paid": 0.0}
		dp.open({"c": app.cm[v["id"]], "level": lv, "perm": pm, "paid": 0, "shop": false, "merge_ok": false, "rb": {}, "u": u}, lv)
		await create_timer(1.0).timeout
		for h in dp.find_children("Price", "", true, false) + dp.find_children("Coin", "", true, false): h.visible = false
		var tr: Rect2 = dp.stars_tab[0].get_meta("tab")
		var g: Dictionary = dp._g
		var gx: Transform2D = dp.get_global_transform_with_canvas()
		meta["dp"] = {"panel": _r(fx * (gx * Rect2(Vector2.ZERO, dp.size))), "tabs": _r(fx * (gx * Rect2(8.0, tr.position.y, g["IW"], tr.size.y))),
			"skill": _r(fx * (gx * Rect2(8.0, g["sk_top"], g["IW"], float(g["sk_bot"]) - float(g["sk_top"])))),
			"stat": _r(fx * ((g["shift"] as Node2D).get_global_transform_with_canvas() * Rect2(g["x"], g["y"], g["cw"], g["rh"]))), "text_h": (g["skill"] as RichTextLabel).get_content_height() * fx.get_scale().y if g["skill"] is RichTextLabel else 0.0}
		for t in ["tabs", "bare"]:
			if t == "bare":
				for sl in dp.stars_tab:
					sl.visible = false
					(sl.get_meta("plate") as Control).visible = false
			for c in {"k": Color.BLACK, "w": Color.WHITE}:
				bg.color = {"k": Color.BLACK, "w": Color.WHITE}[c]
				await create_timer(0.1).timeout
				(await _grab()).save_png("%s/dp_%s_%s_%s.png" % [out, k, t, c])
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

func _box(sp: Sprite3D, id: int, view: Node, fx: Transform2D) -> Variant:   # the picture's own pixels (no empty edge) as a rect on the screen
	if sp == null or sp.texture == null: return null
	var im := sp.texture.get_image()
	if im.is_compressed(): im.decompress()
	var fw := im.get_width() / sp.hframes
	var fh := im.get_height() / sp.vframes
	im = im.get_region(Rect2i(sp.frame_coords.x * fw, sp.frame_coords.y * fh, fw, fh))
	if sp.flip_h: im.flip_x()
	var u := im.get_used_rect()
	im.get_region(u).save_png("%s/spr_%d.png" % [out, id])
	var cam := sp.get_viewport().get_camera_3d()
	var o := Vector2(-fw, -fh) * 0.5 if sp.centered else Vector2.ZERO
	var r: Variant = null
	for c in [u.position, u.end]:
		var l := Vector3((o.x + c.x + sp.offset.x) * sp.pixel_size, (-(o.y + c.y) + sp.offset.y) * sp.pixel_size, 0.0)
		if not sp.centered: l.y = (float(fh) - c.y + sp.offset.y) * sp.pixel_size
		var p: Vector2 = cam.unproject_position(sp.global_transform * l)
		var svp := sp.get_viewport()
		if svp != root: p = p * root.get_visible_rect().size / Vector2(svp.get_visible_rect().size)
		p = fx * p
		r = Rect2(p, Vector2.ZERO) if r == null else (r as Rect2).expand(p)
	return _r(r)
