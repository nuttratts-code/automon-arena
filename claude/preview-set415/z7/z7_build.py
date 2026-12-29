# set 415z-7: boss life bars in several colours + x number. python -I z7_build.py <game folder> (untouched scripts only)
import sys
G = sys.argv[1] + '/scripts/ui/'
def patch(name, pairs):
    p = G + name
    s = open(p, encoding='utf-8', newline='').read()
    crlf = '\r\n' in s
    s = s.replace('\r\n', '\n')
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:70])
        s = s.replace(a, b)
    open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', '\r\n') if crlf else s)
    print(name, len(pairs))

patch('afx_bar.gd', [
('''const FAINT := 0.45
''', '''const FAINT := 0.45
const LIFE := [Color("#bf8530"), Color("#c65a95"), Color("#2f9fae"), Color("#8a5fc0"), Color("#5e9a45")] # 415z-7 (owner S1): colour of a boss's life bar, the LAST bar first; more than 5: the same row again

static func life_col(k: int) -> Color: # k = this bar and all under it
	return LIFE[(k - 1) % LIFE.size()]

# 415z-7: the present life bar of a boss with several: left = bars left, this one too; share = life in it 0..1; one = life of a bar; under = life below it. Empty = no such boss
static func life(v: Dictionary) -> Dictionary:
	var n := int(v.get("bars", 0))
	var one := float(v.get("barHp", 0.0))
	if n < 2 or one <= 0.0: return {}
	var hp := maxf(0.0, float(v["hp"]))
	var k := clampi(ceili(hp / one - 0.0001), 1, n) # a bar that is just empty = the next one, full (sums of the hits are a hair off)
	return {"left": k, "n": n, "one": one, "under": (k - 1) * one, "share": clampf((hp - (k - 1) * one) / one, 0.0, 1.0)}

static func broke(v: Dictionary) -> Color: # colour of the pieces: the bar that just went, a little brighter (z6-4-pieces.jpg P2)
	var q := life(v)
	if q.is_empty(): return COLS[0]
	var c := life_col(mini(q["n"], q["left"] + (1 if q["share"] > 0.999 else 0)))
	return Color(minf(1.0, c.r * 1.115), minf(1.0, c.g * 1.115), minf(1.0, c.b * 1.115))
'''),
('id: Variant, big: bool) -> void:', 'id: Variant, big: bool, col: Color = COLS[0]) -> void:'),
('"big": int(big), "seed"', '"big": int(big), "col": col, "seed"'),
('''			var c: Color = COLS[rng.randi() % (3 + b)]
''', '''			var ci := rng.randi() % (3 + b)
			var c: Color = f["col"] if ci == 0 else COLS[ci]
'''),
])
patch('battle_view.gd', [
('afx.BAR.add(afx, "battle", int(who), big)', 'afx.BAR.add(afx, "battle", int(who), big, afx.BAR.broke(units[int(who)]))'),
])
patch('battle_team.gd', [
('const SC := preload("res://scripts/ui/shop_card.gd")', 'const BAR := preload("res://scripts/ui/afx_bar.gd") # 415z-7: colours and sums of a boss\'s life bars\nconst SC := preload("res://scripts/ui/shop_card.gd")'),
('var _arm299: Array = []', 'var _xn415: Array = []   # 415z-7: [right end, middle, text, colour] of a boss\'s "x4"\nvar _arm299: Array = []'),
('	_arm299.clear()\n', '	_arm299.clear()\n	_xn415.clear()\n'),
('func _own_count() -> int:', '''func _xnum415(right: float, cy: float, t: String, col: Color) -> void:   # 415z-7 (owner N1 C2): bars left, before a boss's bar; digits as on the shield
	_k407 = _scale407()
	var f: Font = TH.font("mono")
	var adv := f.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var xw := adv * 0.86   # the x stands a little closer
	var at := Vector2(_sn407(right - xw - adv * (t.length() - 1)), _sn407(cy + DIG_MID * 8.0))
	for pass_ in 3:
		for i in t.length():
			var p := Vector2(at.x if i == 0 else _sn407(at.x + xw + adv * (i - 1)), at.y)
			if pass_ == 0:
				for dv in EDGE8: _ic_layer.draw_string(f, p + dv * _px407(2.0), t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, MK_DARK)
			else: _ic_layer.draw_string(f, p, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)

func _own_count() -> int:'''),
('''	_soft_rect(Rect2(x0, y0, BAR_W, HP_H), Color(0.09, 0.08, 0.06, 0.65))
''', '''	var boss := BAR.life(v)   # 415z-7: a boss with several life bars shows the present one only, the next one's colour behind it
	if not boss.is_empty():
		var one: float = boss["one"]
		var top: float = boss["under"] + one
		cut = clampf((top - mx) / one, 0.0, 1.0) if mx < float(_mx0[uidb]) else 0.0   # a max HP cut: only what it takes of this bar
		hp = one * float(boss["share"])
		mx = maxf(1.0, one * (1.0 - cut))
		if was > top and hp >= one * 0.999 and not dead: was = -minf(was - top, one)   # the end of the bar that just broke
		else: was = clampf(was - float(boss["under"]), 0.0, one)
	_soft_rect(Rect2(x0, y0, BAR_W, HP_H), Color(0.09, 0.08, 0.06, 0.65))
	if not boss.is_empty() and boss["left"] > 1: _cutbar415(x0, y0, BAR_W, Color(BAR.life_col(boss["left"] - 1), 0.97))
'''),
('''		var hc := Color("#5e9a45", 0.97) if fr > 0.3 else Color("#bf8530", 0.97)
''', '''		var hc := Color(BAR.life_col(boss["left"]), 0.97) if not boss.is_empty() else Color("#5e9a45", 0.97) if fr > 0.3 else Color("#bf8530", 0.97)
'''),
('''	var tw := roundf(minf(was, mx) * sc287) - hw   # 415n: what was just lost
''', '''	if was < 0.0: _cutbar415(x0, y0, roundf(-was * sc287), TRAIL_COL)   # 415z-7: lost with the bar that broke, on the new full one
	var tw := roundf(minf(was, mx) * sc287) - hw   # 415n: what was just lost
'''),
('''	if dead: return
	var aw287''', '''	if dead: return
	if not boss.is_empty():
		_k407 = _scale407()
		_xn415.append([x0 - 1.0 - _px407(4.0), y0 + full * 0.5, "x%d" % boss["left"], BAR.life_col(boss["left"]).lerp(Color.WHITE, 0.35)])
	var aw287'''),
('func _soft_rect(r: Rect2, c: Color) -> void:', '''func _cutbar415(x: float, y: float, w: float, c: Color) -> void:   # 415z-7: a part of the life bar from its left end, that corner cut
	if w >= 3.0: draw_colored_polygon(PackedVector2Array([Vector2(x + 1.5, y), Vector2(x + w, y), Vector2(x + w, y + HP_H), Vector2(x, y + HP_H), Vector2(x, y + 1.5)]), c)
	elif w > 0.0: draw_rect(Rect2(x, y, w, HP_H), c)

func _soft_rect(r: Rect2, c: Color) -> void:'''),
('		for e in _arm299: _shield407(e[0], String(e[1]))\n', '		for e in _arm299: _shield407(e[0], String(e[1]))\n	for e in _xn415: _xnum415(e[0], e[1], e[2], e[3])\n'),
])
patch('detail_panel.gd', [
('''	_bar(_ov, Rect2(a.position + by, a.size), [] if down else [[hp / tot, Color8(94, 154, 69) if hp / mx > 0.3 else Color8(191, 133, 48)], [arm / tot, Color8(237, 237, 230)]])
''', '''	var boss: Dictionary = BTM.BAR.life(v)
	if not down and not boss.is_empty():   # 415z-7 (owner): a boss with several life bars = the present one, its colours as on the field; the shield stays white
		var now: float = boss["one"] * boss["share"]
		var room := clampf(mx - float(boss["under"]), now, boss["one"])   # less after a max HP cut
		tot = maxf(boss["one"], now + arm)
		var parts := [[now / tot, BTM.BAR.life_col(boss["left"])], [arm / tot, Color8(237, 237, 230)]]
		if boss["left"] > 1: parts.append([maxf(0.0, room - now - arm) / tot, BTM.BAR.life_col(boss["left"] - 1)])
		_bar(_ov, Rect2(a.position + by, a.size), parts)
	else: _bar(_ov, Rect2(a.position + by, a.size), [] if down else [[hp / tot, Color8(94, 154, 69) if hp / mx > 0.3 else Color8(191, 133, 48)], [arm / tot, Color8(237, 237, 230)]])
'''),
])
