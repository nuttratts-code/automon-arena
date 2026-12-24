# set 407l step 1: marks at the creatures instead of the team cards. python -I p19a.py <game root>   (after s406/p18.py)
# Every file is patched from its *.bak-s407 copy (made on the first run). Undo = put those copies back. Run p19b.py again after this one.
import os, shutil, sys

root = sys.argv[1]
done = {}


def patch(rel, edits):
    p = os.path.join(root, rel)
    bak = p + ".bak-s407"
    if not os.path.exists(bak):
        shutil.copy2(p, bak)
    raw = open(bak, "rb").read().decode("utf-8")
    crlf = "\r\n" in raw
    t = raw.replace("\r\n", "\n")
    for old, new in edits:
        assert t.count(old) == 1, (rel, t.count(old), old[:90])
        t = t.replace(old, new)
    done[p] = (t.replace("\n", "\r\n") if crlf else t).encode("utf-8")


done[os.path.join(root, "scripts/ui/hole407.gdshader")] = b"""// set 407 T1: bars, tags and marks of the fight are not drawn where the open detail panel stands (battle_team.gd set_hole)
shader_type canvas_item;
uniform vec4 hole = vec4(-1.0);   // left, top, right, bottom in SCREEN_UV
void fragment() {
\tif (SCREEN_UV.x >= hole.x && SCREEN_UV.y >= hole.y && SCREEN_UV.x < hole.z && SCREEN_UV.y < hole.w) discard;
}
"""

