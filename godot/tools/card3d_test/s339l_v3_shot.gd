# s339l (owner D2, 8 Dec): V3 chips (shop_card.gd consts) in the sample — shots of shop 4 chips, shop chip_test, bench, board.
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s339l_v3_shot.gd -- <out dir> <tag>
extends SceneTree
const PREP := preload("res://scripts/ui/prep.gd")
var out := ""
var tag := ""
var app: Node

func _shot(n: String) -> void:
	for i in 14:
		await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, n])

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	tag = a[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339l-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var sh: Array = app.P["shop"]
	for i in sh.size():
		if sh[i] is Dictionary:
			if i == 0:
				sh[i]["id"] = "PL-7"
			elif String(sh[i]["id"]) == "PL-7":
				sh[i]["id"] = "PT-2"
	app.P["gold"] = 99
	app.prep.render()
	app.prep.shop3d.force_at = Vector2(4, 4)
	await create_timer(4.0).timeout
	await _shot("shop4")
	if OS.get_cmdline_user_args().size() > 2:
		var info := app.prep.find_child("Info", true, false) as CanvasItem
		print("S339L info ", info.get_path() if info else "none")
		if info:
			info.visible = false
		await _shot("shop4_noinfo")
		quit()
		return
	PREP.chip_test = true
	app.prep.render()
	await create_timer(2.5).timeout
	await _shot("shop7")
	PREP.chip_test = false
	app.do_buy(0, {"at": "bench", "i": 0.0})
	app.do_buy(1, {"at": "board", "row": 0.0, "lane": 0.0})
	app.prep.render()
	await create_timer(3.0).timeout
	await _shot("bench_board")
	print("S339L done")
	quit()
