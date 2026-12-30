extends SceneTree
# set 416f: as p_hash.gd, but every battle is counted by the game's own app._count (in a thread) while the shop of a real game goes on beside it. Same line per battle → compare with old-<n>.all
# args: <file no> <from> <count> <out file>
const G := preload("res://tests/golden_util.gd")
func _initialize() -> void: go()
func go() -> void:
	var a := OS.get_cmdline_user_args()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://hasht-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	while not app.built: await process_frame
	app._on_name("Test")
	for i in 5: await process_frame
	var fa := FileAccess.open("res://tests/golden/battles-%s.jsonl" % a[0], FileAccess.READ)
	var out := FileAccess.open(a[3], FileAccess.WRITE)
	var row := 0
	var pics := 0
	var most := 0
	while not fa.eof_reached():
		var line := fa.get_line()
		if line == "": continue
		row += 1
		if row <= int(a[1]): continue
		if row > int(a[1]) + int(a[2]): break
		var rec: Variant = G.decode(JSON.parse_string(line))
		var o: Dictionary = rec.o.duplicate()
		o.merge({"log": true}, true)
		var f0 := Engine.get_process_frames()
		app.prep.render() # the shop reads the same rules while the first events are counted
		var got := [null]
		var run := func() -> void: got[0] = await app._count({"units": rec.a, "opts": o}, {"units": rec.b, "opts": {}}, {"detail": true, "live": true, "cdlog": true})
		run.call()
		while got[0] == null:
			app.board_tribes(app.P)
			app.prep.render()
			await process_frame
		var n := Engine.get_process_frames() - f0
		pics += n
		most = maxi(most, n)
		var r: Dictionary = got[0]
		out.store_line("%s %d %s" % [rec.i, r["events"].size(), var_to_bytes(r).hex_encode().sha256_text()])
	print("INFO screen %s, pictures meanwhile %d, most in one fight %d, input off now: %s" % [app.screen, pics, most, root.gui_disable_input])
	quit()
