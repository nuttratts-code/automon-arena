extends SceneTree
# set 416c: which real fight loads the screen most? No window. Every game bot team as the player against the foe the game itself would pick (next_foe), rounds 8 to 20,
# plus full level-3 tribe teams ("heavy"). args: <part> <of> <out>. One line per fight: strikes etc. in the busiest 0.1 s, in the busiest 5 s, length
const BT := preload("res://scripts/botteams.gd")
const T := preload("res://scripts/team.gd")
const R := preload("res://scripts/rules.gd")
const RN := preload("res://scripts/runes.gd")
const RR := preload("res://scripts/runrunes.gd")
const RB := preload("res://scripts/runboss.gd")
const SIM := preload("res://scripts/battle.gd")
const SLOTS := [[0, 0], [0, 1], [1, 0], [1, 1], [2, 0], [2, 1]]
var cm := {}
func _side(team: Array, rn: Array) -> Dictionary:
	var e := RN.equip_runes(T.build_team(team, cm, R.RULES()), RR.rn_from_compact(rn), {"winStreak": 0.0})
	return {"units": e["units"], "opts": {"tribeExtra": e["tribeExtra"]} if e["tribeExtra"].size() > 0 else {}}
func _load(ps: Dictionary, fo: Dictionary, tag: Dictionary, out: FileAccess) -> void:
	var o := {"rules": R.RULES()}
	o.merge(ps["opts"], true)
	o.merge(fo["opts"], true)
	var r := SIM.simulate(ps["units"], fo["units"], o)
	var ts := []
	var kinds := {}
	for e in r["events"]:
		if e["k"] in ["start", "end", "stat", "cdl", "set", "burnLeft", "proc", "attack"]: continue
		ts.append(float(e["t"]))
		kinds[e["k"]] = int(kinds.get(e["k"], 0)) + 1
	var best := {100.0: 0, 5000.0: 0}
	for w in best:
		var j := 0
		for i in ts.size():
			while ts[i] - ts[j] >= w: j += 1
			best[w] = maxi(best[w], i - j + 1)
	tag.merge({"units": ps["units"].size() + fo["units"].size(), "sec": snappedf(float(r["timeMs"]) / 1000.0, 0.1), "p01": best[100.0], "p5": best[5000.0], "all": ts.size(), "kinds": kinds})
	out.store_line(JSON.stringify(tag))
func _initialize() -> void:
	var A := OS.get_cmdline_user_args()
	var out := FileAccess.open(A[2], FileAccess.WRITE)
	cm = T.make_char_map(R.game()["derived"]["characters"])
	var data := BT.BOT_TEAMS()
	var n := 0
	for round in range(8, 21):
		for ti in data["rounds"][mini(round, 19) - 1].size():
			n += 1
			if n % int(A[1]) != int(A[0]): continue
			var t: Dictionary = data["rounds"][mini(round, 19) - 1][ti]
			var fp := float(int(t["pw"]))
			var P := {"round": float(round), "seed": 4244.0}
			var rb: Variant = RB.run_boss_at(P)
			var fo := {}
			if rb != null: fo = {"units": RB.run_boss_team(rb["boss"], rb["k"]), "opts": RB.run_boss_opts(rb["boss"])}
			else:
				var f := BT.pick_foe(data, fp, float(round), 4244.0, false, null, {}, 0.0, 0.0)
				fo = BT.foe_side({"team": f["team"], "pct": f["pct"], "rn": f["rn"], "s": f["s"]}, cm, R.RULES(), null, float(round))
			_load(_side(t["team"], t["rn"]), fo, {"sort": "real" if rb == null else "boss", "round": round, "i": ti}, out)
	var tribes := {}
	for c in R.game()["derived"]["characters"]: (tribes.get_or_add(c["tribe"], []) as Array).append(str(c["id"]))
	var names := tribes.keys()
	for a in names.size():
		for b in range(a, names.size()):
			n += 1
			if n % int(A[1]) != int(A[0]): continue
			var tm := func(ids: Array) -> Array:
				var l := []
				for i in mini(6, ids.size()): l.append({"id": ids[i], "level": 3.0, "row": float(SLOTS[i][0]), "lane": float(SLOTS[i][1]), "perm": {}})
				return l
			_load(_side(tm.call(tribes[names[a]]), []), {"units": T.build_team(tm.call(tribes[names[b]]), cm, R.RULES()), "opts": {}}, {"sort": "heavy", "a": tribes[names[a]].slice(0, 6), "b": tribes[names[b]].slice(0, 6)}, out)
	out.close()
	quit()
