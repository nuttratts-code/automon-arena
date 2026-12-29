extends "D:/GitHub/automon-arena/claude/preview-set415/z3/z3_base.gd"
# set 415z-5: frames for the video, 60 per second, played by the game itself. args: <out> <bar|phB3|phB5|vanish|block|avoid|carry|perm|burn|shock|win|lose|boss4>
func _focus(uid: int) -> void:
	var b := _box(uid)
	print("INFO FOCUS %s uid %d %s at %d %d" % [A[1], uid, view.units[uid]["id"], (b[0] + b[2]) / 2, (b[1] + b[3]) / 2])

func _part(res: Dictionary, cm: Dictionary, uid: int, from: float, to: float) -> void:
	await _go(res, cm, A[1])
	await _to(from)
	_focus(uid)
	await _rec(func(): return view.clock >= to or view.is_ended, 480)

func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	for i in 30: await process_frame
	var p: String = A[1]
	var cm: Dictionary = app.cm
	var res := {}
	var e := {}
	match p:
		"bar", "phB3", "phB5", "vanish":
			var r := _boss({"bar": "B1", "phB3": "B3"}.get(p, "B5"), 400.0 if p == "vanish" else 30.0, 1.4 if p == "vanish" else 3.0)
			res = r[0]
			cm = r[1]
			if p == "bar": e = _first(res, func(x): return x["k"] == "cleanse" and str(x.get("what")) == "bar")
			elif p == "vanish": e = _first(res, func(x): return x["k"] == "vanish")
			else: e = _first(res, func(x): return x["k"] == "phase" and int(x["i"]) == 2)
			await _part(res, cm, 6, float(e["t"]) - 600.0, float(e["t"]) + {"bar": 1100.0, "phB3": 3600.0, "phB5": 2600.0, "vanish": float(e.get("ms", 0.0)) + 700.0}[p])
		"block":
			var g: Dictionary = load("res://tests/golden_util.gd").decode(JSON.parse_string(FileAccess.get_file_as_string("D:/GitHub/automon-arena/claude/preview-set415/z3/blockfight.json")))
			res = _sim(g["a"], g["b"], g["o"].merged({"log": true}, true))
			e = _first(res, func(x): return x["k"] == "ruleBlock" and str(x.get("why")) == "hit")
			await _part(res, _boss("B5", 1.0, 1.0)[1], 6, float(e["t"]) - 700.0, float(e["t"]) + 1300.0)
		"avoid":
			var q: Dictionary = RN.equip_runes(_team(SIX, TWO), _food(["X4"]), {"winStreak": 2.0})
			res = _sim(q["units"], _team(FOES, TWO), {"seed": 77.0})
			e = _first(res, func(x): return x["k"] == "avoid")
			await _part(res, cm, int(e["to"]), float(e["t"]) - 700.0, float(e["t"]) + 1300.0)
		"carry":
			res = _sim(_team(["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0})
			e = _first(res, func(x): return x["k"] == "carry")
			await _part(res, cm, int(e["target"]), float(e["t"]) - 900.0, float(e["t"]) + 1100.0)
		"perm":
			res = _sim(_team(["WN-2", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0})
			e = _first(res, func(x): return x["k"] == "perm")
			await _part(res, cm, int(e["to"]), float(e["t"]) - 700.0, float(e["t"]) + 2000.0)
		"burn": # the same moments as in the 415x video
			await _part(_sim(_team(["PL-7", "PL-1", "PL-3", "PL-4", "PL-5", "PL-2"], TWO), _team(FOES, TWO), {"seed": 77.0}), cm, 7, 1300.0, 3700.0)
		"shock":
			await _part(_sim(_team(["SF-7", "SF-1", "SF-3", "SF-4", "SF-5", "SF-2"], TWO), _team(FOES, TWO), {"seed": 77.0}), cm, 6, 5300.0, 7900.0)
		"win", "lose", "boss4":
			var six := ["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"]
			if p == "boss4":
				var r := _boss("B1", 30.0, 40.0)
				res = r[0]
				cm = r[1]
			else: res = _sim(_team(six if p == "win" else FOES, TWO), _team(FOES if p == "win" else six, TWO), {"seed": 77.0})
			e = (res["events"] as Array).filter(func(x): return x["k"] == "down")[-1]
			await _go(res, cm, p)
			await _to(float(e["t"]) - 1500.0)
			if p == "boss4": app.set_speed(4, false)
			var won: bool = int(view.units[int(e["who"])]["side"]) == 1
			var n := [0]
			await _rec(func():
				if view.is_ended:
					if n[0] == 0: # the game's own result card, with made-up hearts / wins / gold (z/z_zoom.gd)
						var T: Variant = load("res://scripts/ui/battle.gd").TH
						app.battle.show_result({"title": T.ui_text("r_win" if won else "r_lose"), "win": 0 if won else 1, "sub": T.ui_text("r_sub", {"r": "7", "t": "%.1f" % (view.clock / 1000.0)}),
							"chips": {"hearts": "4" if won else T.ui_text("r_hearts_lost", {"n": "3"}), "wins": T.ui_text("r_wins", {"w": "5", "n": "10"}), "gold": T.ui_text("r_gold", {"n": "1"}) if won else ""},
							"msgs": [], "next_text": T.ui_text("n_prep")})
						print("INFO card at picture %d" % num)
					n[0] += 1
				return n[0] > 60, 480)
	print("INFO event ", e)
	print("DONE")
	quit()
