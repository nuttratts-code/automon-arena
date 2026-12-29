# set 407l: field shots of the built sample. args: <out dir> <case,case..>
extends SceneTree
const TH := preload("res://scripts/ui/theme.gd")
var out := ""
var app: Control
var view: Node
var tm: Control

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var ar := OS.get_cmdline_user_args()
	out = ar[0]
	DirAccess.make_dir_recursive_absolute(out)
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
	app.set_speed(1, false)
	app._on_fight()
	await create_timer(1.5).timeout
	view = app.battle.view
	view.advance(3000.0)
	view.playing = false
	await create_timer(0.6).timeout
	tm = app.battle._team
	app.battle.unpick()
	for k in ar[1].split(","):
		_case(k)
		await create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [out, k])
		print("INFO ", k, " fps ", Performance.get_monitor(Performance.TIME_FPS), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	print("DONE")
	quit()

func _put(v: Dictionary, c: Dictionary) -> void:
	for k in ["armor", "burn", "shock"]: v[k] = float(c.get(k, 0.0))
	if v.get("stat") is Dictionary:
		for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: v["stat"][bk[0]] = 0.0
		for k in c.get("stat", {}): v["stat"][k] = c["stat"][k]
	if c.has("down"): v["down"] = true; v["hp"] = 0.0
	else: v["down"] = false; v["hp"] = maxf(float(v["hp"]), 0.4 * float(v["maxHp"]))
	v["stunL"] = float(c.get("stun", 0.0))
	v["stunT"] = float(view.clock) - float(c.get("stun", 0.0)) * 0.35
	view.stage.set_down("battle", int(v["uid"]), v["down"])

func _case(k: String) -> void:
	var full4 := {"hitAmp": 20.0, "burnAmp": 15.0, "cdAmp": 10.0, "burnTaken": 25.0}
	var all13 := {}
	for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: all13[bk[0]] = 25.0
	match k:
		"mock":   # the owner's round 12 picture
			var cases := {0: {"armor": 1250.0, "burn": 120.0, "shock": 48.0, "stat": full4}, 1: {"armor": 42.0, "shock": 12.0, "stat": {"healAmp": 20.0}},
				2: {"burn": 18.0, "stat": {"healAmp": 20.0}}, 3: {"burn": 36.0, "shock": 8.0, "stat": {"dmgTaken": 15.0, "armorAmp": 20.0}},
				4: {"armor": 70.0, "burn": 120.0, "shock": 48.0, "stat": full4}, 5: {"down": true},
				6: {"burn": 18.0, "stat": {"healAmp": 20.0}}, 7: {}, 8: {"armor": 125.0, "shock": 8.0, "stat": {"dmgTaken": 15.0, "armorAmp": 20.0}},
				9: {"burn": 36.0, "stat": {"hitAmp": 20.0}}, 10: {"armor": 1250.0, "burn": 120.0, "shock": 48.0, "stat": full4}, 11: {"armor": 42.0}}
			for v in view.units.values(): _put(v, cases[int(v["uid"])])
		"none":
			for v in view.units.values(): _put(v, {})
		"real", "over":   # the highest of a real run (maxscan407) / far above it: all states, all 6 stat tags on all 12 units
			var hi := k == "over"
			for v in view.units.values():
				_put(v, {"armor": 999999.0 if hi else 1250.0, "burn": 999999.0 if hi else 32.0, "shock": 999999.0 if hi else 13419.0, "stat": all13, "stun": 4000.0})
				v["stat"].merge({"atk": 999999.0 if hi else 1801.0, "multi": 99.0 if hi else 7.0, "burnHit": 999999.0 if hi else 32.0, "shockHit": 999999.0 if hi else 13268.0,
					"armorHit": 999999.0 if hi else 60.0, "healHit": 999999.0 if hi else 20.0, "cd": 99000.0 if hi else 3420.0}, true)
