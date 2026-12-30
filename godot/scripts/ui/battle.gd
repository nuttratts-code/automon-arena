# Set 198 (plan-set196 7c): the battle screen = web #battle: title + clock · the field (battle_view.gd) · rune counts · dock
# (set 325: clock · pause · speed cycle at the top-right; no skip). Set 199 (7d): the full result card (chips, messages, recap, replay / match
# details / next) and the live details of a tapped unit (live.gd). Display only: the match was decided and applied to the run
# state before this screen opens (set 22 rule), so closing the app mid-fight still counts it.
extends Control

const TH := preload("res://scripts/ui/theme.gd")
const BV := preload("res://scripts/ui/battle_view.gd")
const Live := preload("res://scripts/ui/live.gd")
const ARENA := preload("res://scripts/ui/arena.gd")
const PB := preload("res://scripts/ui/plate_bake.gd") # s347 r8k: the shop's painted plates
const R8_INK := Color8(240, 236, 222) # s347 r8k: r8b mock text colours
const R8_MUTE := Color8(160, 170, 182)
const R8_GOLD := Color8(238, 200, 96)

signal next_pressed
signal replay_pressed
signal details_pressed
signal speed_changed(v: int)

const SPEEDS := [1, 2, 4, 8, 16]

var app: Control
var view: Control
var title: Label
var clock: Label
const CLOCK_GAP := 19
var tick_cur := ""
var btn_stop: Button
var speed_btns := {}
var rn_l: Button
var rn_r: Button
var replay_tag: Label
var result_box: Control
var res_title: Label
var res_sub: Label
var res_msgs: VBoxContainer
var res_chips: HBoxContainer
var chip_hearts: Label
var chip_wins: Label
var chip_gold: Label
var chip_gold_box: Control
var recap: VBoxContainer
var btn_details: Button
var live: Control # live.gd: details of the tapped unit
var btn_next: Button
var btn_again: Button
var rune_text := ["", ""]
var rune_names := [[], []]
var rune_plate: RunePlate = null # set 403b (B4, owner A1): the names, under the tapped count button
var _rune_side := -1

# the small silver plate (tip_plate.gd) · a tap anywhere else closes it, and still does what it does there
class RunePlate extends "res://scripts/ui/tip_plate.gd":
	var keep: Array = [] # the two count buttons: they switch the plate themselves
	func _input(e: InputEvent) -> void:
		if visible and e is InputEventMouseButton and e.pressed and not keep.any(func(b: Button) -> bool: return b.is_visible_in_tree() and b.get_global_rect().has_point(e.global_position)):
			visible = false
	# names only (the button above already says what they are): one row = the one-line message plate, more = even rows
	func names(list: Array) -> void:
		var rows: Array = []
		for nm in list: # as many names on a row as fit in ROW_W
			var longer: String = str(nm) if rows.is_empty() else str(rows[-1]) + ", " + str(nm)
			if not rows.is_empty() and F_BODY.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, FS).x <= ROW_W:
				rows[-1] = longer
			else:
				rows.append(str(nm))
		even(rows)
	const ROW_W := 250.0
var _msg_token := 0
var _live_at := 0
var last_runes: Array = []
var field: Control # set 205: the arena move fades it while the world draws the field
var top_hold: Control
var tray_hold: Control
var _margin: MarginContainer

# set 213 (A1): outer margin 8 → 16 sides / 12 top+bottom (= the prep screen) + the phone safe-area inset (theme.gd)
func _apply_safe() -> void:
	if _margin == null:
		return
	var e: Array = TH.safe_insets(get_viewport() if is_inside_tree() else null)
	_margin.add_theme_constant_override("margin_left", 16 + int(e[0]))
	_margin.add_theme_constant_override("margin_top", 12 + int(e[1]))
	_margin.add_theme_constant_override("margin_right", 16 + int(e[2]))
	_margin.add_theme_constant_override("margin_bottom", 12 + int(e[3]))

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_apply_safe()
var slot_runes := {} # "side:row:lane" → rune names worn there (for the live pane)

