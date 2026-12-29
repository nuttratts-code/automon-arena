extends "res://tests/shots.gd"
# set 414f: the spots of the 4 answers. args: --out <dir> <menu|foe|clock|log> (parts run at the same time)
const ST := preload("res://scripts/stage.gd")
const RBX := preload("res://scripts/runboss.gd")
const TT := preload("res://scripts/ui/theme.gd")
var part := ""

func _u(id: String, lv: float, perm := {}) -> Dictionary:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return {"uid": app.P["uid"], "id": id, "level": lv, "perm": perm, "paid": 3.0}

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _team(ids: Array, lv := 2.0) -> void:
	for n in 6: app.P["board"][n / 2][n % 2] = _u(ids[n], lv)

func _panel_state(p: Control, nm: String) -> void: # font the text ended at, lines, scroll?
	var rts := p.find_children("*", "RichTextLabel", true, false).filter(func(x: Node) -> bool: return not x.is_queued_for_deletion())
	for rt in rts:
		print("INFO FIT %s font %d lines %d h %d scroll %s" % [nm, rt.get_theme_font_size("normal_font_size"), rt.get_line_count(), rt.get_content_height(), is_instance_valid(p.get("_long"))])

func _open(p: Control, ctx: Dictionary, vl: int) -> void:
	p.close()
	p.open(ctx, vl)
	var k := 0
	while not (p._built and not p._busy) and k < 200:
		await process_frame
		k += 1

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	out = A[1]
	part = A[2]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	tag = part
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://s414f-%s-%s.json" % [part, k])
	root.add_child(app)
	app.zoom_s = 0.0
	app.player_name = "ทดสอบ"
	await _wait(0.4)
	app.start_new_run(4244)
	app.screen = "prep"
	app.render()
	await _wait(0.8)
	await call("_p_" + part)
	print("DONE ", part)
	_cleanup()
	quit()

func _p_menu() -> void:
	app.sysm.open_pause()
	await _wait(0.4)
	await _shot("pause")
	app.sysm._pick("legend")
	await _wait(0.3)
	await _shot("legend")
	app.popups.open("gloss")
	await _wait(0.3)
	await _shot("gloss")
	app.pop._scroll.scroll_vertical = 100000
	await _shot("gloss-end")
	app.popups.close()
	await _wait(0.3)
	await _shot("back")

func _p_foe() -> void:
	app.P["round"] = 6.0
	app.P["rn"]["bag"] = {"X9": 1.0}
	app.render()
	app.popups.open("diff")
	await _wait(0.3)
	await _shot("mini")

func _start() -> void:
	_team(["PL-4", "SF-7", "PL-6", "SF-8", "PT-8", "HL-5"])
	app.P["round"] = 6.0
	app.P["rn"]["bag"] = {"X8": 1.0, "U4": 1.0, "T1": 1.0, "C8": 1.0, "X10": 1.0, "S5": 1.0}
	app.P["rn"]["at"] = {"U4": app.P["board"][0][0]["uid"]}
	app.render()
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	await _wait(0.4)

func _p_clock() -> void:
	await _start()
	app.battle.view.advance(12000.0)
	await _frames()
	app.battle.btn_stop.set_pressed_no_signal(true)
	app.battle._on_stop()
	var c: Label = app.battle.clock
	for t in ["8.5", "48.8", "148.8"]:
		c.text = TT.ui_text("t_sec", {"t": t})
		await _wait(0.1)
		print("INFO clock ", t, " ", c.get_global_rect(), " stop ", app.battle.btn_stop.get_global_rect())
		await _shot(t)

	c.text = TT.ui_text("t_sec", {"t": "48.8"}) # picture only: the dark edge of the pause icon round the words
	c.add_theme_color_override("font_outline_color", Color("#16202a", 0.85))
	c.add_theme_constant_override("outline_size", 4)
	await _wait(0.1)
	await _shot("edge")

func _p_log() -> void:
	await _start()
	app.battle.view.advance(1500.0)
	app.battle._say_runes(0)
	await _wait(0.3)
	await _shot("names")
	app.battle.skip_now()
	await _wait(0.3)
	for tab in 4:
		app.popups.mx_state["tab"] = tab
		app.popups.open("mx")
		await _wait(0.15)
		await _shot("mx-%d" % tab)
	app.popups.mx_state["log_open"] = true
	app.popups.refresh()
	await _wait(0.3)
	app.pop._scroll.scroll_vertical = 100000
	await _wait(0.2)
	var ob: OptionButton = app.pop.find_child("MxWho", true, false)
	print("INFO who ", range(ob.item_count).map(func(i: int) -> String: return ob.get_item_text(i)))
	app.pop._scroll.ensure_control_visible(ob)
	await _shot("log")
	ob.show_popup()
	await _wait(0.3)
	await _shot("who")
