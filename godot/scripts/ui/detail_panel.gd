# s339u-detail r4k SAMPLE (9 Dec, sample s342h only — never port without the owner's order): the r4i detail panel as the
# real tap panel of the prep screen (owner H1 · I1 real values, hide what Godot lacks · J no buy / sell / คำศัพท์).
# Drawing = tools/card3d_test/s339u3 → s339u4 → s339u4i (only the parts _build_i uses). Owner picks r4k: B1 ★ tabs tappable ·
# C number = innate value, (+n) = everything added (permanent + runes) · D1 no runes / shop / bench → no rune box.
# Rune box: names only (Godot has no per-rune stat line yet — I1 hidden). prep.gd keeps its old `card` as the open/close flag.
extends Control
const NINE := preload("res://scripts/ui/nine_frame.gd")
const TH := preload("res://scripts/ui/theme.gd")
const UV := preload("res://scripts/ui/unit_view.gd")
const R := preload("res://scripts/rules.gd")
const T := preload("res://scripts/team.gd")
const SC := preload("res://scripts/ui/shop_card.gd")
const CARD := preload("res://scenes/shop_card.tscn")
const CARD3D := preload("res://scripts/ui/card3d/card3d.gd")
const SHINE := preload("res://scripts/ui/star_shine.gdshader")
const ST := preload("res://scripts/stage.gd")
const BS := preload("res://scripts/boss.gd")
const RB := preload("res://scripts/runboss.gd")
const RAR_GEM := {"ธรรมดา": "mute", "ไม่ธรรมดา": "r-unc", "หายาก": "r-rare", "หายากมาก": "r-epic", "ตำนาน": "r-legend"}   # = prep.RAR_TOK
const GEM_W := 11.0   # = the gem on the shop Lv tag (odds_item.tscn)
const GLYPH_BOX := 16.0   # r4o C1: = shop_card.tscn Card/Glyph box (16 × 16 units, texture_filter 4 = linear + mipmaps)
const INK := Color("#e8eef2")
const MUTE := Color("#c9d3da", 0.98)
const DIM := Color("#c9d3da", 0.62)
const OUTL := Color(0.04, 0.05, 0.07, 0.8)
const OWN_COL := Color(0.30, 0.56, 0.95)
const P6_FILL := Color("#16283a")
const P6_ON := Color("#24425a")
const P6_EDGE := Color("#e6dcc0")
const SHOP_SHADOW := 17.56 / 141.32 # 339zza (owner B1): share of the shop panel picture's height that is only its baked shadow, under the plate's edge (prep_layout.tscn grow_bottom 22.56 = 5 plate + 17.56 shadow)
const GAP := 4.0
const ORDER8 := ["hp", "atk", "cd", "multi", "burn", "shock", "armor", "heal"]
const KEY8 := {"hp": "maxHp", "atk": "atk", "cd": "cdMs", "multi": "multi", "burn": "burnHit", "shock": "shockHit", "armor": "armorHit", "heal": "healHit"}
const GFS := 9
const CGAP := 4.0
const ICON_PX := 2.0
const BONUS := Color("#7ddc6a")
const K3 := Color8(236, 120, 186)
const GOLD8 := Color8(240, 200, 96)
const OFF8 := Color8(120, 132, 148)
const HI8 := Color8(255, 236, 160)
const LINE8 := Color8(12, 16, 22)
const STAR := ["...Y...", "..YYY..", "YYYYYYY", ".YYYYY.", "..YYY..", ".YY.YY.", "YY...YY"]
const RUNE_COL := Color("#b99cff")
# widest cell = long-case numbers (r4f): the cell width stays fixed whatever the unit
const LONG := {"hp": ["999", "+999"], "atk": ["999", "+999"], "cd": ["12.5", "−2.5"], "multi": ["×10", "+2"],
	"burn": ["99", "+99"], "shock": ["99", "+99"], "armor": ["99", "+99"], "heal": ["99", "+99"]}

var prep: Control
var app: Node
var px_s := 1.0
var card_sz := Vector2(94, 82)
var prect := Rect2()
var _top := 7.0   # r4o: content top (card, column, tabs) = 7 + the badge rise
var hud_hidden := []
var hg_tex: Texture2D
var _serial := 0
var stars_tab: Array = []   # r4l: tab ★ labels, scaled to the card's star size once the card has its layout
# r4m (owner D1): a ★ tab switch changes only what the Lv changes (card stars/numbers, 8 cells, tab look, skill text)
# in one frame; frame / plate / gem / tribes / rune box stay the same nodes (was: every child rebuilt + panel alpha 0
# for 4 frames = the blink, probe s339u4m)
var _kbase := ""
var _built := false
# s339u-detail r4r D1 (owner pick, 9 Dec): a tap rebuilt the whole panel incl. a NEW still card + Card3D (15–31 ms of the
# 27–49 ms panel open, measured r4r/s339u4r_panel_split.gd) → the card holder is kept between opens and re-filled
var _keep: Control = null
var _keep_k := ""   # the card_sz + px_s the kept holder was made for (another screen size → a new holder)
static var _frame_tex := {}   # r4r D1: frame_noband_<rarity>.png decoded once (was read from the file on every open)
var _g := {}           # geometry + parts kept for the switch
const FRAME_COL := {"mute": Color8(189, 202, 214), "r-unc": Color8(117, 214, 133), "r-rare": Color8(97, 151, 214), "r-epic": Color8(174, 133, 214), "r-legend": Color8(218, 181, 100)}   # r4m C1: the frame's lit face, measured in frame_noband_*.png

func setup(p: Control) -> void:
	prep = p
	app = p.app
	name = "DetailPanel"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_up = Node2D.new()   # set 407
	_up.name = "Up"
	add_child(_up)
	set_process(fight)
	if not fight: _warm.call_deferred()   # the shop's panel warmed the rigs for both

# r4r 5c (owner A1): the panel card's tribe rigs run live (5c) → draw each rig live once at shop entry in a hidden
# SubViewport, so its shaders (flame / ore / bolt / wind / spirit / fiend smoke + mist + additive sparks) are compiled
# before the first tap; freed after a few frames. Pictures are already cached by shop_card3d._ready (s342n).
func _warm() -> void:
	var sv := SubViewport.new()
	sv.name = "RigWarm"
	sv.size = Vector2i(96, 128)
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	for s in ["fire", "ore", "bolt", "wind", "spirit", "fiend"]:
		var b := NineFrame.new()
		b.size = Vector2(96, 128)
		sv.add_child(b)
		var r: Control = load("res://scripts/ui/card3d/%s_rig.gd" % s).new()
		r.set("body", b)
		b.add_child(r)
		if r.get("base_tex") != null: b.texture = r.get("base_tex")
		r.set("amount", 1.0)
	for i in 4:
		await get_tree().process_frame
	if is_instance_valid(sv) and sv.get_parent() == self:   # _build / close may have freed it already
		remove_child(sv)
		sv.queue_free()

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
var _page := 1               # fight (set 407t): 1 = HP, cooldown, states · 2 = star tabs, skill
var _none: Label = null      # "no effects" on page 1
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
func _nums() -> Array:   # shock / burn on the unit now: [kind, number] (the shield = the HP line, set 407w)
	return [] if not fight or _bt == null or _fallen() else _bt._row1(_ctx["v"]).filter(func(q: Array) -> bool: return BTM.MK_COL.has(q[0]))

func _effs() -> Array:
	return [] if not fight or _bt == null or _fallen() else _bt._effects(_ctx["v"])

func _mode() -> String:
	if _foodon and not _foods.is_empty(): return "food"
	if fight and _page == 1: return "states"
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
	_none = _lb(TH.ui_text("g_b_none"), 9, Color(MUTE, 0.45))   # stands and looks like "no skill"
	_none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_none.size = Vector2(_g["IW"], float(_g["sk_bot"]) - float(_g["sk_top"]))
	_at(_up, _none, 8, _g["sk_top"])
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
	var x := 8.0 + _u(8.0) if k == "food" else 8.0 + float(_g["IW"]) - _u(8.0) - w
	return Rect2(x, float(_g["sk_bot"]) - _u(40.0), w, _u(32.0))

