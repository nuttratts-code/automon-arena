extends "D:/GitHub/automon-arena/claude/preview-set415/k/p_live.gd"
# set 415s: p_live.gd for the debuffs: has every max HP cut, slower, stun, cooldown stop, no skills a picture (and the cut a number)?
# args: <out> <speed> <mode food|boss> <part> <of> ; a fight is watched for 24 s of its clock. Shots of the first of each kind in boss fights
const HURT := ["cdSlowPct", "freeze", "stun", "silence"]
var STOP := 24000.0
var got := {}
var slow_at := -1.0 # x16 until here, then x4; what came before is not looked at (no pictures at x16)

func _judge(e: Dictionary, down: bool, pics: Array, nums: Array, who: String) -> void:
	if float(e["t"]) < slow_at + 1500.0 and slow_at > 0.0: return
	var cut: bool = e["k"] == "maxhp" and float(e["amount"]) > 0.0
	if not cut and not (e["k"] == "buff" and str(e.get("what")) in HURT): return super._judge(e, down, pics, nums, who)
	var to := int(e["to"])
	var v: Dictionary = view.units[to]
	var key := "%s | %s on side %d%s%s" % [who.get_slice(" way", 0), "max HP cut" if cut else str(e["what"]), int(v["side"]), " by a food" if e.get("d") is Dictionary and str(e["d"].get("src")) == "rune" else "", " rule " + str(e["r"]) if e.has("r") else ""]
	var s: Array = sum.get_or_add(key, [0, 0, 0, 0])
	s[0] += 1
	if _has(pics, to, ["buf hpcut" if cut else "buf slow"], float(e["t"]), 1300.0): s[1] += 1
	elif not down: miss.append([who, key, e["t"], to])
	if cut and _has(nums, to, ["hpCut"], float(e["t"]), 420.0): s[2] += 1
	if down: s[3] += 1

func _food(ids: Array) -> Array:
	var out := []
	for i in ids.size():
		for r in RR.rn_all():
			if r["id"] == ids[i]: out.append({"r": r, "n": 1.0, "slot": [float(i % 3), 0.0], "slot2": [float((i + 1) % 3), 0.0], "partner": [float(i % 3), 1.0]})
	return out

func _run(res: Dictionary, cm: Dictionary, speed: int, who: String) -> void: # stops early: the list is cut, the fight itself stays
	var r := res.duplicate()
	var ev: Array = (res["events"] as Array).filter(func(e): return float(e["t"]) <= STOP)
	if ev[-1]["k"] != "end": ev.append({"t": STOP + 10.0, "k": "end", "winner": 0.0})
	r["events"] = ev
	r["timeMs"] = minf(float(res["timeMs"]), STOP)
	await super._run(r, cm, speed, who)

func _process(_d: float) -> bool:
	if slow_at > 0.0 and view.clock >= slow_at and view.speed > 4.0: app.set_speed(4, false)
	if view != null and is_instance_valid(view) and view.afx != null and is_instance_valid(view.afx) and view._beat_end < 0:
		for f in view.afx.bufs:
			if f["kind"] in ["slow", "hpcut"] and float(f["t"]) > 0.32 and float(f["t"]) < 0.5 and not f.has("shot"):
				f["shot"] = true
				var k := "%s_%s" % [tag, f["kind"]]
				if int(got.get(k, 0)) >= 2: continue
				got[k] = int(got.get(k, 0)) + 1
				root.get_texture().get_image().save_png("%s/%s_%d.png" % [OS.get_cmdline_user_args()[0], k, got[k]])
				break
	return false
var tag := ""

func _initialize() -> void:
	var A := OS.get_cmdline_user_args()
	await _boot(A[0])
	var n := 0
	if A[2] == "boss":
		for id in ["B2", "B4", "B5", "B1", "B3", "B6"]:
			for way in 2:
				n += 1
				if n % int(A[4]) != int(A[3]): continue
				tag = "%s_%d" % [id, way]
				var tm := _team([["WN-7", "HL-1", "HL-2", "WY-7", "PT-4", "HL-3"], ["HL-7", "WY-6", "SF-7", "PL-7", "PT-7", "WY-7"]][way], [3, 3, 3, 3, 3, 3])
				for u in tm: u["maxHp"] = float(u["maxHp"]) * 6.0
				var e: Dictionary = RN.equip_runes(tm, _food(["C8", "X10", "X11", "T6"] if way == 0 else ["T6"]), {})
				var b: Dictionary = RB9.run_boss_by_id(id)
				var cm: Dictionary = app.cm.duplicate()
				cm[id] = RB9.run_boss_char(b, 3.0)
				await _run(_sim(e["units"], RB9.run_boss_team(b, 3.0), {"seed": float(700 + n)}), cm, int(A[1]), "%s way %d" % [id, way])
	elif A[2] == "rule": # B2 no skills, B4 stun come with a later bar: a strong team that lives long; the first fight in which the rule comes is shown
		for x in [["B2", "silence"], ["B4", "stun"]]:
			n += 1
			if n % int(A[4]) != int(A[3]): continue
			var tm := _team(["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"], [1, 1, 1, 1, 1, 1]) # found with the rule in JS: reaches the last part of the boss and stays there
			for u in tm:
				u["maxHp"] = float(u["maxHp"]) * 60.0
				u["atk"] = float(u["atk"]) * (2.0 if x[0] == "B2" else 1.0)
			var b: Dictionary = RB9.run_boss_by_id(x[0])
			var res := _sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0})
			var at: Array = (res["events"] as Array).filter(func(e): return e["k"] == "buff" and str(e.get("what")) == x[1] and e.has("r"))
			print("INFO rule %s %s at %s ms" % [x[0], x[1], at.map(func(e): return e["t"])])
			if at.size() < 2:
				print("FAIL the rule never came: ", x)
				continue
			slow_at = float(at[0]["t"]) - 3000.0
			STOP = float(at[mini(2, at.size() - 1)]["t"]) + 1500.0
			var cm: Dictionary = app.cm.duplicate()
			cm[x[0]] = RB9.run_boss_char(b, 1.0)
			tag = "rule" + x[0]
			await _run(res, cm, 16, x[0])
	else:
		for f in [["C8"], ["X10"], ["X11"], ["T6"], ["C8", "X10", "X11", "T6"]]:
			for side in 2:
				n += 1
				if n % int(A[4]) != int(A[3]): continue
				tag = "food%d" % n
				var l := ["WN-7", "HL-1", "WY-7", "PT-4", "SF-6", "PL-1"]
				var m := ["WY-7", "PT-2", "WN-7", "SF-1", "HL-3", "WY-1"]
				var a: Dictionary = RN.equip_runes(_team(l, [2, 2, 2, 2, 2, 2]), _food(f if side == 0 else []), {})
				var b2: Dictionary = RN.equip_runes(_team(m, [2, 2, 2, 2, 2, 2]), _food(f if side == 1 else []), {})
				await _run(_sim(a["units"], b2["units"], {"seed": float(300 + n)}), app.cm, int(A[1]), "food %s of side %d" % ["+".join(f), side])
	for k in sum: print("INFO %s: %d, picture %d, number %d, already down %d" % [k, sum[k][0], sum[k][1], sum[k][2], sum[k][3]])
	for m in miss: print("FAIL miss ", m)
	print("DONE fights ", fights)
	quit()
