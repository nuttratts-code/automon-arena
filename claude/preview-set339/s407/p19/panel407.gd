# ---------- set 407 (owner rounds 13-15): the same panel in a fight, two pages · food button (shop too) · upper part 18 px up ----------
# Sizes "n px" = px of the owner's 1920x1061 pictures (1 UI = D407 px there), always on whole screen px of this window.
const BTM := preload("res://scripts/ui/battle_team.gd")
const D407 := 2.2104
const BAD8 := Color8(255, 112, 112)
const GOLD_LINE := Color8(196, 160, 88)
const BTN_FILL := Color8(26, 44, 60, 245)
const ARROW8 := Color8(240, 222, 170)
const TXT8 := Color8(236, 240, 243)
const SUB8 := Color8(188, 198, 208)
const ARM8 := Color8(150, 200, 250)
const DARK8 := Color8(8, 12, 16, 230)
const FALLEN8 := Color8(82, 82, 92)
static var shop_box := {}    # where the shop's panel stands: {"y", "h", "card"} (UI), read while the shop stands still
var fight := false           # set before setup(): this is the panel of the battle screen
var _up: Node2D = null       # everything between the fill and the frame
var _ctx := {}
var _vl := 1
var _who := ""
var _page := 1               # fight: 1 = HP, cooldown, skill · 2 = star tabs, states
var _foods: Array = []       # [[food id, name]] worn by this unit
var _foodon := false
var _busy := false           # another star is being built
var _bt: Control = null      # battle_team.gd: what is on the unit
var _ov: Control = null      # draws HP, cooldown and the two corner buttons
var _list: Control = null    # draws the food / state list
var _hits := {}              # "food" / "page" -> tap area
var _rowsd: Array = []
var _total := 0.0
var _stops: Array[float] = [0.0]   # the places the list may rest at: always at the start of a row
var _scroll := 0.0
var _drag := false
var _skey := ""
var _long: RichTextLabel = null   # a skill text that is longer than its room (boss rules in a fight): it scrolls
var _vkey := ""
var _tick := 0
var _was_down := false

func _clean() -> void:   # everything goes but the holder and the kept card
	for ch in get_children():
		if ch == _up: continue
		remove_child(ch)
		ch.queue_free()
	for ch in _up.get_children():
		if ch == _keep: continue
		_up.remove_child(ch)
		ch.queue_free()
	_ov = null
	_list = null
	_long = null
	_hits.clear()

func _u(n: float) -> float:   # n px of the pictures -> UI
	return maxf(1.0, roundf(n / D407 * px_s)) / px_s

func _lift() -> float:
	return _u(18.0)

func _foods_of(ctx: Dictionary) -> Array:
	if ctx.has("foods"): return ctx["foods"]
	return app.foods_on(ctx["u"]) if ctx.has("u") and not bool(ctx["shop"]) else []

func uid() -> int:
	return int(_ctx["v"]["uid"]) if _ctx.has("v") else -1

# the place: the shop's own rect, remembered (the shop is gone while the fight shows); a foe's panel = mirrored at the middle
func remember() -> void:
	if prep.is_visible_in_tree():
		px_s = float(get_tree().root.size.y) / 480.0
		var dp: Control = prep.dpanel
		dp.px_s = px_s
		dp._card_size()
		var r: Rect2 = dp._shop_rect()
		if r.size.y > 60.0: shop_box = {"y": r.position.y, "h": r.size.y, "card": dp.card_sz}

func _fight_rect() -> Rect2:
	var w := 8.0 + card_sz.x + 6.0 + 2.0 * _cell_w() + CGAP + 8.0   # = _shop_rect
	var r := Rect2(pinned_left(), float(shop_box.get("y", 151.7)), w, float(shop_box.get("h", 241.0)))
	if _ctx.has("v") and int(_ctx["v"]["side"]) == 1:   # whole UI units, so everything lands on the same screen px as on the right
		r.position.x -= roundf(r.position.x + r.end.x - get_viewport_rect().size.x)
	return r

func show_unit(v: Dictionary, c: Dictionary, foods: Array, perm: Dictionary, boss: Variant, bt: Control) -> void:
	_bt = bt
	var ctx := {"c": c, "level": clampi(int(v["level"]), 1, 3), "perm": perm, "paid": 0, "shop": false, "gold": 0, "v": v, "foods": foods}
	if boss is Dictionary: ctx["boss"] = {"b": boss["boss"], "k": boss["k"]}
	open(ctx, ctx["level"])

