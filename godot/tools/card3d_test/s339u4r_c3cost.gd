# s339u-detail r4r PROBE (read-only): what a NEW Card3D costs (the detail panel makes one per tap) vs re-filling an old one.
# Args: <out dir> <tag> c3cost
extends "res://tools/card3d_test/s339u4k_check.gd"

const C3 := preload("res://scripts/ui/card3d/card3d.gd")

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	app.prep.card.visible = false
	app.prep.sel = null
	app.prep.render()
	await create_timer(1.0).timeout
	var ids: Array = app.cm.keys()
	var hold := Control.new()
	hold.position = Vector2(40, 40)
	root.add_child(hold)
	var keep: Control = null
	for rep in 4:
		var c: Dictionary = app.cm[ids[rep % ids.size()]]
		var vals: Dictionary = app.prep.card_vals(c, 1)
		# new Card3D (as detail_panel._card_i)
		var t0 := Time.get_ticks_usec()
		var c3: Control = C3.new()
		c3.size = Vector2(70, 98)
		hold.add_child(c3)
		c3.fill_card(c, vals, false, false, false, 1, true)
		c3.set_live(true)
		var t1 := Time.get_ticks_usec()
		await process_frame
		var t2 := Time.get_ticks_usec()
		await process_frame
		var t3 := Time.get_ticks_usec()
		print("S339U4R_C3 new rep%d make=%.1f frame1=%.1f frame2=%.1f" % [rep, (t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0])
		if keep == null:
			keep = c3
		else:
			c3.queue_free()
		await create_timer(0.3).timeout
		# the same old Card3D re-filled with the next unit
		var c2: Dictionary = app.cm[ids[(rep + 5) % ids.size()]]
		var u0 := Time.get_ticks_usec()
		keep.fill_card(c2, app.prep.card_vals(c2, 1), false, false, false, 1, true)
		keep.set_live(true)
		var u1 := Time.get_ticks_usec()
		await process_frame
		var u2 := Time.get_ticks_usec()
		await process_frame
		var u3 := Time.get_ticks_usec()
		print("S339U4R_C3 reuse rep%d fill=%.1f frame1=%.1f frame2=%.1f" % [rep, (u1 - u0) / 1000.0, (u2 - u1) / 1000.0, (u3 - u2) / 1000.0])
		await create_timer(0.3).timeout
