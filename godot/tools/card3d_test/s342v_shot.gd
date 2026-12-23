# s342u check: one drag preview — creature over the board, card over the bench/shop, switch shrink+fade 0.12 s.
# Run windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342u_shot.gd -- <out>
extends SceneTree
var out := ""
var app: Node
var dc: Control
var top: CanvasLayer
func _at(p: Vector2, frames: int) -> void:
	for i in frames:
		dc.position = p
		Input.warp_mouse(root.get_final_transform() * p)
		await process_frame
func _glide(a: Vector2, b: Vector2, frames: int) -> void:
	for i in frames:
		var p := a.lerp(b, float(i + 1) / frames)
		dc.position = p
		Input.warp_mouse(root.get_final_transform() * p)
		await process_frame
func _shot(n: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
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
		app.set(k, "user://s342v-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var prep: Node = app.prep
	top = CanvasLayer.new()
	top.layer = 128
	root.add_child(top)
	app.P["gold"] = 99
	app.do_buy(0, {"at": "board", "row": 1.0, "lane": 0.0})
	app.do_buy(1, {"at": "bench", "i": 0.0})
	prep.render()
	await create_timer(0.6).timeout
	var bh: Control = prep.get("bench_hand")
	print("DIAG root.size=", root.size, " final=", root.get_final_transform(), " win=", DisplayServer.window_get_size())
	print("DIAG bench_hand rect=", bh.get_global_rect(), " canvasT=", bh.get_global_transform_with_canvas(), " screenT=", bh.get_screen_transform())
	print("DIAG dock=", prep.dock.get_global_rect(), " drop=", prep.bench_drop.get_global_rect())
	for i in 5:
		var cc: Control = prep.cells["n_%d" % i]
		print("DIAG n_", i, " ", cc.get_global_rect(), " vis=", cc.visible)
	var dk: Vector2 = prep.dock.get_global_rect().get_center()
	var board := Vector2(430, 250)
	# 1: board unit dragged over the shop dock = creature, faint red
	dc = prep.drag_preview({"at": "board", "row": 1.0, "lane": 0.0}, null, Vector2.ZERO)
	top.add_child(dc)
	await _at(board, 20)
	await _shot("v1_board")
	await _glide(board, dk, 10)
	await _at(dk, 25)
	await _shot("v2_over_dock_s1")
	dc.queue_free()
	await process_frame
	load("res://scripts/ui/drag_card.gd").sell_style = 2
	dc = prep.drag_preview({"at": "board", "row": 1.0, "lane": 0.0}, null, Vector2.ZERO)
	top.add_child(dc)
	await _at(board, 10)
	await _glide(board, dk, 10)
	await _at(dk, 25)
	await _shot("v2_over_dock_s2")
	load("res://scripts/ui/drag_card.gd").sell_style = 1
	dc.queue_free()
	await process_frame
	# 2: shop card over the dock = still the card
	var sc: Control = prep.cells.get("s_2")
	if sc != null:
		dc = prep.drag_preview({"at": "shop", "i": 2.0}, sc, sc.size * 0.5)
		top.add_child(dc)
		await _at(dk, 25)
		await _shot("v3_shopcard_dock")
		dc.queue_free()
		await process_frame
	# 3: move the board unit to another spot = summon light
	app.do_move({"at": "board", "row": 1.0, "lane": 0.0}, {"at": "board", "row": 0.0, "lane": 1.0})
	for f in [0.15, 0.35, 0.6]:
		await create_timer(f if f == 0.15 else 0.2 if f == 0.35 else 0.25).timeout
		await _shot("v4_move_%03d" % int(f * 100))
	print("S342V done")
	quit()