MARKS = '''
# ---------- set 407 (owner rounds 5-12): burn / shock, buff chips and the shield number stand at the creature, no team cards ----------
const CARDS407 := false        # the bottom team cards + console (owner: off, do not propose again); their functions stay in this file
const D407 := 2.2104           # the owner's pictures are 1920x1061, there 1 UI = 2.2104 px; sizes below are px of those pictures
const MK_COL := {"burn": Color8(255, 128, 96), "shock": Color8(255, 216, 74)}
const MK_DARK := Color8(5, 8, 10)
const MK_CHIPS := 4            # more states = 4 chips + "+N" (owner Y1)
const SHIELD_DOT := 5.0        # the dot's own cell in "1.2K"
var _mk_layer: Control = null
var block := Rect2()          # the open detail panel (canvas px): taps there are not for the board
var _k407 := 1.0               # screen px of 1 UI in this window
var _tagtop := {}              # uid -> top of the upper row of stat tags
var _mat407: ShaderMaterial = null
static var _used407 := {}      # texture:flip -> [used part of all idle pictures together, frame w, frame h]

func set_hole(r: Rect2) -> void:   # T1: nothing of this layer inside the open panel (canvas px; an empty rect = no hole)
	if _mat407 == null: return
	var vs := get_viewport().get_visible_rect().size
	_mat407.set_shader_parameter("hole", Vector4(r.position.x / vs.x, r.position.y / vs.y, r.end.x / vs.x, r.end.y / vs.y) if r.has_area() else Vector4(-1, -1, -1, -1))

static var _baked407 := {}   # "icon:px" -> the 128 px icon made once in the exact size it is drawn (a mipmap would blur it)
func _ic407(key: String, side: float) -> Texture2D:
	var n := maxi(4, roundi(side * _k407))
	var id := "%s:%d" % [key, n]
	if not _baked407.has(id):
		var tx := icon_tex(key)
		var im: Image = tx.get_image() if tx != null else null
		if im != null:
			im = im.duplicate()
			if im.is_compressed(): im.decompress()
			im.clear_mipmaps()
			im.convert(Image.FORMAT_RGBA8)
			im.resize(n, n, Image.INTERPOLATE_LANCZOS)
		_baked407[id] = ImageTexture.create_from_image(im) if im != null else null
	return _baked407[id]

func _own_mat(n: CanvasItem) -> void:   # every node of this layer draws with the layer's material (T1)
	n.use_parent_material = true
	for ch in n.get_children():
		if ch is CanvasItem: _own_mat(ch)

func _scale407() -> float:
	return maxf(0.1, (get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().x)

func _px407(n: float) -> float:   # n px of the pictures -> UI, whole screen pixels of this window
	return maxf(1.0, roundf(n / D407 * _k407)) / _k407

func _sn407(x: float) -> float:   # on a screen pixel
	return roundf(x * _k407) / _k407

func _body407(uid: int) -> Variant:   # box round the creature's own pixels, all its idle pictures together (it must not shake)
	var s := _spr(uid)
	var cam := get_viewport().get_camera_3d()
	if s == null or s.texture == null or cam == null: return null
	var key := "%d:%d" % [s.texture.get_instance_id(), int(s.flip_h)]
	if not _used407.has(key):
		var im := s.texture.get_image()
		if im == null: return null
		if im.is_compressed(): im.decompress()
		var fw := im.get_width() / s.hframes
		var fh := im.get_height() / s.vframes
		var all := Rect2i()
		for i in s.hframes * s.vframes:
			var q := im.get_region(Rect2i((i % s.hframes) * fw, (i / s.hframes) * fh, fw, fh)).get_used_rect()
			if not q.has_area(): continue
			if s.flip_h: q.position.x = fw - q.end.x
			all = all.merge(q) if all.has_area() else q
		if not all.has_area(): all = Rect2i(0, 0, fw, fh)
		_used407[key] = [all, fw, fh]
	var u: Rect2i = _used407[key][0]
	var o := Vector2(-float(_used407[key][1]) * 0.5, -float(_used407[key][2]) * 0.5) if s.centered else Vector2(0.0, -float(_used407[key][2]))
	var inv := get_global_transform_with_canvas().affine_inverse()
	var r: Variant = null
	for c in [u.position, u.end]:
		var l := Vector3((o.x + float(c.x) + s.offset.x) * s.pixel_size, (-(o.y + float(c.y)) + s.offset.y) * s.pixel_size, 0.0)
		var p: Vector2 = inv * cam.unproject_position(s.global_transform * l)
		r = Rect2(p, Vector2.ZERO) if r == null else (r as Rect2).expand(p)
	return r

func _draw_marks() -> void:
	if view == null or stage == null: return
	_k407 = _scale407()
	var inv := get_global_transform_with_canvas().affine_inverse()
	var ST3D: Script = stage.get_script()
	var red: float = _sn407((inv * (stage.on_screen(ST3D.slot_pos(0, 0, 0) + Vector3(0, ST3D._shadow_lift, 0.40)) as Vector2)).y + 19.0 / D407)   # the owner's red line: marks of the near line never start above it
	for v in view.units.values():
		if _bar_rect(v) == null: continue
		var num := _row1(v).filter(func(q: Array) -> bool: return MK_COL.has(q[0]))
		var ef := _effects(v)
		if num.is_empty() and ef.is_empty(): continue
		var bx: Variant = _body407(int(v["uid"]))
		if bx == null: continue
		_marks_of(v, bx, num, ef, red)

func _marks_of(v: Dictionary, box: Rect2, num: Array, ef: Array, red: float) -> void:
	var own := int(v["side"]) == 0
	var line := _px407(24.0)
	var cell := _px407(20.0)
	var end := box.position.y + line * num.size() + (_px407(22.0) if not ef.is_empty() else 0.0)
	var y0 := box.position.y - maxf(0.0, end + _px407(1.0) - float(_tagtop.get(int(v["uid"]), 1.0e9)))   # a short body: the last line ends above its own tags
	if int(v["lane"]) == 1: y0 = maxf(red, y0)
	y0 = _sn407(y0)
	var x := _sn407(box.position.x if own else box.end.x)   # the creature's back edge: digits inside, symbols outside
	var f: Font = TH.font("mono")
	for i in num.size():
		var kd := String(num[i][0])
		var t := String(num[i][1])
		var cy := y0 + _px407(11.0) + line * i
		_outlined(kd, Rect2(x - _px407(22.0) if own else x + _px407(2.0), cy - _px407(10.0), cell, cell), MK_COL[kd])
		_mktext(f, Vector2(x if own else x - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x, cy), t, 9, MK_COL[kd])
	var cx := x - _px407(18.0) if own else x + _px407(18.0) - cell   # the chip's outer edge = the flame's own edge
	var cy0 := y0 + _px407(1.0) + line * num.size()
	var step := (cell + _px407(1.0)) * (1.0 if own else -1.0)
	for i in mini(ef.size(), MK_CHIPS):
		_mkchip(Rect2(cx + step * i, cy0, cell, cell), ef[i])
	if ef.size() > MK_CHIPS:
		var t := "+%d" % (ef.size() - MK_CHIPS)
		var ex := cx + step * MK_CHIPS + _px407(1.0) if own else cx + step * (MK_CHIPS - 1) - _px407(3.0) - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		_mktext(f, Vector2(ex, cy0 + cell * 0.5), t, 9, Color.WHITE)

func _outlined(key: String, r: Rect2, col: Color, ci: Control = _mk_layer) -> void:   # symbol with the same 1 px edge as everything here (E1)
	var tx := _ic407(key, r.size.x)
	if tx == null: return
	var w := _px407(1.0)
	for dv in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-0.7, -0.7), Vector2(0.7, -0.7), Vector2(-0.7, 0.7), Vector2(0.7, 0.7)]:
		ci.draw_texture_rect(tx, Rect2(r.position + dv * w, r.size), false, MK_DARK)
	ci.draw_texture_rect(tx, r, false, col)

func _mktext(f: Font, at: Vector2, t: String, fs: int, col: Color, ci: Control = _mk_layer) -> void:   # at = left end, middle of the line
	var p := Vector2(_sn407(at.x), _sn407(at.y + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5))
	ci.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 2, MK_DARK)
	for twice in 2: ci.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)   # twice: thin strokes keep their full colour

func _mkchip(r: Rect2, e: Array, ci: Control = _mk_layer, edge := true) -> void:   # e = one entry of _effects (also drawn by the panel, without the edge)
	var w := _px407(1.0)
	if edge: ci.draw_colored_polygon(_cutpts299(r.grow(w), _px407(3.0) + w * 0.5), MK_DARK)
	ci.draw_colored_polygon(_cutpts299(r, _px407(3.0)), Color8(47, 109, 181, 245) if e[2] else Color8(184, 52, 58, 245))
	var tx := _ic407("n_" + String(e[1]), r.size.x)
	if tx == null: tx = _ic407(String(e[1]), r.size.x)   # n_h2a.png does not exist
	if tx != null: ci.draw_texture_rect(tx, r, false, Color(1, 1, 1, 0.97))
	var mk := _ic407("n_plus", r.size.x) if String(e[5]) == "+" else _ic407("n_minus", r.size.x) if String(e[5]) == "-" else null
	if mk != null: ci.draw_texture_rect(mk, r, false)
	if float(e[3]) >= 0.0:   # time left (stun): the used part = dim veil from the top
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, roundf(r.size.y * (1.0 - float(e[3])) * _k407) / _k407)), Color(0.06, 0.07, 0.08, 0.62))

func _shield407(sr: Rect2, t: String) -> void:   # characters 1-3 centred on the shield as one group, the 4th goes on to the right (owner round 12)
	_k407 = _scale407()
	_outlined("armor", Rect2(_sn407(sr.position.x), _sn407(sr.position.y), _px407(27.0), _px407(27.0)), Color("#a9c8ee"), _ic_layer)
	var f: Font = TH.font("mono")
	var adv := f.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var w := []
	for c in t: w.append(SHIELD_DOT / D407 if c == "." else adv)
	var head := 0.0
	for i in mini(3, w.size()): head += float(w[i])
	for pass_ in 3:   # all edges first, then all digits (twice: thin strokes keep their full colour)
		var x := sr.get_center().x - head * 0.5
		for i in t.length():
			var p := Vector2(_sn407(x - (adv - float(w[i])) * 0.5), _sn407(sr.get_center().y + (f.get_ascent(8) - f.get_descent(8)) * 0.5))
			if pass_ == 0: _ic_layer.draw_string_outline(f, p, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, MK_DARK)
			else: _ic_layer.draw_string(f, p, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
			x += float(w[i])

'''

