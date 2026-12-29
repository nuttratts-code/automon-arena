# set 411q: checks of fire form 3 (attack from the right, small / big targets, fire + lightning). args: <out> <case> <A|B picks a team> <ms,ms,…>
# per moment: the picture as it is (a_) and without the cards in FRONT of the creatures (b_); before the strike: one picture per creature with it hidden = its mask
extends SceneTree
const AFX := preload("res://scripts/ui/attack_fx.gd")
const RB := preload("res://scripts/runboss.gd")
# own team, foe team ("boss" = a boss round), then the strikes [from side, id, to side, id, form, kind, start s]
const CASES := {
	"v1": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 1, "bolt", 0.0]]],
	"v2": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 2, "bolt", 0.0]]],
	"v3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 3, "bolt", 0.0]]],
	"vt": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 1, "tick", 0.0]]],
	"vs1": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-3", 1, "bolt", 0.0]]],
	"vr1": [["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], ["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], [[1, "SF-7", 0, "PT-3", 1, "bolt", 0.0]]],
	"vo1": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 1, "bolt", 0.0]]],
	"vs2": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-3", 2, "bolt", 0.0]]],
	"vr2": [["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], ["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], [[1, "SF-7", 0, "PT-3", 2, "bolt", 0.0]]],
	"vo2": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 2, "bolt", 0.0]]],
	"vs3": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-3", 3, "bolt", 0.0]]],
	"vr3": [["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], ["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], [[1, "SF-7", 0, "PT-3", 3, "bolt", 0.0]]],
	"vo3": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 3, "bolt", 0.0]]],
	"vm": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 2, "bolt", 0.0], [0, "PL-7", 1, "WN-2", 2, "fire", 0.0]]],
	"vx": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 1, "bolt", 0.0], [0, "SF-7", 1, "PL-1", 1, "bolt", 0.0], [0, "SF-7", 1, "WY-5", 1, "bolt", 0.0]]],
	"t_two": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "WN-2", 3, "fire", 0.0], [0, "PL-5", 1, "HL-3", 3, "fire", 0.0]]],
	"t_same": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 3, "fire", 0.0], [0, "PL-5", 1, "HL-3", 3, "fire", 0.1]]],
	"t_cross": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["HL-3", "PT-2", "WY-1", "PL-7", "SF-1", "SF-8"], [[0, "PL-7", 1, "HL-3", 3, "fire", 0.0], [1, "PL-7", 0, "HL-3", 3, "fire", 0.0]]],
	"s1": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "PL-7", 1, "PT-3", 1, "fire", 0.0]]],
	"o1": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "PL-7", 1, "boss", 1, "fire", 0.0]]],
	"r1": [["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], ["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], [[1, "PL-7", 0, "PT-3", 1, "fire", 0.0]]],
	"s2": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "PL-7", 1, "PT-3", 2, "fire", 0.0]]],
	"o2": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "PL-7", 1, "boss", 2, "fire", 0.0]]],
	"r2": [["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], ["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], [[1, "PL-7", 0, "PT-3", 2, "fire", 0.0]]],
	"f1": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 1, "fire", 0.0]]],
	"f2": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 2, "fire", 0.0]]],
	"f3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 3, "fire", 0.0]]],
	"b3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 3, "bolt", 0.0]]],
	"b2": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 2, "bolt", 0.0]]],
	"p1": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "HL-3", 1, "HL-3", 1, "plain", 0.0]]],
	"p3r": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[1, "HL-3", 0, "HL-3", 3, "plain", 0.0]]],
	"two12": [["PL-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-1", 1, "WN-2", 1, "fire", 0.0], [0, "PL-5", 1, "HL-3", 2, "fire", 0.0]]],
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
	AFX.BOLT.lines = int(A[3])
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
	for u in []: # no masks for the stills
		if u == "1 boss" or not app.stage.groups["battle"].has(who[u]): continue
		var s: Sprite3D = app.stage.groups["battle"][who[u]]["spr"]
		s.visible = false
		await _snap("mask_" + u.replace(" ", "_"))
		s.visible = true
	var none := StandardMaterial3D.new()
	none.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	none.albedo_color = Color(0, 0, 0, 0)
	var todo: Array = cs[2].duplicate()
	var was := -float(AFX.LEAD3)
	for ms in A[2].split(","):
		var h := float(ms) / 1000.0
		while not todo.is_empty() and float(todo[0][6]) - (AFX.LEAD if todo[0][5] in ["tick", "plain"] else AFX.lead(todo[0][4], todo[0][5])) <= h:
			var e: Array = todo.pop_front()
			var at: float = float(e[6]) - (AFX.LEAD if e[5] in ["tick", "plain"] else AFX.lead(e[4], e[5]))
			if at > was:
				fx.seek(at - was)
				was = at
			if e[5] == "tick": fx.tick("battle", who["%d %s" % [e[2], e[3]]], "bolt")
			elif e[5] == "plain": fx.plain("battle", who["%d %s" % [e[0], e[1]]], who["%d %s" % [e[2], e[3]]], {who["%d %s" % [e[2], e[3]]]: e[4]})
			else: fx.hit("battle", who["%d %s" % [e[0], e[1]]], who["%d %s" % [e[2], e[3]]], e[4], true, e[5])
			if e == cs[2][0] and not e[5] in ["plain", "tick"]:
				var f: Dictionary = fx.live[-1]
				print("INFO ", A[1], " target ", app.stage.groups["battle"][f["to"]]["spr"].name, " tall ", snappedf(f["tall"], 0.01), " wide ", snappedf(f["wide"], 0.01), " run ", f["run"]["to"] if f["run"] != null else null, " lv ", f["lv"])
		fx.seek(h - was)
		was = h
		await _snap("a_" + ms)
		var hid := []
		var keep: Node = fx.get_node_or_null("Look7")
		if keep != null:
			for m in keep.get_children():
				if not m.visible: continue
				for i in m.mesh.get_surface_count():
					if m.mesh.surface_get_material(i) == fx._mats["xf8"]:
						m.set_surface_override_material(i, none)
						hid.append([m, i])
		for x in hid: x[0].set_surface_override_material(x[1], null)
	fx.seek(3.0)
	await _snap("after")
	print("INFO ", A[1], " left over: live ", fx.live.size(), " after ", fx.after.size(), " night ", fx._night.visible)
	print("DONE")
	quit()
