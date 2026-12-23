# s342w check: no drop at the dock edge · red when > half inside the dock column · B1 veil + plate · pixel break-up
# (old s342u check: one drag preview — creature over the board, card over the bench/shop, switch shrink+fade 0.12 s.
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
		app.set(k, "user://s342w-%s.json" % k)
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
	var dr: Rect2 = prep.dock.get_global_rect()
	var dk: Vector2 = dr.get_center()
	var board := Vector2(430, 250)
	var ref := {"at": "board", "row": 1.0, "lane": 0.0}
	dc = prep.drag_preview(ref, null, Vector2.ZERO)
	root.add_child(dc) # s342w b: same parent as Godot's real drag preview (root canvas), not a top CanvasLayer
	prep.drag_started(ref)
	await _at(board, 20)
	await _shot("w1_board")
	var low := Vector2(dk.x, dr.end.y + 90) # picture ~1/4 inside → not red
	await _glide(board, low, 10)
	await _at(low, 15)
	await _shot("w2_quarter_in")
	var mid := Vector2(dk.x, dr.end.y + 50) # picture ~2/3 inside → red, pointer still below the dock
	await _glide(low, mid, 6)
	await _at(mid, 15)
	await _shot("w3_red_below_dock")
	await _glide(mid, dk, 6)
	await _at(dk, 15)
	await _shot("w4_pointer_in_dock")
	print("DIAG sell_now=", dc.sell_now, " drag_sell=", prep._drag_sell)
	prep._sell_drop(ref)
	dc.queue_free()
	prep.drag_ended()
	for i in 4:
		await create_timer(0.09).timeout
		await _shot("w5_fx_%d" % i)
	print("S342W done")
	quit()
