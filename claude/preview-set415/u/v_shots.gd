extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415u part 4: stills of the samples, env ALT = flags of v_alt.py ("" = as it is today). args: <out> <put|B2>
var A := OS.get_cmdline_user_args()
const AT := [2, 5, 11, 18, 26, 31, 34, 44, 60, 90, 180, 260]
func _process(_d: float) -> bool: return false

func _at(id: int) -> Vector2:
	return view.get_viewport().get_final_transform() * view.get_viewport().get_camera_3d().unproject_position(view.stage.unit("battle", id)["spr"].global_position)

func _film(ids: Dictionary, last: int) -> void:
	var i := 0
	while i <= last:
		await RenderingServer.frame_post_draw
		if i in AT:
			var im: Image = root.get_texture().get_image()
			for n in ids:
				var p: Vector2 = _at(ids[n])
				im.get_region(Rect2i(int(p.x) - 130, int(p.y) - 150, 260, 260)).save_png("%s/%s_%03d.png" % [A[0], n, i])
			if i in [11, 60]: im.save_png("%s/whole_%03d.png" % [A[0], i])
		i += 1
		await process_frame

func _initialize() -> void:
	for f in ["afx_buf.gd", "attack_fx.gd", "battle_view.gd", "battle_team.gd"]:
		var g := GDScript.new()
		g.source_code = FileAccess.get_file_as_string("D:/GitHub/automon-scratch/s415u/alt/" + f)
		g.take_over_path("res://scripts/ui/" + f)
		if g.reload() != OK: print("FAIL ", f)
	await _boot(A[0])
	app.set_speed(1, false)
	if A[1] == "put":
		var res := _sim(_team(["PT-1", "WY-1", "HL-1", "PL-1", "WN-1", "HL-2"], [2, 2, 2, 2, 2, 2]), _team(["PT-1", "WY-1", "SF-1", "PL-1", "WN-1", "HL-1"], [2, 2, 2, 2, 2, 2]), {"seed": 77.0})
		app._show_battle(res, app.cm, "x", [], true)
		while not view.playing: await process_frame
		view.playing = false
		view._fx_make()
		view.afx.rate = 1.0
		for i in 40: await process_frame
		var own: Dictionary = view.units[3]
		var foe: Dictionary = view.units.values().filter(func(q): return int(q["side"]) == 1)[1]
		print("INFO ", own["id"], " ", foe["id"], " ", own.get("stat"))
		for q in [[own, "hitAmp"], [foe, "dmgTaken"]]:
			var st: Dictionary = (q[0]["stat"] as Dictionary).duplicate() if q[0].get("stat") is Dictionary else {}
			st[q[1]] = 20.0
			q[0]["stat"] = st
		view.apply({"k": "atkUp", "t": 0.0, "to": own["uid"], "amount": 5.0})
		view.apply({"k": "buff", "what": "cdSlowPct", "t": 0.0, "to": foe["uid"], "amount": 20.0})
		await _film({"own": int(own["uid"]), "foe": int(foe["uid"])}, 60)
	else:
		var b: Dictionary = RB9.run_boss_by_id("B2")
		var cm: Dictionary = app.cm.duplicate()
		cm["B2"] = RB9.run_boss_char(b, 1.0)
		var tm := _team(["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"], [1, 1, 1, 1, 1, 1])
		for u in tm:
			u["maxHp"] = float(u["maxHp"]) * 60.0
			u["atk"] = float(u["atk"]) * 2.0
		var res := _sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0})
		var e: Dictionary = (res["events"] as Array).filter(func(q): return q["k"] == "buff" and str(q.get("what")) == "silence" and float(q["t"]) > 0.0)[0]
		app._show_battle(res, cm, "x", [], true)
		while not view.playing: await process_frame
		app.set_speed(16, false)
		while view.clock < float(e["t"]) - 1500.0: await process_frame
		app.set_speed(1, false)
		while view.clock < float(e["t"]): await process_frame
		await _film({"b2": int(e["to"])}, 260)
	print("DONE")
	quit()
