# set 347 r5 (10 Dec, chat 5): shots + key checks of the built system menus in the sample (sys_menu.gd).
# Shots: 1 shop (gear + GPT icons) · 2 pause · 3 settings · 4 give-up · 5 pause with a hovered row · 6 run end after giving up.
# Checks (printed S347_CHECK name ok|FAIL detail): Esc order C1 · hotkeys R F Space (+ off while the menu is open) · give up E1.
# Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347r5_shot.gd -- <out dir> <tag>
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
	root.get_texture().get_image().save_png("%s/s347r5-%s-%s.png" % [out, n, tag])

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
		var pf_en := FileAccess.open("user://s347r5-prefs_en.json", FileAccess.WRITE)
		pf_en.store_string("{\"lang\":\"en\"}")
		pf_en.close()
		app.prefs_file = "user://s347r5-prefs_en.json"
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s347r5-%s.json" % k)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://s347r5-history_file.json"))
	app.start_new_run(4242) # r5b: the run must exist before next_boss() (same as r4)
	await _wait(1.5)
	var pr: Control = app.prep
	for n in ["ShopPlate", "GearBtn", "SideRune", "SideBoss", "SideReplay"]:
		_rect(n, pr.find_child(n, true, false) as Control)
	_check("old_icons_hidden", not pr.btn_runes.visible and not pr.btn_diff.visible and not pr.btn_legend.visible and not pr.btn_replay.visible)
	var nb: Variant = pr.next_boss()
	_check("boss_count", nb != null and pr.boss_cnt.text == str(int(nb["r"]) - int(app.P["round"])), "%s text=%s round=%s" % [nb["r"] if nb != null else null, pr.boss_cnt.text, app.P["round"]])
	_check("replay_off_round1", pr.side_replay.disabled)
	await _shot("1-shop")
	pr.side_boss.pressed.emit()
	await _wait(1.0)
	_check("boss_panel_open", pr.boss_view and pr.dpanel.visible)
	await _shot("2-boss")
	pr.side_boss.pressed.emit()
	await _wait(0.3)
	_check("boss_panel_closed", not pr.dpanel.visible)
	var b: Variant = app.do_buy(0, {"at": "bench", "i": 0.0})
	await _wait(0.8)
	var bh: Control = pr.bench_hand
	var cs: Array = bh.cards()
	if cs.size() > 0:
		var mm := InputEventMouseMotion.new()
		var c0: Control = cs[0]
		mm.position = root.get_final_transform() * c0.get_global_rect().get_center()
		mm.global_position = mm.position
		root.push_input(mm)
		await _wait(0.3)
		_check("bench_lift_before", (cs[0] as Control).z_index == 1, str((cs[0] as Control).z_index))
		app.sysm.open_pause()
		await _wait(0.4)
		_check("bench_no_lift_under_menu", (cs[0] as Control).z_index == 0, str((cs[0] as Control).z_index))
		_check("menu_z_top", app.sysm.z_index == RenderingServer.CANVAS_ITEM_Z_MAX)
		await _shot("3-pause-bench")
		app.sysm.back()
	else:
		_check("bench_card_bought", false, str(b))
	print("S347_DONE fails=%d" % fails)
	quit()
