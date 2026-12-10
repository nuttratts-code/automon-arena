# s339u-detail r4q cont. PROBE (read-only, 9 Dec): owner bug "the arena twitches when a card / unit is pressed".
# Per frame around each tap: camera + lens + viewport state, CPU time of tapped(), and a full screenshot.
# Args: <out dir> <tag> <click|none>   (run once with --fixed-fps 60 for frame-aligned shots, once without for real timing)
extends "res://tools/card3d_test/s339u4k_check.gd"

var mode := "click"
var shots := true
var fno := 0

func _state(n: String) -> void:
	var st: Node3D = app.stage
	var cam: Camera3D = st.cam
	var vp := root.get_viewport()
	print("S339U4R_F %s f=%d drawn=%d cam_o=%s cam_proj=%d cam_size=%.6f fo=%s k=%.4f vp=%s vis=%s world=%s blk=%s card=%s cardpos=%s" % [
		n, fno, Engine.get_frames_drawn(), cam.global_transform.origin, cam.projection,
		cam.size, cam.frustum_offset, st.k, st.vp, vp.get_visible_rect().size, app.world.visible,
		app.world.blocker.visible if app.world.get("blocker") != null else "-", app.prep.card.visible, app.prep.card.position])

func _frames(n: String, count: int) -> void:
	for i in count:
		await process_frame
		await RenderingServer.frame_post_draw
		fno += 1
		_state("%s_%02d" % [n, i])
		if shots:
			root.get_texture().get_image().save_png("%s/%s_%s_%02d.png" % [out, tag, n, i])

func _press(ref: Dictionary) -> void:
	if mode != "click":
		return
	var t0 := Time.get_ticks_usec()
	app.prep.tapped(ref, _cell(ref))
	var t1 := Time.get_ticks_usec()
	print("S339U4R_TAP %s cpu_ms=%.2f" % [str(ref), (t1 - t0) / 1000.0])

func _mock() -> void:
	var a := OS.get_cmdline_user_args()
	mode = a[2]
	shots = a.size() < 4 or a[3] != "noshot"
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	app.prep.card.visible = false
	app.prep.sel = null
	app.prep.render()
	await create_timer(1.0).timeout
	for step in [["A_shop", {"at": "shop", "i": 1}], ["B_bench", {"at": "bench", "i": 0}], ["C_board", {"at": "board", "row": 0, "lane": 0}]]:
		await _frames(step[0] + "_pre", 4)
		_press(step[1])
		await _frames(step[0] + "_post", 16)
		await create_timer(0.5).timeout
	# real-time frame pacing (no shots): frame deltas around a tap
	shots = false
	for step in [["D_shop", {"at": "shop", "i": 2}], ["E_board", {"at": "board", "row": 1, "lane": 0}]]:
		var last := Time.get_ticks_usec()
		for i in 30:
			if i == 10:
				_press(step[1])
			await process_frame
			var now := Time.get_ticks_usec()
			print("S339U4R_DT %s %02d %.2f" % [step[0], i, (now - last) / 1000.0])
			last = now
