# set 396: runs ONE test of tests/test_ui.gd (fast red/green check). <godot> --headless --path . -s res://tools/s396/one_test.gd -- test_stage_hub_units
extends SceneTree
func _initialize() -> void:
	var t: Object = load("res://tests/test_ui.gd").new()
	if "root" in t: t.set("root", root)
	var r: Variant = await t.call(OS.get_cmdline_user_args()[0])
	print("ONE TEST: ", r)
	quit(0 if str(r) == "ok" else 1)
