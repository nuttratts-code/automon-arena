# set 416b item 1: applied once to the sample (kept as the exact change list for the port)
exec(open(__file__.replace("fix1.py", "edit.py"), encoding="utf8").read())
edit("battle_team.gd", [
('''var _icons := {} # "id:side"''', '''# set 416b (speed, same look): what stands under a creature is drawn again only when something about it changed. One set of nodes per creature, in the
# order of view.units, each with the list of all that its picture hangs on: [bars, cooldown bar, marks]. A new value in a picture = into its list too.
var _bar_layer: Control = null
var _bar_n: Array = []         # [node, last list]
var _cd_n: Array = []          # [node, last list]
var _mk_n: Array = []          # [node, last list, what _marks_of takes]
var _mk_ci: Control = null     # where the marks are drawn right now
var _ic_last: Array = []
var _chip_last: Array = []     # [bars, keys] of the last _place_chips
var _chip_new := 0             # pictures in which new tags are still placed each time
var _have_k := {}              # uid -> what its tags were worked out from
var _eff_c := {}               # uid -> [what they hang on, _effects]
var _icons := {} # "id:side"'''),
('''	add_child(_cd_layer)
	_cd_layer.draw.connect(_draw_cards)
''', '''	add_child(_cd_layer)
	_cd_layer.draw.connect(_draw_cards)
	_bar_layer = Control.new()
	_bar_layer.name = "Bars"
	_bar_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bar_layer)
'''),
('''	add_child(_mk_layer)
	_mk_layer.draw.connect(_draw_marks)
''', '''	add_child(_mk_layer)
	_mk_ci = _mk_layer
'''),
('''	if get_viewport() != null:
		var hu :=''', '''	if CARDS407 and get_viewport() != null: # only the cards ask for it
		var hu :='''),
('''		var uid := int(v["uid"])
		var list := []
		for it in _haves(v):
			var kd := String(it[0])
			if kd == "armhit": kd = "armor"
			list.append([kd, String(it[1]).replace("×", "x")])
		var key := str(list)
		var row: Array = _chip_rows.get(uid, ["", []])
		if String(row[0]) != key:
''', '''		var uid := int(v["uid"])
		seen[uid] = br
		var st: Variant = v.get("stat")
		var from := [st.hash() if st is Dictionary else 0, v.get("multi")]
		if _have_k.get(uid) == from and _chip_rows.has(uid): continue
		_have_k[uid] = from
		var list := []
		for it in _haves(v):
			var kd := String(it[0])
			if kd == "armhit": kd = "armor"
			list.append([kd, String(it[1]).replace("×", "x")])
		var key := str(list)
		var row: Array = _chip_rows.get(uid, ["", []])
		if String(row[0]) != key or not _chip_rows.has(uid):
			_chip_new = 3
'''),
('''			row = [key, made]
			_chip_rows[uid] = row
		seen[uid] = br
	var tight''', '''			row = [key, made]
			_chip_rows[uid] = row
	if _chip_new <= 0 and _chip_last.size() == 1 and _chip_last[0] == seen: return # nobody moved, no tag is new
	_chip_new -= 1
	_chip_last = [seen]
	var tight'''),
('''func _draw_marks() -> void:
	if view == null or stage == null: return
''', '''func _draw_marks() -> void: # set 416b: works the marks out; _paint_marks draws them when they changed
	if view == null or stage == null: return
	var at := 0
	var win: Rect2 = get_global_transform_with_canvas().affine_inverse() * get_viewport().get_visible_rect()
'''),
('''		if bx == null: continue
		_marks_of(v, bx, num, ef, red)
''', '''		if bx == null: continue
		var on := _signs(v)
		var sig := [v["side"], v["lane"], bx, num, red, _k407, win, _tagtop.get(int(v["uid"])), on, ef.size()]
		for q in num: sig.append(_stage_of(v.get("mk_" + String(q[0]))))
		for i in mini(ef.size(), MK_CHIPS):
			var e: Array = ef[i]
			var cj: Variant = v.get("cj")
			var q: Variant = cj.get(e[0]) if cj is Dictionary else null
			sig.append_array([e[1], e[2], e[3], e[5], -9 if q == null else -2 if float(q[1]) < 0.0 and q[2] else -3 if float(q[1]) < 0.0 else _jump_n(float(q[1]))])
		if at == _mk_n.size(): _mk_n.append([_sub(_mk_layer, _paint_marks.bind(at)), [], []])
		var m: Array = _mk_n[at]
		at += 1
		if m[1] == sig: continue
		m[1] = sig
		m[2] = [v, bx, num, ef, red, on]
		m[0].queue_redraw()
	_rest_off(_mk_n, at)

func _paint_marks(i: int) -> void:
	var a: Array = _mk_n[i][2]
	if a.is_empty(): return
	_mk_ci = _mk_n[i][0]
	_marks_of(a[0], a[1], a[2], a[3], a[4], a[5])
	_mk_ci = _mk_layer

func _jump_n(hold: float) -> int: # 9 = at rest, else the step of the jump
	return 9 if hold >= JUMP_HOLD + 2.0 * JUMP_STEP - 0.001 else clampi(int(floorf((hold - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)

func _stage_of(q: Variant) -> int: # burn / shock: -1 = at rest
	return -1 if q == null or float(q["hold"]) < 0.0 else clampi(int(floorf((float(q["hold"]) - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)

func _sub(layer: Control, paint: Callable) -> Control: # one creature's own node on a layer
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.use_parent_material = true
	layer.add_child(c)
	c.draw.connect(paint)
	return c

func _rest_off(list: Array, from: int) -> void: # nodes no creature uses now draw nothing
	for i in range(from, list.size()):
		if (list[i][1] as Array).is_empty(): continue
		list[i][1] = []
		if list[i].size() > 2: list[i][2] = []
		list[i][0].queue_redraw()
'''),
('func _marks_of(v: Dictionary, box: Rect2, num: Array, ef: Array, red: float) -> void:', 'func _marks_of(v: Dictionary, box: Rect2, num: Array, ef: Array, red: float, on: Array) -> void:'),
('''	var on := _signs(v)   # 415w (owner N3), 415y-2: the sign''', '''	# on = _signs(v): 415w (owner N3), 415y-2: the sign'''),
('func _outlined(key: String, r: Rect2, col: Color, ci: Control = _mk_layer)', 'func _outlined(key: String, r: Rect2, col: Color, ci: Control = _mk_ci)'),
('col: Color, ci: Control = _mk_layer) -> void:   # at = left end', 'col: Color, ci: Control = _mk_ci) -> void:   # at = left end'),
('func _mkchip(r: Rect2, e: Array, ci: Control = _mk_layer, edge := true)', 'func _mkchip(r: Rect2, e: Array, ci: Control = _mk_ci, edge := true)'),
('''	if _cd_layer != null: _cd_layer.queue_redraw()
	_arm299.clear()''', '''	if CARDS407 and _cd_layer != null: _cd_layer.queue_redraw()
	_arm299.clear()'''),
('''	if _ic_layer != null: _ic_layer.queue_redraw()
	if view == null: return
	_bar287.clear()
	_panel_q.clear()
	for v in view.units.values():
		_feet_bars(v)
	if _mk_layer != null: _mk_layer.queue_redraw()
''', '''	if view == null: return
	_bar287.clear()
	_panel_q.clear()
	_k407 = _scale407()
	var at := 0
	for v in view.units.values():
		if at == _bar_n.size():
			_bar_n.append([_sub(_bar_layer, _paint_bar.bind(at)), []])
			_cd_n.append([_sub(_bar_n[at][0], _paint_cd.bind(at)), []])
		_feet_bars(v, at)
		at += 1
	_rest_off(_bar_n, at)
	_rest_off(_cd_n, at)
	_draw_marks()
	var ic := [_k407, _arm299.duplicate(), _xn415.duplicate()]
	if CARDS407 or ic != _ic_last:
		_ic_last = ic
		_ic_layer.queue_redraw()
'''),
('''func _effects(v: Dictionary) -> Array:   # buffs + debuffs''', '''func _effects(v: Dictionary) -> Array:   # set 416b: worked out again only when something in it changed (the list is shared: never change it)
	var st: Variant = v.get("stat")
	var uid := int(v["uid"])
	var from := [st.hash() if st is Dictionary else 0, _stun_left(v), v.get("stunL"), v.get("stunT"), _time_left(v, "sil"), v.get("silL"), v.get("silT"), _time_left(v, "halt") > 0.0, v.get("haltN"), v.get("slowM"), TH.lang]
	var c: Variant = _eff_c.get(uid)
	if c != null and c[0] == from and _seen.has(uid) and is_same(_tbres, view.result): return c[1]
	var out := _effects_now(v)
	_eff_c[uid] = [from, out]
	return out

func _effects_now(v: Dictionary) -> Array:   # buffs + debuffs'''),
])

