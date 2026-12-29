extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415x: which moment of which fight shows each thing alone? No pictures. args: <out>
const FIGHTS := [
	["pl", ["PL-7", "PL-1", "PL-3", "PL-4", "PL-5", "PL-2"], ["WY-7", "PT-4", "WY-1", "PL-3", "HL-3", "WN-1"], 2],
	["sf", ["SF-7", "SF-1", "SF-3", "SF-4", "SF-5", "SF-2"], ["WY-7", "PT-4", "WY-1", "PL-3", "HL-3", "WN-1"], 2],
	["mix3", ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"], ["WY-7", "PT-4", "SF-1", "PL-3", "HL-3", "WN-1"], 3],
	["wy", ["WY-5", "HL-1", "PT-1", "WY-7", "WN-1", "HL-2"], ["WY-7", "PT-4", "HL-1", "WY-5", "HL-3", "WN-1"], 2]]
const MORE := [
	["sfwn", ["SF-7", "SF-1", "SF-2", "SF-3", "WN-7", "SF-8"], ["HL-1", "PT-4", "HL-2", "WY-1", "HL-3", "PT-1"], 3],
	["sf2", ["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"], ["HL-1", "HL-2", "HL-3", "HL-4", "PT-1", "PT-2"], 1],
	["sf3", ["SF-3", "SF-4", "SF-5", "SF-6", "SF-7", "SF-8"], ["PT-1", "PT-2", "PT-3", "PT-4", "WN-1", "WN-2"], 3],
	["wy5", ["HL-1", "PT-1", "HL-2", "WN-1", "WY-5", "PT-2"], ["PT-1", "HL-1", "PT-2", "WN-1", "HL-2", "PT-3"], 3]]
const SKIP := ["stat", "cdl", "set", "burnLeft", "start", "proc"]

func _process(_d: float) -> bool: return false

func _alone(ev: Array, i: int, ms: float) -> bool: # nothing else happens to that creature within ms
	var to := int(ev[i].get("to", ev[i].get("who", -1)))
	for j in ev.size():
		if j == i or ev[j]["k"] in SKIP or absf(float(ev[j]["t"]) - float(ev[i]["t"])) > ms: continue
		if int(ev[j].get("to", ev[j].get("who", -2))) == to: return false
	return true

func _initialize() -> void:
	await _boot(OS.get_cmdline_user_args()[0])
	for r in RR.rn_all():
		var a := _team(["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"], [2, 2, 2, 2, 2, 2])
		var e: Dictionary = RN.equip_runes(a, _food([r["id"]]), {"winStreak": 2.0})
		var h: Array = e["units"].map(func(u): return float(u.get("hitAmp", 0.0) if u.get("hitAmp") != null else 0.0))
		if h.max() > 0.0: print("INFO food hitAmp ", r["id"], " ", h)
	for f in FIGHTS + MORE:
		for seed_ in [77]:
			var l := [f[3], f[3], f[3], f[3], f[3], f[3]]
			var res := _sim(_team(f[1], l), _team(f[2], l), {"seed": float(seed_)})
			var ev: Array = res["events"]
			var got := {}
			for i in ev.size():
				var e: Dictionary = ev[i]
				var k: String = e["k"]
				if k == "dmg": k += " " + str(e["why"])
				elif k == "buff": k += " " + str(e.get("what"))
				if not k in ["dmg burn", "dmg shock", "down", "atkUp", "buff cdSlowPct", "maxhp"] or float(e["t"]) < 1500.0: continue
				if e["k"] == "dmg" and (float(e["amount"]) <= 0.0 or float(e.get("absorbed", 0.0)) > 0.0): continue
				if e["k"] != "down" and not _alone(ev, i, 300.0): continue
				var g: Array = got.get_or_add(k, [])
				if g.size() < 7: g.append([int(e["t"]), int(e.get("to", e.get("who", -1))), e.get("amount")])
			var n := 0
			for i in ev.size():
				var e: Dictionary = ev[i]
				if e["k"] != "dmg" or e["why"] != "shock" or float(e["amount"]) <= 0.0 or float(e.get("absorbed", 0.0)) > 0.0: continue
				var near := []
				for j in ev.size():
					if j != i and not ev[j]["k"] in SKIP and absf(float(ev[j]["t"]) - float(e["t"])) <= 600.0 and int(ev[j].get("to", ev[j].get("who", -2))) == int(e["to"]): near.append("%s %s %d" % [ev[j]["k"], ev[j].get("why", ev[j].get("what", "")), int(float(ev[j]["t"]) - float(e["t"]))])
				if near.size() <= 2 and n < 4:
					n += 1
					print("INFO %s shock t %d to %d amount %s near %s" % [f[0], int(e["t"]), int(e["to"]), e["amount"], near])
			for k in got: if k in ["dmg shock", "atkUp", "buff cdSlowPct"]: print("INFO %s %s %s" % [f[0], k, got[k]])
	print("DONE")
	quit()