func setup(a: Control) -> void:
	app = a
	name = "Battle"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = m
	_apply_safe()
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	m.add_child(v)
	# top (set 325, sample s321eq11 / s297 r35u10 "p"): clock · pause · fast-forward at the top-right; no opponent title
	# (owner C1) and no timeline. The replay tag shows top-left only while watching a replay.
	var hud := HBoxContainer.new()
	hud.name = "Hud"
	hud.custom_minimum_size.y = 60
	hud.add_theme_constant_override("separation", 10)
	title = TH.label("", 13, "ink", "body_b") # kept for the result card / logs; not on the battle screen (owner C1)
	title.name = "Title"
	replay_tag = TH.label(TH.ui_text("watching_replay"), 13, "accent", "body_b")
	replay_tag.name = "ReplayTag"
	replay_tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hud.add_child(replay_tag)
	# set 414f (owner): the time has no plate, only the words, same size (16) · right edge fixed, as far from pause as pause is from play
	var cp := MarginContainer.new()
	cp.name = "ClockBox"
	cp.add_theme_constant_override("margin_right", CLOCK_GAP)
	cp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock = Label.new()
	clock.text = TH.ui_text("t_sec", {"t": "0.0"})
	clock.name = "Clock"
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clock.add_theme_font_override("font", TH.font("display_b"))
	clock.add_theme_font_size_override("font_size", 16)
	PB.text_look(clock, R8_INK)
	clock.add_theme_color_override("font_outline_color", Color("#16202a", 0.85)) # set 414g (owner T2): the dark edge of the pause icon (battle_icon.gd OUT)
	clock.add_theme_constant_override("outline_size", 4)
	cp.add_child(clock)
	var tv := VBoxContainer.new() # set 205: hud + rune row slide in from the top after the arena move
	tv.add_theme_constant_override("separation", 5)
	tv.add_child(hud)
	# rune counts of both sides (tap = the full list in the message line)
	var rr := HBoxContainer.new()
	rr.name = "RuneRow"
	rn_l = _rune_btn("RnL")
	rn_r = _rune_btn("RnR")
	rn_l.pressed.connect(func() -> void: _say_runes(0))
	rn_r.pressed.connect(func() -> void: _say_runes(1))
	rr.add_child(rn_l)
	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rr.add_child(sp2)
	rr.add_child(rn_r)
	tv.add_child(rr)
	top_hold = ARENA.hold(tv, "Top")
	v.add_child(top_hold)
	# the field
	var f := PanelContainer.new()
	f.name = "Field"
	f.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var fe := StyleBoxEmpty.new() # set 206: a window onto the 3D arena (app.stage), no box
	fe.content_margin_left = 10
	fe.content_margin_right = 10
	fe.content_margin_top = 6
	fe.content_margin_bottom = 6
	f.add_theme_stylebox_override("panel", fe)
	f.mouse_filter = Control.MOUSE_FILTER_PASS
	view = BV.new()
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view.custom_minimum_size = Vector2(0, 150)
	view.time_changed.connect(_on_time)
	view.log_line.connect(_on_log)
	view.ended.connect(func(_w: Variant, _t: float) -> void: _finished())
	f.add_child(view)
	field = f
	v.add_child(f)
	var dv := VBoxContainer.new() # set 205: the (empty) bottom tray still slides with the arena move
	_build_top(hud, cp)
	tray_hold = ARENA.hold(dv, "Tray")
	v.add_child(tray_hold)
	# 7d: live details of a tapped unit, floating over the half of the field the unit is NOT on
	view.unit_tapped.connect(_on_unit_tapped)
	flog = load("res://scripts/ui/fight_log.gd").new() # set 415g (owner K3): who hits whom, under the panels and the result card
	flog.view = view
	view.flog = flog
	add_child(flog)
	flog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	live = Live.new()
	live.close_pressed.connect(unpick)
	add_child(live)
	result_box = _build_result()
	add_child(result_box)
	result_box.visible = false
	rune_plate = RunePlate.new() # last child: its _input runs before the team cards take the tap
	rune_plate.name = "RunePlate"
	rune_plate.keep = [rn_l, rn_r]
	rune_plate.visible = false
	add_child(rune_plate)

