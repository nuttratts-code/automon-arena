# s342zb: switch light (style 5 only) colour sample — peak frame (t 0.5) both ways for ★, ★★ now, 3 darker silvers
# (owner B2), ★★★. Run windowed:
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zb_shot.gd -- <out> <id>
extends SceneTree
const DC := preload("res://scripts/ui/drag_card.gd")
const SFX := preload("res://scripts/ui/switch_fx.gd")
var out := ""
var app: Node
var dc: Control
func _at(p: Vector2, frames: int) -> void:
	for i in frames:
		dc.position = p
		Input.warp_mouse(root.get_final_transform() * p)
		await process_frame
func _shot(n: String) -> void:
	await process_frame
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func _pose(dir: int, tt: float) -> void:
	dc.force_want = float(dir)
	dc._want = float(dir)
	dc._fx_dir = dir
	dc._fx_t = tt
	dc._t = tt if dir == 1 else 1.0 - tt
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var uid: String = a[1] if a.size() > 1 else "PT-2"
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zb-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var prep: Node = app.prep
	var sh: Variant = app.P["shop"]
	if sh is Array and sh.size() > 0:
		if sh[0] is Dictionary:
			sh[0]["id"] = uid
		else:
			sh[0] = uid
	app.P["gold"] = 99
	app.do_buy(0, {"at": "board", "row": 1.0, "lane": 0.0})
	prep.render()
	await create_timer(1.2).timeout # board summon light over
	var ref := {"at": "board", "row": 1.0, "lane": 0.0}
	var pt := Vector2(470, 330)
	dc = prep.drag_preview(ref, null, Vector2.ZERO)
	root.add_child(dc)
	prep.drag_started(ref)
	await _at(pt, 20)
	dc.hold = true
	# crop box in image px: card + creature + light reach
	var k: Vector2 = dc.get_global_transform_with_canvas().get_scale()
	var cr := Rect2(-dc._grab * dc._src_scale, dc.c3.size * dc._src_scale)
	var mr := Rect2(Vector2(-48, -112), Vector2(96, 96))
	var u := cr.merge(mr).grow(70.0)
	var ft := root.get_final_transform()
	var o: Vector2 = dc.get_global_transform_with_canvas().origin
	var p0: Vector2 = ft * (o + u.position)
	var p1: Vector2 = ft * (o + u.end)
	print("DIAG crop=", [int(p0.x), int(p0.y), int(p1.x), int(p1.y)], " k=", k)
	var cols := {"lv1": DC.FX_COL[0], "lv2_now": DC.FX_COL[1], "lv2_s1": Color(0.62, 0.72, 0.90),
		"lv2_s2": Color(0.50, 0.64, 0.92), "lv2_s3": Color(0.40, 0.54, 0.86), "lv3": DC.FX_COL[2]}
	dc._lvl = 2
	for n in cols:
		DC.FX_COL[1] = cols[n]
		for dir in [1, 0]:
			for tt in [0.3, 0.5]:
				_pose(dir, tt)
				await _shot("%s_d%d_t%d" % [n, dir, int(tt * 10)])
	print("S342ZB done")
	quit()
