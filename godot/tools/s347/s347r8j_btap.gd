# s347 r8j SAMPLE check (from r8h_btap): battle tap grid (owner A1 E1 B1) — zone points + the old box centres. Same 6-unit team as s347r8_shot.
# Every battle cell (both sides): click the centre + 4 corners 8 % in with real mouse events → that slot's unit is picked.
# Prints BT_CELL rects (window px) + BT_TAPS ok/total; shots 1-shop · 2-battle-start · 3-battle-tap.
# Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347r8j_btap.gd -- <out dir> <tag>
#   old = r8h_bdx zeroed (the r8g battle spots) for a before/after.
extends SceneTree
const ST3D := preload("res://scripts/ui/stage3d.gd")

var out := ""
var tag := ""
var app: Node

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/s347r8j-%s-%s.png" % [out, n, tag])

func _click(p: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = p; mm.global_position = p; root.push_input(mm)
	await process_frame
	var d := InputEventMouseButton.new(); d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = p; d.global_position = p
	root.push_input(d)
	await process_frame
	var u := d.duplicate() as InputEventMouseButton; u.pressed = false; root.push_input(u)
	await _wait(0.2)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	tag = args[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s347r8j-%s.json" % k)
	app.start_new_run(4244)
	var team := [["HL-3", 3.0], ["HL-2", 3.0], ["HL-6", 2.0], ["PL-6", 3.0], ["PL-4", 2.0], ["PL-8", 2.0]]
	var uid := 500.0
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": uid, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
		uid += 1.0
	app.P["uid"] = uid
	app.P["round"] = 6.0
	app.P["wins"] = 3.0
	app.screen = "prep"
	app.render()
	await _wait(1.5)
	await _shot("1-shop")
	app.set_speed(1, false)
	app._on_fight()
	await _wait(0.6)
	await _shot("2-battle-start")
	var bv = app.battle.view
	var ft := root.get_final_transform()
	var ok := 0
	var tot := 0
	var keys: Array = bv.cells.keys()
	keys.sort()
	for key in keys:
		var c: Control = bv.cells[key]
		var v: Variant = bv.unit_at_cell(key)
		if v == null or not c.is_visible_in_tree():
			continue
		var r := Rect2(ft * c.get_global_rect().position, c.get_global_rect().size * ft.get_scale())
		print("BT_CELL %s uid=%d rect=%.1f..%.1f x %.1f..%.1f" % [key, int(v["uid"]), r.position.x, r.end.x, r.position.y, r.end.y])
		for q in [Vector2(0.5, 0.5), Vector2(0.08, 0.08), Vector2(0.92, 0.08), Vector2(0.08, 0.92), Vector2(0.92, 0.92)]:
			app.battle.unpick()
			await _click(r.position + r.size * q)
			tot += 1
			if bv.picked != null and int(bv.picked) == int(v["uid"]):
				ok += 1
			else:
				print("BT_MISS %s at %s picked=%s" % [key, str(q), str(bv.picked)])
	print("BT_TAPS %d/%d" % [ok, tot])
	var ok2 := 0
	var tot2 := 0
	for key in keys: # the old slot_rect box centre (where the unit stands) still picks that unit
		var v2: Variant = bv.unit_at_cell(key)
		if v2 == null:
			continue
		var kp: PackedStringArray = str(key).split(":")
		var o: Rect2 = app.stage.slot_rect(int(kp[0]), int(kp[1]), int(kp[2]))
		var p2: Vector2 = ft * o.get_center()
		app.battle.unpick()
		await _click(p2)
		tot2 += 1
		if bv.picked != null and int(bv.picked) == int(v2["uid"]):
			ok2 += 1
		else:
			print("BT_MISS_OLDC %s picked=%s" % [key, str(bv.picked)])
	print("BT_OLDC %d/%d" % [ok2, tot2])
	if app.battle._team != null:
		print("BT_CARDS_TOP %.1f" % (ft * Vector2(0, app.battle._team.cards_top())).y)
	# overlap check between cells on the same side + line
	for a in keys:
		for b in keys:
			if str(a) < str(b):
				var ra: Rect2 = (bv.cells[a] as Control).get_global_rect()
				var rb: Rect2 = (bv.cells[b] as Control).get_global_rect()
				if ra.intersects(rb):
					print("BT_OVERLAP %s %s" % [a, b])
	for v in bv.units.values():
		if v["side"] == 0 and int(v["row"]) == 2 and int(v["lane"]) == 1:
			app.battle._on_unit_tapped(v["uid"])
	await _wait(0.4)
	await _shot("3-battle-tap")
	print("BT: done")
	quit()
