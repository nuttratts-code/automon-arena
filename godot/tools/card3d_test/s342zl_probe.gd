# s342zl probe (sample only): chip rows by count (set 326 G1) — widths for every creature + shots before / after F6 + Lv2 stars
extends SceneTree
const SC := preload("res://scripts/ui/shop_card.gd")
const PREP := preload("res://scripts/ui/prep.gd")
var out := ""
var app: Node

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zl-%s.json" % k)
	_widths()
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var b0 := {"at": "board", "row": 1.0, "lane": 0.0}
	var sh: Array = app.P["shop"]
	for i in 3:
		if sh[i] is Dictionary:
			sh[i]["id"] = "PL-7"
	app.P["gold"] = 99
	app.do_buy(0, b0)
	app.prep.render()
	await create_timer(1.5).timeout
	_report("before_f6")
	root.get_texture().get_image().save_png("%s/a_before_f6.png" % out)
	app.prep._cheat_two_rows()
	await create_timer(1.5).timeout
	_report("after_f6")
	root.get_texture().get_image().save_png("%s/b_after_f6.png" % out)
	app.do_buy_merge(0, b0)
	await create_timer(3.0).timeout
	_report("after_lv2")
	root.get_texture().get_image().save_png("%s/c_lv2.png" % out)
	quit()

func _row_w(rl: Array) -> float:
	var w := 0.0
	for pr in rl:
		var ch: Control = SC.make_chip(pr[0], pr[1])
		w += (SC.CHIP_GAP if w > 0.0 else 0.0) + ch.size.x
		ch.free()
	return w

func _widths() -> void:
	var mx := 0.0
	var who := ""
	var n5 := 0
	for id in app.cm:
		for lv in [1, 2, 3]:
			var rows: Array = SC.chip_rows(SC.chip_list(PREP.card_vals(app.cm[id], lv)))
			if rows.size() > 1:
				n5 += 1
			for rl in rows:
				var w := _row_w(rl)
				if w > mx:
					mx = w
					who = "%s Lv%d (%d chips)" % [id, lv, rl.size()]
	print("ZL widest row %.2f card units = %s · creatures*levels with 2 rows: %d" % [mx, who, n5])
	PREP.chip_test = true
	var r7: Array = SC.chip_rows(SC.chip_list(PREP.card_vals(app.cm["PL-7"], 3)))
	print("ZL test PL-7 Lv3: rows %d · bottom %.2f · top %.2f" % [r7.size(), _row_w(r7[0]), _row_w(r7[1]) if r7.size() > 1 else 0.0])
	PREP.chip_test = false

func _report(tag: String) -> void:
	for k in app.prep.cells:
		var cell: Control = app.prep.cells[k]
		if not (String(k).begins_with("s_") or String(k).begins_with("b")):
			continue
		var chips := cell.find_children("Chips", "", true, false)
		var frames := cell.find_children("Frame", "", true, false)
		if chips.is_empty() or not (chips[0] as Control).is_visible_in_tree() or (chips[0] as Control).get_child_count() == 0:
			continue
		var u := Rect2()
		var first := true
		for ch in (chips[0] as Control).get_children():
			var r := (ch as Control).get_global_rect()
			u = r if first else u.merge(r)
			first = false
		var fr: Rect2 = (frames[0] as Control).get_global_rect() if not frames.is_empty() else Rect2()
		print("ZL %s cell %s chips=%d union=%s frame=%s inside=%s" % [tag, k, (chips[0] as Control).get_child_count(), str(u), str(fr), str(fr.encloses(u))])
	for row in app.prep.unit_chips.get_children():
		print("ZL %s board %s grect=%s kids=%d up=%s" % [tag, row.name, str((row as Control).get_global_rect()), row.get_child_count(), str(row.get_meta("up", 0.0))])