func _fallen() -> bool:
	var v: Dictionary = _ctx.get("v", {})
	return v.get("down") == true or float(v.get("hp", 1.0)) <= 0.0

func _dark(on: bool) -> void:   # a fallen creature: its picture as dark as on the field; frame, stars, tags and name stay lit
	_was_down = on
	if not is_instance_valid(_keep): return
	var c3 := _keep.get_node("Card3D")
	var col := FALLEN8 if on else Color.WHITE
	for k in [_keep.get_child(0), c3.get("card"), c3.get("card_lo")]:
		((k as Node).get_node("Card/ClipMask/Pic") as CanvasItem).modulate = col
	for k in [c3.get("bg_body"), c3.get("win_body")]:
		if k is CanvasItem: (k as CanvasItem).modulate = col

func _short(s: String) -> String:   # "+999999" -> "+999K"
	var i := 0
	while i < s.length() and not s[i].is_valid_int(): i += 1
	return s.substr(0, i) + BTM.short_num(float(s.substr(i)))

func _val(v: Array, x: float, y: float, fs0: int) -> void:   # "base (+bonus)": base white, bonus green, a value worse than innate red
	var q := [String(v[0]), String(v[1])]
	var fs := fs0
	if fight:   # numbers of a fight can be far wider than a cell: smaller, then shortened
		var room := _cell_w() - _isz() - 2.0 + CGAP - 1.0
		while fs > 7 and _val_w(q, fs) > room: fs -= 1
		if _val_w(q, fs) > room:
			q = [_short(q[0]), _short(q[1]) if q[1] != "" else ""]
			fs = fs0
			while fs > 6 and _val_w(q, fs) > room: fs -= 1
		y += (_lh(fs0) - _lh(fs)) / 2.0
	_at(_up, _lb(q[0], fs, INK, true), x, y)
	if q[1] != "":
		_at(_up, _lb(" (" + q[1] + ")", fs, BAD8 if v.size() > 2 and v[2] else BONUS, true), x + _tw(q[0], fs), y)

# ---------- what the skill box shows ----------
func _nums() -> Array:   # burn / shock on the unit now: [kind, number]
	return [] if not fight or _bt == null or _fallen() else _bt._row1(_ctx["v"]).filter(func(q: Array) -> bool: return BTM.MK_COL.has(q[0]))

func _effs() -> Array:
	return [] if not fight or _bt == null or _fallen() else _bt._effects(_ctx["v"])

func _mode() -> String:
	if _foodon and not _foods.is_empty(): return "food"
	if fight and _page == 2 and _vl == int(_ctx["level"]) and not (_nums().is_empty() and _effs().is_empty()): return "states"
	return "skill"

func _extras() -> void:
	_list = Control.new()
	_list.name = "List"
	_list.clip_contents = true
	_list.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_list.draw.connect(_draw_list)
	_list.gui_input.connect(_on_list)
	_up.add_child(_list)
	_ov = Control.new()
	_ov.name = "Live"
	_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ov.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ov.size = prect.size
	_ov.draw.connect(_draw_ov)
	_up.add_child(_ov)
	for k in ["food", "page"]:
		var h := Control.new()
		h.name = "Btn_" + k
		h.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		h.gui_input.connect(_on_btn.bind(k))
		_up.add_child(h)
		_hits[k] = h
	_scroll = 0.0
	_vkey = ""
	_lay()

func _btn_rect(k: String) -> Rect2:   # lower left = food, lower right = page; 8 px from the box's edges, 32 px high
	var w := _u(34.0)
	if k == "food": w = _u(34.0 if _foodon else 72.0 if _foods.size() < 10 else 82.0)
	elif _page == 1: w = _u(88.0 if _effs().is_empty() else 112.0)
	var x := 8.0 + _u(8.0) if k == "food" else 8.0 + float(_g["IW"]) - _u(8.0) - w
	return Rect2(x, float(_g["sk_bot"]) - _u(40.0), w, _u(32.0))

