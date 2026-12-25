# set 407r (round 23): the ground must not cut a standing creature. Runs on a TRIAL copy with p20.py (BACK_DN static var, next_foe takes
# the meta "foe407"). off = near_set 0 = the look before p20, on = p20, both of the SAME frozen picture.
# args: <out> l                                    list: how far each creature reaches under the ground, its share, cost of reading the picture
#       <out> s <name:star:own a,b,c:foe a,b,c> …  shop + fight, off / on
#       <out> b <same as s>                        only the shop boxes (json, no pictures)
#       <out> u <id:star> …                        summon light picture by picture, off / on ("3+" = the merge light too)
#       <out> p <id>                               white line of the picked one, merge line (shop) and picked in the fight, off / on
extends SceneTree
const BTM := preload("res://scripts/ui/battle_team.gd")
const UP := ["HL-1", "PT-2", "SF-1"]   # the upper row (its bars do not depend on who stands there, see "bars" lines)
var out := ""
var app: Control
var _tops := {}
var shop := ""
var shop_box := []
var only_box := false

func _wait(s: float) -> void: await create_timer(s).timeout

func _team(front: Array, star: float) -> Array:
	var o := []
	for c in 3:
		o.append({"id": UP[c], "level": 1.0, "row": float(c), "lane": 0.0})
		if str(front[c]) != "-": o.append({"id": front[c], "level": star, "row": float(c), "lane": 1.0})
	return o

