extends SceneTree
# set 415k: looks for a fight in which somebody falls to the storm (no picture)
func _initialize() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await process_frame
	await process_frame
	var ids := []
	for id in app.cm:
		var c: Dictionary = app.cm[id]
		if str(id).contains("-"): ids.append(id)
	print("INFO creatures ", ids.size())
	var rng := RandomNumberGenerator.new()
	rng.seed = 415
	var t0 := Time.get_ticks_msec()
	var tried := 0
	var hits := 0
	var longest := 0.0
	while Time.get_ticks_msec() - t0 < 45000 and hits < 3:
		tried += 1
		var tm := [[], []]
		for s in 2:
			var bag := ids.duplicate()
			for i in 6 if tried % 2 else 2:
				var j := rng.randi_range(0, bag.size() - 1)
				tm[s].append({"id": bag[j], "level": 1.0, "row": float(i / 2), "lane": float(i % 2)})
				bag.remove_at(j)
		var ps: Dictionary = app.player_side(tm[0], [], 0.0)
		var fo: Dictionary = app.foe_units(tm[1], 100.0, 12.0, [], 0.0)
		if ps.has("error") or fo.has("error"): continue
		var res: Dictionary = app._sim(ps, fo, {"detail": true})
		longest = maxf(longest, float(res["timeMs"]))
		var last := {}
		var by_storm := 0
		for e in res.get("events", res.get("log", [])):
			if e.get("k") == "dmg" and float(e["amount"]) > 0.0: last[int(e["to"])] = str(e.get("why", ""))
			elif e.get("k") == "down" and last.get(int(e["who"]), "") == "storm": by_storm += 1
		if by_storm > 0:
			hits += 1
			print("INFO storm falls ", by_storm)
			print("INFO HIT ", res["timeMs"], " ", JSON.stringify(tm.map(func(t): return t.map(func(e): return e["id"]))))
	print("INFO tried ", tried, " longest ", longest)
	print("DONE")
	quit()