BT = open(os.path.join(root, "scripts/ui/battle_team.gd.bak-s407" if os.path.exists(os.path.join(root, "scripts/ui/battle_team.gd.bak-s407")) else "scripts/ui/battle_team.gd"), "rb").read().decode("utf-8").replace("\r\n", "\n")
a = BT.index("\t\tvar mf: Font = TH.font(\"mono\")\n\t\tvar af := 0 if false else 8\n")
b = BT.index("\t_draw_tip()\n\nfunc _draw_tip()")
OLD_SHIELD = BT[a:b]

patch("scripts/ui/battle_team.gd", [
    ("\tadd_child(_chip_layer)\n",
     "\tadd_child(_chip_layer)\n"
     "\t_mk_layer = Control.new()   # set 407: burn / shock / buff marks at the creatures\n"
     "\t_mk_layer.name = \"Marks\"\n"
     "\t_mk_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE\n"
     "\t_mk_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS\n"
     "\t_mk_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)\n"
     "\tadd_child(_mk_layer)\n"
     "\t_mk_layer.draw.connect(_draw_marks)\n"),
    ("\t_pn_layer.draw.connect(_draw_panels)\n",
     "\t_pn_layer.draw.connect(_draw_panels)\n"
     "\t_mat407 = ShaderMaterial.new()\n"
     "\t_mat407.shader = load(\"res://scripts/ui/hole407.gdshader\")\n"
     "\tmaterial = _mat407\n"
     "\tfor ch in get_children(): _own_mat(ch)\n"),
    ("\t\t\t\t_chip_layer.add_child(c)\n", "\t\t\t\t_own_mat(c)\n\t\t\t\t_chip_layer.add_child(c)\n"),
    # stat tags: 4 per row like the shop's board, tags 5+ in the row above
    ("\t\tvar w := 0.0\n\t\tfor c in row[1]: w += (c as Control).size.x + 1.0\n\t\tvar r: Rect2 = br\n"
     "\t\tvar x := r.get_center().x - (w - 1.0) * 0.5\n\t\tfor c in row[1]:\n"
     "\t\t\t(c as Control).position = Vector2(x, r.position.y - SC.CHIP_H - 1.5)\n\t\t\tx += (c as Control).size.x + 1.0\n",
     "\t\tvar r: Rect2 = br\n"
     "\t\tvar y := r.position.y - SC.CHIP_H - 1.5\n"
     "\t\t_tagtop[uid] = r.position.y if (row[1] as Array).is_empty() else y\n"
     "\t\tfor part in SC.chip_rows(row[1]):   # set 407: 4 per row, the first row at the bar, 5+ above it\n"
     "\t\t\tvar w := 0.0\n\t\t\tfor c in part: w += (c as Control).size.x + 1.0\n"
     "\t\t\tvar x := r.get_center().x - (w - 1.0) * 0.5\n"
     "\t\t\tfor c in part:\n\t\t\t\t(c as Control).position = Vector2(x, y)\n\t\t\t\tx += (c as Control).size.x + 1.0\n"
     "\t\t\t_tagtop[uid] = y\n\t\t\ty -= SC.CHIP_H + 1.0\n"),
    # bars up to the shadow's front edge
    ("\treturn Rect2(roundf(c.x - BAR_W * 0.5), roundf(low.y + 4.0), BAR_W, HP_H + 3.0)\n",
     "\treturn Rect2(roundf(c.x - BAR_W * 0.5), roundf(low.y - HP_H), BAR_W, HP_H + 3.0)   # set 407: was low.y + 4 (battle_view.gd R8J_BAR)\n"),
    ("\tvar y0 := roundf(low.y + 4.0)\n", "\tvar y0 := roundf(low.y - HP_H)\n"),
    # cards + console off
    ("\tif _order.is_empty(): return\n\t# r35j: one size",
     "\tif _mk_layer != null: _mk_layer.queue_redraw()\n\t_con_r = Rect2()\n\tif not CARDS407 or _order.is_empty(): return\n\t# r35j: one size"),
    ("func _draw_panels() -> void:\n", "func _draw_panels() -> void:\n\tif not CARDS407: return\n"),
    ("\treturn get_global_rect().position.y + size.y - L4_PB - (L4_SH * 2.0 + L4_G)\n",
     "\treturn get_global_rect().position.y + size.y - (L4_PB + L4_SH * 2.0 + L4_G if CARDS407 else 0.0)\n"),
    (OLD_SHIELD, "\t\tfor e in _arm299: _shield407(e[0], String(e[1]))\n"),
    ("\tif picked >= 0 and _pgbtn.has_point(p):", "\tif block.has_point(p): return   # set 407: the open detail panel takes its own taps\n\tif picked >= 0 and _pgbtn.has_point(p):"),
    ("clampf(sl / tot, 0.0, 1.0), \"มึนงง เหลือ %.1f วิ\" % sl, \"\"])", "clampf(sl / tot, 0.0, 1.0), TH.ui_text(\"st_stun\", {\"t\": \"%.1f\" % sl}), \"\"])"),
    ("String(bk[2]) % R_num(val)", "TH.ui_text(\"st_%s\" % bk[0], {\"n\": R_num(val)})"),
    ("String(dk[2]) % R_num(val)", "TH.ui_text(\"st_%s\" % dk[0], {\"n\": R_num(val)})"),
    ("func _own_count() -> int:\n", MARKS.lstrip("\n") + "func _own_count() -> int:\n"),
])

