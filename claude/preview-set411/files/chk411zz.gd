# set 411q: checks of fire form 3 (attack from the right, small / big targets, fire + lightning). args: <out> <case> <A|B picks a team> <ms,ms,…>
# per moment: the picture as it is (a_) and without the cards in FRONT of the creatures (b_); before the strike: one picture per creature with it hidden = its mask
extends SceneTree
const AFX := preload("res://scripts/ui/attack_fx.gd")
const RB := preload("res://scripts/runboss.gd")
# own team, foe team ("boss" = a boss round), then the strikes [from side, id, to side, id, form, kind, start s]
const CASES := {
	"f1": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 1, "fire", 0.0]]],
	"f2": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 2, "fire", 0.0]]],
	"f3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 3, "fire", 0.0]]],
	"b3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 3, "bolt", 0.0]]],
	"l_near": [["PL-7", "PL-5", "PL-1", "PT-4", "WY-5", "HL-3"], ["HL-3", "PT-2", "WY-1", "WN-2", "SF-8", "SF-1"], [[0, "PL-7", 1, "PT-2", 3, "fire", 0.0]]],
	"l_far": [["PL-7", "PL-5", "PL-1", "PT-4", "WY-5", "HL-3"], ["WN-2", "PT-2", "WY-1", "HL-2", "SF-8", "SF-1"], [[0, "PL-7", 1, "WN-2", 3, "fire", 0.0]]],
	"l_back": [["PT-4", "WY-5", "PL-1", "HL-3", "PL-5", "PL-7"], ["HL-3", "PT-2", "WY-1", "WN-2", "SF-1", "SF-8"], [[0, "PL-7", 1, "SF-8", 3, "fire", 0.0]]],
	"r_near": [["HL-3", "PT-2", "WY-1", "WN-2", "SF-8", "SF-1"], ["PL-7", "PL-5", "PL-1", "PT-4", "WY-5", "HL-3"], [[1, "PL-7", 0, "PT-2", 3, "fire", 0.0]]],
	"r_far": [["WN-2", "PT-2", "WY-1", "HL-2", "SF-8", "SF-1"], ["PL-7", "PL-5", "PL-1", "PT-4", "WY-5", "HL-3"], [[1, "PL-7", 0, "WN-2", 3, "fire", 0.0]]],
	"r_back": [["HL-3", "PT-2", "WY-1", "WN-2", "SF-1", "SF-8"], ["PT-4", "WY-5", "PL-1", "HL-3", "PL-5", "PL-7"], [[1, "PL-7", 0, "SF-8", 3, "fire", 0.0]]],
	"l_small": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "PL-7", 1, "PT-3", 3, "fire", 0.0]]],
	"l_low": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-1", "PT-7", "WN-4", "PT-3", "WY-5", "HL-3"], [[0, "PL-7", 1, "PT-7", 3, "fire", 0.0]]],
	"l_wide": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "HL-1", "WN-4", "PT-3", "WY-5", "PT-1"], [[0, "PL-7", 1, "HL-1", 3, "fire", 0.0]]],
	"l_tall": [["PL-7", "PL-1", "PL-3", "HL-3", "PT-2", "WY-1"], ["PT-7", "PL-5", "WN-4", "PT-3", "WY-5", "PT-1"], [[0, "PL-7", 1, "PL-5", 3, "fire", 0.0]]],
	"l_boss": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "PL-7", 1, "boss", 3, "fire", 0.0]]],
	"r_small": [["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], ["PL-7", "PL-5", "PL-1", "HL-2", "PT-2", "WY-1"], [[1, "PL-7", 0, "PT-3", 3, "fire", 0.0]]],
	"r_wide": [["PT-7", "HL-1", "WN-4", "PT-3", "WY-5", "PT-1"], ["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], [[1, "PL-7", 0, "HL-1", 3, "fire", 0.0]]],
	"m_same": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 3, "fire", 0.0], [0, "SF-7", 1, "HL-3", 3, "bolt", 0.0]]],
	"m_two": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "WN-2", 3, "fire", 0.0], [0, "SF-7", 1, "HL-3", 3, "bolt", 0.0]]],
	"m_cross": [["PL-7", "PT-2", "PL-1", "HL-3", "PT-1", "WY-1"], ["SF-7", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "SF-7", 3, "fire", 0.0], [1, "SF-7", 0, "PL-7", 3, "bolt", 0.0]]],
	"m_after": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 3, "fire", 0.0], [0, "SF-7", 1, "HL-3", 3, "bolt", 0.3]]],
}
const F3 := ["PL-7", "PL-5", "SF-7"]
var app: Control
var out := ""
func _wait(s: float) -> void: await create_timer(s).timeout
func _t(ids: Array) -> Array:
	var o := []
	for i in 6: o.append({"id": ids[i], "level": 3.0 if ids[i] in F3 else 1.0, "row": float(i / 2), "lane": float(i % 2)})
	return o
