extends "D:/GitHub/automon-arena/claude/preview-set415/y/y_time.gd"
# set 415y-3 (F1): which materials are drawn for the first time in the fight? run ALONE, FIX= (no --fixed-fps), new tag = empty shader cache.
# args: <out> game <open> ; every picture whose drawing takes over 40 ms is printed with the materials that no picture before it had
var seen := {}

func _key(m: Material, how: String) -> String:
	if m is ShaderMaterial and m.shader != null:
		var c: String = m.shader.code
		return "%s shader %d %s [%s]" % [how, m.shader.get_rid().get_id() & 0xffffffff, m.shader.resource_path.get_file(), c.substr(c.find("render_mode"), 90).replace("\n", " ")]
	if m is BaseMaterial3D: return "%s std tr%d sh%d cull%d blend%d bill%d em%d nodepth%d tex%s" % [how, m.transparency, m.shading_mode, m.cull_mode, m.blend_mode, m.billboard_mode, int(m.emission_enabled), int(m.no_depth_test), m.albedo_texture != null]
	return "%s %s" % [how, m]

func _look() -> Array:
	var out := []
	for n in root.find_children("*", "", true, false):
		var l := []
		if n is GeometryInstance3D and n.is_visible_in_tree():
			var how: String = n.get_class()
			for m in [n.material_override, n.material_overlay]: if m != null: l.append(_key(m, how))
			if n is SpriteBase3D: l.append("Sprite cut%d tr%s sh%s bill%d dbl%s flt%d nod%s" % [n.alpha_cut, n.transparent, n.shaded, n.billboard, n.double_sided, n.texture_filter, n.no_depth_test])
			var me: Mesh = n.mesh if n is MeshInstance3D else n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh != null else null
			if me != null:
				how += "/" + me.get_class()
				for i in me.get_surface_count():
					var m: Material = me.surface_get_material(i)
					if n is MeshInstance3D and i < n.get_surface_override_material_count() and n.get_surface_override_material(i) != null: m = n.get_surface_override_material(i)
					if m != null: l.append(_key(m, how))
		elif n is CanvasItem and n.is_visible_in_tree():
			if n.material != null: l.append(_key(n.material, "2D"))
		for k in l:
			if not seen.has(k):
				seen[k] = true
				out.append("%s @ %s" % [k, n.name])
	return out

func _worst(n: String, secs: float) -> void:
	var t0 := Time.get_ticks_usec()
	var was := t0
	while was - t0 < secs * 1.0e6 and not view.is_ended:
		await RenderingServer.frame_pre_draw
		var mid := Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var end := Time.get_ticks_usec()
		var new := _look()
		if end - mid > 40000 or not new.is_empty(): print("INFO %s clock %d drawing %.0f ms, new %d" % [n, view.clock, (end - mid) / 1000.0, new.size()])
		for k in new: print("INFO      ", k)
		await process_frame
		was = Time.get_ticks_usec()

func _initialize() -> void:
	RenderingServer.frame_post_draw.connect(func(): if view != null and not view.playing: _look()) # all that was drawn before the fight
	await super._initialize()
