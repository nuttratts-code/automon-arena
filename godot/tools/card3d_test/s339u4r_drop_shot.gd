# s339u-detail r4r cont. 4 (owner A1 · B1 · D2): the lifted card's drop shadow vs the shop frame's gold line.
# States: rest · hover shop 2 · pick shop 2 (panel open, pointer away) · pick + hover · hover first / last shop card ·
# deal hop frames after a reroll · bench (hand): hover n_1 · pick n_1. Prints the shop line top (screen px, ShopPlate
# frame bottom − 13 texture rows) and each visible drop shadow's screen rect.
# Run: <godot> --path . --resolution WxH --fixed-fps 60 -s res://tools/card3d_test/s339u4r_drop_shot.gd -- <out> <tag>
extends SceneTree

var out := ""
var tag := ""
var app: Node
var ctl: Node
var row: Control
const AWAY := Vector2(5, 5)

func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, n])

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _pt(c: Control, f := Vector2(0.5, 0.42)) -> Vector2:
	return c.get_global_transform_with_canvas() * (c.size * f)

func _say(n: String) -> void:
	var ft := root.get_final_transform()
	var pl := app.prep.find_child("ShopPlate", true, false) as Control
	var fr: Rect2 = pl.call("frame_rect")
	var gx := pl.get_global_transform_with_canvas()
	var y_top: float = (ft * gx * Vector2(0.0, fr.end.y - 13.0 * float(pl.get("corner_scale")))).y
	var y_end: float = (ft * gx * fr.end).y
	var s := ""
	for c3 in get_nodes_in_group(&"card3d"):
		var d: Variant = c3.get("drop")
		if d == null or not is_instance_valid(d) or (d as CanvasItem).modulate.a <= 0.01 or not (d as CanvasItem).is_visible_in_tree():
			continue
		var dr := d as Control
		var r: Rect2 = ft * dr.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, dr.size)
		s += " [%s a=%.2f x %.1f–%.1f y %.1f–%.1f]" % [c3.get_parent().name, dr.modulate.a, r.position.x, r.end.x, r.position.y, r.end.y]
	print("S339U4R4 %s line_top=%.2f frame_end=%.2f%s" % [n, y_top, y_end, s])

# same frame twice (time frozen): cut on | cut off → only rows from the line down may differ
func _ab(n: String) -> void:
	Engine.time_scale = 0.0
	for i in 3:
		await process_frame
	await _shot(n + "_cuton")
	var pl: Variant = ctl.get("plate")
	ctl.set("plate", null)
	for i in 3:
		await process_frame
	await _shot(n + "_cutoff")
	ctl.set("plate", pl)
	for i in 3:
		await process_frame
	Engine.time_scale = 1.0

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
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339u4r4-%s.json" % k)
	app.start_new_run(4242)
	await _wait(1.5)
	row = app.prep.shop_row
	ctl = app.prep.get_node("ShopCard3D")
	print("S339U4R4_SIZE root=%s final=%s" % [root.size, root.get_final_transform()])
	ctl.force_at = AWAY
	await _wait(0.8)
	_say("0_rest")
	await _shot("0_rest")
	var c2 := row.get_child(2) as Control
	ctl.force_at = _pt(c2)
	await _wait(0.8)
	_say("1_hover2")
	await _shot("1_hover2")
	if ctl.get("plate") != null:
		await _ab("1_hover2")
	ctl.force_at = AWAY
	await _wait(0.6)
	app.prep.tapped(c2.get("ref"), c2)
	await _wait(1.0)
	_say("2_pick2")
	await _shot("2_pick2")
	ctl.force_at = _pt(c2)
	await _wait(0.8)
	_say("3_pick2_hover")
	await _shot("3_pick2_hover")
	if ctl.get("plate") != null:
		await _ab("3_pick2_hover")
	app.prep.dpanel.close()
	app.prep.sel = null
	app.prep.card.visible = false
	app.prep.render()
	ctl.force_at = AWAY
	await _wait(0.8)
	for i in [0, row.get_child_count() - 1]:
		var c := row.get_child(i) as Control
		ctl.force_at = _pt(c)
		await _wait(0.8)
		_say("4_hover%d" % i)
		await _shot("4_hover%d" % i)
	ctl.force_at = AWAY
	await _wait(0.8)
	app.P["gold"] = 99
	app.do_reroll()
	for f in 24:
		await process_frame
		if f % 2 == 1:
			_say("5_deal%02d" % f)
			root.get_texture().get_image().save_png("%s/%s_5_deal%02d.png" % [out, tag, f])
	await _wait(1.0)
	app.P["gold"] = 99
	for i in 3:
		app.do_buy(i, {"at": "bench", "i": float(i)})
		await process_frame
	app.prep.render()
	await _wait(1.0)
	var n1: Control = app.prep.cells["n_1"]
	ctl.force_at = n1.get_global_transform_with_canvas() * (n1.size * Vector2(0.8, 0.3))
	await _wait(0.8)
	_say("6_bench_hover")
	await _shot("6_bench_hover")
	ctl.force_at = AWAY
	await _wait(0.6)
	app.prep.tapped(n1.get("ref"), n1)
	await _wait(1.0)
	_say("7_bench_pick")
	await _shot("7_bench_pick")
	print("S339U4R4 done")
	quit()
