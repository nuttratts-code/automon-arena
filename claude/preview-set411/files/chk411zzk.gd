# set 411q: checks of fire form 3 (attack from the right, small / big targets, fire + lightning). args: <out> <case> <A|B picks a team> <ms,ms,…>
# per moment: the picture as it is (a_) and without the cards in FRONT of the creatures (b_); before the strike: one picture per creature with it hidden = its mask
extends SceneTree
const AFX := preload("res://scripts/ui/attack_fx.gd")
const RB := preload("res://scripts/runboss.gd")
# own team, foe team ("boss" = a boss round), then the strikes [from side, id, to side, id, form, kind, start s]
const CASES := {
	"n5": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 36, "num:burn", 0.0], [0, "SF-7", 1, "WN-2", 999, "num:hit", 0.0], [0, "SF-7", 1, "WN-2", 12, "num:hit", 0.0], [0, "SF-7", 1, "HL-3", 999, "num:hit", 0.0], [0, "SF-7", 1, "HL-3", 36, "num:burn", 0.0], [0, "SF-7", 1, "HL-3", 20, "num:+armor", 0.0], [0, "SF-7", 1, "PL-1", 8, "num:+heal", 0.0], [0, "SF-7", 1, "PL-1", 36, "num:burn", 0.0], [0, "SF-7", 1, "PL-1", 999, "num:hit", 0.0], [0, "SF-7", 1, "PL-1", 13, "num:+heal", 0.0], [0, "SF-7", 1, "PT-4", 999, "num:hit", 0.0], [0, "SF-7", 1, "PL-5", 999, "num:hit", 0.0], [0, "SF-7", 1, "PL-5", 999, "num:hit", 0.0], [0, "SF-7", 1, "PL-5", 5, "num:shock", 0.0], [0, "SF-7", 1, "WY-5", 7, "num:hit", 0.0], [0, "SF-7", 1, "WY-5", 999, "num:hit", 0.0]]],
	"n4": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 128, "num:hit", 0.0], [0, "SF-7", 1, "WN-2", 36, "num:burn", 0.0], [0, "SF-7", 1, "WN-2", 12, "num:shock", 0.0], [0, "SF-7", 1, "WN-2", 20, "num:+armor", 0.0], [0, "SF-7", 1, "HL-3", 128, "num:hit", 0.0], [0, "SF-7", 1, "HL-3", 36, "num:burn", 0.0], [0, "SF-7", 1, "PL-1", 45, "num:hit", 0.0], [0, "SF-7", 1, "PL-1", 4, "num:+atkUp", 0.0], [0, "SF-7", 1, "PL-1", 30, "num:+hpUp", 0.0], [0, "SF-7", 1, "PT-4", 240, "num:hit", 0.0], [0, "SF-7", 1, "PT-4", 16, "num:burn", 0.0], [0, "SF-7", 1, "PL-5", 99, "num:hit", 0.0], [0, "SF-7", 1, "PL-5", 40, "num:+revive", 0.0], [0, "SF-7", 1, "WY-5", 128, "num:hit", 0.0], [0, "SF-7", 1, "WY-5", 12, "num:shock", 0.0], [0, "SF-7", 1, "WY-5", 6, "num:+healHitUp", 0.0]]],
	"flame": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 1, "healup", 0.0], [0, "SF-7", 1, "HL-3", 6, "num:+healHitUp", 0.3], [0, "SF-7", 1, "PL-1", 1, "hpbuf", 0.0], [0, "SF-7", 1, "PL-1", 30, "num:+hpUp", 0.3], [0, "SF-7", 1, "PL-5", 1, "heal", 0.0], [0, "SF-7", 1, "PL-5", 8, "num:+heal", 0.3]]],
	"hit": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "WN-2", 1, "plain", 0.0], [0, "SF-7", 1, "HL-3", 1, "plain", 0.0], [0, "PL-1", 1, "PL-1", 1, "plain", 0.0], [0, "HL-3", 1, "PT-4", 1, "plain", 0.0], [0, "PT-2", 1, "PL-5", 1, "plain", 0.0], [0, "WY-1", 1, "WY-5", 1, "plain", 0.0], [0, "PL-7", 1, "WN-2", 12, "num:hit", 0.0], [0, "SF-7", 1, "HL-3", 12, "num:hit", 0.0], [0, "PL-1", 1, "PL-1", 12, "num:hit", 0.0], [0, "HL-3", 1, "PT-4", 12, "num:hit", 0.0], [0, "PT-2", 1, "PL-5", 12, "num:hit", 0.0], [0, "WY-1", 1, "WY-5", 12, "num:hit", 0.0]]],
	"hit_s": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-7", 1, "plain", 0.0], [0, "PL-5", 1, "PT-3", 1, "plain", 0.0], [0, "PL-1", 1, "WN-4", 1, "plain", 0.0], [0, "HL-3", 1, "PT-1", 1, "plain", 0.0], [0, "PT-2", 1, "WY-5", 1, "plain", 0.0], [0, "WY-1", 1, "HL-3", 1, "plain", 0.0], [0, "SF-7", 1, "PT-7", 12, "num:hit", 0.0], [0, "PL-5", 1, "PT-3", 12, "num:hit", 0.0], [0, "PL-1", 1, "WN-4", 12, "num:hit", 0.0], [0, "HL-3", 1, "PT-1", 12, "num:hit", 0.0], [0, "PT-2", 1, "WY-5", 12, "num:hit", 0.0], [0, "WY-1", 1, "HL-3", 12, "num:hit", 0.0]]],
	"n1": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 12, "num:hit", 0.0], [0, "SF-7", 1, "HL-3", 3, "num:burn", 0.0], [0, "SF-7", 1, "PL-1", 5, "num:shock", 0.0], [0, "SF-7", 1, "PT-4", 20, "num:+armor", 0.0], [0, "SF-7", 1, "PL-5", 8, "num:+heal", 0.0], [0, "SF-7", 1, "WY-5", 30, "num:+hpUp", 0.0]]],
	"n2": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 4, "num:+atkUp", 0.0], [0, "SF-7", 1, "HL-3", 3, "num:+burnHitUp", 0.0], [0, "SF-7", 1, "PL-1", 5, "num:+shockHitUp", 0.0], [0, "SF-7", 1, "PT-4", 2, "num:+armorHitUp", 0.0], [0, "SF-7", 1, "PL-5", 6, "num:+healHitUp", 0.0], [0, "SF-7", 1, "WY-5", 1, "num:+multiUp", 0.0]]],
	"n3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 12, "num:hit", 0.0], [0, "SF-7", 1, "WN-2", 5, "num:shock", 0.0], [0, "SF-7", 1, "HL-3", 128, "num:hit", 0.0], [0, "SF-7", 1, "HL-3", 36, "num:burn", 0.0], [0, "SF-7", 1, "PL-1", 3, "num:burn", 0.0], [0, "SF-7", 1, "PT-4", 7, "num:hit", 0.0], [0, "SF-7", 1, "PT-4", 20, "num:+armor", 0.0], [0, "SF-7", 1, "PL-5", 9, "num:reflect", 0.0], [0, "SF-7", 1, "WY-5", 45, "num:hit", 0.0], [0, "SF-7", 1, "WY-5", 12, "num:shock", 0.0]]],
	"hit3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "HL-3", 1, "HL-3", 3, "plain", 0.0]]],
	"hitr": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[1, "HL-3", 0, "HL-3", 1, "plain", 0.0], [1, "WN-2", 0, "PL-7", 1, "plain", 0.0]]],
	"hit_o": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 1, "plain", 0.0]]],
	"v1": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 1, "bolt", 0.0]]],
	"v2": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 2, "bolt", 0.0]]],
	"v3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "HL-3", 3, "bolt", 0.0]]],
	"f1": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 1, "fire", 0.0]]],
	"f2": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 2, "fire", 0.0]]],
	"f3": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "PL-7", 1, "HL-3", 3, "fire", 0.0]]],
	"tickbolt": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 1, "tickbolt", 0.0], [0, "SF-7", 1, "HL-3", 1, "tickbolt", 0.0], [0, "SF-7", 1, "PL-1", 1, "tickbolt", 0.0], [0, "SF-7", 1, "PT-4", 1, "tickbolt", 0.0], [0, "SF-7", 1, "PL-5", 1, "tickbolt", 0.0], [0, "SF-7", 1, "WY-5", 1, "tickbolt", 0.0]]],
	"tickbolt_s": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-7", 1, "tickbolt", 0.0], [0, "SF-7", 1, "PT-3", 1, "tickbolt", 0.0], [0, "SF-7", 1, "WN-4", 1, "tickbolt", 0.0], [0, "SF-7", 1, "PT-1", 1, "tickbolt", 0.0], [0, "SF-7", 1, "WY-5", 1, "tickbolt", 0.0], [0, "SF-7", 1, "HL-3", 1, "tickbolt", 0.0]]],
	"tickbolt_o": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 1, "tickbolt", 0.0]]],
	"tickfire": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 1, "tickfire", 0.0], [0, "SF-7", 1, "HL-3", 1, "tickfire", 0.0], [0, "SF-7", 1, "PL-1", 1, "tickfire", 0.0], [0, "SF-7", 1, "PT-4", 1, "tickfire", 0.0], [0, "SF-7", 1, "PL-5", 1, "tickfire", 0.0], [0, "SF-7", 1, "WY-5", 1, "tickfire", 0.0]]],
	"tickfire_s": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-7", 1, "tickfire", 0.0], [0, "SF-7", 1, "PT-3", 1, "tickfire", 0.0], [0, "SF-7", 1, "WN-4", 1, "tickfire", 0.0], [0, "SF-7", 1, "PT-1", 1, "tickfire", 0.0], [0, "SF-7", 1, "WY-5", 1, "tickfire", 0.0], [0, "SF-7", 1, "HL-3", 1, "tickfire", 0.0]]],
	"tickfire_o": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 1, "tickfire", 0.0]]],
	"heal": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 1, "heal", 0.0], [0, "SF-7", 1, "HL-3", 1, "heal", 0.0], [0, "SF-7", 1, "PL-1", 1, "heal", 0.0], [0, "SF-7", 1, "PT-4", 1, "heal", 0.0], [0, "SF-7", 1, "PL-5", 1, "heal", 0.0], [0, "SF-7", 1, "WY-5", 1, "heal", 0.0]]],
	"heal_s": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-7", 1, "heal", 0.0], [0, "SF-7", 1, "PT-3", 1, "heal", 0.0], [0, "SF-7", 1, "WN-4", 1, "heal", 0.0], [0, "SF-7", 1, "PT-1", 1, "heal", 0.0], [0, "SF-7", 1, "WY-5", 1, "heal", 0.0], [0, "SF-7", 1, "HL-3", 1, "heal", 0.0]]],
	"heal_o": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 1, "heal", 0.0]]],
	"clean": [["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], [[0, "SF-7", 1, "WN-2", 1, "clean", 0.0], [0, "SF-7", 1, "HL-3", 1, "clean", 0.0], [0, "SF-7", 1, "PL-1", 1, "clean", 0.0], [0, "SF-7", 1, "PT-4", 1, "clean", 0.0], [0, "SF-7", 1, "PL-5", 1, "clean", 0.0], [0, "SF-7", 1, "WY-5", 1, "clean", 0.0]]],
	"clean_s": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], [[0, "SF-7", 1, "PT-7", 1, "clean", 0.0], [0, "SF-7", 1, "PT-3", 1, "clean", 0.0], [0, "SF-7", 1, "WN-4", 1, "clean", 0.0], [0, "SF-7", 1, "PT-1", 1, "clean", 0.0], [0, "SF-7", 1, "WY-5", 1, "clean", 0.0], [0, "SF-7", 1, "HL-3", 1, "clean", 0.0]]],
	"clean_o": [["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], "boss", [[0, "SF-7", 1, "boss", 1, "clean", 0.0]]],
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
	load("res://scripts/ui/afx_swirl.gd").pick = 8 # the fire as in the game page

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
	var nums: Control = load("res://scripts/ui/dmg_num.gd").new()
	nums.stage = app.stage
	nums.hold = true
	view.add_child(nums)
	var nt := 0.0
	var todo: Array = cs[2].duplicate()
	var was := -float(AFX.LEAD3)
	for ms in A[2].split(","):
		var h := float(ms) / 1000.0
		while not todo.is_empty() and float(todo[0][6]) - ((0.0 if not "plain" in [todo[0][5]] else AFX.LEAD) if (str(todo[0][5]).begins_with("num") or todo[0][5] in ["tickbolt", "tickfire", "healup", "hpbuf", "heal", "clean", "plain"]) else AFX.lead(todo[0][4], todo[0][5])) <= h:
			var e: Array = todo.pop_front()
			var at: float = float(e[6]) - ((AFX.LEAD if e[5] == "plain" else 0.0) if (str(e[5]).begins_with("num") or e[5] in ["tickbolt", "tickfire", "healup", "hpbuf", "heal", "clean", "plain"]) else AFX.lead(e[4], e[5]))
			if at > was:
				fx.seek(at - was)
				was = at
			if str(e[5]).begins_with("num"):
				nums.pop("battle", who["%d %s" % [e[2], e[3]]], str(e[4]), str(e[5]).substr(4), int(e[4]) > 900)
				continue
			if e[5] in ["heal", "clean", "healup", "hpbuf"]: fx.buf("battle", who["%d %s" % [e[2], e[3]]], e[5])
			elif e[5] == "plain": fx.plain("battle", who["%d %s" % [e[0], e[1]]], who["%d %s" % [e[2], e[3]]], {who["%d %s" % [e[2], e[3]]]: e[4]})
			else: fx.hit("battle", who["%d %s" % [e[0], e[1]]], who["%d %s" % [e[2], e[3]]], e[4], true, e[5])
			if e == cs[2][0] and not str(e[5]).begins_with("num") and not e[5] in ["plain", "tickbolt", "tickfire", "healup", "hpbuf", "heal", "clean"]:
				var f: Dictionary = fx.live[-1]
				print("INFO ", A[1], " target ", app.stage.groups["battle"][f["to"]]["spr"].name, " tall ", snappedf(f["tall"], 0.01), " wide ", snappedf(f["wide"], 0.01), " run ", f["run"]["to"] if f["run"] != null else null, " lv ", f["lv"])
		fx.seek(h - was)
		nums.seek(h - nt)
		nt = h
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
