extends SceneTree
# set 416b: first differences to the web core's result. args: <file no> <from> <count>
const BT := preload("res://scripts/battle.gd")
const G := preload("res://tests/golden_util.gd")
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var fa := FileAccess.open("res://tests/golden/battles-%s.jsonl" % a[0], FileAccess.READ)
	var row := 0
	var bad := 0
	while not fa.eof_reached():
		var line := fa.get_line()
		if line == "": continue
		row += 1
		if row <= int(a[1]): continue
		if row > int(a[1]) + int(a[2]): break
		var rec: Variant = G.decode(JSON.parse_string(line))
		var o: Dictionary = rec.o.duplicate()
		o.merge({"log": true, "detail": true, "live": true}, true)
		var got := BT.simulate(rec.a, rec.b, o)
		var d := G.diff(got, rec.res, "res")
		if d != "":
			bad += 1
			if bad < 4: print("INFO battle %s: %s" % [rec.i, d])
	print("INFO file %s from %s: %d of %d differ" % [a[0], a[1], bad, int(a[2])])
	quit()
