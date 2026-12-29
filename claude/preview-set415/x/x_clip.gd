extends "D:/GitHub/automon-arena/claude/preview-set415/t/t_clip.gd"
# set 415x: frames for the video, 60 per second, x1, and where the creature to look at stands. args: <out> <fire|bolt|burn|shock|fall|buff|amp|slow|cut|B2|B4|B5>
const FOES := ["WY-7", "PT-4", "WY-1", "PL-3", "HL-3", "WN-1"]
const PLS := ["PL-7", "PL-1", "PL-3", "PL-4", "PL-5", "PL-2"]
const SIX := ["PT-1", "WY-1", "SF-1", "PL-1", "WN-1", "HL-1"]

func _plain(ours: Array, foes: Array, lv := 2) -> Dictionary:
	var l := [lv, lv, lv, lv, lv, lv]
	return _sim(_team(ours, l), _team(foes, l), {"seed": 77.0})

func _focus(uid: int) -> void: # the middle of its box, in pixels of the picture
	var s: Sprite3D = view.stage.unit("battle", uid)["spr"]
	var cam: Camera3D = s.get_viewport().get_camera_3d()
	var h := float(s.texture.get_height()) / s.vframes * s.pixel_size * s.scale.y
	var foot: Vector2 = s.get_viewport().get_final_transform() * cam.unproject_position(s.global_position)
	var top: Vector2 = s.get_viewport().get_final_transform() * cam.unproject_position(s.global_position + s.global_transform.basis.y.normalized() * h * 0.5)
	print("INFO FOCUS %s uid %d %s at %d %d half %d" % [A[1], uid, view.units[uid]["id"], int(foot.x), int(foot.y), int(absf(foot.y - top.y))])

func _part(res: Dictionary, cm: Dictionary, uid: int, from: float, to: float) -> void:
	await _go(res, cm, A[1])
	await _to(from)
	_focus(uid)
	await _rec(func(): return view.clock >= to or view.is_ended, 480)

func _first(res: Dictionary, ok: Callable) -> Dictionary:
	for e in res["events"]: if ok.call(e): return e
	return {}

func _initialize() -> void:
	await _boot(A[0])
	match A[1]:
		"fire", "bolt":
			await _go(_fight2(["PL-1", "PL-2", "PL-3", "PL-4", "PL-5", "PL-6"] if A[1] == "fire" else ["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"], SIX, [], []), app.cm, A[1])
			await _rec(func(): return _opening_over(900.0), 480)
		"burn": await _part(_plain(PLS, FOES), app.cm, 7, 1300.0, 3700.0)
		"shock": await _part(_plain(["SF-7", "SF-1", "SF-3", "SF-4", "SF-5", "SF-2"], FOES), app.cm, 6, 5300.0, 7900.0)
		"fall": await _part(_plain(PLS, FOES), app.cm, 6, 13200.0, 15400.0)
		"fallb", "fallc": # no fire on it: the shadow is seen
			var q: Array = [6, 30000.0] if A[1] == "fallb" else [1, 32000.0]
			await _part(_plain(["WY-5", "HL-1", "PT-1", "WY-7", "WN-1", "HL-2"], ["WY-7", "PT-4", "HL-1", "WY-5", "HL-3", "WN-1"]), app.cm, q[0], q[1] - 700.0, q[1] + 1600.0)
		"buff": await _part(_plain(PLS, FOES), app.cm, 4, 7300.0, 9500.0)
		"slow": await _part(_plain(["WY-5", "HL-1", "PT-1", "WY-7", "WN-1", "HL-2"], ["WY-7", "PT-4", "HL-1", "WY-5", "HL-3", "WN-1"]), app.cm, 3, 11300.0, 13700.0)
		"amp", "cut": # in the opening: a food with more damage, a max HP cut
			var res := _fight2(["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], SIX, ["T11", "T12"] if A[1] == "amp" else ["X11"], [])
			var uid := 0
			if A[1] == "cut": uid = int(_first(res, func(e): return e["k"] == "maxhp" and float(e["amount"]) > 0.0)["to"])
			print("INFO first events ", (res["events"] as Array).filter(func(e): return float(e["t"]) <= 0.0 and e["k"] == "maxhp").slice(0, 8).map(func(e): return [e["to"], e["amount"]]))
			await _go(res, app.cm, A[1])
			_focus(uid)
			await _rec(func(): return _opening_over(1500.0), 480)
		"B2", "B4", "B5":
			var id: String = A[1]
			var b: Dictionary = RB9.run_boss_by_id(id)
			var cm: Dictionary = app.cm.duplicate()
			cm[id] = RB9.run_boss_char(b, 1.0)
			var tm := _team(["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"], [1, 1, 1, 1, 1, 1])
			for u in tm:
				u["maxHp"] = float(u["maxHp"]) * 60.0
				u["atk"] = float(u["atk"]) * (2.0 if id == "B2" else 1.0)
			var res := _sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0})
			var what: String = {"B2": "silence", "B4": "stun", "B5": "freeze"}[id]
			var e := _first(res, func(q): return q["k"] == "buff" and str(q.get("what")) == what and float(q["t"]) > 0.0)
			print("INFO rule ", e, " all at once: ", (res["events"] as Array).filter(func(q): return q["k"] == "buff" and q.get("what") == what and q["t"] == e["t"]).map(func(q): return q["to"]))
			await _part(res, cm, int(e["to"]), float(e["t"]) - 1000.0, float(e["t"]) + (4600.0 if id == "B2" else 2400.0))
	print("DONE")
	quit()
