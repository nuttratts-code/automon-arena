# s342zj CHECK (sample only): F6 cheat → PL-7 Lv1 board + bench + shop card 1, then buy card 1 → Lv2 on the board.
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zj_f6.gd -- <out>
extends SceneTree
const SH := preload("res://scripts/shop.gd")
var out := ""
var app: Node

func _shot(n: String) -> void:
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	await _wait(10)
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zj-%s.json" % k)
	app.start_new_run(4242)
	await _wait(30)
	var g0 := float(app.P["gold"])
	var ev := InputEventKey.new()
	ev.keycode = KEY_F6
	ev.pressed = true
	Input.parse_input_event(ev)
	await _wait(60)
	var units := SH.all_units(app.P).filter(func(x): return x["u"]["id"] == "PL-7")
	print("ZJ after F6: PL-7 units=%s shop0=%s gold %s -> %s" % [str(units.map(func(x): return [x["ref"], x["u"]["level"]])), str(app.P["shop"][0]), g0, app.P["gold"]])
	await _shot("1_after_f6")
	var tgt: Dictionary = units.filter(func(x): return x["ref"]["at"] == "board")[0]["ref"]
	var r: Variant = app.do_buy_merge(0, tgt)
	print("ZJ buy_merge card 0 -> %s : %s" % [str(tgt), str(r)])
	await _wait(240)
	units = SH.all_units(app.P).filter(func(x): return x["u"]["id"] == "PL-7")
	print("ZJ after buy: PL-7 units=%s" % str(units.map(func(x): return [x["ref"], x["u"]["level"]])))
	await _shot("2_after_buy_lv2")
	quit()
