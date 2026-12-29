# set 415y-3: stun = stands still, grey bar, dull body, white sign after its picture (no skills: sign the same way) · B5's cooldown stop looks like
# Ducool's slower cooldown (owner) · a new or renewed chip in front · burn + shock first in the detail panel · stun of the opening comes with its picture
# usage: python -I y3_build.py <game root>   (on top of 415w)
import sys
root = sys.argv[1]
U = root + '/scripts/ui/'
def edit(name, pairs):
    p = U + name
    s = open(p, encoding='utf-8', newline='').read()
    crlf = '\r\n' in s
    s = s.replace('\r\n', '\n')
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:90])
        s = s.replace(a, b)
    open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', '\r\n') if crlf else s)

STOP = 'const STOP_COL := Color("#9aa2ad", 0.97)   # 415y: the cooldown bar while a stun holds it\n'
BAR = '''		draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W * cf, 2.0), STOP_COL if _stun_left(v) > 0.0 else Color(1, 0.98, 0.9, 0.85) if rem_s < 0.4 else Color(col, 0.97))
'''
SIGNCOL = 'Color("#e8eef2")'

edit('battle_team.gd', [
('func _cd_rem(v: Dictionary) -> float:\n	if not v.has("cdl"): return -1.0\n	return maxf(0.0, float(v["cdl"]) - maxf(0.0, float(view.clock) - float(v["cdlT"]))) / 1000.0\n',
 STOP + '''func _cd_rem(v: Dictionary) -> float:   # without the time it stands: the bar keeps its place until it goes on
	if not v.has("cdl"): return -1.0
	return maxf(0.0, (float(v["cdl"]) - maxf(0.0, float(view.clock) - float(v["cdlT"]))) / 1000.0 - _stun_left(v))
'''),
('	draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W, 2.0), Color(0.09, 0.08, 0.06, 0.6))\n	if cf >= 0.0:\n', '	draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W, 2.0), Color(STOP_COL.darkened(0.55), 0.97) if _stun_left(v) > 0.0 else Color(0.09, 0.08, 0.06, 0.6))   # an empty bar shows it too\n	if cf >= 0.0:\n'),
('		draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W * cf, 2.0), Color(1, 0.98, 0.9, 0.85) if rem_s < 0.4 else Color(col, 0.97))\n', BAR),
('''	if _time_left(v, "sil") > 0.0:   # 415w (owner N3): the forbidden sign on the body as long as it can use no skill
		var a := _px407(64.0)
		_outlined("n_nosk", Rect2(_sn407(box.get_center().x - a * 0.5), _sn407(box.get_center().y - a * 0.5), a, a), Color8(255, 86, 86))
''', '''	var on := _signs(v)   # 415w (owner N3), 415y-2: the sign on the body as long as it lasts, two at once side by side
	var a := _px407(64.0 if on.size() < 2 else 48.0)
	for i in on.size():
		_outlined("n_" + String(on[i]), Rect2(_sn407(box.get_center().x + a * (float(i) - 0.5 * on.size())), _sn407(box.get_center().y - a * 0.5), a, a), ''' + SIGNCOL + ''')
'''),
('func _run_chips(d: float) -> void:\n', '''func _held(v: Dictionary) -> Array:   # what holds it now: no skills, stun
	var out := []
	if _time_left(v, "sil") > 0.0: out.append("nosk")
	if v.get("down") != true and _stun_left(v) > 0.0: out.append("stun")
	return out

func _signs(v: Dictionary) -> Array:   # 415y (owner): the sign comes when the debuff picture on the body is over
	var out := _held(v)
	if out.is_empty() or view.afx == null or not is_instance_valid(view.afx): return out
	for f in view.afx.bufs:
		if f["to"] == int(v["uid"]) and f["g"] == "battle" and f["kind"] in ["slow", "hpcut"] and not f.has("cut"): return []
	return out

func _run_chips(d: float) -> void:
'''),
('''			if _time_left(v, "sil") > 0.0: fx.dull[int(v["uid"])] = true
			else: fx.dull.erase(int(v["uid"]))
''', '''			if _held(v).is_empty(): fx.dull.erase(int(v["uid"]))
			else: fx.dull[int(v["uid"])] = true
		var g: Variant = _grp(int(v["uid"]))
		if g != null: g["still"] = v.get("down") != true and _stun_left(v) > 0.0   # 415y-2 (owner): a stunned one stands still
'''),
('''	for q in [["nosk", "sil"], ["halt", "halt"]]: # 415w: no skills, cooldown stop
		var left := _time_left(v, q[1])
		if left > 0.0: now.append([q[0], q[0], false, clampf(left * 1000.0 / maxf(1.0, float(v[q[1] + "L"])), 0.0, 1.0), TH.ui_text("st_%s" % q[0], {"t": "%.1f" % left}), "", float(v[q[1] + "T"]) + float(v[q[1] + "L"])])
''', '''	var left := _time_left(v, "sil") # 415w: no skills
	if left > 0.0: now.append(["nosk", "nosk", false, clampf(left * 1000.0 / maxf(1.0, float(v["silL"])), 0.0, 1.0), TH.ui_text("st_nosk", {"t": "%.1f" % left}), "", float(v["silT"]) + float(v["silL"])])
	if _time_left(v, "halt") > 0.0: now.append(["halt", "cd", false, -1.0, TH.ui_text("st_halt", {"n": R_num(float(v["haltN"]))}), "+", float(v["haltN"])]) # 415y (owner): as a slower cooldown
'''),
('''		if not seen.has(e[0]): seen[e[0]] = float(view.clock) + float(seen.size()) * 0.001
		keep[e[0]] = seen[e[0]]
''', '''		var was: Variant = seen.get(e[0])
		if was == null or float(e[6]) > float(was[1]) + 0.05: _seen_n += 1 # new, or put on again (more, or longer): to the front
		keep[e[0]] = [_seen_n if was == null or float(e[6]) > float(was[1]) + 0.05 else was[0], float(e[6])]
'''),
('	now.sort_custom(func(p, q): return float(keep[p[0]]) < float(keep[q[0]]))\n', '	now.sort_custom(func(p, q): return int(keep[p[0]][0]) > int(keep[q[0]][0]))   # 415y (owner): the newest in front\n'),
('var _seen := {}   # r35l: uid -> {effect key: clock first seen} (arrival order)\n', 'var _seen := {}   # r35l: uid -> {effect key: [running number of when it came or was put on again, how much]}\nvar _seen_n := 0\n'),
('''	cd = maxf(cd, rem)
	if cd <= 0.0: return 1.0
''', '''	cd = maxf(cd, rem)
	if _time_left(v, "halt") > 0.0: cd = maxf(cd * float(v.get("haltX", 1.0)), rem) # 415y: a longer cooldown: the bar does not jump back, it fills slower
	if cd <= 0.0: return 1.0
'''),
('func _effects(v: Dictionary) -> Array:   # buffs + debuffs in arrival order:', 'func _effects(v: Dictionary) -> Array:   # buffs + debuffs, the newest first:'),
('	_seen[uid] = keep   # an effect that ends and comes back later joins the end of the line', '	_seen[uid] = keep   # an effect that ends and comes back later is new again'),
])
edit('detail_panel.gd', [
('''			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += step   # set 407m (owner D1): buffs before shock / burn, as on the field
			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += step
''', '''			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += step   # 415y (owner): burn + shock are always the first two
			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += step
'''),
('[[maxf(0.0, _bt._cd_frac(v)), Color8(79, 127, 196) if', '[[maxf(0.0, _bt._cd_frac(v)), Color(_bt.STOP_COL, 1.0) if _bt._stun_left(v) > 0.0 else Color8(79, 127, 196) if'),
])
edit('stage3d.gd', [
('''			var a: Array = s.get_meta("idle")
			s.frame = idle_frame(''', '''			var a: Array = s.get_meta("idle")
			if g[id].get("still") == true: a[3] = float(a[3]) - delta # 415y-2 (owner): stunned = keeps its picture and goes on from it
			s.frame = idle_frame('''),
])
edit('battle_view.gd', [
('''							bv["stunL"] = float(e["amount"])
''', '''							if bv.has("cdl"): bv["cdl"] = float(bv["cdl"]) + float(e["t"]) + float(e["amount"]) - maxf(float(e["t"]), float(bv.get("stunT", 0.0)) + float(bv.get("stunL", 0.0))) # until the next "cdl" list
							bv["stunL"] = float(e["amount"])
'''),
('''						bv["haltL"] = maxf(0.0, float(bv.get("haltL", 0.0)) - (float(e["t"]) - float(bv.get("haltT", 0.0)))) + float(e["amount"])
						bv["haltT"] = float(e["t"])
''', '''						var on := float(bv.get("haltT", 0.0)) + float(bv.get("haltL", 0.0)) > float(e["t"])
						var was := maxf(1.0, float(bv.get("cdl", 0.0)) - (float(e["t"]) - float(bv.get("cdlT", 0.0))))
						bv["haltN"] = (float(bv.get("haltN", 0.0)) if on else 0.0) + float(e["amount"]) / 1000.0
						bv["haltX"] = (float(bv.get("haltX", 1.0)) if on else 1.0) * (was + float(e["amount"])) / was # 415y: how much longer this cooldown is now
						bv["haltL"] = was + float(e["amount"]) # it is over with the next strike, as in battle.gd
						bv["haltT"] = float(e["t"])
						if bv.has("cdl"): bv["cdl"] = float(bv["cdl"]) + float(e["amount"]) # until the next "cdl" list
'''),
('''	var out := []
	for b in g.size():
		if g[b].is_empty(): continue
''', '''	for i in g[0].size(): # 415y-2: the list of time 0 knows the stun already; here it comes with its own picture
		var e: Dictionary = g[0][i]
		if e["k"] != "cdl" or (e.get("s", {}) as Dictionary).is_empty(): continue
		var c := e.duplicate()
		c["m"] = (e["m"] as Dictionary).duplicate()
		for k in e["s"]: if c["m"].has(k): c["m"][k] = float(c["m"][k]) - float(e["s"][k])
		c["s"] = {}
		g[0][i] = c
	var out := []
	for b in g.size():
		if g[b].is_empty(): continue
'''),
])
edit('attack_fx.gd', [
('''	_put(_ground, flat)
	_night.visible = true''', '''	_put(_ground, flat)
	var small := _first_looks()
	_night.visible = true'''),
('''	m.queue_free()
	if live.is_empty()''', '''	m.queue_free()
	for n in small: n.queue_free()
	if live.is_empty()'''),
('''func _screen(code: String, prio: int)''', '''# 415y (owner F1): what the first fight draws besides the strikes: a creature with its white shape, its two shadows, a lit ring on a tile, a bird, the
# fight's own bars. Too small to be seen. The materials stay in _kept: Godot throws a look away with its last material
var _kept := []
func _first_looks() -> Array:
	var out := []
	var tex := PlaceholderTexture2D.new()
	tex.size = Vector2(4, 4)
	var s := Sprite3D.new()
	s.texture = tex
	s.pixel_size = 0.0001
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.material_override = stage.unit_mat(tex)
	s.material_overlay = FALL.white(null)
	out.append(s)
	var oval := StandardMaterial3D.new()
	oval.albedo_texture = tex
	oval.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	oval.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var bird := oval.duplicate() as StandardMaterial3D
	bird.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bird.disable_fog = true
	bird.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var cast := ShaderMaterial.new()
	cast.shader = load(stage.UNIT_SHADOW)
	cast.set_shader_parameter("strength", 0.0)
	for mat in [oval, bird, cast, stage._mat(Color.WHITE, 0.25)]:
		var n := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.0002, 0.0002)
		n.mesh = q
		n.material_override = mat
		out.append(n)
	for n in out:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 16000.0
		_kept.append(n.material_override)
		add_child(n)
	_kept.append(s.material_overlay)
	var bars := ColorRect.new()
	bars.color = Color(0, 0, 0, 0.004)
	bars.size = Vector2.ONE
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bars.material = ShaderMaterial.new()
	(bars.material as ShaderMaterial).shader = load("res://scripts/ui/hole407.gdshader")
	_kept.append(bars.material)
	add_child(bars)
	out.append(bars)
	return out

func _screen(code: String, prio: int)'''),
])
for f, a, b in [('ui_th.json', '"st_halt": "หยุดคูลดาวน์อีก {t} วินาที"', '"st_halt": "คูลดาวน์เพิ่ม {n} วินาที"'), ('ui_en.json', '"st_halt": "Cooldown stopped for {t} s"', '"st_halt": "Cooldown {n} s longer"')]:
    p = root + '/data/' + f
    t = open(p, encoding='utf-8', newline='').read()
    assert t.count(a) == 1, f
    open(p, 'w', encoding='utf-8', newline='').write(t.replace(a, b))
print('ok')