func _fight(own: Array, foe: Array, star: float) -> void:
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	var n := 0
	for e in _team(own, star):
		app.P["board"][int(e["row"])][int(e["lane"])] = {"uid": 500.0 + n, "id": e["id"], "level": e["level"], "perm": {}, "paid": 3.0}
		n += 1
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.set_meta("foe407", {"tier": 1.0, "stage": 11.0, "span": 0.0, "round": 12.0, "team": _team(foe, star), "pct": 100.0, "rn": [], "s": 0.0})
	app.screen = "prep"
	app.render()
	await _wait(0.35)
	if shop != "":
		await _wait(1.3)   # the summon light is over
		shop_box = _boxes("prep")   # now: the fight has another camera
		if only_box: return
		await _pair(shop, "prep")
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 400:
		await process_frame
		k += 1
	if not ("SF-6" in own or "SF-6" in foe): app.battle.view.advance(60.0)   # SF-6 blows itself up at the start: its picture is taken before that
	app.battle.view.playing = false
	await _wait(0.45)
	app.battle.unpick()
	var j := 0
	for v in app.battle.view.units.values():
		if int(v["lane"]) == 0:
			v["armor"] = [1250.0, 70.0, 125.0][j % 3]
			j += 1
		else: v["armor"] = 0.0
		v["burn"] = 0.0
		v["shock"] = 0.0
	app.battle._team.queue_redraw()
	await _wait(0.2)

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var A := OS.get_cmdline_user_args()
	out = A[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	match A[1]:
		"l": _list()
		"s": await _shots(Array(A.slice(2)))
		"b":
			only_box = true
			await _shots(Array(A.slice(2)))
		"p": await _picked(A[2])
		"u": await _summons(Array(A.slice(2)))
	print("DONE")
	quit()

const ST := preload("res://scripts/ui/stage3d.gd")
const SF := preload("res://scripts/ui/summon_fx.gd")

func _snap(path: String) -> void:
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func _all_near(group: String, k: float) -> void:
	for v in app.stage.groups[group].values(): ST.near_set(v["spr"], k)

func _pair(path: String, group: String) -> void:   # the same frozen picture without / with p20
	Engine.time_scale = 0.0
	await _snap(path + "_on.png")
	await _snap(path + "_on2.png")   # must equal _on = nothing moves by itself
	_all_near(group, 0.0)
	await _snap(path + "_off.png")
	_all_near(group, 1.0)
	Engine.time_scale = 1.0

func _boxes(group: String) -> Array:
	var l := []
	for v in app.stage.groups[group].values():
		var s: Sprite3D = v["spr"]
		var cam := root.get_camera_3d()
		var h := float(s.texture.get_height()) * s.pixel_size
		var w := h * float(s.texture.get_width()) / float(s.hframes) / float(s.texture.get_height())
		var a := cam.unproject_position(s.global_transform * Vector3(-w / 2.0, h / 2.0, 0))
		var b := cam.unproject_position(s.global_transform * Vector3(w / 2.0, -h / 2.0, 0))
		l.append([v["cid"], int(v["side"]), a.x, a.y, b.x, b.y, s.position.z])
	return l

func _shots(list: Array) -> void:
	var info := {}
	for one in list:
		var q: PackedStringArray = one.split(":")
		shop = "%s/%s_shop" % [out, q[0]]
		await _fight(Array(q[2].split(",")), Array(q[3].split(",")), float(q[1]))
		info[q[0] + "_shop"] = shop_box
		if only_box: continue
		await _pair("%s/%s_fight" % [out, q[0]], "battle")
		info[q[0] + "_fight"] = _boxes("battle")
	var f := FileAccess.open("%s/%s_%s.json" % [out, "box" if only_box else "info", list[0].split(":")[0]], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()

func _list() -> void:
	app.start_new_run(4244)
	app.screen = "prep"
	app.render()
	print("INFO cam heights prep ", app.stage.pose_prep.origin.y, " battle ", app.stage.pose_battle.origin.y)
	var n := 0
	var worst := 1.0
	for id in app.cm.keys():
		for lv in [1, 3]:
			app.stage.add_unit("prep", {"id": "zz", "side": 0, "row": 0, "lane": 1, "c": app.cm[id], "level": lv})
			var s: Sprite3D = app.stage.unit("prep", "zz")["spr"]
			var need: float = ST.near_need(s, s.texture.get_height(), 0.0)
			n += 1
			if need < worst: worst = need
			print("ROW ", id, " ", lv, " need ", snappedf(need, 0.0001), "" if need >= ST.NEAR else " TOO SMALL")
	print("INFO worst need ", worst, " NEAR ", ST.NEAR, " = ", "OK" if worst >= ST.NEAR else "FAIL")
	print("INFO rows ", n)

func _summons(list: Array) -> void:
	for one in list:
		var id: String = one.split(":")[0]
		app.start_new_run(4244)
		for n in 6: app.P["board"][n / 2][n % 2] = null
		app.P["board"][1][1] = {"uid": 500.0, "id": id, "level": float(one.split(":")[1].trim_suffix("+")), "perm": {}, "paid": 3.0}
		app.P["uid"] = 510.0
		app.screen = "prep"
		app.render()
		await _wait(1.6)
		var g: Dictionary = app.stage.groups["prep"]
		var v: Dictionary = g.values()[0]
		var s: Sprite3D = v["spr"]
		Engine.time_scale = 0.0
		for style in ([3, 2] if one.ends_with("+") else [3]):
			SF.play(app.stage, s, app.stage.slot_pos(0, 1, 1), Color("#5bd0ff"), style)
			var fx: Node3D = SF._live[-1]
			fx.set_process(false)
			for x in ([0.2, 0.25, 0.3, 0.4, 0.5, 0.58, 0.62, 0.65, 0.7, 0.9] if style == 3 else [0.2, 0.32, 0.4, 0.5, 0.7]):
				fx._tick(x)
				var nm := "%s/%s_%d_%03d" % [out, id, style, int(round(x * 100))]
				var now: float = ST.near_now(s)
				await _snap(nm + "_on.png")
				ST.near_set(s, 0.0)
				var dots: Array = [] if style == 3 else [fx.orb] + fx.sparks.map(func(q: Array) -> Node: return q[0])
				for q in dots: ST.near_mat(q.material_override, 1.0)
				await _snap(nm + "_off.png")
				for q in dots: ST.near_mat(q.material_override, ST.NEAR)
				print("ROW ", id, " style ", style, " x ", x, " near ", snappedf(now, 0.0001), " y ", snappedf(s.position.y - v["home"].y, 0.001))
				fx._tick(x)
				if style == 2: ST.near_set(s, 1.0)
			fx._end()
		print("ROW ", id, " end near ", snappedf(ST.near_now(s), 0.0001))
		Engine.time_scale = 1.0

func _picked(id: String) -> void:
	shop = "-"
	only_box = true
	await _fight([id, "WY-5", "SF-8"], [id, "WN-2", "PT-5"], 3.0)   # stops in the shop
	for k in app.stage.groups["prep"].keys():
		if app.stage.groups["prep"][k]["cid"] != id: continue
		var s: Sprite3D = app.stage.unit("prep", k)["spr"]
		app.stage.outline("prep", k, true)
		await _pair("%s/pk_%s_line" % [out, id], "prep")
		app.stage.outline("prep", k, false)
		print("INFO after the line ", s.material_override.z_clip_scale)
		app.stage.merge_line("prep", k, 1.0, 3, Rect2(0, 0, 1, 1))
		await _pair("%s/pk_%s_merge" % [out, id], "prep")
		app.stage.merge_line("prep", k, 0.0, 3, Rect2(0, 0, 1, 1))
		print("INFO after merge ", s.material_override.z_clip_scale)
	shop = ""
	only_box = false
	await _fight([id, "WY-5", "SF-8"], [id, "WN-2", "PT-5"], 3.0)
	for v in app.battle.view.units.values():
		if int(v["side"]) == 0 and int(v["lane"]) == 1 and str(v["id"]) == id: app.battle._team.picked = int(v["uid"])
	app.battle._team._sync_outline()
	print("INFO lines on the picked one ", app.battle._team._outl.size(), " near ", app.battle._team._outl[0].material_override.z_clip_scale)
	await _pair("%s/pk_%s_fight" % [out, id], "battle")