func _lay() -> void:   # shows the parts of the page
	if _ov == null: return
	var m := _mode()
	(_g["skg"] as Node2D).visible = m == "skill"
	(_g["tabs"] as Node2D).visible = not fight or _page == 2
	_hits["food"].visible = not _foods.is_empty()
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
	_none.visible = m == "states" and _rowsd.is_empty()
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
				var ls := _wrap(TH.food_text(str(f[0])), w - tx - _u(14.0 if bar else 0.0))
				_rowsd.append({"y": y, "pic": pic, "x": tx, "food": f, "lines": ls})
				y += _u(22.0) * (1 + ls.size()) + _u(7.0)
			_total = y - _u(7.0)
		else:
			y = _u(23.0)
			var step := _u(32.0 if _foods.is_empty() else 30.0)   # set 407u: clear of the food button
			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += step   # 415y (owner): burn + shock are always the first two
			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += step
			_total = y - step + _u(10.0)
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
	var bw := _u(180.0)   # cooldown part; the HP part gets the rest = room for the shield's words (set 407w, owner B3)
	var h := floorf((float(_g["IW"]) - _u(4.0) - gap - bw) * px_s) / px_s
	var a := _al(m, Rect2(8.0 + _u(2.0), float(_g["ty"]) + _u(2.0), h, _u(8.0)))
	var b := Rect2(a.position + Vector2(h + gap, 0.0), Vector2(bw, a.size.y))
	var cy := a.position.y + _u(9.0)
	var down := _fallen()
	var hp := 0.0 if down else maxf(0.0, float(v["hp"]))
	var mx := maxf(1.0, float(v["maxHp"]))
	var arm := 0.0 if down else maxf(0.0, float(v.get("armor", 0.0)))
	var left := h
	_tx(_ov, m, f, a.position.x, cy, "HP", 8, Color8(126, 224, 143))
	if arm > 0.0:
		var part := TH.ui_text("st_armoron", {"n": "\t"}).split("\t")
		var tw := 0.0
		for q in [[part[1], TXT8], [BTM.R_num(arm), ARM8], [part[0], TXT8]]:   # from the right end
			if q[0] != "": tw += _tx(_ov, m, f, a.end.x - tw, cy, q[0], 8, q[1], true)
		_sym(_ov, "armor", _al(m, Rect2(a.end.x - tw - _u(24.0), a.position.y - _u(2.0), _u(18.0), _u(18.0))), ARM8)
		left -= tw + _u(24.0)
	var t := "%d/%d" % [ceili(hp), roundi(mx)]
	if _u(33.0) + _tw(t, 8) > left - _u(6.0): t = "%s/%s" % [BTM.short_num(ceilf(hp)), BTM.short_num(roundf(mx))]
	_tx(_ov, m, f, a.position.x + _u(33.0), cy, t, 8, TXT8)
	var by := Vector2(0.0, _u(25.0))
	var tot := maxf(mx, hp + arm)
	var boss: Dictionary = BTM.BAR.life(v)
	if not down and not boss.is_empty():   # 415z-7 (owner): a boss with several life bars = the present one, its colours as on the field; the shield stays white
		var now: float = boss["one"] * boss["share"]
		var room := clampf(mx - float(boss["under"]), now, boss["one"])   # less after a max HP cut
		tot = maxf(boss["one"], now + arm)
		var parts := [[now / tot, BTM.BAR.life_col(boss["left"])], [arm / tot, Color8(237, 237, 230)]]
		if boss["left"] > 1: parts.append([maxf(0.0, room - now - arm) / tot, BTM.BAR.life_col(boss["left"] - 1)])
		_bar(_ov, Rect2(a.position + by, a.size), parts)
	else: _bar(_ov, Rect2(a.position + by, a.size), [] if down else [[hp / tot, Color8(94, 154, 69) if hp / mx > 0.3 else Color8(191, 133, 48)], [arm / tot, Color8(237, 237, 230)]])
	if down:
		_tx(_ov, m, f, b.position.x, cy, TH.ui_text("fallen"), 8, TXT8)
		_bar(_ov, Rect2(b.position + by, b.size), [])
		return
	_tx(_ov, m, f, b.position.x, cy, TH.ui_text("cd"), 8, SUB8)
	_tx(_ov, m, f, b.end.x, cy, TH.ui_text("t_cd", {"t": "%.2f" % _bt._cd_now(v)}), 8, TXT8, true)
	_bar(_ov, Rect2(b.position + by, b.size), [[maxf(0.0, _bt._cd_frac(v)), Color(_bt.STOP_COL, 1.0) if _bt._stun_left(v) > 0.0 else Color8(79, 127, 196) if int(v["side"]) == 0 else Color8(192, 86, 79)]])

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
		_arrow(Rect2(r.position.x + _u(12.0), cy - _u(7.0), _u(9.0), _u(14.0)), _page == 1)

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


# ---------- open / close ----------
var _key := ""

func _kb(ctx: Dictionary, runes: Array) -> String: # set 339zzc: + unlocked or not, so a merge to ★★★ redraws an open panel
	var id := str(ctx["c"]["id"])
	return JSON.stringify([id, ctx.get("v", {}).get("uid", -1), ctx["level"], ctx["shop"], ctx.get("perm", {}), ctx.get("rb"), runes, ctx.get("gold", 0), app.f3_open(id)])

# set 339zzc (owner B2): the ★★★ view of a creature this player never turned into form 3 = its dark shape
func _sil(ctx: Dictionary, vl: int) -> bool:
	if fight and vl == int(ctx["level"]): return false   # set 407: it stands on the field in this form
	return vl >= 3 and ctx.get("boss") == null and not app.f3_open(str(ctx["c"]["id"]))

func open(ctx: Dictionary, vl: int) -> void:   # prep.render() calls this often: rebuild only when what it shows changed
	var c: Dictionary = ctx["c"]
	var who := str(ctx.get("v", ctx.get("u", {})).get("uid", "shop"), ":", c["id"])
	if who != _who:   # another creature starts on page 1, its food list closed
		_who = who
		_page = 1
		_foodon = false
	var runes: Array = _foods_of(ctx)
	var kb := _kb(ctx, runes) + str(get_tree().root.size)
	var k := kb + "|" + str(vl)
	if visible and k == _key:
		return
	_key = k
	_serial += 1
	var my := _serial
	if visible and _built and kb == _kbase:   # r4m D1: only the viewed Lv changed
		_ctx = ctx
		_vl = vl
		_busy = true
		await _switch_vl(ctx, vl, my)
		if my == _serial:
			_busy = false
			_lay()
		return
	_kbase = kb
	_built = false
	_busy = false
	_ctx = ctx
	_vl = vl
	px_s = float(get_tree().root.size.y) / 480.0
	_card_size()
	_hud_back()
	visible = true
	modulate.a = 0.0   # built unseen (the skill font fit takes a few frames), shown when done
	# r4r E1 (owner pick, 9 Dec): the tap frame keeps only the tap + prep.render(); the panel builds in the next frames
	# (one frame for the card, one for the rest) → no frame carries the whole ~100 ms, the arena keeps moving
	await get_tree().process_frame
	if my != _serial:
		return
	await _build(ctx, vl, my)
	if my != _serial:
		return
	modulate.a = 1.0
	_built = true
	if not fight: _hud_off(prect)

func close() -> void:
	_who = ""   # set 407: opened again = page 1, food list closed
	_key = ""
	_kbase = ""
	_built = false
	_serial += 1
	visible = false
	if is_instance_valid(_keep):   # r4r D1: kept for the next open, frozen while closed
		_keep.visible = false
		(_keep.get_node("Card3D") as Control).call("set_live", false)
	_clean()
	_hud_back()

# ---------- helpers (s339u3 / s339u4 / s339u4i) ----------
static func _n(x: Variant) -> String:
	var f := float(x)
	return str(int(f)) if f == floorf(f) else str(snappedf(f, 0.01))

static func _cut(r: Rect2, k: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(r.position.x + k, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - k),
		Vector2(r.end.x - k, r.end.y), Vector2(r.position.x, r.end.y), Vector2(r.position.x, r.position.y + k)])

static func _p6(ci: CanvasItem, r: Rect2, on: bool, k: float) -> void:
	var p := _cut(r, k)
	var fill: Color = Color(P6_ON, 0.90) if on else Color(P6_FILL, 0.84)
	var cols := PackedColorArray()
	for q in p:
		var t := clampf((q.y - r.position.y) / maxf(1.0, r.size.y), 0.0, 1.0)
		cols.append(Color(fill.lightened(0.16 * (1.0 - t)).darkened(0.18 * t), fill.a))
	ci.draw_polygon(p, cols)
	var po := _cut(r.grow(1.0), k + 1.0)
	ci.draw_polyline(po + PackedVector2Array([po[0]]), Color(0.05, 0.05, 0.06, 0.85), 1.0)
	ci.draw_polyline(p + PackedVector2Array([p[0]]), Color(P6_EDGE, 0.83 if on else 0.45), 1.0)

func _plate(kind: String, on := false) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(_draw_plate.bind(c, kind, on))
	return c

func _draw_plate(c: Control, kind: String, on: bool) -> void:
	var r := Rect2(Vector2(1, 1), c.size - Vector2(2, 2))
	match kind:
		"fill":   # A1 P6 fill (lit top → dark bottom), no drawn edge: the D4 painted frame goes on top
			var p := _cut(r, 5.0)
			var cols := PackedColorArray()
			for q in p:
				var t := clampf((q.y - r.position.y) / maxf(1.0, r.size.y), 0.0, 1.0)
				var f := Color(P6_FILL, 0.84)
				cols.append(Color(f.lightened(0.16 * (1.0 - t)).darkened(0.18 * t), f.a))
			c.draw_polygon(p, cols)
		"inner":
			var p2 := _cut(Rect2(Vector2.ZERO, c.size), 3.0)
			c.draw_colored_polygon(p2, Color(0.03, 0.05, 0.08, 0.42))
			c.draw_polyline(p2 + PackedVector2Array([p2[0]]), Color(P6_EDGE, 0.14), 1.0)
		"tab": _p6(c, r, bool(c.get_meta("on", on)), 3.0)