# the bars: working out and drawing apart
s = open(D + "battle_team.gd", encoding="utf8", newline="").read()
nl = "\r\n" if "\r\n" in s else "\n"
s = s.replace("\r\n", "\n")
i = s.index("func _feet_bars(v: Dictionary) -> void:")
j = s.index("func _cutbar415(")
new = '''func _feet_bars(v: Dictionary, at: int) -> void: # set 416b: works the bars out; _paint_bar and _paint_cd draw them when they changed
	var sig := _bar_sig(v, at)
	if sig.is_empty():
		if not (_bar_n[at][1] as Array).is_empty():
			_bar_n[at][1] = []
			_bar_n[at][0].queue_redraw()
	elif sig != _bar_n[at][1]:
		_bar_n[at][1] = sig
		_bar_n[at][0].queue_redraw()
	var cd := []
	if not sig.is_empty() and not sig[8]:
		var cf := _cd_frac(v)
		var held := _stun_left(v) > 0.0
		cd = [sig[0], sig[1], cf, held, not held and cf >= 0.0 and _cd_rem(v) < 0.4, int(v["side"]) == 0]
	if cd != _cd_n[at][1]:
		_cd_n[at][1] = cd
		_cd_n[at][0].queue_redraw()

func _bar_sig(v: Dictionary, _at: int) -> Array: # all a life bar's picture hangs on, [] = none
	var dead: bool = v.get("down") == true or float(v["hp"]) <= 0.0
	var was := _trail_of(v)
	if dead and was <= 0.0: return []   # 415n: the bar goes when the last part has run out
	var g: Variant = _grp(int(v["uid"]))
	if g == null: return []
	var sh: Variant = g.get("shadow")
	if not (sh is Node3D) or not ((sh as Node3D).is_visible_in_tree() or dead and stage.shown == "battle"): return []
	var cam := get_viewport().get_camera_3d()
	if cam == null: return []
	var gp := (sh as Node3D).global_position
	if cam.is_position_behind(gp): return []
	var inv := get_global_transform_with_canvas().affine_inverse()
	var c: Vector2 = inv * cam.unproject_position(gp)
	var low: Vector2 = inv * cam.unproject_position(gp + Vector3(0, 0, 0.40))   # front edge of the shadow
	var x0 := roundf(c.x - BAR_W * 0.5)
	var y0 := _bar_y(v, low.y)
	var mx := maxf(1.0, float(v["maxHp"]))
	var uidb := int(v["uid"])
	_mx0[uidb] = maxf(float(_mx0.get(uidb, 0.0)), mx)
	var full := HP_H + 3.0
	if not dead: _bar287[uidb] = Rect2(x0, y0, BAR_W, full)   # s287c: HP + cooldown bar = the divider line
	var boss := BAR.life(v)   # 415z-7: a boss with several life bars shows the present one only, the next one's colour behind it
	var arm287 := maxf(0.0, float(v.get("armor", 0.0)))
	if not dead:
		if not boss.is_empty(): _xn415.append([x0 - 1.0 - _px407(4.0), y0 + full * 0.5, "x%d" % boss["left"], BAR.life_col(boss["left"]).lerp(Color.WHITE, 0.35)])
		if ARM299 and arm287 > 0.0:   # s299 r35z18: shield symbol + armour number at the bar end
			var ss := 12.0
			_arm299.append([Rect2(x0 + BAR_W - ss * 0.35, y0 - 5.0 / D407, ss, ss), R_num(arm287)])   # set 407n (owner S1): starts under the stat tags (the picture has 4 empty px on top)
	return [x0, y0, mx, float(_mx0[uidb]), clampf(float(v["hp"]), 0.0, mx), was, 0.0 if ARM299 else arm287, boss, dead]

func _paint_bar(at: int) -> void:
	var q: Array = _bar_n[at][1]
	if q.is_empty(): return
	var ci: Control = _bar_n[at][0]
	var x0: float = q[0]
	var y0: float = q[1]
	var mx: float = q[2]
	var hp: float = q[4]
	var was: float = q[5]
	var arm287: float = q[6]
	var boss: Dictionary = q[7]
	var dead: bool = q[8]
	var cut := 1.0 - mx / float(q[3])
	var fr := hp / mx
	# r35h: soft bar — see-through edge, muted colours, 1 px rounded ends (owner: blend with the background)
	var full := HP_H + 3.0
	ci.draw_colored_polygon(_cutpts299(Rect2(x0 - 1.0, y0 - 1.0, BAR_W + 2.0, full + 2.0), 2.5), Color(0.07, 0.06, 0.05, 0.62))   # s299 r35z22: cut-corner HP bar
	if not boss.is_empty():
		var one: float = boss["one"]
		var top: float = boss["under"] + one
		cut = clampf((top - mx) / one, 0.0, 1.0) if mx < float(q[3]) else 0.0   # a max HP cut: only what it takes of this bar
		hp = one * float(boss["share"])
		mx = maxf(1.0, one * (1.0 - cut))
		if was > top and hp >= one * 0.999 and not dead: was = -minf(was - top, one)   # the end of the bar that just broke
		else: was = clampf(was - float(boss["under"]), 0.0, one)
	_soft_rect(Rect2(x0, y0, BAR_W, HP_H), Color(0.09, 0.08, 0.06, 0.65), ci)
	if not boss.is_empty() and boss["left"] > 1: _cutbar415(x0, y0, BAR_W, Color(BAR.life_col(boss["left"] - 1), 0.97), ci)
	var sc287 := BAR_W * (1.0 - cut) / (mx if ARM299 else maxf(mx, hp + arm287))   # s287d: armour = white part right after the HP (owner C1)
	var hw := roundf(hp * sc287)
	if hw > 0.0:
		var hc := Color(BAR.life_col(boss["left"]), 0.97) if not boss.is_empty() else Color("#5e9a45", 0.97) if fr > 0.3 else Color("#bf8530", 0.97)
		if hw >= 3.0: ci.draw_colored_polygon(PackedVector2Array([Vector2(x0 + 1.5, y0), Vector2(x0 + hw, y0), Vector2(x0 + hw, y0 + HP_H), Vector2(x0, y0 + HP_H), Vector2(x0, y0 + 1.5)]), hc)
		else: _soft_rect(Rect2(x0, y0, hw, HP_H), hc, ci)
	if was < 0.0: _cutbar415(x0, y0, roundf(-was * sc287), TRAIL_COL, ci)   # 415z-7: lost with the bar that broke, on the new full one
	var tw := roundf(minf(was, mx) * sc287) - hw   # 415n: what was just lost
	if tw > 0.0:
		if hw < 1.0 and tw >= 3.0: ci.draw_colored_polygon(PackedVector2Array([Vector2(x0 + 1.5, y0), Vector2(x0 + tw, y0), Vector2(x0 + tw, y0 + HP_H), Vector2(x0, y0 + HP_H), Vector2(x0, y0 + 1.5)]), TRAIL_COL)
		else: ci.draw_rect(Rect2(x0 + hw, y0, tw, HP_H), TRAIL_COL)
	if dead: return
	var aw287 := roundf((hp + arm287) * sc287) - hw
	if aw287 > 0.0 and not ARM299: ci.draw_rect(Rect2(x0 + hw, y0, aw287, HP_H), Color(0.93, 0.93, 0.9, 0.95))   # s299 r35z19: no white part
	if hw > 2.0: ci.draw_rect(Rect2(x0 + 1.0, y0, hw - 2.0, 1.0), Color(1.0, 0.98, 0.85, 0.14))   # sun-lit top edge
	if cut > 0.001:   # r35l: max HP cut = black part eating the bar from the right
		var cw := roundf(BAR_W * cut)
		ci.draw_rect(Rect2(x0 + BAR_W - cw, y0, cw, HP_H), Color(0.02, 0.02, 0.02, 0.95))

func _paint_cd(at: int) -> void: # [left, top, share, stunned, nearly ready, own]
	var q: Array = _cd_n[at][1]
	if q.is_empty(): return
	var ci: Control = _cd_n[at][0]
	ci.draw_rect(Rect2(q[0], q[1] + HP_H + 1.0, BAR_W, 2.0), Color(STOP_COL.darkened(0.55), 0.97) if q[3] else Color(0.09, 0.08, 0.06, 0.6))   # an empty bar shows it too
	if q[2] >= 0.0: ci.draw_rect(Rect2(q[0], q[1] + HP_H + 1.0, BAR_W * q[2], 2.0), STOP_COL if q[3] else Color(1, 0.98, 0.9, 0.85) if q[4] else Color(Color("#4f7fc4") if q[5] else Color("#c0564f"), 0.97))

'''
s = s[:i] + new + s[j:]
a = s.index("func _cutbar415("); b = s.index("# s293 r35s6: one plate")
t = s[a:b]
t = t.replace("c: Color) -> void:", "c: Color, ci: CanvasItem = self) -> void:").replace("draw_colored_polygon(", "ci.draw_colored_polygon(").replace("draw_rect(", "ci.draw_rect(")
s = s[:a] + t + s[b:]
open(D + "battle_team.gd", "w", encoding="utf8", newline="").write(s.replace("\n", nl))

