# set 347 r4 (10 Dec, chat 5): shots + key checks of the built system menus in the sample (sys_menu.gd).
# Shots: 1 shop (gear + GPT icons) · 2 pause · 3 settings · 4 give-up · 5 pause with a hovered row · 6 run end after giving up.
# Checks (printed S347_CHECK name ok|FAIL detail): Esc order C1 · hotkeys R F Space (+ off while the menu is open) · give up E1.
# Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347r4_shot.gd -- <out dir> <tag>
extends SceneTree

const TH := preload("res://scripts/ui/theme.gd")

var out := ""
var tag := ""
var app: Node
var fails := 0

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/s347r4-%s-%s.png" % [out, n, tag])

func _check(n: String, ok: bool, detail := "") -> void:
	print("S347_CHECK %s %s %s" % [n, "ok" if ok else "FAIL", detail])
	if not ok:
		fails += 1

func _key(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	root.push_input(e)
	var u := e.duplicate() as InputEventKey
	u.pressed = false
	root.push_input(u)

func _rect(n: String, c: Control) -> void:
	var ft := root.get_final_transform()
	var r := c.get_global_rect()
	var p := ft * r.position
	var e := ft * r.end
	print("S347_RECT %s %.1f %.1f %.1f %.1f" % [n, p.x, p.y, e.x - p.x, e.y - p.y])

func _pause_vis() -> String:
	var s: Control = app.sysm
	if not s.visible:
		return "closed"
	for k in s.boxes:
		if s.boxes[k].visible:
			return k
	return "?"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	tag = args[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	if args.size() > 2 and args[2] == "en": # r4b: English layout check — own prefs file, never the player's user://prefs.json
		var pf_en := FileAccess.open("user://s347r4-prefs_en.json", FileAccess.WRITE)
		pf_en.store_string("{\"lang\":\"en\"}")
		pf_en.close()
		app.prefs_file = "user://s347r4-prefs_en.json"
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s347r4-%s.json" % k)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://s347r4-history_file.json"))
	app.start_new_run(4242)
	await _wait(1.5)
	app.prep.get_node("ShopCard3D").force_at = Vector2(5, 5)
	await _wait(0.8)
	print("S347_SIZE root=%s final=%s" % [root.size, root.get_final_transform()])
	for n in ["ShopPlate", "Lock", "Reroll", "GearBtn", "RuneBtn", "DiffBtn", "LegendBtn"]:
		_rect(n, app.prep.find_child(n, true, false) as Control)
	await _shot("1-shop")
	# Esc order (C1)
	_key(KEY_ESCAPE)
	_check("esc_opens_pause", _pause_vis() == "pause", _pause_vis())
	await _wait(0.3)
	for k in ["pause", "settings", "giveup"]:
		app.sysm._show(k)
		await _wait(0.3)
		_rect("Box_" + k, app.sysm.boxes[k])
		for b in app.sysm.boxes[k].find_children("*", "Button", true, false):
			if b.visible:
				_rect("Btn_%s_%s" % [k, b.name], b)
		await _shot({"pause": "2-pause", "settings": "3-settings", "giveup": "4-giveup"}[k])
	app.sysm._show("pause")
	var row: Control = app.sysm.boxes["pause"].get_node("Settings")
	var mm := InputEventMouseMotion.new()
	mm.position = root.get_final_transform() * row.get_global_rect().get_center()
	root.push_input(mm)
	await _wait(0.3)
	await _shot("5-pause-hover")
	var mm2 := InputEventMouseMotion.new()
	mm2.position = Vector2(4, 890)
	root.push_input(mm2)
	_key(KEY_ESCAPE)
	_check("esc_pause_closes", _pause_vis() == "closed", _pause_vis())
	app.sysm._show("settings")
	_key(KEY_ESCAPE)
	_check("esc_settings_to_pause", _pause_vis() == "pause", _pause_vis())
	app.sysm._show("giveup")
	_key(KEY_ESCAPE)
	_check("esc_giveup_to_pause", _pause_vis() == "pause", _pause_vis())
	_key(KEY_ESCAPE)
	app.popups.open("legend")
	await _wait(0.2)
	_key(KEY_ESCAPE)
	_check("esc_closes_popup_first", not app.popups.is_open() and _pause_vis() == "closed", "%s %s" % [app.popups.is_open(), _pause_vis()])
	var bought: Variant = app.do_buy(0, {"at": "board", "row": 0.0, "lane": 0.0}) # the tribe list needs an owned unit (prep render closes it when none)
	print("S347_BUY %s" % JSON.stringify(bought))
	await _wait(0.3)
	app.prep.tribes_open = true
	app.prep.render()
	_key(KEY_ESCAPE)
	_check("esc_closes_tribes_first", not app.prep.tribes_open and _pause_vis() == "closed", "%s %s" % [app.prep.tribes_open, _pause_vis()])
	# hotkeys: off while the menu is open, then R · F
	var shop0 := JSON.stringify(app.P["shop"])
	var gold0 := float(app.P["gold"])
	app.sysm.open_pause()
	_key(KEY_R)
	_check("hotkey_off_in_menu", JSON.stringify(app.P["shop"]) == shop0 and float(app.P["gold"]) == gold0)
	app.sysm.close_all()
	_key(KEY_R)
	await _wait(0.5)
	_check("hotkey_R_rerolls", JSON.stringify(app.P["shop"]) != shop0, "gold %s → %s" % [gold0, app.P["gold"]])
	var lt: Label = app.prep.btn_lock.get_node("LockText")
	var l0 := lt.text
	_key(KEY_F)
	await _wait(0.5)
	_check("hotkey_F_locks", lt.text != l0, "%s → %s" % [l0, lt.text])
	_key(KEY_F)
	await _wait(0.3)
	# settings write (B2: calm is kept)
	app.sysm._apply("calm", true)
	var pf := FileAccess.get_file_as_string("user://s347r4-prefs_file.json")
	_check("settings_saved", app.pref_calm and pf.contains("\"calm\":true"), pf)
	app.sysm._apply("calm", false)
	# give up (C1 E1)
	app.sysm._pick("giveup")
	await _wait(1.0)
	var hist := FileAccess.get_file_as_string("user://s347r4-history_file.json")
	_check("giveup_run_end", app.screen == "runEnd" and app.run_end.title.text == TH.ui_text("g_end_gaveup"), "%s '%s'" % [app.screen, app.run_end.title.text])
	_check("giveup_history", hist.contains("\"gu\":true"), hist.left(160))
	app.run_end.show_details(true)
	await _wait(0.4)
	await _shot("6-runend")
	app.run_end.show_details(false)
	_key(KEY_ESCAPE)
	_check("esc_off_on_run_end", _pause_vis() == "closed", _pause_vis())
	# Space = fight (new run)
	app.start_new_run(4243)
	await _wait(1.5)
	app.do_buy(0, {"at": "board", "row": 0.0, "lane": 0.0}) # an empty team asks "fight anyway?" first (app _on_fight)
	await _wait(0.3)
	_key(KEY_SPACE)
	await _wait(0.6)
	_check("hotkey_Space_fights", app.screen == "battle", app.screen)
	print("S347_DONE fails=%d" % fails)
	quit()