# set 205 arena move: p = 0 in place … 1 gone (top up, dock down, past the screen edge)
func slide(p: float) -> void:
	ARENA.slide(top_hold, -p * (top_hold.size.y + 16.0))
	ARENA.slide(tray_hold, p * (tray_hold.size.y + 16.0))
	_away = p
	flog.modulate.a = 1.0 - p


var _team: Control = null # battle_team.gd: bars + badges under every unit, team panels, picked-unit details
func _process(_d: float) -> void:
	if _team == null:
		_team = load("res://scripts/ui/battle_team.gd").new()
		_team.name = "TeamPanel"
		add_child(_team)
		move_child(_team, live.get_index()) # under the live pane and the result card
		_team.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_team.view = view
	_team.stage = app.stage
	if view.team_board != _team: # s347 r8j B1: the near tap zones end at the team cards
		view.team_board = _team
		view.place_cells()
	_follow_pick()
	_place_cols()

# ---------- set 407: the tapped unit's details = the shop's panel (detail_panel.gd, fight mode): own right, foe left ----------
var fight_info := {} # {"team": your entries at the start (perm), "boss": {"boss", "k"} | null} (app._show_battle)
var flog: Control = null # set 415g: the fight log
var slot_foods := {} # "side:row:lane" -> [[food id, name]]
var _first := {}     # uid -> "side:row:lane" of the start (a summoned one has no foods)
var _fp: Control = null

# ---------- set 407m (owner A2 B1): the shop's tribe column, own side left, foe right (tribe_col.gd) ----------
var _cols := []            # [own, foe]
var tribe_n := [{}, {}] # [own, foe]: creatures of each tribe, foods in (app.show_result_of)
var _col_y := 136.0        # = the shop's column (read before the arena moves)
var _away := 0.0           # 0 in place … 1 past the screen edge (slide)

func make_cols() -> void: # set 416b: called while the game loads (app.gd), so that the first press does not wait for it
	for l in [PB.info_parts(), PB.still_parts(), PB.lock_parts(), ["fight_btn"]]: l.map(PB.source) # set 416c: the pictures the result card is made of
	if _cols.is_empty():
		for i in 2:
			var c: Button = load("res://scripts/ui/tribe_col.gd").new()
			c.setup(app.prep, i == 1)
			c.pick_tribe.connect(func(t: String) -> void: app.popups.open_fight_tribe(t, c.counts, c.steps))
			add_child(c)
			move_child(c, live.get_index()) # over the field, under the result card
			c.visible = false
			_cols.append(c)

func _tribe_cols() -> void:   # a new match
	make_cols()
	var on: Array = [{}, {}]
	for e in view.events:
		if e["k"] == "start":
			on = e["tribes"]
			break
	for i in 2:
		_cols[i].fill(tribe_n[i], on[i])
	_place_cols()

func _place_cols() -> void:   # the panel stands on a part of the column of its side: that column is off as long as it is open
	var fp := _panel()
	var side := -1
	if fp.visible and _team != null and view.units.has(_team.picked): side = int(view.units[_team.picked]["side"])
	var out: Array = []
	for i in _cols.size():
		var c: Button = _cols[i]
		c.visible = c._list.get_child_count() > 0 and side != 1 - i
		c.global_position = Vector2((get_viewport_rect().size.x - c.size.x + _away * 40.0) if i == 1 else -_away * 40.0, _col_y)
		if c.visible: out.append(c.area())
	if _team != null: _team.keep_out = out

func remember_panel() -> void:
	if app.prep.is_visible_in_tree() and app.prep.tribe_btn != null: _col_y = app.prep.tribe_btn.global_position.y
	_panel().remember()