func _lb(t: String, fs: int, col: Color, bold := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", TH.font("body_b" if bold else "body"))
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(OUTL, OUTL.a * col.a))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _skill_bb(txt: String, trig := "") -> String:   # skill text white; trigger accent, numbers gold
	var body := txt.replace("[", "(").replace("]", ")")
	var acc := TH.c("accent").to_html(false)
	var gold := TH.c("gold").to_html(false)
	var re := RegEx.new()
	re.compile("(?<!Lv)(?<![\\d–\\-.])(\\d+(\\.\\d+)?%?)")
	body = re.sub(body, "[color=#%s][b]$1[/b][/color]" % gold, true)
	if trig != "":
		return "[color=#%s][b]%s[/b][/color] %s" % [acc, trig, body]
	return body

func _hg() -> Texture2D:
	if hg_tex == null:
		hg_tex = load("res://data/ui_shop/s339u4/px12s_cd_k3.png")   # set 403b (B1): the imported picture, a source PNG is not in an export
	return hg_tex

func _tw(t: String, fs: int, bold := true) -> float:
	return TH.font("body_b" if bold else "body").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

func _lh(fs: int) -> float:
	return ceilf(fs * 1.116 - 1e-6) + ceilf(fs * 0.534 - 1e-6)

func _isz() -> float:
	return 12.0 * ICON_PX / px_s

func _val_w(v: Array, fs: int) -> float:
	return _tw(v[0], fs) + (_tw(" (" + v[1] + ")", fs) if v[1] != "" else 0.0)

func _cell_w() -> float:
	var m := 0.0
	for k in ORDER8:
		m = maxf(m, _isz() + 2.0 + _val_w(LONG[k], GFS))
	return m + 1.0

func _drawn(n: Control) -> Array:
	var g := n.get_global_rect()
	return [g.position.x - float(n.get("grow_left")), g.position.y - float(n.get("grow_top")), g.end.x + float(n.get("grow_right")), g.end.y + float(n.get("grow_bottom"))]

# s347 r8d A1a SAMPLE (owner, 11 Dec): the panel's left edge = the set 339 spot (9 Dec probe logs s339u4o/q/r: 587.37 UI on an
# 854-wide view = 1600×900 · 595.56 on 868 = 1920×1061; other widths on the line through those two). It was the right end of
# the board cells + GAP: the r7b grid zones pushed it to 645.4 → 50 UI past the right edge (r8c).
func pinned_left() -> float:
	var w: float = prep.app.stage.vp.x if prep.app != null and prep.app.stage != null else 854.0
	return 587.3726 + (w - 854.0) * (595.5596 - 587.3726) / 14.0

func _shop_end(sp: Control) -> float: # y of the shop plate's bottom edge, where the panel hangs from
	var d := _drawn(sp)
	return d[3] - SHOP_SHADOW * (d[3] - d[1]) # not the end of its shadow

func _panel_rect() -> Rect2:
	return _fight_rect() if fight else _shop_rect()

func _shop_rect() -> Rect2:   # K2 left edge (right of the field, under the shop plate, above the bench) · K1 width = measured need
	var sp := prep.find_child("ShopPlate", true, false) as Control
	var shop_end := _shop_end(sp)
	var field_r := pinned_left() - GAP # s347 r8d A1a (owner): pinned, no longer the right end of the board cells
	var bench_t := 1e9
	for k in prep.cells:
		var cell: Control = prep.cells[k]
		if not cell.is_visible_in_tree(): continue
		if cell.ref["at"] == "bench": bench_t = minf(bench_t, cell.get_global_rect().position.y)
	# r4l (owner F1): bottom = the bench row top even when the bench is empty — BenchDrop keeps the card row's top
	# (measured 376.8 at 0 / 1 / 5 cards, 1600×900 + 1920×1061); empty bench cells are hidden, so they gave 1e9
	var bd := prep.bench_hand.get_node_or_null("BenchDrop") as Control if prep.bench_hand != null else null
	if bd != null:
		bench_t = bd.get_global_rect().position.y
	var need := 8.0 + card_sz.x + 6.0 + 2.0 * _cell_w() + CGAP + 8.0
	# r4o (owner A1): the gem badge straddles the top edge → the panel top moves down by its rise, so the badge top keeps
	# the old GAP under the shop plate; the bottom stays at the bench row
	var rise: float = _badge()["rise"]
	return Rect2(Vector2(field_r + GAP, shop_end + GAP + rise), Vector2(need, bench_t - GAP - shop_end - GAP - rise))

func _badge() -> Dictionary:   # r4o (owner A1 · B2 · F1): rarity gem badge on the panel's top edge, sizes from the D4 frame art
	var cs := (card_sz.x - 9.0) / 460.0       # = the frame's corner_scale (_build)
	var t := 10.0 * cs                         # frame line = 10 art px (frame_noband_*.png top edge)
	var cp := 30.0 * cs                        # frame cut leg = 30 art px
	var cg := GEM_W * 32.0 / 96.0              # gem cut leg (gem_*.png: 96 px, cut 32)
	var qt := (cp - cg) / (2.0 - sqrt(2.0))    # gem edge → plate outer edge, same clearance on the straight and the cut sides
	var s := GEM_W + 2.0 * qt                  # B2: plate just around the gem
	var dd := GAP + t                          # detour line (owner drawing): GAP from the plate, frame-line thick
	# r4q (owner B1, mock OK r4p cont.): the badge is its own closed piece, the frame line runs into its sides and stops →
	# no detour any more; rise = how far the plate sticks out above the line top (= hangs below its bottom)
	return {"cs": cs, "t": t, "cp": cp, "s": s, "D": dd, "rise": s / 2.0 - t / 2.0}

# r4q (owner B1 · picture per screen size): the gem badge = a baked picture (r4q/s339u4q_badge_bake.py, sample files
# data/ui_shop/s339u4q/badge_<rar>_<WxH>.png + badge.json, no import) drawn 1:1 on whole screen px: Node2D holder (not
# snapped like Controls) scaled to 1 / panel px scale, picture top-left = round(plate box px) − margin. Plate centred on the
# panel centre x + the frame line centre. Screen size without a picture → the nearest baked scale (printed).
static var _bmeta := {}
func _badge_piece(c: Dictionary) -> void:
	if _bmeta.is_empty():
		_bmeta = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_shop/s339u4q/badge.json"))
	var m: Transform2D = SC.px_xform(self)
	var sx := m.x.x
	var sy := m.y.y
	var key := ""
	var best := 1e9
	for k in _bmeta["sizes"]:
		var d := absf(float(_bmeta["sizes"][k]["sx"]) - sx) + absf(float(_bmeta["sizes"][k]["sy"]) - sy)
		if d < best:
			best = d
			key = k
	if best > 0.002:
		print("S339U4Q badge: no picture for px scale %s, using %s" % [Vector2(sx, sy), key])
	var rar: String = SC.RAR_FILE.get(str(c["rarity"]), "mute")
	var b: Dictionary = _badge()
	var mg := float(_bmeta["margin"])
	var p := Vector2(roundf(m.origin.x + (size.x / 2.0 - b["s"] / 2.0) * sx) - mg, roundf(m.origin.y + (b["t"] / 2.0 - b["s"] / 2.0) * sy) - mg)
	var h := Node2D.new()
	h.name = "BadgeHold"
	add_child(h)
	h.position = (p - m.origin) / Vector2(sx, sy)
	h.scale = Vector2(1.0 / sx, 1.0 / sy)
	var sp := Sprite2D.new()
	sp.name = "Badge"
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.texture = load("res://data/ui_shop/s339u4q/badge_%s_%s.png" % [rar, key])
	h.add_child(sp)

static var _ink_cache := {}
static func _ink(tex: Texture2D) -> Rect2:   # r4o: the icon's ink rect inside its GLYPH_BOX (units), from the picture's used rect
	var k := tex.resource_path
	if not _ink_cache.has(k):
		var im := tex.get_image()
		var u := im.get_used_rect()
		var f := GLYPH_BOX / float(maxi(im.get_width(), im.get_height()))
		_ink_cache[k] = Rect2(Vector2(u.position) * f, Vector2(u.size) * f)
	return _ink_cache[k]

func _card_size() -> void:
	if fight:   # set 407: as large as the shop's cards were
		if shop_box.has("card"): card_sz = shop_box["card"]
		return
	for n in prep.find_children("*", "Control", true, false):
		if n.get_script() == SC and n.is_visible_in_tree() and n.size.x > 20.0 and not is_ancestor_of(n):
			card_sz = n.size
			break

func _hud_off(pr: Rect2) -> void:   # F1: HUD buttons under the open panel are hidden
	var hb := prep.find_child("HudButtons", true, false) as Control
	if hb == null: return
	for b in hb.get_children():
		if b is Control and (b as Control).visible and (b as Control).get_global_rect().intersects(pr):
			(b as Control).modulate.a = 0.0   # the panel (MOUSE_FILTER_STOP, drawn above) takes the taps
			hud_hidden.append(b)

