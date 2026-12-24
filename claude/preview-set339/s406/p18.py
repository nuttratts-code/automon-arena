# set 406: creature shadows stay under the creature and follow it. python -I p18.py <game root>
# Every file is patched from its *.bak-s406 copy (made on the first run). Undo = put those copies back.
import os, shutil, sys

root = sys.argv[1]
done = {}


def patch(rel, edits):
    p = os.path.join(root, rel)
    bak = p + ".bak-s406"
    if not os.path.exists(bak):
        shutil.copy2(p, bak)
    raw = open(bak, "rb").read().decode("utf-8")
    crlf = "\r\n" in raw
    t = raw.replace("\r\n", "\n")
    for old, new in edits:
        assert t.count(old) == 1, (rel, t.count(old), old[:90])
        t = t.replace(old, new)
    done[p] = (t.replace("\n", "\r\n") if crlf else t).encode("utf-8")


STEN_W = "stencil_mode write, compare_always, 7; // set 406: no shadow is drawn on a creature (stage3d.gd STENCIL)\n"

patch("art/arena_r38/shader/s239_unitshadow.gdshader", [
    ("shadows_disabled, fog_disabled;\n",
     "shadows_disabled, fog_disabled;\nstencil_mode read, compare_not_equal, 7;   // set 406: never on a creature (stage3d.gd STENCIL)\n"),
    ("uniform sampler2D tex : source_color, filter_nearest;\n",
     "uniform sampler2D tex : source_color, filter_nearest;   // set 406: the whole idle sheet, one row\n"
     "uniform float hframes = 1.0;\nuniform float frame = 0.0;   // the picture the creature shows right now\n"),
    ("void fragment() {\n",
     "float body(vec2 p) {   // p = inside one frame; nothing outside it (the next frame starts there)\n"
     "\tif (p.x < 0.0 || p.x >= 1.0 || p.y < 0.0 || p.y >= 1.0) return 0.0;\n"
     "\treturn step(0.5, texture(tex, vec2((p.x + frame) / hframes, p.y)).a);\n}\nvoid fragment() {\n"),
    ("a += step(0.5, texture(tex, uv + vec2(float(i), float(j)) * st).a);", "a += body(uv + vec2(float(i), float(j)) * st);"),
])
for f in ("unit_outline", "merge_line_3d"):
    patch(f"scripts/ui/{f}.gdshader", [
        ("render_mode unshaded, cull_disabled, depth_draw_opaque;\n", "render_mode unshaded, cull_disabled, depth_draw_opaque;\n" + STEN_W)])

