# set 415y-2: stun = stands still · signs on the body for stun + cooldown stop · stopped cooldown bar · new chips in front · stun of the opening comes with its picture
# usage: python -I y2_build.py <game root> [--alt]   (--alt = env BARV 0..3 + SIGNV 1..2 for the stills, copies only)
import sys
root, alt = sys.argv[1], '--alt' in sys.argv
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

STOP = 'const STOP_COL := Color("#9aa2ad", 0.97)   # 415y-2: the cooldown bar while it is stopped (stun, cooldown stop)\n'
if alt: STOP = 'static var _barv := int(OS.get_environment("BARV"))\nstatic var STOP_COL: Color = [Color("#4f7fc4", 0.97), Color("#9aa2ad", 0.97), Color("#e3f1fb", 0.97), Color("#9aa2ad", 0.97)][_barv]\n'
BAR = '''		var stopped := _cd_stop(v) > 0.0
		draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W * cf, 2.0), STOP_COL if stopped else Color(1, 0.98, 0.9, 0.85) if rem_s < 0.4 else Color(col, 0.97))
'''
if alt: BAR += '''		if stopped and _barv == 3:
			for i in int(BAR_W * cf / 4.0): draw_rect(Rect2(x0 + 2.0 + i * 4.0, y0 + HP_H + 1.0, 2.0, 2.0), Color(0.09, 0.08, 0.06, 0.95))
'''
SIGNCOL = 'Color8(255, 86, 86)'
if alt: SIGNCOL = '(Color8(255, 86, 86) if on[i] == "nosk" or OS.get_environment("SIGNV") != "2" else Color("#e8eef2"))'

edit('battle_team.gd', [
('func _cd_rem(v: Dictionary) -> float:\n	if not v.has("cdl"): return -1.0\n	return maxf(0.0, float(v["cdl"]) - maxf(0.0, float(view.clock) - float(v["cdlT"]))) / 1000.0\n',
 STOP + '''func _cd_stop(v: Dictionary) -> float:   # s the cooldown still stands (stun, cooldown stop)
	return _stun_left(v) + _time_left(v, "halt")

func _cd_rem(v: Dictionary) -> float:   # without the time it stands: the bar keeps its place until it goes on
	if not v.has("cdl"): return -1.0
	return maxf(0.0, (float(v["cdl"]) - maxf(0.0, float(view.clock) - float(v["cdlT"]))) / 1000.0 - _cd_stop(v))
'''),
('	draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W, 2.0), Color(0.09, 0.08, 0.06, 0.6))\n	if cf >= 0.0:\n', '	draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W, 2.0), Color(STOP_COL.darkened(0.55), 0.97) if _cd_stop(v) > 0.0 else Color(0.09, 0.08, 0.06, 0.6))   # an empty bar shows it too\n	if cf >= 0.0:\n'),
('		draw_rect(Rect2(x0, y0 + HP_H + 1.0, BAR_W * cf, 2.0), Color(1, 0.98, 0.9, 0.85) if rem_s < 0.4 else Color(col, 0.97))\n', BAR),
('''	if _time_left(v, "sil") > 0.0:   # 415w (owner N3): the forbidden sign on the body as long as it can use no skill
		var a := _px407(64.0)
		_outlined("n_nosk", Rect2(_sn407(box.get_center().x - a * 0.5), _sn407(box.get_center().y - a * 0.5), a, a), Color8(255, 86, 86))
''', '''	var on := _signs(v)   # 415w (owner N3), 415y-2: the sign on the body as long as it lasts, two at once side by side
	var a := _px407(64.0 if on.size() < 2 else 48.0)
	for i in on.size():
		_outlined("n_" + String(on[i]), Rect2(_sn407(box.get_center().x + a * (float(i) - 0.5 * on.size())), _sn407(box.get_center().y - a * 0.5), a, a), ''' + SIGNCOL + ''')
'''),
('func _run_chips(d: float) -> void:\n', '''func _signs(v: Dictionary) -> Array:   # what holds it now: no skills, stun, cooldown stop
	var out := []
	if _time_left(v, "sil") > 0.0: out.append("nosk")
	if v.get("down") != true and _stun_left(v) > 0.0: out.append("stun")
	if _time_left(v, "halt") > 0.0: out.append("halt")
	return out

func _run_chips(d: float) -> void:
'''),
('''			if _time_left(v, "sil") > 0.0: fx.dull[int(v["uid"])] = true
			else: fx.dull.erase(int(v["uid"]))
''', '''			if _signs(v).is_empty(): fx.dull.erase(int(v["uid"]))
			else: fx.dull[int(v["uid"])] = true
		var g: Variant = _grp(int(v["uid"]))
		if g != null: g["still"] = v.get("down") != true and _stun_left(v) > 0.0   # 415y-2 (owner): a stunned one stands still
'''),
('	now.sort_custom(func(p, q): return float(keep[p[0]]) < float(keep[q[0]]))\n', '	now.sort_custom(func(p, q): return float(keep[p[0]]) > float(keep[q[0]]))   # 415y-2 (owner): the newest in front\n'),
('func _effects(v: Dictionary) -> Array:   # buffs + debuffs in arrival order:', 'func _effects(v: Dictionary) -> Array:   # buffs + debuffs, the newest first:'),
('	_seen[uid] = keep   # an effect that ends and comes back later joins the end of the line', '	_seen[uid] = keep   # an effect that ends and comes back later is new again'),
])
edit('detail_panel.gd', [
('[[maxf(0.0, _bt._cd_frac(v)), Color8(79, 127, 196) if', '[[maxf(0.0, _bt._cd_frac(v)), Color(_bt.STOP_COL, 1.0) if _bt._cd_stop(v) > 0.0 else Color8(79, 127, 196) if'),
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
('''						bv["haltT"] = float(e["t"])
''', '''						bv["haltT"] = float(e["t"])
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
print('ok')
