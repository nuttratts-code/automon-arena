extends SceneTree
# set 416b item 2: the fight counted plain and with details: is it the same fight? All golden battles of the files given. args: <file no>...
const BT := preload("res://scripts/battle.gd")
const G := preload("res://tests/golden_util.gd")
const SV := preload("res://scripts/save.gd")
const RB := preload("res://scripts/runboss.gd")
func _stats() -> Dictionary: return {"matches": 0.0, "timeMs": 0.0, "w": 0.0, "l": 0.0, "d": 0.0, "streak": 0.0, "best": 0.0, "dmg": {}}
func _bare(r: Dictionary) -> String:
	var u: Array = r["units"].map(func(x):
		var y: Dictionary = x.duplicate()
		y.erase("ini")
		y.erase("fin")
		return y)
	return var_to_str([r["winner"], r["timeMs"], r["perm"], u, r.get("aborted"), SV.add_match_stats(_stats(), r), RB.dummy_score(r)])
func _initialize() -> void:
	var n := 0
	var bad := 0
	var gold := 0
	var a := 0
	var b := 0
	var from := int(OS.get_environment("FROM"))
	var row := 0
	for no in OS.get_cmdline_user_args():
		var fa := FileAccess.open("res://tests/golden/battles-%s.jsonl" % no, FileAccess.READ)
		while not fa.eof_reached():
			var line := fa.get_line()
			if line == "": continue
			row += 1
			if row <= from or row > from + 250: continue
			var rec: Variant = G.decode(JSON.parse_string(line))
			var t0 := Time.get_ticks_usec()
			var o0: Dictionary = rec.o.duplicate(true)
			o0.merge({"log": true, "detail": false, "live": false}, true) # as the press counted it before
			var p := BT.simulate(rec.a.duplicate(true), rec.b.duplicate(true), o0)
			var t1 := Time.get_ticks_usec()
			var o: Dictionary = rec.o.duplicate(true)
			o.merge({"log": true, "detail": true, "live": true, "cdlog": true}, true)
			var q := BT.simulate(rec.a.duplicate(true), rec.b.duplicate(true), o)
			a += t1 - t0
			b += Time.get_ticks_usec() - t1
			n += 1
			var o2: Dictionary = rec.o.duplicate()
			o2.merge({"log": true, "detail": true, "live": true}, true) # = tests/test_battle.gd: every event as the web core gives it
			if G.diff(BT.simulate(rec.a, rec.b, o2), rec.res, "res") != "": gold += 1
			if _bare(p) != _bare(q):
				bad += 1
				if bad < 3: print("FAIL battle %s of file %s" % [rec.i, no])
	print("INFO file %s: %d battles, %d differ, %d not as the web core · plain %.1f ms, with details %.1f ms a battle" % [",".join(OS.get_cmdline_user_args()), n, bad, gold, a / 1000.0 / n, b / 1000.0 / n])
	quit()