patch("scripts/ui/stage3d.gd", [
    ("const USHADOW := Vector3(0.5, 1.4, 0.15) # sample USHADOW: strength (x hub str / 0.5), max length (x unit height), lift\n",
     "const USHADOW := Vector3(0.5, 1.4, 0.06) # sample USHADOW: strength (x hub str / 0.5), max length (x unit height), lift (set 406: 0.15 → 0.06,\n"
     "# the sun shines toward the camera, so a sheet above the feet lay over the shins)\n"
     "const STENCIL := 7 # set 406: creatures mark their pixels with it, the shadow shader leaves those out (= the hub: creature drawn over the shadow)\n"),
    ("static var _sil := {} # cid -> frame-1 texture (shadow silhouette)\n", ""),
    ("	s.modulate = LIT\n	var home :=", "	s.modulate = LIT\n	s.material_override = unit_mat(tex)\n	var home :="),
    ("	var odx := float(us[\"dx\"]) * TILE * (-1.0 if side == 1 else 1.0) # the enemy faces the other way: mirror the oval offset\n"
     "	sh.position = feet + Vector3(odx, _shadow_lift, float(us[\"dy\"]) * TILE)\n",
     "	var oval := 1.0 if float(us[\"a\"]) > 0.0 else 0.0 # set 406: an oval that is off moves nothing (the HP bar hangs on this node; HL-1's stood 122 px off)\n"
     "	var odx := float(us[\"dx\"]) * TILE * (-1.0 if side == 1 else 1.0) * oval # the enemy faces the other way: mirror the oval offset\n"
     "	sh.position = feet + Vector3(odx, _shadow_lift, float(us[\"dy\"]) * TILE * oval)\n"),
    ("	if arena_loaded and not sm9.is_empty():\n		_sun_shadow(sh, s, pk, us, fsize, feet)\n",
     "	var cast: MeshInstance3D = null\n	if arena_loaded and not sm9.is_empty():\n		cast = _sun_shadow(sh, s, us, fsize, feet)\n"),
    ("{\"spr\": s, \"shadow\": sh, \"ring\": ring, \"home\": home,", "{\"spr\": s, \"shadow\": sh, \"cast\": cast, \"ring\": ring, \"home\": home,"),
    ("func _sun_shadow(blob: MeshInstance3D, s: Sprite3D, cid: String, us: Dictionary, fsize: Vector2i, feet: Vector3) -> void:\n"
     "	if not _sil.has(cid):\n		var t: Texture2D = s.texture\n		if s.hframes > 1:\n			var im := t.get_image()\n			if im == null:\n				return\n"
     "			if im.is_compressed():\n				im.decompress()\n			t = ImageTexture.create_from_image(im.get_region(Rect2i(0, 0, fsize.x, fsize.y)))\n"
     "		_sil[cid] = t\n	var stex: Texture2D = _sil[cid]\n",
     "func _sun_shadow(blob: MeshInstance3D, s: Sprite3D, us: Dictionary, fsize: Vector2i, feet: Vector3) -> MeshInstance3D:\n"),
    ("	m.set_shader_parameter(\"tex\", stex)\n",
     "	m.set_shader_parameter(\"tex\", s.texture)\n	m.set_shader_parameter(\"hframes\", float(s.hframes))\n	m.set_shader_parameter(\"frame\", float(s.frame))\n"),
    ("	m.set_shader_parameter(\"dir\", g2 * tall * f.y * minf(float(sdr[1]), USHADOW.y) * float(us[\"len\"]))\n",
     "	var dir := g2 * tall * f.y * minf(float(sdr[1]), USHADOW.y) * float(us[\"len\"])\n	m.set_shader_parameter(\"dir\", dir)\n"),
    ("	blob.add_child(mi)\n",
     "	mi.set_meta(\"rest\", [mi.position, f.y, dir, tall]) # _follow\n	blob.add_child(mi)\n	return mi\n\n"
     "# set 406: a creature's own look (= Sprite3D's: unshaded, nearest, hard edge, modulate) + its stencil mark\n"
     "static func unit_mat(tex: Texture2D) -> StandardMaterial3D:\n"
     "	var m := StandardMaterial3D.new()\n	m.albedo_texture = tex\n	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST\n"
     "	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED\n	m.vertex_color_use_as_albedo = true\n	m.vertex_color_is_srgb = true\n"
     "	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR\n	m.alpha_scissor_threshold = 0.5\n	m.cull_mode = BaseMaterial3D.CULL_DISABLED\n"
     "	m.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM\n	m.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE\n"
     "	m.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS\n	m.stencil_reference = STENCIL\n	return m\n\n"
     "# set 406 (owner C1): the cast shadow does what the creature does: same picture, same place on the ground, gone while it is hidden;\n"
     "# a creature coming up out of the ground (summon light) casts only the part that is out. The HP bar's node stays on the slot.\n"
     "func _follow(v: Dictionary) -> void:\n"
     "	var c: Variant = v.get(\"cast\")\n	if c == null or not is_instance_valid(c) or not is_instance_valid(v[\"spr\"]):\n		return\n"
     "	var s: Sprite3D = v[\"spr\"]\n	var r: Array = c.get_meta(\"rest\")\n	var d: Vector3 = s.position - v[\"home\"]\n"
     "	var feet_row := maxf(float(r[1]), 0.01)\n	var rows := clampf(feet_row + minf(d.y, 0.0) / float(r[3]), 0.0, 1.0) # picture rows above the ground\n"
     "	c.position = r[0] + Vector3(d.x, 0.0, d.z)\n	c.visible = s.visible and rows > 0.02\n"
     "	var now := [s.frame, rows]\n	if c.get_meta(\"now\", []) == now:\n		return\n	c.set_meta(\"now\", now)\n"
     "	var m: ShaderMaterial = c.material_override\n	m.set_shader_parameter(\"frame\", float(s.frame))\n"
     "	m.set_shader_parameter(\"feet_v\", rows)\n	m.set_shader_parameter(\"dir\", (r[2] as Vector3) * (rows / feet_row))\n"),
    ("			s.frame = idle_frame(int(a[0]), float(a[1]), bool(a[2]), _clock + float(a[3]))\n",
     "			s.frame = idle_frame(int(a[0]), float(a[1]), bool(a[2]), _clock + float(a[3]))\n		_follow(g[id])\n"),
    ("	if not on:\n		s.material_override = null\n		return\n	if s.material_override == null:\n",
     "	var plain := s.material_override is StandardMaterial3D\n	if not on:\n		if not plain:\n			s.material_override = unit_mat(s.texture)\n		return\n	if plain:\n"),
    ("		if on:\n			s.material_override = null\n		return\n", "		if on:\n			s.material_override = unit_mat(s.texture)\n		return\n"),
    ("	tw.tween_property(s, \"position\", v[\"home\"] + dir, sec * 0.4)\n	tw.tween_property(s, \"position\", v[\"home\"], sec * 0.6)\n",
     "	var c: Variant = v.get(\"cast\") # set 406: moved in the same tween (_follow runs before tweens = one picture late)\n"
     "	var rest: Vector3 = c.get_meta(\"rest\")[0] if c != null else Vector3.ZERO\n"
     "	tw.tween_property(s, \"position\", v[\"home\"] + dir, sec * 0.4)\n"
     "	if c != null:\n		tw.parallel().tween_property(c, \"position\", rest + Vector3(dir.x, 0.0, dir.z), sec * 0.4)\n"
     "	tw.tween_property(s, \"position\", v[\"home\"], sec * 0.6)\n"
     "	if c != null:\n		tw.parallel().tween_property(c, \"position\", rest, sec * 0.6)\n"),
])
patch("scripts/ui/battle_team.gd", [
    ("			o.shaded = false\n			o.double_sided = true\n", "			o.shaded = false\n			o.double_sided = true\n			o.material_override = ST.unit_mat(sil) # set 406: no shadow on the picked unit's line\n"),
])
for p, b in done.items():
    open(p, "wb").write(b)
    print("patched", os.path.relpath(p, root))