func _hud_back() -> void:
	for b in hud_hidden:
		if is_instance_valid(b):
			(b as Control).modulate.a = 1.0
	hud_hidden.clear()

func _at(par: Node, n: Control, x: float, y: float) -> Control:
	n.position = Vector2(x, y)
	par.add_child(n)
	return n

func _snap(x: float, y: float) -> Vector2:   # panel-local UI → the nearest whole screen px (icons / stars stay crisp)
	var o := prect.position * px_s
	return (Vector2(roundf(o.x + x * px_s), roundf(o.y + y * px_s)) - o) / px_s

func _tex(t: Texture2D, x: float, y: float, w_ui: float, fade := 1.0, snap := true, filt := CanvasItem.TEXTURE_FILTER_NEAREST) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.texture_filter = filt
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.size = Vector2(w_ui, w_ui * float(t.get_height()) / float(t.get_width()))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate.a = fade
	_up.add_child(r)
	r.position = _snap(x, y) if snap else Vector2(x, y)
	return r

func _star_tex(on: bool) -> Texture2D:
	var im := Image.create(9, 9, false, Image.FORMAT_RGBA8)
	for y in 7:
		for x in 7:
			if STAR[y][x] == "Y":
				for dx in [-1, 0, 1]:
					for dy in [-1, 0, 1]:
						if im.get_pixel(x + 1 + dx, y + 1 + dy).a == 0.0:
							im.set_pixel(x + 1 + dx, y + 1 + dy, LINE8)
	for y in 7:
		for x in 7:
			if STAR[y][x] == "Y":
				var c := GOLD8 if on else OFF8
				if on and y <= 2 and x in [2, 3, 4]: c = HI8
				im.set_pixel(x + 1, y + 1, c)
	im.resize(18, 18, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(im)

func _diamond(x: float, y: float, m: float, col: Color) -> void:
	var d := Control.new()
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.size = Vector2(m, m)
	d.draw.connect(func() -> void: d.draw_colored_polygon(PackedVector2Array([Vector2(m / 2, 0), Vector2(m, m / 2), Vector2(m / 2, m), Vector2(0, m / 2)]), col))
	_at(_up, d, x, y)

# ---------- our card with the K3 CD chip ----------
func _card_i(c: Dictionary, vals: Dictionary, cd_txt: String, ctx: Dictionary, vl: int) -> Control:
	var kk := str(card_sz, "|", px_s)
	if is_instance_valid(_keep) and _keep.get_parent() == _up and _keep_k == kk:
		return _card_refill(_keep, c, vals, cd_txt, ctx, vl)
	if is_instance_valid(_keep):   # another screen size: the old holder goes
		if _keep.get_parent() == _up: _up.remove_child(_keep)
		_keep.queue_free()
	_keep = null
	var hold := Control.new()
	hold.custom_minimum_size = card_sz
	hold.size = card_sz
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.visible = false   # r4l: the 3D card's shader ignores the panel fade → shown when the build is done
	_at(_up, hold, 8, _top)  # in the tree first: Card3D builds its viewports in _ready
	var cd: Control = CARD.instantiate()
	cd.set_anchors_preset(Control.PRESET_TOP_LEFT)
	cd.size = card_sz
	cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.add_child(cd)
	var cant := bool(ctx["shop"]) and float(c["price"]) > float(ctx["gold"])
	# r4l (owner D1): the card's own level stars at the viewed Lv (Lv1 none · ★★ silver · ★★★ gold, as bench cards)
	cd.fill(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))
	_cd_chip(cd, vals, cd_txt)
	cd.modulate.a = 0.0   # r4l (owner B1): the still card = source only; the game's 3D card draws it, swaying all the time
	var c3: Control = CARD3D.new()
	c3.name = "Card3D"
	c3.size = card_sz
	hold.add_child(c3)
	c3.fill_card(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))
	for k in [c3.get("card"), c3.get("card_lo")]:
		_cd_chip(k, vals, cd_txt)
		c3.call("_unhint", k)
	c3.call("_copy_chips")
	c3.set("_sway_on", true)   # up-star sway (6°) always
	c3.set("_glow_kind", 0)    # sway only, no glowing edge
	c3.set("allow", false)     # B1: no lift / tilt under the mouse
	c3.set("live_hold", 1.0)   # r4r 5c (owner E1 D1): tribe background + rig live as on the hovered shop card
	c3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c3.match_card(cd)
	c3.set_live(true)
	_keep = hold
	_keep_k = kk
	return hold

# r4r D1: the kept holder shows another unit — same steps as a new one (fill, CD chip, 3D card copy), no new nodes.
# It goes to the end of the children = the place a new holder gets at this point of _build (over the fill plate).
func _card_refill(hold: Control, c: Dictionary, vals: Dictionary, cd_txt: String, ctx: Dictionary, vl: int) -> Control:
	hold.visible = false
	_up.move_child(hold, _up.get_child_count() - 1)
	hold.position = Vector2(8, _top)
	var cd := hold.get_child(0) as Control
	var cant := bool(ctx["shop"]) and float(c["price"]) > float(ctx["gold"])
	cd.fill(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))
	_cd_chip(cd, vals, cd_txt)
	cd.modulate.a = 0.0
	var c3 := hold.get_node("Card3D") as Control
	c3.fill_card(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))
	for k in [c3.get("card"), c3.get("card_lo")]:
		_cd_chip(k, vals, cd_txt)
		c3.call("_unhint", k)
	c3.call("_copy_chips")
	c3.set("_sway_on", true)
	c3.set("_glow_kind", 0)
	c3.set("allow", false)
	c3.set("live_hold", 1.0)   # r4r 5c
	c3.match_card(cd)
	c3.set_live(true)
	return hold