func _panel() -> Control:
	if _fp == null:
		_fp = load("res://scripts/ui/detail_panel.gd").new()
		_fp.fight = true
		_fp.setup(app.prep)
		_fp.name = "FightPanel"
		add_child(_fp)
		move_child(_fp, live.get_index()) # over the marks, under the result card
	return _fp

func _boss_of(v: Dictionary) -> Variant: # {"boss", "k"} when this unit is the round's boss (the unit itself carries no mark)
	var b: Variant = fight_info.get("boss")
	return b if b is Dictionary and int(v["side"]) == 1 and b.get("boss") is Dictionary and str(b["boss"].get("id")) == str(v["id"]) else null

func _follow_pick() -> void:
	var fp := _panel()
	var uid: int = _team.picked
	if uid >= 0 and ((result_box.visible and not _card_unseen) or not view.units.has(uid)):
		_team.picked = -1
		uid = -1
	if uid < 0:
		if view.picked != null:
			view.set_picked(null) # else the next tap on the same unit would only clear this
		if fp.visible:
			fp.close()
	elif not fp.visible or fp.uid() != uid:
		var v: Dictionary = view.units[uid]
		var own: bool = int(v["side"]) == 0 and _first.has(uid)
		var perm := {}
		for e in (fight_info.get("team") if own and fight_info.get("team") is Array else []):
			if e is Dictionary and int(e.get("row", -1)) == int(v["row"]) and int(e.get("lane", -1)) == int(v["lane"]) and e.get("perm") is Dictionary:
				perm = e["perm"]
		fp.show_unit(v, view.cm[v["id"]], slot_foods.get(_first.get(uid, ""), []), perm, _boss_of(v), _team)
	if uid >= 0 and (view.picked == null or int(view.picked) != uid):
		view.set_picked(uid) # a tap on the body beside its slot: the ring goes to the unit of the panel
	var r: Rect2 = fp.get_global_rect() if fp.visible else Rect2()
	_team.block = r
	_team.set_hole(r if fp.modulate.a > 0.0 else Rect2())

func _cycle_speed() -> void:
	var i := SPEEDS.find(int(app.speed))
	speed_changed.emit(SPEEDS[(i + 1) % SPEEDS.size()])

# set 415j (owner B2): the foods of a side = the cloche alone, no plate, words or number (22 UI in a 33 x 25 tap area). Tap = the full list as before.
func _rune_btn(nm: String) -> Button:
	var b := Button.new()
	b.name = nm
	b.visible = false
	b.custom_minimum_size = Vector2(33.0, 25.0)
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var ic := TextureRect.new()
	ic.name = "Cloche"
	ic.texture = load("res://data/ui_shop/s347/rune.png")
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.size = Vector2(22.0, 22.0)
	ic.position = Vector2(5.0, 1.0)
	b.add_child(ic)
	b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	return b

# clock + pause + fast-forward (tap = next speed 1 → 2 → 4 → 8 → 16) as white icons, grouped at the top-right edge.
# No skip / auto-skip (owner set 325 B2: the sample has none; a match plays to its end, up to 16×).
func _build_top(hud: HBoxContainer, cp: Control) -> void:
	var sb := Button.new()
	sb.name = "SpeedCycle"
	sb.pressed.connect(_cycle_speed)
	speed_btns[0] = sb
	btn_stop = Button.new()
	btn_stop.name = "Stop"
	btn_stop.toggle_mode = true
	btn_stop.pressed.connect(_on_stop)
	var none := StyleBoxEmpty.new()
	for pair in [[btn_stop, "pause"], [sb, "ff"]]:
		var b: Button = pair[0]
		b.custom_minimum_size = Vector2(54, 54)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			b.add_theme_stylebox_override(st, none)
		var ic: Control = load("res://scripts/ui/battle_icon.gd").new()
		ic.kind = pair[1]
		ic.set("white", true)
		b.add_child(ic)
		_icons[pair[1]] = ic
	var grp := HBoxContainer.new()
	grp.name = "TopGroup"
	grp.add_theme_constant_override("separation", -14) # the buttons carry ~10 px empty sides around the icon
	btn_stop.modulate.a = 0.75 # s347 r8k: the icons as before; the time stays solid
	sb.modulate.a = 0.75
	for nd in [cp, btn_stop, sb]:
		grp.add_child(nd)
	var spc := Control.new()
	spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(spc)
	grp.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hud.add_child(grp)