func _lay() -> void:   # shows the parts of the page
	if _ov == null: return
	var m := _mode()
	(_g["skg"] as Node2D).visible = m == "skill"
	(_g["tabs"] as Node2D).visible = not fight or _page == 2
	_hits["food"].visible = not _foods.is_empty() and m != "states"
	_hits["page"].visible = fight
	for k in _hits:
		var r := _btn_rect(k).grow(3.0)
		_hits[k].position = r.position
		_hits[k].size = r.size
	var lg := m == "skill" and is_instance_valid(_long)
	_list.visible = m != "skill" or lg
	if is_instance_valid(_long): _long.visible = lg
	_skey = ""   # else a new state with the very text of the last one shown would never come up
	if m != "skill": _rows(m)
	elif lg: _long_rows()
	_ov.queue_redraw()

func _rows(m: String) -> void:   # [{"y", "lines": [[y, x, font, colour, text]], …}]
	var w := float(_g["IW"]) - _u(22.0)
	var full := float(_g["sk_bot"]) - float(_g["sk_top"]) - _u(10.0) - _u(46.0 if m == "food" else 40.0)
	_skey = _state_key() if m == "states" else ""
	for bar in [false, true]:
		_rowsd = []
		var y := 0.0
		if m == "food":
			var pic := 32.0 * maxf(1.0, roundf(px_s / D407)) / px_s   # 32 art px on whole screen px
			for f in _foods:
				var tx := pic + _u(12.0)
				var ls := _wrap(str(TH.labels().get("runeDesc", {}).get(f[0], "")), w - tx - _u(14.0 if bar else 0.0))
				_rowsd.append({"y": y, "pic": pic, "x": tx, "food": f, "lines": ls})
				y += _u(22.0) * (1 + ls.size()) + _u(7.0)
			_total = y - _u(7.0)
		else:
			y = _u(23.0)
			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += _u(32.0)
			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += _u(32.0)
			_total = y - _u(22.0)
		if _total <= full: break
	var win := minf(full, _total)
	_stops = [0.0]
	if _total > full:
		for q in _rowsd.slice(1):
			_stops.append(float(q["y"]) - float(_rowsd[0]["y"]))
			if _total - _stops[-1] <= win + 0.01: break
	_list.position = Vector2(8.0 + _u(14.0), float(_g["sk_top"]) + _u(10.0))
	_list.size = Vector2(w, win)
	_list.mouse_filter = Control.MOUSE_FILTER_STOP if _stops.size() > 1 else Control.MOUSE_FILTER_IGNORE
	_scroll = clampf(_scroll, 0.0, _stops[-1])
	_list.queue_redraw()

func _long_text(rt: RichTextLabel, avail: float) -> void:   # after _fit: still too long at the smallest size
	if _list == null or rt.get_content_height() + 6.0 <= avail + 0.5: return
	rt.size.x -= _u(14.0)
	for i in 2: await get_tree().process_frame
	if _list == null or not is_instance_valid(rt) or not rt.is_inside_tree(): return
	var at := _up.get_global_transform().affine_inverse() * rt.global_position
	rt.get_parent().remove_child(rt)
	_list.add_child(rt)
	rt.set_meta("at", at)
	rt.set_meta("room", avail - 4.0)
	_long = rt
	_lay()

func _long_rows() -> void:   # whole lines only, like the lists
	_rowsd = []
	var ends: Array[float] = []
	for i in range(1, _long.get_line_count()): ends.append(_long.get_line_offset(i))
	_total = float(_long.get_content_height())
	ends.append(_total)
	var win := 0.0
	for e in ends:
		if e <= float(_long.get_meta("room")): win = maxf(win, e)
	_stops = [0.0]
	for e in ends:
		if _total - _stops[-1] <= win + 0.01: break
		_stops.append(e)
	var at: Vector2 = _long.get_meta("at")
	_list.position = at
	_list.size = Vector2(8.0 + _u(14.0) + float(_g["IW"]) - _u(22.0) - at.x, win)   # the bar stands where the lists have it
	_list.mouse_filter = Control.MOUSE_FILTER_STOP
	_scroll = clampf(_scroll, 0.0, _stops[-1])
	_long.position = Vector2(0.0, -_scroll)
	_list.queue_redraw()

func _wrap(t: String, w: float) -> Array:
	var p := TextParagraph.new()
	p.width = w
	p.add_string(t, TH.font("body"), 8)
	var out := []
	for i in p.get_line_count():
		var r := p.get_line_range(i)
		out.append(t.substr(r.x, r.y - r.x).strip_edges())
	return out

