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
	load("res://scripts/ui/afx_swirl.gd").pick = 8
	var cs: Array = CASES[A[1]]
	AFX.look = int(A[3])
	AFX.violet_night = A[4] == "1"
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
	# form 3: every quad of the old code (411zz) against the new one, same seed, same moment
	var OLD: GDScript = load("res://out/attack_fx_411zzd.gd")
	var two := []
	for K in [OLD, AFX]:
		var x: Node3D = K.new()
		x.stage = app.stage
		x.hold = true
		app.stage.add_child(x)
		two.append(x)
	var n_q := 0
	var geo := 0
	var col := 0
	var num := 0
	var what := {}
	var early := 0
	for turn in 12:
		var cs_: Array = [["bolt", 1], ["bolt", 2], ["bolt", 3], ["fire", 1], ["fire", 2], ["fire", 3], ["tick", 0], ["tick", 1]][turn % 6]
		var was := geo + col + num
		for x in two:
			x.clear()
			if cs_[0] == "tick": x.tick("battle", who["1 HL-3"], "fire" if cs_[1] == 1 else "bolt")
			else: x.hit("battle", who["0 SF-7" if turn % 2 == 0 or cs_[0] == "bolt" else "0 PL-7"], who["1 HL-3"], cs_[1], true, cs_[0])
		for k_ in 80:
			var qs := []
			for x in two:
				x.seek(1.0 / 60.0)
				var all := []
				for key in x._q:
					for q in x._q[key]: all.append([str(key), q])
				qs.append(all)
			if cs_[0] == "bolt" and not two[1].live.is_empty() and float(two[1].live[-1]["t"]) - AFX.LEAD <= 0.02:
				early += absi(qs[0].size() - qs[1].size()) # the caster part, wanted
				continue
			if qs[0].size() != qs[1].size(): num += 1
			for j in mini(qs[0].size(), qs[1].size()):
				n_q += 1
				var a: Array = qs[0][j]
				var b: Array = qs[1][j]
				if a[0] != b[0]: geo += 1
				else:
					for p in 4:
						if not (a[1][p] as Vector3).is_equal_approx(b[1][p]):
							geo += 1
							break
				if not (a[1][4] as Color).is_equal_approx(b[1][4]): col += 1
		what["%s %d turn %d" % [cs_[0], cs_[1], turn]] = geo + col + num - was
	print("INFO caster quads gone ", early)
	print("INFO differences per kind ", what)
	print("INFO look ", AFX.look, " quads ", n_q, " moments with another number ", num, " other shape ", geo, " other colour ", col)
	print("DONE")
	quit()