var _icons := {}

# s347 r8k part 6 (r8b mock): result chips = lock-row plates (58 px @1600 = 31 UI) · shop icon 30 px = 16 UI at 18 px in ·
# words Mitr 26 px = 14 UI (gold words for the win bonus)
func _chip(icon: String, gold: bool, nm: String) -> Array:
	var p := PB.panel(PB.still_parts(), Vector4(9.6, 0, 10.7, 0)) # 339zzg: result chips, nothing to press
	p.name = nm
	p.custom_minimum_size.y = 31
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := TextureRect.new()
	ic.texture = load("res://data/ui_shop/%s.png" % icon)
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(16, 16)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var l := Label.new()
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", TH.font("display"))
	l.add_theme_font_size_override("font_size", 14)
	PB.text_look(l, R8_GOLD if gold else R8_INK)
	h.add_child(l)
	p.add_child(h)
	return [p, l]

func _plate_btn(nm: String, t: String, fn: Callable) -> Button:
	var b := PB.button(PB.lock_parts(), t, 14, TH.font("display"), R8_INK)
	b.name = nm
	var f: Font = TH.font("display")
	b.custom_minimum_size = Vector2(ceilf(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 26.0), 44)
	b.pressed.connect(fn)
	return b

# 7d: the full result card (web #result): small line (round · time) · big win / lose word · chips (hearts, wins, win-bonus gold)
# · messages · recap (top 3 damage dealers of your team + who took the most) · what comes next · replay / match details / next
# s347 r8k part 6 (owner B1, r8b mock): the card = the shop's m338_info panel (608 × 240 UI at least) on a darker dim ·
# replay + details on lock-row plates · next on the Fight plate · recap damage bars kept as they are (r8b)
func _build_result() -> Control:
	var box := Control.new()
	box.name = "Result"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color8(4, 8, 14, 110)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(cc)
	var p := PB.panel(PB.info_parts(), Vector4(20, 14, 14, 12), 46)
	p.name = "ResCard"
	p.custom_minimum_size = Vector2(608, 240)
	cc.add_child(p)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	p.add_child(vb)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(cols)
	# left: the outcome
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 300
	left.add_theme_constant_override("separation", 5)
	cols.add_child(left)
	res_sub = TH.label("", 13, "mute")
	res_sub.name = "ResSub"
	res_sub.add_theme_color_override("font_color", R8_MUTE)
	left.add_child(res_sub)
	res_title = TH.label("", 34, "ink", "display_b")
	res_title.name = "ResTitle"
	left.add_child(res_title)
	res_chips = HBoxContainer.new()
	res_chips.name = "ResChips"
	res_chips.add_theme_constant_override("separation", 6)
	var c1 := _chip("icon_heart", false, "ChipHearts")
	var c2 := _chip("icon_trophy", false, "ChipWins")
	var c3 := _chip("coin", true, "ChipGold")
	chip_hearts = c1[1]
	chip_wins = c2[1]
	chip_gold = c3[1]
	chip_gold_box = c3[0]
	for c in [c1[0], c2[0], c3[0]]:
		res_chips.add_child(c)
	left.add_child(res_chips)
	res_msgs = VBoxContainer.new()
	res_msgs.name = "ResMsgs"
	res_msgs.add_theme_constant_override("separation", 1)
	left.add_child(res_msgs)
	# right: recap
	recap = VBoxContainer.new()
	recap.name = "Recap"
	recap.custom_minimum_size.x = 250
	recap.add_theme_constant_override("separation", 4)
	cols.add_child(recap)
	var acts := HBoxContainer.new()
	acts.name = "ResActs"
	acts.alignment = BoxContainer.ALIGNMENT_END
	acts.add_theme_constant_override("separation", 7)
	btn_again = _plate_btn("ReplayThis", TH.ui_text("r_replay"), func() -> void: replay_pressed.emit())
	btn_again.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	acts.add_child(btn_again)
	btn_details = _plate_btn("ToMx", TH.ui_text("r_details"), func() -> void: details_pressed.emit())
	btn_details.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	acts.add_child(btn_details)
	# the next step on the Fight plate (282 × 92 px @1600 = 150 × 49 UI; fight_btn 70 px → 26 px @1600 = 13.9 UI)
	btn_next = PB.button(["fight_btn"], "", 15, TH.font("display_b"), R8_INK, PB.FIGHT_M, PB.FIGHT_CS)
	btn_next.name = "Next"
	btn_next.custom_minimum_size = Vector2(150, 49)
	btn_next.pressed.connect(func() -> void: next_pressed.emit())
	acts.add_child(btn_next)
	vb.add_child(acts)
	return box