# ---------- drawing (whole screen px) ----------
func _tx(ci: Control, m: Transform2D, f: Font, x: float, cy: float, t: String, fs: int, col: Color, right := false) -> float:   # x = left (or right) end, cy = middle of the line; returns the width
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := Vector2(x - w if right else x, cy + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5)
	ci.draw_string(f, m.affine_inverse() * (m * p).round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	return w

func _al(m: Transform2D, r: Rect2) -> Rect2:
	return Rect2(m.affine_inverse() * (m * r.position).round(), r.size)

func _sym(ci: Control, key: String, r: Rect2, col: Color) -> void:
	var t: Texture2D = _bt._ic407(key, r.size.x) if _bt != null else null
	if t != null: ci.draw_texture_rect(t, r, false, col)

func _bar(ci: Control, r: Rect2, parts: Array) -> void:   # dark track, 1 px wider all round, then [share, colour] …
	ci.draw_rect(r.grow(_u(1.0)), DARK8)
	var x := r.position.x
	for p in parts:
		var w := minf(roundf(r.size.x * float(p[0]) * px_s) / px_s, r.end.x - x)
		if w > 0.0: ci.draw_rect(Rect2(x, r.position.y, w, r.size.y), p[1])
		x += maxf(0.0, w)

func _draw_vitals(m: Transform2D) -> void:   # HP + shield · cooldown, side by side, in the place of the star tabs
	var v: Dictionary = _ctx["v"]
	var f: Font = TH.font("body_b")
	var gap := _u(20.0)
	var h := floorf((float(_g["IW"]) - _u(4.0) - gap) / 2.0 * px_s) / px_s
	var a := _al(m, Rect2(8.0 + _u(2.0), float(_g["ty"]) + _u(2.0), h, _u(8.0)))
	var b := Rect2(a.position + Vector2(h + gap, 0.0), a.size)
	var cy := a.position.y + _u(9.0)
	var down := _fallen()
	var hp := 0.0 if down else maxf(0.0, float(v["hp"]))
	var mx := maxf(1.0, float(v["maxHp"]))
	var arm := 0.0 if down else maxf(0.0, float(v.get("armor", 0.0)))
	var left := h
	_tx(_ov, m, f, a.position.x, cy, "HP", 8, Color8(126, 224, 143))
	if arm > 0.0:
		var tw := _tx(_ov, m, f, a.end.x, cy, BTM.R_num(arm), 8, ARM8, true)
		_sym(_ov, "armor", _al(m, Rect2(a.end.x - tw - _u(24.0), a.position.y - _u(2.0), _u(18.0), _u(18.0))), ARM8)
		left -= tw + _u(24.0)
	var t := "%d/%d" % [ceili(hp), roundi(mx)]
	if _u(33.0) + _tw(t, 8) > left - _u(6.0): t = "%s/%s" % [BTM.short_num(ceilf(hp)), BTM.short_num(roundf(mx))]
	_tx(_ov, m, f, a.position.x + _u(33.0), cy, t, 8, TXT8)
	var by := Vector2(0.0, _u(25.0))
	var tot := maxf(mx, hp + arm)
	_bar(_ov, Rect2(a.position + by, a.size), [] if down else [[hp / tot, Color8(94, 154, 69) if hp / mx > 0.3 else Color8(191, 133, 48)], [arm / tot, Color8(237, 237, 230)]])
	if down:
		_tx(_ov, m, f, b.position.x, cy, TH.ui_text("fallen"), 8, TXT8)
		_bar(_ov, Rect2(b.position + by, b.size), [])
		return
	_tx(_ov, m, f, b.position.x, cy, TH.ui_text("cd"), 8, SUB8)
	_tx(_ov, m, f, b.end.x, cy, TH.ui_text("t_sec", {"t": "%.2f" % _bt._cd_now(v)}), 8, TXT8, true)
	_bar(_ov, Rect2(b.position + by, b.size), [[maxf(0.0, _bt._cd_frac(v)), Color8(79, 127, 196) if int(v["side"]) == 0 else Color8(192, 86, 79)]])

func _arrow(r: Rect2, right: bool) -> void:   # triangle 9 x 14 px
	var p := PackedVector2Array([r.position, Vector2(r.end.x, r.get_center().y), Vector2(r.position.x, r.end.y)]) if right else PackedVector2Array([Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), Vector2(r.position.x, r.get_center().y)])
	_ov.draw_colored_polygon(p, ARROW8)
	_ov.draw_polyline(p + PackedVector2Array([p[0]]), ARROW8, _u(1.0) * 0.5, true)

