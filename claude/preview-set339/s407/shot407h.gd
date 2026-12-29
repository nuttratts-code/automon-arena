# set 407g: = shot407e.gd without the violet rune mark + a bars layer without shields (tb_k / tb_w). Set 407e: = shot407d.gd without the shop panel; bars + tags as an own layer (tm_k / tm_w) + the foot line of each unit. args: <out folder> · run with --resolution 1920x1061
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
	for cell in view.cells.values():   # set 407g: the violet rune mark is out (owner)
		if cell == null: continue
		for ch in cell.get_children():
			if String(ch.name).begins_with("RuneMark"): ch.visible = false
	await create_timer(0.3).timeout
	(await _grab()).save_png(out + "/full.png")
	var xf := fx * tm.get_global_transform_with_canvas()
	for id in tm._rects:
		if not view.units.has(id): continue
		var v: Dictionary = view.units[id]
		var br: Variant = tm._bar_rect(v)
		meta["units"].append({"uid": id, "id": v["id"], "lv": v.get("level", 1), "side": v["side"], "card": _r(xf * (tm._rects[id] as Rect2)), "box": _box(tm._spr(id), id, view, fx),
			"bar": _r(xf * (br as Rect2)) if br is Rect2 else null, "foot": _foot(tm, id, fx), "down": v.get("down") == true, "row1": tm._row1(v), "eff": tm._effects(v), "short": tm._effects(v).map(func(e: Array) -> String: return tm._short4(e)), "slots": tm._slots(v),
			"hp": v["hp"], "maxHp": v["maxHp"], "armor": v.get("armor", 0.0), "cd": float(v["stat"].get("cd", 0.0)) / 1000.0, "cdf": tm._cd_frac(v), "name": v.get("name", ""),
			"mirror": bool(tm.ST.unit_shadow(str(v["id"]))["mirror"])})
	# the bars + tags as their own layer: a flat colour right behind them, once black, once white (set 407e: they can move without leftovers)
	var bg := ColorRect.new()
	bg.show_behind_parent = true
	bg.position = Vector2(-4000, -4000)
	bg.size = Vector2(12000, 12000)
	tm.add_child(bg)
	for c in {"k": Color.BLACK, "w": Color.WHITE}:
		bg.color = {"k": Color.BLACK, "w": Color.WHITE}[c]
		await create_timer(0.1).timeout
		(await _grab()).save_png("%s/tm_%s.png" % [out, c])
	var arm := {}   # set 407g: the same layer once more without the shields (armour 0) -> tb_k / tb_w
	for id in view.units: arm[id] = view.units[id]["armor"]; view.units[id]["armor"] = 0.0
	tm.queue_redraw()
	for c in {"k": Color.BLACK, "w": Color.WHITE}:
		bg.color = {"k": Color.BLACK, "w": Color.WHITE}[c]
		await create_timer(0.1).timeout
		(await _grab()).save_png("%s/tb_%s.png" % [out, c])
	for id in arm: view.units[id]["armor"] = arm[id]
	bg.visible = false
	tm.visible = false
	await create_timer(0.1).timeout
	(await _grab()).save_png(out + "/clean.png")
	var f := FileAccess.open(out + "/units.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, " "))
	f.close()
	print("DONE units ", meta["units"].size(), " of ", tm._rects.size())
	quit()

func _foot(tm: Control, id: int, fx: Transform2D) -> Variant:
	var g: Variant = tm._grp(id)
	if g == null or not (g.get("shadow") is Node3D): return null
	var cam := tm.get_viewport().get_camera_3d()
	var gp := (g["shadow"] as Node3D).global_position
	return [(fx * cam.unproject_position(gp)).y, (fx * cam.unproject_position(gp + Vector3(0, 0, 0.40))).y]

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