func _cd_chip(cd: Control, vals: Dictionary, cd_txt: String) -> void:   # K3 CD chip after hp / atk
	var lst: Array = SC.chip_list(vals).filter(func(it): return it[0] != "cd")   # s347 r8l: card_vals now carries cd → one chip only
	var at := 0
	for it in lst:
		if it[0] in ["hp", "atk"]: at += 1
	lst.insert(at, ["cd", cd_txt])
	cd.set("_list", lst)
	cd.call("_chips")
	for ch in cd.find_children("Chip_cd", "", true, false):
		((ch as Node).get_node("Icon") as TextureRect).texture = _hg()
		var pl := (ch as Node).get_node("Plate")
		pl.set("color", K3)
		(pl as CanvasItem).queue_redraw()
	for ch in cd.find_children("*", "Control", true, false):
		(ch as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE

# ---------- real values (owner C: number = innate, (+n) = everything added: permanent + runes) ----------
func _stats(ctx: Dictionary, vl: int) -> Dictionary:
	var c: Dictionary = ctx["c"]
	var v: Dictionary = prep.card_vals(c, vl)
	var rules: Dictionary = R.RULES()
	var u0 := {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}
	var base := T.unit_of(c, u0, rules, app.cm)
	var rb: Variant = ctx.get("rb") if vl == int(ctx["level"]) else null   # web: rune numbers only at the unit's own level
	var add: Dictionary = prep.vals_added(c, vl, ctx.get("perm", {}), rb)   # 339zzp: the same sum as the tags on the field and the bench cards
	var fv: Variant = ctx.get("v")
	var now: Variant = fv["stat"] if fv is Dictionary and vl == int(ctx["level"]) else null
	var out2 := {}
	for k in ORDER8:
		var key: String = KEY8[k]
		var d := float(add[k])
		if now is Dictionary: d = snappedf((float(fv["maxHp"]) if k == "hp" else float(now.get("cd" if k == "cd" else key, float(base[key]) + d))) - float(base[key]), 1.0 if k == "cd" else 0.1)   # set 407
		var b := ""
		if k == "cd": b = _n(float(base["cdMs"]) / 1000.0)
		elif k == "multi": b = ("×" + _n(v["multi"])) if float(v["multi"]) > 1.0 or d != 0.0 else ""
		elif float(v.get(k, 0.0)) != 0.0 or d != 0.0: b = _n(v.get(k, 0.0))
		var bs := ""
		if d != 0.0:
			bs = ("+" if d > 0.0 else "−") + (_n(snappedf(absf(d) / 1000.0, 0.01)) if k == "cd" else _n(absf(d)))
		out2[k] = [b, bs, d > 0.0 if k == "cd" else d < 0.0] if b != "" else null   # set 407: 3rd = worse than innate (red)
	return out2

func _build(ctx: Dictionary, vl: int, my: int) -> void:
	_clean()   # r4r D1: the kept card stays, _card_i re-fills it
	_foods = _foods_of(ctx)
	var c: Dictionary = ctx["c"]
	stars_tab.clear()
	prect = _panel_rect()
	position = prect.position
	size = prect.size
	var W := prect.size.x
	var H := prect.size.y
	_top = 7.0 + float(_badge()["rise"])   # r4o: content starts below the badge (it hangs as far below the line as it rises above)
	var op := _plate("fill")
	op.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(op)
	move_child(_up, -1)   # set 407: the content over the fill, under the frame; the upper part 18 px higher (owner round 15)
	_up.position = Vector2(0.0, -_lift())
	var st := _stats(ctx, vl)
	var rules: Dictionary = R.RULES()
	var base := T.unit_of(c, {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}, rules, app.cm)
	var hold3 := _card_i(c, prep.card_vals(c, vl), _n(float(base["cdMs"]) / 1000.0), ctx, vl)
	var boss: Variant = ctx.get("boss")   # s347 r5c (owner B1): boss card = no price, no ★ tabs
	_price_vis(hold3, boss == null and not fight)
	_dark(fight and _fallen())
	await get_tree().process_frame   # r4r E1: the card (10–30 ms) has its own frame; the boxes, tabs, skill text next frame
	if my != _serial or not is_instance_valid(hold3):
		return
	# column: rarity gem · glyph + tribe, then 4 rows × 2 cells, centred on the card height
	var CH := card_sz.y
	var cw := _cell_w()
	var rh := _lh(GFS)
	var NR := ceili(ORDER8.size() / 2.0)
	var h := _lh(8) + 2.0 + NR * rh + (NR - 1)
	var y := _top + (CH - h) / 2.0
	var x := 8.0 + card_sz.x + 6.0
	# r4r cont. (owner A1 · B1 · C1, 9 Dec): the tribe row (and its divider) left the stat area → first line inside the
	# skill box (_tribe_line, after the skill box fill). The stat block goes up half the old row, rounded to whole screen
	# px (= centred on the card height). h above keeps the old row so the centring is the same formula as before the move.
	# Old header code: detail_panel.gd.bak-s339u4r-tribe.
	# r4r cont. 2 (owner G2): the cells are built at the OLD y (each Control floors to whole UI units the same way as
	# before) inside StatShift, a Node2D (not floored) raised by exactly that many screen px (1920: 18 px = 8.14 UI ·
	# 1600: 15 px = 8 UI) → every stat px = the pre-move look, moved up whole (built at the new y the numbers
	# landed one UI unit = 2 px higher than their icons at 1920).
	var tbs: Array = [c["tribe"]] + Array(c["extraTribes"])
	y += _lh(8) + 2.0
	_g = {"c": c, "x": x, "y": y, "cw": cw, "rh": rh, "card": hold3}
	var sh := Node2D.new()
	sh.name = "StatShift"
	sh.position = Vector2(0.0, -roundf((_lh(8) + 2.0) / 2.0 * px_s) / px_s)
	_up.add_child(sh)
	_g["shift"] = sh
	_g["box"] = _stat_box(st, x, y, cw, rh)
	# ★ tabs (owner B1: tap = view that Lv)
	var IW := W - 16.0
	var ty := _top + CH + 4.0
	var tabs := Node2D.new()
	tabs.name = "Tabs"
	_up.add_child(tabs)
	var th := _lh(9) + 2.0 if boss == null or fight else -4.0   # s347 r5c B1: no tab row → the rule box starts under the card
	var tw_ := (IW - 6.0) / 3.0
	for L: int in ([1, 2, 3] if boss == null else []):
		var on: bool = L == vl
		var tx: float = 8.0 + (L - 1) * (tw_ + 3.0)
		var tp := _plate("tab", on)
		tp.set_meta("on", on)
		tp.size = Vector2(tw_, th)
		tp.mouse_filter = Control.MOUSE_FILTER_STOP
		tp.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tp.gui_input.connect(_on_tab.bind(L))
		_at(tabs, tp, tx, ty)
		# r4l (owner D1): the card's own ★ (UpStar look, level colour); picked tab full + shine, others faded
		var sl := Label.new()
		sl.text = "★".repeat(L)
		sl.add_theme_font_override("font", get_theme_font("font", "Label"))   # a Node2D parent cuts the theme chain
		sl.add_theme_color_override("font_color", SC.star_col(L))
		sl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))   # r4o (owner): no shadow on the tab ★ (card ★ keeps its own)
		sl.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.06, 1))
		sl.add_theme_constant_override("outline_size", 6)
		sl.add_theme_constant_override("shadow_offset_x", 0)
		sl.add_theme_constant_override("shadow_offset_y", 2)
		sl.add_theme_constant_override("shadow_outline_size", 7)
		sl.add_theme_font_size_override("font_size", SC.STAR_FS)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if on:
			var sm := ShaderMaterial.new()
			sm.shader = SHINE
			sl.material = sm
		else:
			sl.modulate.a = 0.45
		sl.set_meta("tab", Rect2(tx, ty, tw_, th))
		sl.set_meta("plate", tp)
		tabs.add_child(sl)
		stars_tab.append(sl)
	var lh8 := _lh(8)
	# skill box between the tabs and the rune box: only the viewed Lv lines (E1), font 8 → 5
	var sk_top := ty + th + 4.0
	var sk_bot := H - 7.0 + _lift()   # set 407: the box keeps its bottom, so it is 18 px taller; worn food = the button in it
	var sb := _plate("inner")
	sb.size = Vector2(IW, sk_bot - sk_top)
	_at(_up, sb, 8, sk_top)
	var skg := Node2D.new()   # set 407: tribe line + skill text, hidden while a list shows
	skg.name = "Skill"
	_up.add_child(skg)
	_g.merge({"skg": skg, "tabs": tabs, "plate": sb, "ty": ty})
	_g.merge({"IW": IW, "sk_top": sk_top, "sk_bot": sk_bot, "trow": lh8 + 2.0, "boss": boss})   # trow = the tribe line (skill text below it)
	var tdrop := _tribe_line(tbs, sk_top)
	var ss := Node2D.new()   # r4r cont. 3 (owner A1): the skill text moves down with the tribe name (whole screen px, not floored)
	ss.name = "SkillShift"
	ss.position = Vector2(0.0, tdrop)
	skg.add_child(ss)
	_g.merge({"tdrop": tdrop, "sshift": ss})
	var sn := _skill_node(c, vl)
	var rt: RichTextLabel = sn as RichTextLabel
	_g["skill"] = sn
	_extras()
	# D4 frame (our card's metal frame, rarity colour, band taken out)
	var fr := NINE.new()
	var rk: String = SC.RAR_FILE.get(str(c["rarity"]), "mute")
	if not _frame_tex.has(rk):   # r4r D1: decoded once per rarity
		_frame_tex[rk] = load("res://data/ui_shop/s339u4/frame_noband_%s.png" % rk)
	fr.texture = _frame_tex[rk]
	fr.mode = 0
	fr.margin_px = 60.0
	fr.corner_scale = (card_sz.x - 9.0) / 460.0
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fr.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fr)
	_badge_piece(c)
	if rt != null and not await _fit(rt, my): return
	await get_tree().process_frame
	if my != _serial or not is_instance_valid(hold3): return
	_tab_stars(hold3)
	hold3.visible = true

const TRIBE_EN := {"เหล็กกล้า": "Steel", "เพลิงเผา": "Blaze", "สายฟ้า": "Thunder", "วายุ": "Wind", "ภูติ": "Spirit", "อสูร": "Demon"}   # picked by the owner in 339zt (J1); prep.gd's tribe column reads this list too
const TRIBE_GAP := 12.0   # UI between two tribe items on the line (r4r cont. 3, owner J2: was 8; the divider sits in its middle)
# r4r cont. 3 (owner D1): the WHITE part of each tribe icon (dark outline not counted) as the eye sees it on screen = first /
# last row in its 480 px picture. Calibrated on real shots at 1920x1061 + 1600x900 (bright = RGB mean > 110; the middle of
# the texel range that gives the seen row at both sizes): thin tips (wind / spirit / fiend) fade when mipmapped and wide
# white ends (bolt) bleed past their edge, so these differ from the picture's raw white rows (raw: steel 57–436 · fire 47–427 · bolt 10–417 · wind 81–427 · spirit 116–405 ·
# fiend 60–426). Re-measure when a picture changes (r4r/s339u4r_tribe_base_meas.py).
const TRIBE_WHITE := {"steel": Vector2i(58, 433), "fire": Vector2i(52, 425), "bolt": Vector2i(0, 434), "wind": Vector2i(80, 409), "spirit": Vector2i(125, 396), "fiend": Vector2i(66, 418)}

func _hold(nm: String, dy_px: float) -> Node2D:   # r4r cont. 3: a Node2D (origin not floored) moved down by whole screen px
	var h := Node2D.new()
	h.name = nm
	h.position = Vector2(0.0, dy_px / px_s)
	(_g["skg"] as Node).add_child(h)
	return h

