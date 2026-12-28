extends SceneTree
# set 415k: foods_at against the fight engine itself: put ONE food into a team (one creature also has a given tribe) and see which creatures equip_runes changes.
const RN := preload("res://scripts/runes.gd")
const RR := preload("res://scripts/runrunes.gd")
const R := preload("res://scripts/rules.gd")
const T := preload("res://scripts/team.gd")
const TEAMS := [["PL-7", "SF-7", "PT-2", "HL-3", "PL-1", "WY-1"], ["WN-2", "HL-3", "PT-2", "HL-4", "PL-5", "WY-5"]]
func _initialize() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await process_frame
	await process_frame
	var n := 0
	var bad := {}
	var off := 0
	for team_ids in TEAMS:
		var team := []
		for i in 6: team.append({"id": team_ids[i], "level": 1.0, "row": float(i / 2), "lane": float(i % 2)})
		for dna in ["D1", "D2", "D3", "D4", "D5", "D6"]:
			for r in RR.rn_all():
				if r["eff"] == "addTribe": continue
				var pre := [{"id": dna, "n": 1.0, "s": [0.0, 1.0]}]
				var x := {"id": r["id"], "n": 2.0}
				if r["scope"] == "one": x["s"] = [1.0, 0.0]
				if RR.rn_needs_partner(r): x["p"] = [2.0, 1.0]
				var a: Array = _eq(app, team, pre)
				var b: Array = _eq(app, team, pre + [x])
				var got: Dictionary = app.foods_at(pre + [x], team)
				for i in 6:
					var key := "%d:%d" % [i / 2, i % 2]
					var changed: bool = var_to_str(a[i]) != var_to_str(b[i])
					var listed: bool = got[key].any(func(f): return f[0] == r["id"])
					n += 1
					if changed != listed:
						var k := "%s %s %s changed %s listed %s" % [r["id"], r["scope"], r["eff"], changed, listed]
						bad[k] = int(bad.get(k, 0)) + 1
				off += 1
	print("INFO checks ", n, " foods x teams ", off, " differences ", bad.size())
	for k in bad: print("INFO DIFF ", k, " x", bad[k])
	print("DONE")
	quit()
func _eq(app: Control, team: Array, list: Array) -> Array:
	return RN.equip_runes(T.build_team(team, app.cm, R.RULES()), RR.rn_from_compact(list), {"winStreak": 3.0})["units"]
