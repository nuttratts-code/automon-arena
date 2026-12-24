# set 407j round 15: = shot407k.gd with the panel's upper part (card, stat cells, tabs, skill text) UP screen px higher, all the room goes to the skill box. Everything between fill and frame hangs on one Node2D (a smaller _top moved the numbers 20 px and the icons 18: Controls are floored to whole UI units). The sample's files are not touched. args: <out folder> <foods> · env UP = screen px (18)
extends SceneTree
const TH := preload("res://scripts/ui/theme.gd")
var out := ""
var app: Control
var up := 0.0

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	out = OS.get_cmdline_user_args()[0]
	up = float(OS.get_environment("UP"))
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
	var dp0: Control = prep.dpanel   # the shop page itself with the panel open (no food worn: the skill box in its full height)
	var b0: Dictionary = app.P["board"][2][0]
	dp0.open({"c": app.cm[b0["id"]], "level": 3, "perm": {"hp": 61.0}, "paid": 0, "shop": false, "merge_ok": false, "rb": {}, "u": b0}, 3)
	await create_timer(1.2).timeout
	var h0 := _lift(dp0, true)
	await create_timer(0.3).timeout
	(await _grab()).save_png(out + "/shop.png")
	_drop(dp0, h0)
	dp0.close()
	await create_timer(0.4).timeout
	(await _grab()).save_png(out + "/shop0.png")   # the same page, panel closed
	var fd := []
	for f in ["X4", "D1", "X6", "D2", "X1", "X3"]:
		app.P["rn"]["bag"] = [f]
		app.P["rn"]["at"] = {f: [2.0, 0.0]}
		var nn: Array = app.runes_on(b0)
		fd.append([f, nn[0] if nn.size() > 0 else "", str(TH.labels().get("runeDesc", {}).get(f, ""))])
	app.P["rn"]["bag"] = []
	app.P["rn"]["at"] = {}
	meta["foods"] = fd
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
	view.stage.set_down("battle", 5, true)   # the fallen unit looks as in the game (dark, no shadow)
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
	var dp: Control = prep.dpanel
	var lay := CanvasLayer.new()
	lay.layer = 90
	root.add_child(lay)
	dp.reparent(lay, false)
	var bg2 := ColorRect.new()
	bg2.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bl := CanvasLayer.new()
	bl.layer = 89
	root.add_child(bl)
	bl.add_child(bg2)
	var foods := OS.get_cmdline_user_args().slice(1)
	var bu: Dictionary = app.P["board"][2][0]
	# case: [unit on the field, viewed star, permanent, in the fight, with food]
	var pc := {"own": [4, 3, {"hp": 61.0}, {"atk": 16.0}, false], "star": [4, 2, {"hp": 61.0}, {"atk": 16.0}, false], "food": [4, 3, {"hp": 61.0}, {"atk": 16.0}, true],
		"worse": [4, 3, {"hp": -80.0}, {"atk": 16.0, "cd": 1200.0}, false], "fall": [5, 2, {}, {}, false], "foe": [10, 2, {}, {"atk": 2.0}, false]}
	for k in pc:
		var q: Array = pc[k]
		var pv: Dictionary = view.units[q[0]]
		var lv := int(pv.get("level", 1))
		var pu := {"uid": 900.0 + lv, "id": pv["id"], "level": lv, "perm": q[2], "paid": 0.0}
		app.P["rn"]["bag"] = foods if q[4] else []
		app.P["rn"]["at"] = {}
		if q[4]:
			bu["perm"] = q[2]
			pu = bu
			for f in foods: app.P["rn"]["at"][f] = [2.0, 0.0]
			print("INFO foods ", app.runes_on(pu))
		dp.open({"c": app.cm[pv["id"]], "level": lv, "perm": q[2], "paid": 0, "shop": false, "merge_ok": false, "rb": q[3], "u": pu}, int(q[1]))
		await create_timer(1.0).timeout
		for h in dp.find_children("Price", "", true, false) + dp.find_children("Coin", "", true, false): h.visible = false
		var lifted := _lift(dp, false)
		await create_timer(0.3).timeout
		var tr: Rect2 = dp.stars_tab[0].get_meta("tab")
		var g: Dictionary = dp._g
		var gx: Transform2D = dp.get_global_transform_with_canvas()
		meta["dp_" + k] = {"panel": _r(fx * (gx * Rect2(Vector2.ZERO, dp.size))), "tabs": _r(fx * (gx * Rect2(8.0, tr.position.y - up / dp.px_s, g["IW"], tr.size.y))),
			"skill": _r(fx * (gx * Rect2(8.0, float(g["sk_top"]) - up / dp.px_s, g["IW"], float(g["sk_bot"]) - float(g["sk_top"]) + up / dp.px_s))),
			"stat": _r(fx * ((g["shift"] as Node2D).get_global_transform_with_canvas() * Rect2(g["x"], g["y"], g["cw"], g["rh"]))), "text_h": (g["skill"] as RichTextLabel).get_content_height() * fx.get_scale().y if g["skill"] is RichTextLabel else 0.0}
		for t in ["tabs", "bare"]:
			if k == "star" and t == "bare": continue
			for sl in dp.stars_tab:
				sl.visible = t == "tabs"
				(sl.get_meta("plate") as Control).visible = t == "tabs"
			for c in {"k": Color.BLACK, "w": Color.WHITE}:
				bg2.color = {"k": Color.BLACK, "w": Color.WHITE}[c]
				await create_timer(0.1).timeout
				(await _grab()).save_png("%s/dp_%s_%s_%s.png" % [out, k, t, c])
		_drop(dp, lifted)
	meta["dp"] = meta["dp_own"]
	var f := FileAccess.open(out + "/units.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, " "))
	f.close()
	print("DONE units ", meta["units"].size(), " of ", tm._rects.size())
	quit()

func _lift(dp: Control, say: bool) -> Node2D:   # everything between the fill and the frame goes on one Node2D, UP px higher; the skill box grows by the same
	var fr: Node = null
	for ch in dp.get_children():
		if "texture" in ch and ch.get("texture") in dp._frame_tex.values(): fr = ch
	var mv := []
	var fill := true
	for ch in dp.get_children():
		if ch == fr: break
		if ch != dp._keep and fill: fill = false; continue
		mv.append(ch)
	var h := Node2D.new()
	h.name = "UpShift"
	h.position = Vector2(0.0, -up / dp.px_s)
	dp.add_child(h)
	dp.move_child(h, fr.get_index())
	var n := 0
	for ch in mv:
		if ch is Control and absf(ch.position.y - float(dp._g["sk_top"])) < 0.01 and absf(ch.size.x - float(dp._g["IW"])) < 0.01:
			ch.size.y += up / dp.px_s
			ch.set_meta("grown", true)
			n += 1
		ch.reparent(h, false)
	if say: print("INFO lifted ", mv.size(), " boxes grown ", n, " left ", dp.get_children().map(func(c: Node) -> String: return String(c.name)))
	return h

func _drop(dp: Control, h: Node2D) -> void:
	var i := h.get_index()   # the same order and box height as before: another star of the same unit keeps these nodes
	for ch in h.get_children():
		if ch.has_meta("grown"): ch.size.y -= up / dp.px_s; ch.remove_meta("grown")
		ch.reparent(dp, false)
		dp.move_child(ch, i)
		i += 1
	h.free()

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