func _tribe_line(tbs: Array, sk_top: float) -> float:   # returns the skill text drop (UI)
	# r4r cont. (owner A1 · B1 · C1): icon + name per tribe on the skill box's first line, left on the skill text x, side by side.
	# r4r cont. 3 (owner I · A1 · B1 · C1 · D1 · J2 Jb): the NAME baseline (bottom row of the base letters; ุ / p hang below)
	# sits on the line = the lowest icon's white bottom row; a higher icon moves down onto it; the skill text moves down
	# with the name. Every part keeps its old Control place (Godot floors it the same way) inside a Node2D holder moved by
	# whole screen px (G2 trick) → the same result at 1920 and 1600. 2 tribes: 12 UI gap + the old header divider
	# (1 screen px, rarity frame colour, old length) centred on the icons' white span. Mock: r4r/s339u4r_tribe_base_mock.py.
	var en := TH.lang == "en" or (TH.lang == "" and OS.get_environment("AM_LANG").to_lower() == "en")
	var o := prect.position * px_s
	var lh8 := _lh(8)
	var x := 13.0   # = the skill text x (_skill_node)
	var ry := _snap(0.0, sk_top + 3.0).y   # = the skill text's old first line top, on a whole screen px
	var its: Array = []
	var line := 0.0
	var has_line := false
	for tb in tbs:
		# r4o (owner C1): the card's own tribe icon (glyphol = dark outline), the card's 16-unit box, mipmapped
		var kf: String = SC.TRIBE_FILE.get(str(tb), "")
		var gp := "res://data/ui_shop/glyphol_%s.png" % kf
		var ink := Rect2()
		var gt: Texture2D = null
		if kf != "" and ResourceLoader.exists(gp):
			gt = load(gp)
			ink = _ink(gt)
		var nm: String = str(TRIBE_EN.get(str(tb), tb)) if en else str(tb)
		var nx := _snap(x, ry).x   # icon ink left
		var it := {"gt": gt, "nm": nm, "nx": nx + ink.size.x + 2.0, "ip": _snap(nx - ink.position.x, ry + lh8 / 2.0 - ink.get_center().y)}
		if gt != null and TRIBE_WHITE.has(kf):
			var wr: Vector2i = TRIBE_WHITE[kf]
			var f := GLYPH_BOX * px_s / float(maxi(gt.get_width(), gt.get_height()))
			var top := o.y + floorf(float(it["ip"].y) + 0.5) * px_s   # where Godot draws the icon top (Control origin = floor(UI + 0.5))
			it["wt"] = floorf(top + wr.x * f + 0.5)   # first white row on screen
			it["wb"] = floorf(top + (wr.y + 1) * f - 0.5)   # last white row on screen
			line = maxf(line, it["wb"]) if has_line else float(it["wb"])
			has_line = true
		its.append(it)
		x = nx + ink.size.x + 2.0 + _tw(nm, 8) + TRIBE_GAP
	var lt := o.y + floorf(ry + 0.5) * px_s   # the name label's old top on screen
	var base_row := floorf(lt + TH.font("body_b").get_ascent(8) * px_s - 0.5)   # its old baseline row
	var dn := (line - base_row) if has_line else 0.0   # name + skill text drop, whole screen px
	var top_w := INF
	for it: Dictionary in its:
		var sh := (line - float(it["wb"])) if it.has("wb") else 0.0
		if it.has("wt"): top_w = minf(top_w, float(it["wt"]) + sh)
		if it["gt"] != null:
			var gt: Texture2D = it["gt"]
			var gr := TextureRect.new()
			gr.name = "TribeIcon"
			gr.texture = gt
			gr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			gr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			gr.stretch_mode = TextureRect.STRETCH_SCALE
			gr.size = Vector2(GLYPH_BOX, GLYPH_BOX * float(gt.get_height()) / float(gt.get_width()))
			gr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gr.position = it["ip"]
			_hold("TribeIconHold", sh).add_child(gr)
		var nl := _lb(str(it["nm"]), 8, INK, true)
		nl.position = Vector2(float(it["nx"]), ry)
		_hold("TribeNameHold", dn).add_child(nl)
	if its.size() > 1 and has_line:   # J2 Jb: divider in the middle of each 12 UI gap, centred on the icons' white span
		var fcol: Color = FRAME_COL.get(SC.RAR_FILE.get(str(_g["c"]["rarity"]), "mute"), FRAME_COL["mute"])
		var n := roundf(lh8 * px_s)   # old header divider length (screen px)
		var ya := roundf((top_w + line) / 2.0 - (n - 1.0) / 2.0)
		for k in range(1, its.size()):
			var x0: float = float(its[k - 1]["nx"]) + _tw(str(its[k - 1]["nm"]), 8)
			var cx := roundf(o.x + (x0 + TRIBE_GAP / 2.0) * px_s - 0.5)
			var dh := Node2D.new()
			dh.name = "DividerHold"
			dh.position = (Vector2(cx, ya) - o) / px_s
			(_g["skg"] as Node).add_child(dh)
			var r := ColorRect.new()
			r.name = "Divider"
			r.color = fcol
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r.size = Vector2(1.0, n) / px_s
			dh.add_child(r)
	_g["tline"] = {"o": o, "ry": ry, "lt": lt, "base_row": base_row, "line": line, "dn": dn, "top_w": top_w, "asc": TH.font("body_b").get_ascent(8), "rows": its.map(func(d): return [d.get("wt", -1), d.get("wb", -1), d["ip"]])}   # probe read-out
	return dn / px_s

func _skill_node(c: Dictionary, vl: int) -> Control:   # skill text of the viewed Lv (rich text) or "no skill"
	var IW: float = _g["IW"]
	var sk_top: float = _g["sk_top"]
	var sk_bot: float = _g["sk_bot"]
	var groups: Variant = TH.texts()["skills"].get(str(c["id"]))
	var rt: RichTextLabel = null
	var bss: Variant = _g.get("boss")   # s347 r5c A1: a boss shows its rules (3 phases + weak/resist) instead of skills
	if bss != null or (groups is Array and groups.size() > 0):
		rt = RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rt.add_theme_font_override("normal_font", TH.font("body"))
		rt.add_theme_font_override("bold_font", TH.font("body_b"))
		rt.add_theme_color_override("default_color", Color(1, 1, 1, 1))
		rt.add_theme_constant_override("outline_size", 2)
		rt.add_theme_color_override("font_outline_color", OUTL)
		rt.add_theme_constant_override("line_separation", -1)
		var bb := PackedStringArray()
		for g in (groups if bss == null else []):
			if g.get("lv") == null or (g["lv"] is Array and g["lv"].has(float(vl))):
				var txts: Array = g["body"]
				bb.append(_skill_bb(str(txts[clampi(vl - 1, 0, txts.size() - 1)]), str(g["trig"])))
		rt.text = "\n".join(bb) if bss == null else _boss_bb(bss)
		rt.size = Vector2(IW - 10.0, 0)
		rt.position = Vector2(13, sk_top + 3.0 + float(_g.get("trow", 0.0)))   # r4r cont.: one tribe line down
		var ss: Node2D = _g.get("sshift") as Node2D   # r4r cont. 3: inside SkillShift (moved down with the tribe name)
		(ss if ss != null and is_instance_valid(ss) else _g["skg"] as Node2D).add_child(rt)
		return rt
	var nl := _lb(TH.ui_text("no_skill"), 9, Color(MUTE, 0.45))   # r4r cont. (owner C2): stays centred on the whole box
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nl.size = Vector2(IW, sk_bot - sk_top)
	return _at(_g["skg"], nl, 8, sk_top)

func _fit(rt: RichTextLabel, my: int) -> bool:   # font 8 → 5 until the text fits the skill box; false = a newer open/switch won
	var avail: float = float(_g["sk_bot"]) - float(_g["sk_top"]) - float(_g.get("trow", 0.0)) - float(_g.get("tdrop", 0.0)) - (_u(44.0) if fight or not _foods.is_empty() else 0.0)   # set 407: a button stands in the corner · r4r cont. (owner B1): minus the tribe line · r4r cont. 3 (A1): minus the name drop
	for fs in [8, 7, 6, 5]:
		for s2 in ["normal_font_size", "bold_font_size"]: rt.add_theme_font_size_override(s2, fs)
		for i in 3:
			await get_tree().process_frame
		if my != _serial or not is_instance_valid(rt): return false
		if rt.get_content_height() + 6.0 <= avail + 0.5: break
	await _long_text(rt, avail)   # set 407: boss rules in a fight scroll
	return my == _serial