func _img() -> Image:
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
func _snap(n: String) -> void: (await _img()).save_png("%s/%s.png" % [out, n])

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	out = A[0] + "/" + A[1]
	DirAccess.make_dir_recursive_absolute(out)
	var cs: Array = CASES[A[1]]
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	var own := _t(cs[0])
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": own[n]["id"], "level": own[n]["level"], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	var team_b: Variant = null if cs[1] is String else _t(cs[1])
	if team_b == null:
		for r in range(4, 19):
			app.P["round"] = float(r)
			var rb: Variant = RB.run_boss_at(app.P)
			if rb != null and not RB.is_dummy(rb["boss"]):
				print("INFO boss ", rb["boss"]["id"], " round ", r)
				team_b = {"boss": rb["boss"]["id"], "k": rb["k"]}
				break
	app.screen = "prep"
	app.render()
	await _wait(0.35)
	app.set_speed(1, false)
	# the enemy team is set here: app._on_fight() always takes a bot team
	var ps: Dictionary = app.player_side(own, [], 0.0)
	var fo: Dictionary = app.foe_units(team_b, 100.0, 12.0, [], 0.0)
	if ps.has("error") or fo.has("error"): print("INFO ERROR team ", ps.get("error"), " ", fo.get("error"))
	var res: Dictionary = app._sim(ps, fo, {})
	app._show_battle(app.show_result_of(own, team_b, res, [], 0.0, 100.0, 12.0, [], 0.0), app.view_map(team_b), "411q", [app._rn_battle([]), app._rn_battle([])], false, {"team": own, "boss": null})
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 400:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	view.advance(60.0)
	view.playing = false
	await _wait(0.45)
	app.battle.unpick()
	Engine.time_scale = 0.0
	var who := {} # "side id" -> uid
	for u in view.units.values():
		who["%d %s" % [int(u["side"]), u["id"]]] = u["uid"]
		if int(u["side"]) == 1 and cs[1] is String: who["1 boss"] = u["uid"]
	var fx: Node3D = AFX.new()
	fx.stage = app.stage
	fx.hold = true
	app.stage.add_child(fx)
	view.afx = fx
	for i in 6: await process_frame
	await _snap("before")
	# 411za: args <out> <case> <ms from the hit,…> <speed> <what>: one | n2 | n5 | n100 | crowd (4 attackers, one target) | row (each to its own)
	view._num(who.values()[0], 1.0, "hit")
	view.nums.clear()
	view.nums.hold = true
	var rate := float(A[3])
	fx.rate = rate
	view.nums.rate = rate
	var cam: Camera3D = fx.get_viewport().get_camera_3d()
	var worst := 0.0
	var old_ := 0.0
	for u9 in who.values():
		var v9: Dictionary = app.stage.unit("battle", u9)
		var bb: Rect2 = AFX.body(v9["spr"])
		var h9: Vector3 = v9["home"]
		var g9: float = cam.unproject_position((v9["shadow"] as Node3D).global_position).x
		var n9: float = cam.unproject_position(app.stage.to_global(h9 + AFX._to_cam() * 0.5 + Vector3.RIGHT * AFX.BUF.axis(fx, v9) + AFX._up() * bb.position.y)).x
		var o9: float = cam.unproject_position(app.stage.to_global(h9 + AFX._to_cam() * 0.5 + Vector3.RIGHT * bb.get_center().x + AFX._up() * bb.position.y)).x
		worst = maxf(worst, absf(n9 - g9))
		old_ = maxf(old_, absf(o9 - g9))
		print("INFO off %s old %.1f new %.1f px" % [v9["cid"], o9 - g9, n9 - g9])
	print("INFO worst old %.1f new %.1f" % [old_, worst])
	var L := []
	var R := []
	for k2 in who:
		if k2.begins_with("0"): L.append(who[k2])
		elif not (cs[1] is String) or k2 == "1 boss": R.append(who[k2])
	if cs[0][0] in ["PT-7", "HL-3"]: # the right side attacks
		var x := L
		L = R
		R = x
	var what: String = A[4]
	fx._n = 100
	var kinds := ["armor", "heal", "atkUp", "burnHitUp", "shockHitUp", "multiUp"]
	var plain := what in ["n1", "n5", "row", "runner", "refl", "refl5"]
	var B: Node = view
	var good := func(id: int, w: String) -> void: B._good({"k": "buff" if w.ends_with("Up") and w != "atkUp" else w, "what": w, "to": id, "amount": 8.0, "t": 0.0})
	if plain:
		for i in (6 if what == "row" else 1): fx.plain("battle", L[i], R[i % R.size()], {R[i % R.size()]: 5 if what in ["n5", "refl5"] else 1})
	if what.begins_with("refl"): fx.plain("battle", R[0], L[0], {L[0]: 5 if what == "refl5" else 1}, false, true)
	var was := -float(fx.LEAD) if plain else 0.0
	var done := false
	for ms in A[2].split(","):
		var h: float = float(ms) / 1000.0
		while h - was > 0.0001 or (not done and h >= 0.0):
			if not done and was >= -0.0001:
				done = true
				if what == "buf":
					for i in L.size(): good.call(L[i], kinds[i])
					for i in R.size(): good.call(R[i], kinds[(i + 1) % 6])
				if what == "shield":
					for id in L + R: good.call(id, "armor")
				if what == "heal":
					for id in L + R: good.call(id, "heal")
				if what.begins_with("k="): # one buff look on everybody, every colour
					for i in 6:
						good.call(L[i], ["atkUp", "burnHitUp", "shockHitUp", "multiUp", "hpUp"][i % 5])
						if i < R.size(): good.call(R[i], ["burnHitUp", "shockHitUp", "multiUp", "hpUp", "atkUp"][i % 5])
				if what == "new": # 411zg: cooldown left, cleanse right, then every colour
					for i in L.size(): B._good({"k": "cdPct", "to": L[i], "pct": 3.0, "t": 0.0})
					for i in R.size(): B._good({"k": "cleanse", "what": "pct", "to": R[i], "burn": 0.0, "shock": 0.0, "t": 0.0})
				if what == "ring": # rings on both sides, colour = the 6th argument
					for id in [L[0], L[2], L[4], R[0], R[2], R[4]]:
						view._tag_proc(view.units[id])
						var kp: PackedStringArray = str(view.units[id]["cell"].name).substr(1).split("_")
						if A.size() > 5: app.stage.tint(int(kp[0]), int(kp[1]), int(kp[2]), Color(A[5]))
				if what == "zu": # 411zu: left = cooldown beside its neighbours in colour; right = 3 rings "uses its skill", 3 shields
					var az := ["cdPct", "multiUp", "atkUp", "cdPct", "multiUp", "burnHitUp"]
					for i in L.size(): fx.buf("battle", L[i], AFX.BUF.WHAT[az[i]])
					for i in R.size():
						if i % 2 == 0: view._tag_proc(view.units[R[i]])
						else: fx.buf("battle", R[i], "shield")
				if what == "all7":
					var a7 := ["cdPct", "cleanse", "atkUp", "burnHitUp", "shockHitUp", "multiUp"]
					for i in L.size(): fx.buf("battle", L[i], AFX.BUF.WHAT[a7[i]])
					for i in R.size(): fx.buf("battle", R[i], AFX.BUF.WHAT[(["hpUp"] + a7)[i]])
				if what == "two":
					for i in L.size():
						good.call(L[i], kinds[i])
						good.call(L[i], kinds[(i + 1) % 6])
						good.call(L[i], kinds[(i + 2) % 6])
					for i in R.size():
						for w in ["armor", "armor", "armorHitUp"]: good.call(R[i], w)
				if what == "runner":
					good.call(L[0], "armor")
					good.call(L[0], "heal")
				if plain:
					for i in (6 if what == "row" else 1):
						fx.jerk("battle", R[i % R.size()], 1.0)
						view._num(R[i % R.size()], 12.0, "hit")
					if what.begins_with("refl"):
						fx.jerk("battle", L[0], -1.0)
						view._num(L[0], 5.0, "reflect")
			var st: float = clampf(h - was, 0.0, 0.016 * rate)
			fx.seek(st)
			view.nums.seek(st * minf(rate, 2.0) / rate)
			was += st
		print("INFO ", ms, " ms pictures ", fx.bufs.size(), " numbers ", view.nums.live.map(func(f: Dictionary) -> String: return f["n"].text + f["why"]))
		await _snap("a_" + ms)
	for z in 200:
		fx.seek(0.016 * rate)
		view.nums.seek(0.03)
	var on := 0
	for k3 in fx.cards:
		for c in fx.cards[k3]["all"]: on += 1 if c[0].visible else 0
	print("INFO end pictures ", fx.bufs.size(), " hits ", fx.hits.size(), " numbers ", view.nums.live.size(), " quads still on ", on, " pool ", fx.cards.keys().map(func(q: String) -> String: return "%s:%d" % [q, fx.cards[q]["all"].size()]))
	await _snap("after")
	print("DONE")
	quit()
