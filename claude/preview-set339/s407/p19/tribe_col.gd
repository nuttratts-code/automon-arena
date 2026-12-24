# set 407m (owner A2 B1): the shop's tribe column in the fight. Own tribes = left screen edge, the foe's = right edge (mirrored).
# Look, sizes and order = prep.gd _fill_tribe_row, same strip node and row scenes. The levels come from the match's own start event
# (so a food that adds to a tribe counts), the numbers from the creatures of that side.
# Closed = emblems · tap = rows with count + steps · tap a row = the tribe's table · tap anywhere else = closed.
extends Button
const TH := preload("res://scripts/ui/theme.gd")
const R := preload("res://scripts/rules.gd")
const T := preload("res://scripts/team.gd")
const PREP := preload("res://scripts/ui/prep.gd")
const SC := preload("res://scripts/ui/shop_card.gd")
const ROW := preload("res://scenes/tribe_row.tscn")
const DIV := preload("res://scenes/tribe_divider.tscn")
const OFF := Color8(150, 154, 160)

signal pick_tribe(t: String)
var foe := false
var opened := false
var counts := {}
var steps := {}
var _strip: Control
var _list: GridContainer
var _lang := ""

func setup(prep: Control, is_foe: bool) -> void:
	foe = is_foe
	name = "TribesFoe" if foe else "TribesOwn"
	flat = true
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]: add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_strip = prep.tribe_btn.get_node("Strip").duplicate(Node.DUPLICATE_SCRIPTS)
	add_child(_strip)
	_list = GridContainer.new()
	_list.name = "TribeChips"
	_list.columns = 1
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_theme_constant_override("v_separation", 7)
	add_child(_list)
	pressed.connect(func() -> void:
		opened = not opened
		lay())

func fill(ents: Array, cm: Dictionary, st: Dictionary, more: Array) -> void:
	counts = T.count_tribes(ents, cm)
	for x in more:   # a food counts only for a tribe that stands there (battle.gd)
		if float(counts.get(x["tribe"], 0.0)) > 0.0: counts[x["tribe"]] += float(x["count"])
	steps = st
	opened = false
	lay()

func lay() -> void:
	_lang = str(TH.lang)
	for ch in _list.get_children():
		_list.remove_child(ch)
		ch.queue_free()
	var have := counts.keys().filter(func(t): return float(counts[t]) > 0.0 and SC.TRIBE_FILE.has(t))
	have.sort_custom(func(a, b): return float(counts[a]) > float(counts[b]))
	visible = not have.is_empty()
	if have.is_empty(): opened = false
	var ts: Array = R.RULES()["tribeSteps"]
	var on_l := have.filter(func(t): return float(steps.get(t, 0)) > 0.0)
	var off_l := have.filter(func(t): return float(steps.get(t, 0)) <= 0.0)
	var w := 76.0 if opened else 23.0
	for li in 2:
		if li == 1 and not on_l.is_empty() and not off_l.is_empty():
			var dv: Control = DIV.instantiate()
			if foe: dv.size_flags_horizontal = Control.SIZE_SHRINK_END
			_list.add_child(dv)
		for t in (on_l if li == 0 else off_l):
			_list.add_child(_row(str(t), ts, ts.find(float(steps.get(t, 0.0))) + 1 if li == 0 else 0, w))
	var want := _list.get_combined_minimum_size()
	size = Vector2(13.0 if opened else 31.0, want.y + 14.0)
	_list.size = want
	_list.position = Vector2(size.x - want.x if foe else 0.0, 7.0)
	_strip.offset_left = size.x - 13.0 if foe else -6.4   # the same plate, its off-screen side changes: right edge cut on the left, left edge cut on the right
	_strip.offset_right = size.x + 6.4 if foe else 13.0
	_strip.offset_bottom = want.y + 14.0

func _row(t: String, ts: Array, lvl: int, w: float) -> Control:
	var row: Control = ROW.instantiate()
	row.name = "R_" + t
	var emb := row.get_node("Emblem") as TextureRect
	var plate := row.get_node("Plate") as TextureRect
	var box := row.get_node("Box") as Control
	var nm := row.get_node("Name") as Label
	var st := row.get_node("Steps") as RichTextLabel
	emb.texture = load("res://data/ui_shop/tribe_emb_%s_%d.png" % [SC.TRIBE_FILE.get(t, "steel"), lvl])
	(row.get_node("Box/Count") as Label).text = PREP._n(float(counts[t]))
	nm.text = PREP._tribe_nm(t)
	var tx := ""
	if lvl > 0:
		var parts := PackedStringArray()
		for i in ts.size(): parts.append("[color=%s]%s[/color]" % [PREP.TRIBE_STEP_COL[0] if i == lvl - 1 else PREP.TRIBE_STEP_COL[1], PREP._n(float(ts[i]))])
		tx = ("[color=%s] / [/color]" % PREP.TRIBE_STEP_COL[2]).join(parts)
	else:
		plate.texture = load("res://data/ui_shop/tribe_row_off.png")
		nm.add_theme_color_override("font_color", OFF)
		tx = "[color=#969aa0]%s / %s[/color]" % [PREP._n(float(counts[t])), PREP._n(float(ts[0]))]
	st.text = "[right]" + tx + "[/right]" if foe else tx
	var x := 39.5 if lvl > 0 else 25.5   # words start here, counted from the screen edge
	if foe:
		_span(emb, w - 23.0, 20.0)
		_span(plate, w - 76.0, 63.0)
		plate.flip_h = true   # turned by 180 degrees: its cut corner stands top-left
		plate.flip_v = true
		_span(box, w - 36.83, 11.33)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		x = w - x - 37.0   # words are 74 wide at half size
	_span(nm, x, 74.0)
	_span(st, x, 74.0)
	var f := nm.get_theme_font("font")
	nm.offset_top = 9.4 - f.get_ascent(nm.get_theme_font_size("font_size")) * nm.scale.y   # = prep.gd
	for p in [plate, box, nm, st]: p.visible = opened and (p != box or lvl > 0)
	row.custom_minimum_size.x = w
	row.mouse_filter = Control.MOUSE_FILTER_STOP if opened else Control.MOUSE_FILTER_IGNORE
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			opened = false
			lay()
			pick_tribe.emit(t))
	return row

func _span(c: Control, x: float, w: float) -> void:
	c.offset_left = x
	c.offset_right = x + w

func area() -> Rect2:   # what takes taps now (battle_team.gd leaves it alone)
	return get_global_rect().merge(_list.get_global_rect()) if is_visible_in_tree() else Rect2()

func _process(_d: float) -> void:
	if _lang != "" and _lang != str(TH.lang): lay()

func _input(e: InputEvent) -> void:
	if opened and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and is_visible_in_tree():
		if not area().has_point(e.global_position):
			opened = false
			lay()