func _tab_stars(hold3: Control) -> void:
	# r4l (owner D1): tab ★ = the card's UpStar at its on-screen size (same font size × the card's own scale)
	var cn := hold3.get_child(0) as Control
	var k := (cn.get_node("Card") as Control).get_global_transform().get_scale().x / get_global_transform().get_scale().x
	# r4n C (owner OK): the ★ ink (+ its even outline) centred on the tab face. Causes found: ① the label height is clamped
	# to the font line (22 UI > tab 18) and hung 4 UI below the tab · ② Godot rounds a Control's origin to whole UI units
	# (2.21 px at 1920) → the label sits in a Node2D holder (origin not rounded, like the s342zm chips) placed on whole
	# screen px from the tab plate as really drawn (SC.px_xform) and the ★ glyph box (_star_ink_off)
	for sl: Label in stars_tab:
		var tr: Rect2 = sl.get_meta("tab")
		var tp: Control = sl.get_meta("plate")
		sl.scale = Vector2(k, k)
		# ③ Label centres with whole units (int(width − text) / 2) → width = text + an even whole number of units
		# (≈ the tab width, so the shine sweep stays the same), the text then sits exactly in the middle of the label
		var tl := TextLine.new()
		tl.add_string(sl.text, sl.get_theme_font("font"), sl.get_theme_font_size("font_size"))
		var tw := tl.get_size().x
		sl.size = Vector2(tw + 2.0 * floorf((tr.size.x / k - tw) / 2.0) + 0.001, tr.size.y / k)
		var h: Node2D = sl.get_meta("hold") if sl.has_meta("hold") else null
		if h == null:
			var par := sl.get_parent()
			h = Node2D.new()
			h.name = "StarPx"
			sl.set_meta("hold", h)
			var i := sl.get_index()
			par.remove_child(sl)
			par.add_child(h)
			par.move_child(h, i)
			h.add_child(sl)
			sl.position = Vector2.ZERO
		var pm := SC.px_xform(tp)           # tab plate in screen px (rounded origins included)
		var face_c := pm * (tr.size / 2.0)   # face centre = plate centre (the edge lines are even on every side)
		var s := pm.x.x                      # screen px per panel UI
		var d := _star_ink_off(sl, k * s)
		sl.set_meta("ink_d", d)
		var ink_local := (sl.size / 2.0 - d) * k   # ★ ink centre inside the holder, panel UI
		var p := (face_c - ink_local * s).round()  # holder origin on a whole screen px
		h.position = SC.px_xform(h.get_parent() as CanvasItem).affine_inverse() * p
		if sl.material != null:
			(sl.material as ShaderMaterial).set_shader_parameter("width_px", sl.size.x)

func _star_ink_off(sl: Label, s: float) -> Vector2:   # r4n C (owner OK): ★ ink centre → centre of the label's line box (label units)
	# ★ is in none of the game fonts (IBM Plex Sans Thai / Mitr) → drawn from a system fallback font; read that glyph's box
	# from the shaped line, so the star itself (+ its even outline) sits in the middle, the shadow hangs below as on the card.
	# s = screen px per label unit: the glyph is rasterised at fs × s, so its box is read at that size (whole raster px)
	var f: Font = sl.get_theme_font("font")
	var fs: int = sl.get_theme_font_size("font_size")
	var tl := TextLine.new()
	tl.add_string("★", f, fs)
	var ts := TextServerManager.get_primary_interface()
	var gl: Array = ts.shaped_text_get_glyphs(tl.get_rid())
	if gl.is_empty(): return Vector2.ZERO
	var g: Dictionary = gl[0]
	var rs := maxi(1, roundi(fs * s))
	var go: Vector2 = ts.font_get_glyph_offset(g["font_rid"], Vector2i(rs, 0), g["index"]) * fs / rs + Vector2(g["offset"])
	var gs: Vector2 = ts.font_get_glyph_size(g["font_rid"], Vector2i(rs, 0), g["index"]) * fs / rs
	sl.set_meta("ink_src", "%s rs=%d base_off=%s base_size=%s r_off=%s r_size=%s" % [ts.font_get_name(g["font_rid"]), rs,
		ts.font_get_glyph_offset(g["font_rid"], Vector2i(fs, 0), g["index"]), ts.font_get_glyph_size(g["font_rid"], Vector2i(fs, 0), g["index"]), go, gs])
	var box_cy := (tl.get_line_descent() - tl.get_line_ascent()) / 2.0   # from the baseline, down = +
	return Vector2(float(g["advance"]) / 2.0 - (go.x + gs.x / 2.0), box_cy - (go.y + gs.y / 2.0))

func _stat_box(st: Dictionary, x: float, y: float, cw: float, rh: float) -> Control:   # the 8 cells, in one holder (r4m: swapped whole on a ★ switch)
	var n0 := _up.get_child_count()
	for i in ORDER8.size():
		var k: String = ORDER8[i]
		var cx := x + (i % 2) * (cw + CGAP)
		var cy := y + (i / 2) * (rh + 1.0)
		var v: Variant = st[k]
		var t: Texture2D = _hg() if k == "cd" else SC.tex("res://data/ui_icons/px12s_%s.png" % k)
		_tex(t, cx, cy + (rh - _isz()) / 2.0 - 0.5, 13.0 * ICON_PX / px_s, 1.0 if v != null else 0.35)
		if v != null: _val(v, cx + _isz() + 2.0, cy, GFS)
		else: _at(_up, _lb("–", 9, Color(MUTE, 0.28)), cx + _isz() + 3.0, cy)
	var box := Control.new()
	box.name = "StatBox"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kids := _up.get_children().slice(n0)
	_up.add_child(box)
	_up.move_child(box, n0)
	for ch in kids:
		_up.remove_child(ch)
		box.add_child(ch)   # same positions: the box sits at 0,0
	var sh: Node2D = _g.get("shift") as Node2D
	if sh != null and is_instance_valid(sh):   # r4r cont. 2 (G2): into the unfloored lift (box still at 0,0 inside it)
		_up.remove_child(box)
		sh.add_child(box)
	return box

func _divider(x0: float, gap: float, y: float, col: Color) -> void:   # r4m C1: 1 screen px line centred in the gap, height = the tribe row, whole screen px
	var o := prect.position * px_s
	var cx := roundf(o.x + (x0 + gap / 2.0) * px_s - 0.5)
	var t := roundf(o.y + y * px_s)
	var b := roundf(o.y + (y + _lh(8)) * px_s)
	var r := ColorRect.new()
	r.name = "Divider"
	r.color = col
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.position = (Vector2(cx, t) - o) / px_s
	r.size = Vector2(1.0, b - t) / px_s
	add_child(r)

func _switch_vl(ctx: Dictionary, vl: int, my: int) -> void:   # r4m D1: build the new parts unseen, then swap them all in one frame
	var c: Dictionary = _g["c"]
	var old_box: Control = _g["box"]
	var old_sk: Control = _g["skill"]
	var box := _stat_box(_stats(ctx, vl), _g["x"], _g["y"], _g["cw"], _g["rh"])
	box.visible = false
	if box.get_parent() == old_box.get_parent():   # r4r cont. 2: both sit in StatShift (box order inside it does not matter)
		box.get_parent().move_child(box, old_box.get_index())
	var sk := _skill_node(c, vl)
	sk.modulate.a = 0.0
	if sk.get_parent() == old_sk.get_parent():   # r4r cont. 3: rich text sits in SkillShift, "no skill" in the panel
		sk.get_parent().move_child(sk, old_sk.get_index())
	elif sk.get_parent() == _g["skg"]:
		sk.get_parent().move_child(sk, (old_sk.get_parent() as Node).get_index() if old_sk.get_parent() != _g["skg"] else old_sk.get_index())
	if sk is RichTextLabel and not await _fit(sk as RichTextLabel, my):
		if is_instance_valid(box): box.queue_free()
		if is_instance_valid(sk): sk.queue_free()
		return
	if my != _serial:
		box.queue_free()
		sk.queue_free()
		return
	# --- one frame from here: every changed part at once ---
	var hold3: Control = _g["card"]
	var cd := hold3.get_child(0) as Control
	var c3 := hold3.get_node("Card3D") as Control
	var base := T.unit_of(c, {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}, R.RULES(), app.cm)
	var vals: Dictionary = prep.card_vals(c, vl)
	var cd_txt := _n(float(base["cdMs"]) / 1000.0)
	var cant := bool(ctx["shop"]) and float(c["price"]) > float(ctx["gold"])
	cd.fill(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))
	_cd_chip(cd, vals, cd_txt)
	c3.fill_card(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))
	for k in [c3.get("card"), c3.get("card_lo")]:
		_cd_chip(k, vals, cd_txt)
		c3.call("_unhint", k)
	c3.call("_copy_chips")
	c3.set("_sway_on", true)
	c3.set("_glow_kind", 0)
	c3.match_card(cd)
	old_box.get_parent().remove_child(old_box); old_box.queue_free()   # r4r cont. 2: parent = StatShift
	old_sk.get_parent().remove_child(old_sk); old_sk.queue_free()   # r4r cont. 3: parent = SkillShift or the panel
	box.visible = true
	sk.modulate.a = 1.0
	_g["box"] = box
	_g["skill"] = sk
	for sl: Label in stars_tab:
		var L: int = (sl.text as String).length()
		var on := L == vl
		var tp: Control = sl.get_meta("plate")
		tp.set_meta("on", on)
		tp.queue_redraw()
		if on:
			var sm := ShaderMaterial.new()
			sm.shader = SHINE
			sm.set_shader_parameter("width_px", sl.size.x)
			sl.material = sm
			sl.modulate.a = 1.0
		else:
			sl.material = null
			sl.modulate.a = 0.45

func _on_tab(e: InputEvent, L: int) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if _foodon:   # set 407: a star shows that star's skill
			_foodon = false
			_lay()
		if fight:
			open(_ctx, L)
			return
		prep.card.vl = L
		prep._refresh_card()


