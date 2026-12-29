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
	# 411w: everybody hurt at once through the fight's own event code, one foe with the shield taking all of it
	view._num(who.values()[0], 1.0, "hit")
	view.nums.clear()
	view.nums.hold = true
	var spr := func(id: Variant) -> Sprite3D: return app.stage.unit("battle", id)["spr"]
	var off := func() -> Array:
		var o := []
		for u in who: o.append(int(spr.call(who[u]).offset.x))
		return o
	var keys := who.keys()
	print("INFO who ", keys)
	print("INFO pixel size ", keys.map(func(u: Variant) -> float: return snappedf(spr.call(who[u]).pixel_size, 0.0001)), " x ", keys.map(func(u: Variant) -> float: return snappedf(app.stage.unit("battle", who[u])["home"].x, 0.1)))
	print("INFO rest ", off.call())
	var shield: Variant = null
	for u in who:
		var why: String = ["hit", "shock", "burn", "reflect", "storm"][keys.find(u) % 5]
		var full: bool = str(u).begins_with("1 ") and shield == null and cs[1] is Array
		if full: shield = u
		view.apply({"t": 60.0, "k": "dmg", "to": who[u], "amount": 9.0, "absorbed": 9.0 if full else 2.0, "why": why})
	print("INFO shield takes all: ", shield, " jerks ", fx.jerks.size(), " of ", who.size())
	var was := 0.0
	for ms in A[2].split(","):
		var h := float(ms) / 1000.0
		fx.seek(h - was)
		view.nums.seek(h - was)
		was = h
		print("INFO ", ms, " ms ", off.call())
		await _snap("a_" + ms)
	fx.seek(3.0)
	view.nums.seek(3.0)
	print("INFO rest after ", off.call(), " jerks ", fx.jerks.size())
	await _snap("after")
	# one shake at 60 pictures/s, at x1 x2 x4
	for r in [1.0, 2.0, 4.0]:
		fx.rate = r
		var u0: Variant = who.values()[0]
		fx.jerk("battle", u0, -1.0)
		var row := []
		for i in 36:
			fx.seek(r / 60.0)
			row.append(int(spr.call(u0).offset.x))
		print("INFO x", r, " ", row)
	fx.rate = 1.0
	# traps: a strike that starts while its target jerks · a jerk in the strike's tail · hurt again half way · one that falls · clear() half way
	var a: Variant = null
	var b: Variant = null
	for u in who:
		if str(u).begins_with("0 ") and a == null: a = who[u]
		if str(u).begins_with("1 "): b = who[u]
	fx.jerk("battle", b, 1.0)
	fx.seek(0.04)
	print("INFO trap start, jerk ", spr.call(b).offset.x)
	fx.hit("battle", a, b, 3, true, "bolt")
	fx.hit("battle", a, b, 3, true, "fire")
	fx.seek(AFX.LEAD)
	fx.jerk("battle", b, 1.0)
	print("INFO at the strike: jerks ", fx.jerks.size(), " (want 1)")
	fx.seek(0.45)
	fx.jerk("battle", b, 1.0)
	fx.seek(0.04)
	print("INFO in the tail: jerks ", fx.jerks.size(), " offset ", spr.call(b).offset.x)
	fx.seek(0.10)
	fx.jerk("battle", b, 1.0)
	fx.seek(0.03)
	print("INFO again half way ", spr.call(b).offset.x)
	fx.seek(4.0)
	print("INFO rest ", off.call())
	fx.jerk("battle", b, 1.0)
	fx.seek(0.04)
	app.stage.set_down("battle", b, true)
	fx.seek(0.01)
	print("INFO fallen: ", spr.call(b).offset.x, " jerks ", fx.jerks.size())
	app.stage.set_down("battle", b, false)
	fx.jerk("battle", b, 1.0)
	fx.seek(0.04)
	fx.clear()
	print("INFO clear: ", spr.call(b).offset.x)
	print("DONE")
	quit()
