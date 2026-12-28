extends "D:/GitHub/automon-arena/claude/preview-set415/k/p_live.gd"
# set 415p: whole-window pictures of the new effects, ours (side 0) and the foe's (side 1). args: <out> <speed> <part> <of> [only these ids]
# x16 up to 1.3 s before the moment, then the speed asked for. Names: <case>_<side>_x<speed>_<ms from the event>.png
const CASES := [["WY-4", "dmg", "skill"], ["PL-4", "burn", ""], ["PL-6", "burn", ""], ["SF-2", "shock", ""], ["HL-5", "burn", ""], ["SF-6", "shock", ""], ["WY-2", "dmg", "skill"],
	["WN-7", "maxhp", ""], ["SF-8", "steal", ""], ["WY-7", "buff", "cdSlowPct"]] # these three still have no picture
const AT := [-120, 0, 60, 130, 200, 280, 380, 520]

func _initialize() -> void:
	var A := OS.get_cmdline_user_args()
	await _boot(A[0])
	var n := -1
	for c in CASES:
		if A.size() > 4 and not c[0] in A[4].split(","): continue
		for side in 2:
			n += 1
			if n % int(A[3]) != int(A[2]): continue
			await _case(A[0], c, side, int(A[1]))
	print("DONE")
	quit()

func _case(out: String, c: Array, side: int, speed: int) -> void:
	var mine := _team([c[0], "HL-1", "PT-1", "WY-1", "HL-7", "PT-4"] if c[0] != "SF-6" else ["HL-1", "PT-1", c[0], "WY-1", "HL-7", "PT-4"], [2, 2, 2, 2, 2, 2])
	var foe := _team(["HL-1", "WY-5", "PT-1", "WY-6", "HL-4", "PT-4"], [2, 2, 2, 2, 2, 2])
	for u in mine + foe: u["maxHp"] = float(u["maxHp"]) * 2.0 # nobody falls too early
	var res := _sim(mine if side == 0 else foe, foe if side == 0 else mine, {"seed": 77.0})
	var who := -1
	for u in res["events"][0]["units"]:
		if u["id"] == c[0] and int(u["side"]) == side: who = int(u["uid"])
	var hit := {}
	var ev: Variant = null
	for e in res["events"]:
		if e["k"] == "set" and int(e["who"]) == who and e.get("target") != null: hit[int(e["t"])] = int(e["target"])
	for e in res["events"]:
		if e["k"] != c[1] or e.get("from") == null or int(e["from"]) != who or (c[2] != "" and e.get("why", e.get("what")) != c[2]): continue
		if c[1] in ["burn", "shock", "dmg"] and int(hit.get(int(e["t"]), -1)) == int(e["to"]): continue
		if float(e["t"]) < 1500.0 and c[0] not in ["SF-6", "WN-7"]: continue
		ev = e
		break
	if ev == null:
		print("FAIL no event ", c, " side ", side)
		return
	var t := float(ev["t"])
	app.set_speed(16 if t > 1400.0 else speed, false)
	app._show_battle(res, app.cm, "x", [], true)
	var k := 0
	while not view.playing and k < 600:
		await process_frame
		k += 1
	var i := 0
	var ff := t > 1400.0
	while i < AT.size() and not view.is_ended:
		await process_frame
		if ff and view.clock >= t - 1300.0:
			ff = false
			app.set_speed(speed, false)
		if view.clock >= t + float(AT[i]) * (1.0 if speed == 1 else 1.0):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s_%d_x%d_%d.png" % [out, c[0], side, speed, i])
			i += 1
	var a: Vector2 = view.stage.on_screen(view.stage.unit("battle", who)["spr"].global_position)
	var to: Vector2 = view.stage.on_screen(view.stage.unit("battle", int(ev["to"]))["spr"].global_position)
	print("INFO ", c[0], " side ", side, " t ", t, " from ", a.round(), " to ", to.round(), " amount ", ev["amount"])
	view.skip()
	await process_frame
