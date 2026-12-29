extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415z: which moment of which fight shows each missing thing? No pictures. args: <out>
const SIX := ["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"]
const FOES := ["WY-7", "PT-4", "WY-1", "PL-3", "HL-3", "WN-1"]

func _process(_d: float) -> bool: return false

func _show(tag: String, res: Dictionary, kinds: Array) -> void:
	var ev: Array = res["events"]
	for k in kinds:
		var l: Array = ev.filter(func(e): return e["k"] == k and (k != "perm" or e.get("key") == "atk"))
		print("INFO %s %s n %d: %s" % [tag, k, l.size(), l.slice(0, 5).map(func(e): return [int(e["t"]), e.get("who"), e.get("by"), e.get("target"), e.get("to"), e.get("from"), e.get("why"), e.get("rule"), e.get("i"), e.get("left"), e.get("amount")])])
	var d: Array = ev.filter(func(e): return e["k"] == "down")
	print("INFO %s last down %s end %s winner %s" % [tag, [int(d[-1]["t"]), d[-1].get("who")] if d.size() else null, int(ev[-1]["t"]), ev[-1].get("winner")])

func _initialize() -> void:
	await _boot(OS.get_cmdline_user_args()[0])
	var two := [2, 2, 2, 2, 2, 2]
	for id in ["B1", "B2", "B3", "B4", "B5", "B6"]:
		var b: Dictionary = RB9.run_boss_by_id(id)
		var tm := _team(SIX, two)
		for u in tm:
			u["maxHp"] = float(u["maxHp"]) * 30.0
			u["atk"] = float(u["atk"]) * 3.0
		_show(id, _sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0}), ["bar", "phase", "ruleBlock"])
	for f in [["pt6", ["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"]], ["wn2", ["WN-2", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"]], ["wn2b", ["HL-1", "WN-2", "PT-1", "WY-1", "SF-1", "PL-1"]]]:
		_show(f[0], _sim(_team(f[1], two), _team(FOES, two), {"seed": 77.0}), ["carry", "perm", "avoid"])
	for r in RR.rn_all():
		var e: Dictionary = RN.equip_runes(_team(SIX, two), _food([r["id"]]), {"winStreak": 2.0})
		var res := _sim(e["units"], _team(FOES, two), {"seed": 77.0})
		if (res["events"] as Array).any(func(q): return q["k"] == "avoid"): _show("food " + str(r["id"]), res, ["avoid"])
	print("DONE")
	quit()
