# s339n: gold float number (look ข4) in game — buy / reroll / sell / round start; per action a shot just after (0.08 s) and near
# the top (0.66 s), each with a twin frame where only the float is hidden (diff = the float's ink, for the frame-line measure).
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s339n_goldfloat.gd -- <out dir> <tag>
extends SceneTree
var out := ""
var tag := ""
var app: Node
var info := {}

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
		app.set(k, "user://s339n-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	app.P["gold"] = 30
	app.prep.render()
	app.prep.shop3d.force_at = Vector2(4, 4)
	await create_timer(4.0).timeout
	info["chip"] = _rect(app.prep.chip_gold)
	await _act("buy", func() -> void: app.do_buy(0, {"at": "bench", "i": 0.0}))
	await _act("reroll", func() -> void: app.do_reroll())
	await _act("sell", func() -> void: app.do_sell({"at": "bench", "i": 0.0}))
	await _act("round", func() -> void: app.begin_round())
	var f := FileAccess.open("%s/%s.json" % [out, tag], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("S339N done")
	quit()

func _rect(c: Control) -> Array:
	var r := c.get_global_rect()
	var m: Transform2D = c.get_viewport().get_final_transform() # canvas → window px
	var p0: Vector2 = m * r.position
	var p1: Vector2 = m * r.end
	return [p0.x, p0.y, p1.x - p0.x, p1.y - p0.y]

func _act(name: String, fn: Callable) -> void:
	var g0: float = float(app.P["gold"])
	fn.call()
	var gf: Label = app.prep._gf
	info[name] = {"gold": [g0, float(app.P["gold"])], "text": gf.text if gf != null else ""}
	await create_timer(0.08).timeout
	await _pair(name + "_t0")
	await create_timer(0.5).timeout
	await _pair(name + "_t1")
	await create_timer(1.2).timeout

func _pair(name: String) -> void:
	var gf: Label = app.prep._gf
	var tw: Tween = app.prep._gf_tw
	if tw != null:
		tw.pause()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, name])
	info[name] = {"rect": _rect(gf) if gf != null else [], "a": gf.modulate.a if gf != null else 0.0, "value": app.prep.chip_gold.text}
	if gf != null:
		gf.visible = false
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png("%s/%s_%s_off.png" % [out, tag, name])
		gf.visible = true
	if tw != null:
		tw.play()