patch("scripts/ui/battle_view.gd", [
    ("const R8J_BAR := 4.0 + 6.0 # battle_team._feet_bars: bar top = shadow front edge + 4, bar height HP_H 3 + 3\n",
     "const R8J_BAR := -3.0 + 6.0 # battle_team._feet_bars: bar top = shadow front edge - HP_H 3 (set 407), bar height HP_H 3 + 3\n"),
])

BB = open(os.path.join(root, "scripts/ui/battle.gd"), "rb").read().decode("utf-8").replace("\r\n", "\n")
a = BB.index("\t\t\tvar cell: Variant = view.cells.get(key)\n\t\t\tif cell == null:\n\t\t\t\tcontinue\n\t\t\tvar names: Array = d[\"slot\"][key]\n") if "var names: Array = d[\"slot\"][key]" in BB else -1
if a >= 0:
    b = BB.index("\t\t\tcell.add_child(mk)\n", a) + len("\t\t\tcell.add_child(mk)\n")
    OLD_RUNE = BB[a:b]
else:
    t = open(os.path.join(root, "scripts/ui/battle.gd.bak-s407"), "rb").read().decode("utf-8").replace("\r\n", "\n")
    a = t.index("\t\t\tvar cell: Variant = view.cells.get(key)\n\t\t\tif cell == null:\n\t\t\t\tcontinue\n\t\t\tvar names: Array = d[\"slot\"][key]\n")
    OLD_RUNE = t[a:t.index("\t\t\tcell.add_child(mk)\n", a) + len("\t\t\tcell.add_child(mk)\n")]
patch("scripts/ui/battle.gd", [
    ("\t\t\tslot_runes[key] = d[\"slot\"][key]\n" + OLD_RUNE,
     "\t\t\tslot_runes[key] = d[\"slot\"][key]   # set 407 (owner): no violet mark on the field; the food button of the panel shows them\n"),
])

for p, b in done.items():
    open(p, "wb").write(b)
for f in ("scripts/ui/detail_panel.gd", "scripts/ui/app.gd", "data/ui_th.json", "data/ui_en.json"):   # p19b.py's own files: back to the state before set 407
    q = os.path.join(root, f)
    if not os.path.exists(q + ".bak-s407"): shutil.copy2(q + ".bak-s407b" if os.path.exists(q + ".bak-s407b") else q, q + ".bak-s407")
    shutil.copy2(q + ".bak-s407", q)
for f in ("scripts/ui/battle_team.gd", "scripts/ui/battle.gd", "scripts/ui/battle_view.gd", "scripts/ui/detail_panel.gd", "scripts/ui/app.gd", "data/ui_th.json", "data/ui_en.json"):   # p19b.py starts again from these
    q = os.path.join(root, f + ".bak-s407b")
    if os.path.exists(q): os.remove(q)
print("patched", len(done))