# ---------- showing a match ----------
# res = simulate() result with events · charmap = characters (+ the boss card) · runes = [your compact list, enemy compact list]
func start(res: Dictionary, charmap: Dictionary, title_text: String, runes: Array, as_replay: bool) -> void:
	result_box.visible = false
	_card_seen()
	_card_todo = true
	_card_in = 4 # 416g: not in the first picture of the opening, that one has the most to do already
	rune_plate.visible = false
	unpick()
	if _team != null:
		_team.new_match()
	last_runes = runes
	replay_tag.visible = as_replay
	title.text = title_text
	tick_cur = title_text
	btn_stop.set_pressed_no_signal(false)
	clock.text = TH.ui_text("t_sec", {"t": "0.0"})
	view.speed = float(app.speed)
	flog.clear()
	view.load_result(res, charmap)
	flog.prepare()
	_first = {}
	for k in view.units:
		var u0: Dictionary = view.units[k]
		_first[int(k)] = "%d:%d:%d" % [u0["side"], u0["row"], u0["lane"]]
	_tribe_cols()
	_place_runes(runes)
	set_speed_ui(app.speed)
	view.play()

# "ดูรีเพลย์" on the result card: this match again right away (display only) with the same title and rune marks
func replay_again() -> void:
	start(view.result, view.cm, title.text, last_runes, true)

func set_speed_ui(v: int) -> void:
	view.speed = float(v)
	if _icons.has("ff"):
		_icons["ff"].speed = v

func _on_stop() -> void:
	if view.result == null or view.is_ended:
		btn_stop.set_pressed_no_signal(false)
		return
	if _icons.has("pause"):
		_icons["pause"].paused = view.playing
	if view.playing:
		view.pause()
		btn_stop.set_pressed_no_signal(true)
	else:
		btn_stop.set_pressed_no_signal(false)
		view.play()

func skip_now() -> void:
	btn_stop.set_pressed_no_signal(false)
	if view.result != null and not view.is_ended:
		view.skip()

# set 416c (speed, same look): the outcome is known when fight is pressed. The card is filled and laid out unseen as the fight opens and its plates
# are painted beside the game, else the picture in which the card comes stood still for half a second.
var _card_todo := false
var _card_in := 0
var _card_unseen := false

func _card_ahead() -> void:
	_card_todo = false
	var d: Variant = app.result_card()
	if d == null:
		return
	_fill_result(d)
	_card_unseen = true
	PB.unseen = result_box
	result_box.modulate.a = 0.0
	result_box.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	result_box.visible = true
	for i in 2: # the containers settle
		await get_tree().process_frame
	if _card_unseen:
		_card_seen()
	if app.replay_mode == null and bool(app.P.get("over", false)): # set 416e: the run ends with this fight
		app.end_ahead()