# ---- s347 r5c (owner A1 · B1 · C1, 11 Dec): the next boss in the detail panel ----
func _price_vis(hold: Control, on: bool) -> void:   # B1: coin + price off on the boss card (the kept holder gets them back)
	for nm in ["Price", "Coin"]:
		for n in hold.find_children(nm, "", true, false):
			(n as CanvasItem).visible = on

# C1: made-up EN placeholders, sample only (Thai = BOSS_RULES text, its R/X/S code cut) · [main, sub of v2, sub of v3]
const BOSS_RULE_EN := {
	"aoe": ["Boss hits every unit (damage each)"], "armorBar": ["Boss gains armor (% of 1 bar)"],
	"burnAura": ["Every 5 s all your units catch fire"], "burnImmune": ["Boss resists burn (100 = immune)"],
	"cdPulse": ["Every X s all your cooldowns grow", "by"], "cleanse": ["Boss clears its burn and shock"],
	"downAtk": ["Each of your units that falls makes the boss hit harder"],
	"flameShell": ["Flame shell: X layers cut damage, each normal hit breaks one (burn does not), all back every Z s", "cut per layer", "back every"],
	"galeGuard": ["Wind veil: hits below X% of 1 bar deal less, big hits go through", "cut"],
	"healCut": ["Your healing is weaker"], "lifesteal": ["Boss drains life from its damage (up to the current bar)"],
	"mendPulse": ["Mending: every X s the boss heals (% of 1 bar), not while burning", "heals"],
	"noArmor": ["Your units cannot gain armor"],
	"plating": ["Plates: X at the start, each cuts normal hit damage, a shock on the boss breaks one", "cut per plate", "1 regrows every"],
	"rage": ["Rage: your hits of X% of 1 bar give the boss a stack, each heal removes one", "per stack", "max"],
	"randomSilence": ["Every X s one random unit cannot use skills", "for"],
	"reflect": ["Reflects damage back"], "shockImmune": ["Boss resists shock (100 = immune)"],
	"staticChain": ["Static: each X hits on the boss shock the attacker (its armor takes it first)", "shock"],
	"stunPulse": ["Every X s one random unit is stunned", "for"],
	"untargetable": ["Boss cannot be hit for a while"], "vanish": ["Every X s the boss vanishes (cannot be hit)", "for"],
	"atkUp": ["Boss hits harder"], "fastAtk": ["Boss cooldown is faster"], "armorCut": ["Your armor is lower"],
	"regen": ["Boss heals every second (% of 1 bar)"], "multiUp": ["Boss hits more times"], "enrage": ["Boss hits harder every 10 s"],
	"cdSlow": ["Your cooldowns are slower"], "tribeOff": ["Your tribe bonuses are off"], "hunter": ["Boss hits the lowest HP unit first"],
	"backStrike": ["Boss hits the back row first"], "execute": ["A hit below this HP = instant fall"],
}
const UNIT_EN := {"วิ": "s", "ไฟ": "burn", "ชั้น": "layers", "แผ่น": "plates", "ฮิต": "hits", "ช็อต": "shock", "สแตก": "stacks", "ครั้ง": "times"}

static func _en() -> bool:
	return TH.lang == "en" or (TH.lang == "" and OS.get_environment("AM_LANG").to_lower() == "en")

func _rule_row(id: Variant) -> Variant:   # = labels.js bossRuleRow (BOSS_RULES, then BOSS_PHASE_FX)
	var q: Variant = ST.boss_rule_def(id)
	if q != null:
		return q
	for z in ST.M()["BOSS_PHASE_FX"]:
		if z[0] == id:
			return z
	return null

func _unit(u: Variant, en: bool) -> String:
	var t := str(u)
	return ("%" if t == "%" else " " + (str(UNIT_EN.get(t, t)) if en else t))

func _rule_txt(r: Dictionary, en: bool) -> String:   # = labels.js bossRuleText, code cut, EN placeholder when en
	var id: Variant = r.get("id")
	var own: Variant = TH.texts()["rules"].get(str(id))   # set 414e: the owner's sentence with its places; below = rules without one yet
	if own is String and not en:
		var at := {}
		for k in ["v", "v2", "v3"]:
			if r.get(k) != null: at[k] = _n(r[k])
		return (own as String).format(at)
	var q: Variant = _rule_row(id)
	var e: Array = BOSS_RULE_EN.get(str(id), [])
	if q == null:
		return str(id) if id != "untargetable" else (str(e[0]) if en else "บอสตีไม่โดนชั่วคราว")
	var name := str(q[1])
	var re := RegEx.new()
	re.compile("^[RXS]\\d+ ")
	name = re.sub(name, "")
	if en and e.size() > 0:
		name = str(e[0])
	var vals := PackedStringArray()
	var ix := RegEx.new()   # r5c: "X" / "Z" in the text = v / v3 → the number goes in place, not again in brackets
	ix.compile("(?<![A-Za-z])X(?=th|[^A-Za-z]|$)")
	var iz := RegEx.new()
	iz.compile("(?<![A-Za-z])Z(?=[^A-Za-z]|$)")
	if name.contains("100 ="):   # burn/shock immune: the editor hint "(% ที่กันได้ · 100 = …)" is not player text
		name = name.substr(0, name.find(" (")) if name.find(" (") > 0 else name
	if q.size() > 4 and R.is_num(q[4]) and float(q[4]) != 0.0 and r.get("v") != null:
		var vt := _n(r["v"]) + ("%" if str(q[5]) == "%" else "")
		if ix.search(name) != null:
			name = ix.sub(name, vt, true).replace("%%", "%")
		elif str(q[5]) == "%" and name.contains("(% "):   # "(% ของ 1 แถบ)" → "(50% ของ 1 แถบ)"
			name = name.replace("(% ", "(%s%% " % _n(r["v"]))
		else:
			vals.append(_n(r["v"]) + _unit(q[5], en))
	for j in [6, 7]:
		var vk := "v2" if j == 6 else "v3"
		if j == 7 and r.get(vk) != null and iz.search(name) != null:
			name = iz.sub(name, _n(r[vk]), true)
			continue
		if q.size() > j and q[j] is Array and r.get(vk) != null:
			var sub: String = str(e[j - 5]) if en and e.size() > j - 5 else str(q[j][0])
			if sub == str(q[j][4]) or (en and sub == str(UNIT_EN.get(str(q[j][4]), ""))):   # "ช็อต 3 ช็อต" → "3 ช็อต"
				vals.append(_n(r[vk]) + _unit(q[j][4], en))
			else:
				vals.append("%s %s%s" % [sub, _n(r[vk]), _unit(q[j][4], en)])
	return "%s (%s)" % [name, " · ".join(vals)] if vals.size() > 0 else name

func _boss_bb(bss: Dictionary) -> String:   # A1: [whole fight: weak / resist (+ heat)] · start · 2 bars broken · 4 bars broken
	var en := _en()
	var b: Dictionary = bss["b"]
	var acc := TH.c("accent").to_html(false)
	var g2: Variant = RB.RUN_STAGE().get("boss2")
	var lines := PackedStringArray()
	var head := func(t: String) -> String: return "[color=#%s][b]%s[/b][/color]" % [acc, t]
	# whole fight: the base rules boss_v2_phases puts first (tribeWeak / tribeResist) + heat rules of this boss number
	var allp: Array = BS.boss_v2_phases(b, float(bss["k"]), g2 if g2 is Dictionary else null)
	var first: Array = allp[0]["rules"] if allp.size() > 0 else []
	var own := {}
	for p in b.get("phases", []):
		for r in p.get("rules", []):
			own[r["id"]] = true
	var whole := PackedStringArray()
	for r in first:
		var id := str(r["id"])
		if own.has(id):
			continue
		if id == "tribeWeak" or id == "tribeResist":
			var tb := str(r.get("tribe"))
			var tn: String = str(TRIBE_EN.get(tb, tb)) if en else tb
			if en:
				whole.append(("Weak to %s: takes +%s%%" if id == "tribeWeak" else "Resists %s: takes −%s%%") % [tn, _n(r["v"])])
			else:
				whole.append(("เผ่า%sตีบอสแรงขึ้น %s%%" if id == "tribeWeak" else "เผ่า%sตีบอสเบาลง %s%%") % [tn, _n(r["v"])])
		else:
			whole.append(_rule_txt(r, en))
	if whole.size() > 0:
		lines.append(head.call("Whole fight" if en else "ตลอดการสู้"))
		for t in whole:
			lines.append(_skill_bb("• " + t))
	for p in b.get("phases", []):
		var at := R.js_i32(p.get("at"))
		var t0 := ("Start" if en else "ตั้งแต่เริ่มสู้") if at == 0 else (("After %d bars break" % at) if en else ("เมื่อ HP หมด %d แถบ" % at))
		var ls := PackedStringArray()
		for r in p.get("rules", []) + p.get("fx", []):
			ls.append(_rule_txt(r, en))
		if ls.is_empty():
			continue
		lines.append(head.call(t0))
		for t in ls:
			lines.append(_skill_bb("• " + t))
	return "\n".join(lines)