func _draw_btn(r: Rect2) -> void:   # gold line = can be pressed
	_ov.draw_colored_polygon(_cut(r, _u(7.0)), GOLD_LINE)
	_ov.draw_colored_polygon(_cut(r.grow(-_u(2.0)), _u(6.0)), Color(BTN_FILL, 1.0))

func _draw_ov() -> void:
	if _g.get("plate") == null: return
	var m := SC.px_xform(_ov)
	if fight and (_page == 1 or _g.get("boss") != null): _draw_vitals(m)
	if (_hits["food"] as Control).visible:
		var r := _al(m, _btn_rect("food"))
		var cy := r.position.y + _u(16.0)
		_draw_btn(r)
		if _foodon: _arrow(Rect2(r.position.x + _u(12.0), cy - _u(7.0), _u(9.0), _u(14.0)), false)
		else:
			var t := _cloche(_u(26.0))
			_ov.draw_texture_rect(t, _al(m, Rect2(Vector2(r.position.x + _u(12.0), cy - t.get_height() / px_s * 0.5), t.get_size() / px_s)), false)
			_tx(_ov, m, TH.font("body_b"), r.position.x + _u(48.0), cy, str(_foods.size()), 8, TXT8)
	if fight:
		var r := _al(m, _btn_rect("page"))
		var cy := r.position.y + _u(16.0)
		_draw_btn(r)
		if _page == 2:
			_arrow(Rect2(r.position.x + _u(12.0), cy - _u(7.0), _u(9.0), _u(14.0)), false)
			return
		var on := _nums().map(func(q: Array) -> String: return q[0])
		for i in 2:
			var k: String = ["burn", "shock"][i]
			_sym(_ov, k, Rect2(r.position.x + _u(10.0) + _u(24.0) * i, cy - _u(10.0), _u(20.0), _u(20.0)), BTM.MK_COL[k] if on.has(k) else Color8(90, 100, 110))
		var ef := _effs()
		if not ef.is_empty(): _bt._mkchip(Rect2(r.position.x + _u(59.0), cy - _u(10.0), _u(20.0), _u(20.0)), ef[0], _ov, false)
		_arrow(Rect2(r.end.x - _u(21.0), cy - _u(7.0), _u(9.0), _u(14.0)), true)

static var _cl := {}
func _cloche(w: float) -> Texture2D:   # the food sign, cut to its ink and made once in the drawn size
	var n := maxi(4, roundi(w * px_s))
	if not _cl.has(n):
		var im: Image = (load("res://data/ui_shop/s347/rune.png") as Texture2D).get_image().duplicate()
		if im.is_compressed(): im.decompress()
		im.clear_mipmaps()
		im = im.get_region(im.get_used_rect())
		im.resize(n, maxi(1, roundi(float(n) * im.get_height() / im.get_width())), Image.INTERPOLATE_LANCZOS)
		_cl[n] = ImageTexture.create_from_image(im)
	return _cl[n]

func _draw_list() -> void:
	var m := SC.px_xform(_list)
	var f: Font = TH.font("body_b")
	var sc := roundf(_scroll * px_s) / px_s
	for r in _rowsd:
		var y: float = r["y"] - sc
		if y > _list.size.y + 20.0 or y < -90.0: continue
		if r.has("food"):
			var id: String = r["food"][0]
			var t: Texture2D = TH.art("rune", id[0] if id.length() == 2 and id[0] in ["D", "F"] and id[1] in ["1", "2", "3", "4", "5", "6"] else id)   # = popups._icon
			if t != null and _inwin(y + _u(11.0)):   # the picture goes with its title
				_list.draw_set_transform(Vector2.ZERO)
				_pic(t, _al(m, Rect2(0.0, y + _u(6.0), r["pic"], r["pic"])))
			if _inwin(y + _u(11.0)): _tx(_list, m, f, r["x"], y + _u(11.0), r["food"][1], 8, TXT8)
			for i in r["lines"].size():
				var cy: float = y + _u(33.0) + _u(22.0) * i
				if _inwin(cy): _tx(_list, m, TH.font("body"), r["x"], cy, r["lines"][i], 8, SUB8)
		elif not _inwin(y): continue
		elif r.has("num"):
			var k: String = r["num"][0]
			_sym(_list, k, _al(m, Rect2(0.0, y - _u(10.0), _u(20.0), _u(20.0))), BTM.MK_COL[k])
			var part := TH.ui_text("st_%son" % k, {"n": "\t"}).split("\t")
			var x := _u(32.0)
			x += _tx(_list, m, f, x, y, part[0], 8, TXT8)
			x += _tx(_list, m, f, x, y, r["num"][1], 8, BTM.MK_COL[k])
			if part.size() > 1: _tx(_list, m, f, x, y, part[1], 8, TXT8)
		else:
			_bt._mkchip(_al(m, Rect2(0.0, y - _u(10.0), _u(20.0), _u(20.0))), r["eff"], _list, false)
			_tx(_list, m, f, _u(32.0), y, r["eff"][4], 8, TXT8)
	if _stops.size() > 1:
		var x := _list.size.x - _u(5.0)
		var h := _list.size.y - _u(8.0)   # stays clear of the button below it
		var th := h * _list.size.y / (_stops[-1] + _list.size.y)
		_list.draw_rect(Rect2(x, 0.0, _u(5.0), h), DARK8)
		_list.draw_rect(Rect2(x, (h - th) * sc / _stops[-1], _u(5.0), th), GOLD_LINE)