func _card_seen() -> void: # the card is as always again, hidden
	if not _card_unseen:
		return
	_card_unseen = false
	PB.unseen = null
	result_box.visible = false
	result_box.modulate.a = 1.0
	result_box.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED

func _on_time(ms: float) -> void:
	if view.playing and not view.is_ended:
		if _card_todo:
			_card_in -= 1
			if _card_in < 0: _card_ahead()
		else: PB.take_one()
	clock.text = TH.ui_text("t_sec", {"t": "%.1f" % (ms / 1000.0)})
	if live.visible and live.shown_ver != view.ver and (view.fast == false) and Time.get_ticks_msec() - _live_at >= 150:
		_show_live() # repaint ≤ ~7 times a second while the match plays

# ---------- live details of a tapped unit (web bPick / renderBInfo) ----------
func _on_unit_tapped(uid: int) -> void:
	if uid < 0:   # s299 r35z12: the same unit again keeps it picked; empty = back to the field
		unpick()
		return
	view.set_picked(uid)
	if _team != null:
		_team._pick(uid) # the details show in the team board (battle_team.gd)
	_show_live()

func unpick() -> void:
	if view.picked != null:
		view.set_picked(null)
	if _team != null:
		_team.picked = -1
	live.visible = false
	live.uid = null

# set 325 (sample s299 r35z11): the old live pane is off; the picked unit's details are drawn by battle_team.gd
func _show_live() -> void:
	live.visible = false

# the wrapped text height is only known after the containers were laid out at the new width (two frames)
func _on_log(line: String) -> void:
	tick_cur = line # the newest event line (no ticker on screen since set 325; kept for tests / logs)

func _finished() -> void:
	if live.visible:
		_show_live()
	btn_stop.set_pressed_no_signal(false)
	app.on_battle_finished()

# d = {title, win (0 you · 1 enemy · 2 draw), sub, chips: null | {hearts, wins, gold ("" = hidden)}, msgs: [text], next_text}
func show_result(d: Dictionary) -> void:
	unpick() # set 407: the panel closes, taps on the result card no longer reach the board
	rune_plate.visible = false
	_card_todo = false
	_card_seen()
	_fill_result(d)
	result_box.visible = true

