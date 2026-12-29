extends SceneTree
# one golden battle file, same steps as tests/test_battle.gd
func _init() -> void:
	var T: GDScript = load("res://tests/test_battle.gd")
	var C: Dictionary = T.get_script_constant_map()
	var fa := FileAccess.open(String(C["DIR"]) + "/battles-0%s.jsonl" % OS.get_cmdline_user_args()[0], FileAccess.READ)
	var n := 0
	var bad := 0
	var t0 := Time.get_ticks_msec()
	while not fa.eof_reached():
		var line := fa.get_line()
		if line == "": continue
		var rec: Variant = C["G"].decode(JSON.parse_string(line))
		var o: Dictionary = rec.o.duplicate()
		o.merge(C["BATTLE_OPTS"], true)
		var d: String = C["G"].diff(C["Battle"].simulate(rec.a, rec.b, o), rec.res, "res")
		n += 1
		if d != "":
			bad += 1
			if bad == 1: print("FIRST battle %d: %s" % [int(rec.i), d])
		if n % 100 == 0: print("AT %d bad %d s %d" % [n, bad, (Time.get_ticks_msec() - t0) / 1000])
	print("PART done %d bad %d s %d" % [n, bad, (Time.get_ticks_msec() - t0) / 1000])
	quit(1 if bad > 0 else 0)