func _inwin(cy: float) -> bool:   # only whole lines are drawn, none is cut at the edge
	return cy - _u(9.0) > -0.01 and cy + _u(10.0) < _list.size.y + 0.01

func _pic(t: Texture2D, r: Rect2) -> void:   # pixel art: whole screen px, no smoothing (its own size x a whole number)
	var id := "pic:%d:%d" % [t.get_instance_id(), roundi(r.size.x * px_s)]
	if not _cl.has(id):
		var im: Image = t.get_image().duplicate()
		if im.is_compressed(): im.decompress()
		im.clear_mipmaps()
		im.resize(roundi(r.size.x * px_s), roundi(r.size.y * px_s), Image.INTERPOLATE_NEAREST)
		_cl[id] = ImageTexture.create_from_image(im)
	_list.draw_texture_rect(_cl[id], r, false)

# ---------- taps, scrolling, live values ----------
func _on_btn(e: InputEvent, k: String) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	accept_event()
	if not _built or _busy: return
	_scroll = 0.0
	if k == "food":
		_foodon = not _foodon
	else:
		_foodon = false
		_page = 3 - _page
		if _page == 1 and _vl != int(_ctx["level"]):   # page 1 = the unit as it stands there
			open(_ctx, int(_ctx["level"]))
			return
	_lay()

func _on_list(e: InputEvent) -> void:   # wheel = one row; dragging follows the finger, then rests at the nearest row
	accept_event()
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			_drag = e.pressed
			if not _drag:
				var best := 0.0
				for s in _stops:
					if absf(s - _scroll) < absf(best - _scroll): best = s
				_scroll = best
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			for s in _stops:
				if s > _scroll + 0.01:
					_scroll = s
					break
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			for n in range(_stops.size() - 1, -1, -1):
				if _stops[n] < _scroll - 0.01:
					_scroll = _stops[n]
					break
	elif e is InputEventMouseMotion and _drag:
		_scroll = clampf(_scroll - e.relative.y, 0.0, _stops[-1])
	if is_instance_valid(_long): _long.position.y = -roundf(_scroll * px_s) / px_s
	_list.queue_redraw()

func _state_key() -> String:
	return str(_nums(), _effs().map(func(q: Array) -> Array: return [q[0], q[4], snappedf(float(q[3]), 0.05)]))

func _process(_d: float) -> void:   # fight only: HP and cooldown every frame, numbers and states about 7 times a second
	if not visible or not _built or _busy or _ov == null or not _ctx.has("v"): return
	_ov.queue_redraw()
	if Time.get_ticks_msec() - _tick < 150: return
	_tick = Time.get_ticks_msec()
	if _kbase != _kb(_ctx, _foods) + str(get_tree().root.size):   # the window changed
		open(_ctx, _vl)
		return
	if _fallen() != _was_down: _dark(_fallen())
	var st := _stats(_ctx, _vl)
	if str(st) != _vkey:
		_vkey = str(st)
		var old: Control = _g["box"]
		_g["box"] = _stat_box(st, _g["x"], _g["y"], _g["cw"], _g["rh"])
		old.get_parent().remove_child(old)
		old.queue_free()
	if _mode() != "states" or _state_key() != _skey: _lay()

