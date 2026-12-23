# s339u-detail r4q SAMPLE check: B1 gem badge as a baked 1:1 picture (detail_panel _badge_piece) + panel rise s/2 − t/2.
# Same states as the r4o check (mock pictures were made on those). Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4o_check.gd"

func _geo(n: String) -> void:
	super(n)
	var d: Control = app.prep.dpanel
	var sp := d.find_child("Badge", true, false) as Sprite2D
	if sp == null:
		print("S339U4Q_BADGE %s none" % n)
		return
	var t: Transform2D = SC.px_xform(sp)   # snapped like the renderer (Controls on whole units)
	print("S339U4Q_BADGE %s px_origin=%s px_scale=%s tex=%s clip=%s" % [n, t.origin, t.get_scale(), sp.texture.get_size(), d.clip_contents])
