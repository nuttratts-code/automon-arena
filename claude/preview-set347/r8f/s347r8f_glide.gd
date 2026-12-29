# s347 r8f SAMPLE probe: shop units glide with the camera — at k 0 / 0.5 / 1 / 0 every unit's feet offset from its slot stays the same.
extends "res://tools/card3d_test/s339u4o_check.gd"
const ST3D := preload("res://scripts/ui/stage3d.gd")

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	app.prep.render(); await create_timer(0.6).timeout
	var st = app.stage
	var base := {}
	for kk in [0.0, 0.5, 1.0, 0.0]:
		st.set_k(kk)
		var worst := 0.0
		var n := 0
		for g in st.groups:
			for id in st.groups[g]:
				var v: Dictionary = st.groups[g][id]
				var sk: String = v.get("slot", "")
				if sk == "":
					continue
				var p: Array = sk.split(":")
				var off: Vector3 = (v["spr"] as Node3D).position - ST3D.slot_pos(int(p[0]), int(p[1]), int(p[2]))
				var bk := "%s/%s" % [g, id]
				if not base.has(bk):
					base[bk] = off
				worst = maxf(worst, (off - base[bk]).length())
				n += 1
		print("R8F_GLIDE k=%.1f cam_k=%.2f units=%d worst_drift=%.5f" % [kk, ST3D.cam_k, n, worst])
