extends SceneTree
# set 416b: one line per golden battle = the hash of the whole result (every event, with details, live stats, cooldowns). Old and new game → the same file. args: <file no> <from> <count> <out file>
const BT := preload("res://scripts/battle.gd")
const G := preload("res://tests/golden_util.gd")
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var fa := FileAccess.open("res://tests/golden/battles-%s.jsonl" % a[0], FileAccess.READ)
	var out := FileAccess.open(a[3], FileAccess.WRITE)
	var row := 0
	while not fa.eof_reached():
		var line := fa.get_line()
		if line == "": continue
		row += 1
		if row <= int(a[1]): continue
		if row > int(a[1]) + int(a[2]): break
		var rec: Variant = G.decode(JSON.parse_string(line))
		var o: Dictionary = rec.o.duplicate()
		o.merge({"log": true, "detail": true, "live": true, "cdlog": true}, true)
		var r := BT.simulate(rec.a, rec.b, o)
		out.store_line("%s %d %s" % [rec.i, r["events"].size(), var_to_bytes(r).hex_encode().sha256_text()])
	quit()