# the shop while it is hidden
edit("price_coin.gd", [('''func _process(_d: float) -> void:
''', '''var _seen_text := ""

func _process(_d: float) -> void:
	if text == _seen_text and not is_visible_in_tree(): # set 416b: rests while the shop is hidden
		return
	_seen_text = text
''')])
edit("bench_hand.gd", [('''func _process(dt: float) -> void:
''', '''var _hid := 0 # set 416b: pictures since the shop was hidden
var _hid_n := -1

func _process(dt: float) -> void:
	_hid = 0 if is_visible_in_tree() or Engine.is_editor_hint() or _hid_n != get_child_count() else _hid + 1
	_hid_n = get_child_count()
	if _hid > 10: # it rests, everything is at its place
		return
''')])
edit("round_box.gd", [('''func _process(dt: float) -> void:
	if auto_layout:
''', '''var _calm: Array = [] # set 416b: hidden and all at rest = the values it rests at

func _process(dt: float) -> void:
	if not _calm.is_empty():
		if _calm == [wins, wins_max, lives, lives_max] and not is_visible_in_tree():
			_last_mouse = get_global_mouse_position()
			return
		_calm = []
	if auto_layout:
'''), ('''	_tip(hover)

# where Godot really paints''', '''	_tip(hover)
	if not Engine.is_editor_hint() and not is_visible_in_tree():
		for s in [_wins_s, _lives_s]:
			if s.f > 0.0 or absf(s.t) > 1.0e-4 or absf(s.v) > 1.0e-4: return
		if is_equal_approx(_wins_s.lv, clampf(float(wins) / maxf(1.0, float(wins_max)), 0.0, 1.0)) and is_equal_approx(_lives_s.lv, clampf(float(lives) / maxf(1.0, float(lives_max)), 0.0, 1.0)):
			_calm = [wins, wins_max, lives, lives_max]

# where Godot really paints''')])
edit("shop_card3d.gd", [('''	var all := _cells()
	var shown := not all.is_empty()
''', '''	var all := _cells()
	var shown := not all.is_empty()
	if _rests(shown):
		return
'''), ('''func _process(dt: float) -> void:
''', '''var _hid := 0 # set 416b: pictures since shop and bench were hidden
func _rests(shown: bool) -> bool: # hidden and no card changed: the 3D cards stand still, their viewports too, until the shop comes back
	_hid = 0 if shown else _hid + 1
	if _hid < 10:
		return false
	for cell in _on:
		var c3: Variant = _on[cell]
		if not is_instance_valid(cell) or not is_instance_valid(c3) or int(c3.get_meta("n", -1)) != int(cell.get_node("ShopCard").get("fill_n") if cell.has_node("ShopCard") else -2):
			_hid = 0
			return false
	for cell in _on:
		if bool(_on[cell].get_meta("live", false)):
			_on[cell].set_meta("live", false)
			_on[cell].set_live(false)
	return true

func _process(dt: float) -> void:
''')])
print("ok")
