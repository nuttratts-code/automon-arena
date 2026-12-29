extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415t: frames for the video, 60 per second, x1. args: <out> <mix|tribe|B2|B4|B5|shake|shakeold>
var A := OS.get_cmdline_user_args()
var num := 0
var part := ""

func _process(_d: float) -> bool: return false

func _rec(until: Callable, most: int) -> void: # writes every picture until it says stop
	var k := 0
	while k < most and not until.call():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("%s/%s_%04d.jpg" % [A[0], part, num], 0.95)
		num += 1
		k += 1
		await process_frame
	print("INFO part %s: %d pictures, clock %d" % [part, num, view.clock])

func _go(res: Dictionary, cm: Dictionary, name_: String) -> void:
	part = name_
	num = 0
	app.set_speed(1, false)
	app._show_battle(res, cm, "x", [], true)
	var k := 0
	while not view.playing and k < 600:
		await process_frame
		k += 1

func _opening_over(ms: float) -> bool: return not view._beat_on and view._beats.is_empty() and view.clock >= ms

func _to(ms: float) -> void: # quickly on to this time, then x1
	app.set_speed(16, false)
	while view.clock < ms - 1500.0 and not view.is_ended: await process_frame
	app.set_speed(1, false)
	while view.clock < ms and not view.is_ended: await process_frame

func _fight2(ours: Array, foes: Array, f0: Array, f1: Array, lv := 2) -> Dictionary:
	var l := [lv, lv, lv, lv, lv, lv]
	var a: Dictionary = RN.equip_runes(_team(ours, l), _food(f0), {"winStreak": 2.0})
	var b: Dictionary = RN.equip_runes(_team(foes, l), _food(f1), {"winStreak": 2.0})
	var o := {"seed": 77.0}
	if a["tribeExtra"].size() > 0: o["tribeExtra"] = a["tribeExtra"]
	return _sim(a["units"], b["units"], o)

func _initialize() -> void:
	if A[1] == "shakeold": # the script as it was before the fix, in the place of the new one
		var g := GDScript.new()
		g.source_code = FileAccess.get_file_as_string("D:/GitHub/automon-scratch/s339zzf/bak-415t-scripts/battle_team.gd")
		g.take_over_path("res://scripts/ui/battle_team.gd")
		print("INFO old script ", g.reload())
	await _boot(A[0])
	var six := ["PT-1", "WY-1", "SF-1", "PL-1", "WN-1", "HL-1"]
	if A[1] == "mix":
		await _go(_fight2(["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], ["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], ["C8", "X10", "T6"], ["X11", "X10", "T6"]), app.cm, "mix")
		await _rec(func(): return _opening_over(1200.0), 600)
	elif A[1] == "tribe":
		for x in [["steel", ["HL-1", "HL-2", "HL-3", "HL-4", "HL-5", "HL-6"]], ["fire", ["PL-1", "PL-2", "PL-3", "PL-4", "PL-5", "PL-6"]], ["bolt", ["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"]]]:
			await _go(_fight2(x[1], six, [], []), app.cm, x[0])
			await _rec(func(): return _opening_over(700.0), 400)
	elif A[1].begins_with("shake"):
		var res := _sim(_team(["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"], [3, 3, 1, 2, 2, 1]), _team(["WY-7", "PT-4", "SF-1", "PL-3", "HL-3", "WN-1"], [2, 2, 2, 2, 2, 2]), {"seed": 77.0})
		await _go(res, app.cm, A[1])
		await _to(6500.0)
		await _rec(func(): return view.clock >= 13800.0, 460)
	else:
		var id: String = A[1]
		var b: Dictionary = RB9.run_boss_by_id(id)
		var cm: Dictionary = app.cm.duplicate()
		cm[id] = RB9.run_boss_char(b, 3.0)
		var tm := _team(["WN-7", "HL-1", "HL-2", "WY-7", "PT-4", "HL-3"], [3, 3, 3, 3, 3, 3])
		for u in tm: u["maxHp"] = float(u["maxHp"]) * 6.0
		var e: Dictionary = RN.equip_runes(tm, _food(["C8", "X10", "X11", "T6"]), {})
		var res := _sim(e["units"], RB9.run_boss_team(b, 3.0), {"seed": 701.0})
		await _go(res, cm, id + "a")
		await _rec(func(): return _opening_over(800.0), 600)
		var what: String = {"B2": "silence", "B4": "stun", "B5": "freeze"}[id]
		if id != "B5": # these two rules come with a later bar: the fight found in 415s
			tm = _team(["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"], [1, 1, 1, 1, 1, 1])
			for u in tm:
				u["maxHp"] = float(u["maxHp"]) * 60.0
				u["atk"] = float(u["atk"]) * (2.0 if id == "B2" else 1.0)
			cm[id] = RB9.run_boss_char(b, 1.0)
			res = _sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0})
		var at: Array = (res["events"] as Array).filter(func(q): return q["k"] == "buff" and str(q.get("what")) == what and float(q["t"]) > 0.0)
		print("INFO %s %s at %s" % [id, what, at.slice(0, 8).map(func(q): return [q["t"], q["to"], q.get("r")])])
		if at.is_empty():
			print("FAIL no ", what)
		else:
			await _go(res, cm, id + "b")
			var t0 := float(at[0]["t"])
			await _to(t0 - 1200.0)
			await _rec(func(): return view.clock >= t0 + 2000.0 or view.is_ended, 300)
	print("DONE")
	quit()
