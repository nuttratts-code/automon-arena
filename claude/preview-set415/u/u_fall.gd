extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415u: a fall, every 3rd picture, zoomed on the one who falls. args: <out>
var A := OS.get_cmdline_user_args()
func _process(_d: float) -> bool: return false
func _initialize() -> void:
	await _boot(A[0])
	var res := _sim(_team(["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"], [3, 3, 1, 2, 2, 1]), _team(["WY-7", "PT-4", "SF-1", "PL-3", "HL-3", "WN-1"], [2, 2, 2, 2, 2, 2]), {"seed": 77.0})
	app.set_speed(4, false)
	app._show_battle(res, app.cm, "x", [], true)
	while not view.playing: await process_frame
	while view.clock < 11500.0: await process_frame
	app.set_speed(1, false)
	while view.afx.falls.is_empty() and not view.is_ended: await process_frame
	var p: Vector2 = view.stage.on_screen(view.stage.unit("battle", view.afx.falls[0]["to"])["home"])
	print("INFO p ", p, view.get_viewport().get_visible_rect(), root.get_texture().get_size(), " cam ", view.get_viewport().get_camera_3d().unproject_position(view.stage.unit("battle", view.afx.falls[0]["to"])["home"]))
	p = view.get_viewport().get_final_transform() * view.get_viewport().get_camera_3d().unproject_position(view.stage.unit("battle", view.afx.falls[0]["to"])["home"])
	var f0: Dictionary = view.afx.falls[0]
	print("INFO sh ", f0.get("shade"), " ", f0["shade"].position if f0.get("shade") != null else null, " ", view.stage.unit("battle", f0["to"])["cast"].global_position)
	for i in 12:
		await RenderingServer.frame_post_draw
		var im: Image = root.get_texture().get_image()
		im.get_region(Rect2i(int(p.x) - 150, int(p.y) - 130, 300, 260)).save_png("%s/f_%02d.png" % [A[0], i])
		if f0.get("shade") != null:
			f0["shade"].visible = false
			view.afx.hold = true
			Engine.time_scale = 0.0
			await process_frame
			await RenderingServer.frame_post_draw
			var b: Image = root.get_texture().get_image().get_region(Rect2i(int(p.x) - 150, int(p.y) - 130, 300, 260))
			b.save_png("%s/n_%02d.png" % [A[0], i])
			f0["shade"].visible = true
			view.afx.hold = false
			Engine.time_scale = 1.0
		for j in 3: await process_frame
	print("INFO shade ", view.afx.falls)
	print("DONE")
	quit()