func _fill_result(d: Dictionary) -> void:
	res_title.text = str(d["title"])
	res_title.add_theme_color_override("font_color", TH.c("bad" if int(d["win"]) == 1 else "ok"))
	res_title.add_theme_font_size_override("font_size", 34 if d.get("chips") != null else 24)
	res_sub.text = str(d["sub"])
	var ch: Variant = d.get("chips")
	res_chips.visible = ch is Dictionary
	if ch is Dictionary:
		chip_hearts.text = str(ch["hearts"])
		chip_wins.text = str(ch["wins"])
		chip_gold.text = str(ch["gold"])
		chip_gold_box.visible = str(ch["gold"]) != ""
	for c in res_msgs.get_children():
		res_msgs.remove_child(c)
		c.queue_free()
	for m in (d["msgs"] as Array).slice(0, 6):
		var l := TH.label("• " + str(m), 13, "ink")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 300
		res_msgs.add_child(l)
	res_msgs.visible = res_msgs.get_child_count() > 0
	_fill_recap(view.result)
	(btn_next.get_node("Text") as Label).text = str(d["next_text"])
	var nf: Font = TH.font("display_b")
	btn_next.custom_minimum_size.x = maxf(150.0, ceilf(nf.get_string_size(str(d["next_text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 40.0))
	btn_again.visible = view.result != null
	btn_details.visible = view.result != null

# web renderRecap(): facts only · your side · top 3 by damage dealt + the one who took the most damage
func _fill_recap(res: Variant) -> void:
	for c in recap.get_children():
		recap.remove_child(c)
		c.queue_free()
	var us: Array = []
	if res is Dictionary and res.get("units") is Array:
		us = (res["units"] as Array).filter(func(u): return int(u["side"]) == 0)
	var top := us.filter(func(u): return float(u["dealt"]) > 0.0)
	top.sort_custom(func(a, b): return float(a["dealt"]) > float(b["dealt"]))
	top = top.slice(0, 3)
	recap.visible = not top.is_empty()
	if top.is_empty():
		return
	recap.add_child(TH.label(TH.ui_text("recap_title"), 13, "mute", "body_b"))
	var mx := float(top[0]["dealt"])
	for u in top:
		var c: Variant = view.cm.get(u["id"])
		var row := HBoxContainer.new()
		row.name = "RecapRow"
		row.set_meta("tag", "RecapRow")
		row.add_theme_constant_override("separation", 6)
		var nm := TH.label(str(c["name"]) if c is Dictionary else str(u["id"]), 13, "ink")
		nm.custom_minimum_size.x = 96
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		row.add_child(nm)
		var bar := Bar.new()
		var tok: String = TH.TRIBE_SHAPE[c["tribe"]][1] if c is Dictionary and TH.TRIBE_SHAPE.has(c.get("tribe")) else "mute"
		bar.parts = [[1.0, TH.c(tok)]]
		bar.frac = maxf(0.04, float(u["dealt"]) / mx)
		bar.under = TH.c("soft")
		bar.custom_minimum_size = Vector2(70, 10)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(bar)
		var num := TH.label(fmt_n(float(u["dealt"])), 13, "ink", "mono")
		num.custom_minimum_size.x = 52
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(num)
		recap.add_child(row)
	var tank: Variant = null
	for u in us:
		if float(u["taken"]) > 0.0 and (tank == null or float(u["taken"]) > float(tank["taken"])):
			tank = u
	if tank != null:
		var tc: Variant = view.cm.get(tank["id"])
		var t := TH.label(TH.ui_text("recap_tank", {"n": str(tc["name"]) if tc is Dictionary else str(tank["id"])}) + fmt_n(float(tank["taken"])), 13, "mute")
		t.name = "RecapTank"
		recap.add_child(t)

# 1234567 → "1,234,567" (web toLocaleString('en-US') of a rounded number)
static func fmt_n(v: float) -> String:
	var s := str(int(roundf(absf(v))))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if v < -0.5 else "") + s + out

# a bar of coloured parts: frac = filled share of the width · parts = [[share of the filled part, colour]]
class Bar extends Control:
	var frac := 1.0
	var parts: Array = []
	var under := Color(0, 0, 0, 0)
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), under)
		var x := 0.0
		var w := size.x * clampf(frac, 0.0, 1.0)
		for p in parts:
			var pw := w * float(p[0])
			draw_rect(Rect2(x, 0, pw, size.y), p[1])
			x += pw

# ---------- rune strips ----------
func _place_runes(runes: Array) -> void:
	slot_runes = {}
	slot_foods = {}
	for i in 2:
		var d: Dictionary = runes[i] if i < runes.size() and runes[i] is Dictionary else {"team": [], "slot": {}}
		var team: Array = d["team"]
		rune_text[i] = TH.ui_text("b_runes_full", {"who": TH.ui_text("b_who_foe" if i == 1 else "b_who_you"), "list": " · ".join(PackedStringArray(team))}) if not team.is_empty() else ""
		rune_names[i] = team
		var b: Button = rn_r if i == 1 else rn_l
		b.visible = not team.is_empty()
		slot_foods.merge(d.get("ids", {}))
		for key in d["slot"]:
			slot_runes[key] = d["slot"][key]   # set 407 (owner): no violet mark on the field; the food button of the panel shows them

func _say_runes(i: int) -> void:
	if rune_plate.visible and _rune_side == i:
		rune_plate.visible = false
		return
	if rune_names[i].is_empty():
		return
	_rune_side = i
	rune_plate.names(rune_names[i])
	var r: Rect2 = ([rn_l, rn_r][i] as Button).get_global_rect()
	rune_plate.place(Vector2(r.position.x if i == 0 else r.end.x - rune_plate.size.x, r.end.y + 4.0))
	rune_plate.visible = true
