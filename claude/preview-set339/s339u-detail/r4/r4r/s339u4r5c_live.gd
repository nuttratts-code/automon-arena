# s339u-detail r4r 5c PROBE (read-only): is the detail-panel card's tribe rig live? Taps 3 shop cards + 1 board unit,
# prints rig kind / amount / _live after 1 s and saves 2 panel-card crops 0.4 s apart (motion = they differ).
# Args: <out dir> <tag>
extends "res://tools/card3d_test/s339u4k_check.gd"

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	await create_timer(0.5).timeout
	print("S5C warm_left=", app.prep.dpanel.get_node_or_null("RigWarm") != null)
	for ref in [{"at": "shop", "i": 0}, {"at": "shop", "i": 1}, {"at": "shop", "i": 2}, {"at": "shop", "i": 3}, {"at": "shop", "i": 4}, {"at": "board", "row": 1, "lane": 0}]:
		app.prep.tapped(ref, _cell(ref))
		await create_timer(1.0).timeout
		var dp: Control = app.prep.dpanel
		var k: Control = dp.get("_keep")
		if k == null:
			print("S5C ", ref, " no card"); continue
		var c3: Control = k.get_node("Card3D")
		var rig: Node = c3.get("rig")
		print("S5C ", ref, " tribe_kind=", c3.get("_rig_kind"), " live=", c3.get("_live"), " amount=", rig.get("amount") if rig else -1.0, " visible=", k.is_visible_in_tree())
		var r := Rect2i(k.get_global_rect())
		var sc := root.get_viewport().get_final_transform()
		r = Rect2i(Vector2i(sc * Vector2(r.position)), Vector2i(Vector2(r.size) * sc.get_scale()))
		for j in 2:
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.get_region(r).save_png("%s/%s_%s_%d.png" % [out, tag, str(ref.get("i", "b")), j])
			await create_timer(0.4).timeout
	quit()
