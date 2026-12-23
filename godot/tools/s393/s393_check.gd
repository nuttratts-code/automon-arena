# set 393 (owner D1): every creature x form — size, frame, facing, feet and shadow of the Godot unit = the hub export.
# Run: <godot console> --headless --path . -s res://tools/s393/s393_check.gd
extends SceneTree
const ST := preload("res://scripts/ui/stage3d.gd")

func _initialize() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/unit_shadows.json"))
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/units_stage.json"))
	var st: Node3D = ST.new()
	st.build()
	var n := 0
	var bad := []
	for f in [["units", "scale", 1], ["units_f3", "scale_f3", 3]]:
		for id in m[f[0]]:
			n += 1
			var u: Dictionary = d[f[0]][id]
			var k := float(d[f[1]][id]["k"])
			st.add_unit("battle", {"id": id, "side": 0, "row": 0, "lane": 0, "form_level": f[2], "c": {"id": id, "tribe": ""}})
			var g: Dictionary = st.unit("battle", id)
			var s: Sprite3D = g["spr"]
			var fh := float(m[f[0]][id]["fh"])
			var fw := float(m[f[0]][id]["fw"])
			var why := ""
			if not s.texture.resource_path.ends_with("%s%s.png" % [id, "_f3" if f[2] == 3 else ""]): why = "picture " + s.texture.resource_path
			elif absf(s.pixel_size - ST.wpp() * k) > 0.000001: why = "size %f want %f" % [s.pixel_size, ST.wpp() * k]
			elif s.flip_h != bool(u["mirror"]): why = "facing"
			elif g["shadow"].get_node_or_null("SunShadow") == null: why = "no shadow"
			else: # feet point of the picture lands on the slot (seen along the sprite plane)
				var up: Vector3 = ST.lean()
				var fx := (float(u["feet"][0]) - 0.5) * fw * s.pixel_size * (-1.0 if s.flip_h else 1.0)
				var p: Vector3 = s.position + Vector3(fx, 0, 0) + up * ((0.5 - float(u["feet"][1])) * fh * s.pixel_size)
				var want: Vector3 = st.slot_pos(0, 0, 0) + Vector3(0, 0.05, 0)
				if p.distance_to(want) > 0.001: why = "feet off by %s" % str(p - want)
			if why != "": bad.append("%s form %d: %s" % [id, f[2], why])
	print("S393 CHECK: %d / %d" % [n - bad.size(), n])
	for b in bad: print("  ", b)
	quit(0 if bad.is_empty() else 1)
