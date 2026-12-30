# Set 199 (plan-set196 7d): the run end screen (web #runEnd / renderRunEnd). Set 325 (sample s216 R1–R3 / s321eq11 9_runend,
# owner D1): a dark sheet on the left over the 3D arena (the last fight's teams stay on it) — outcome · 3 numbers (wins, losses,
# best streak) · the run's top unit · extra-match warning · copy code + "stats · replays" · player name; the main button sits
# bottom-right where Fight lives (extra matches when offered, else new run, the other choice above it). Stats, this run's
# replays and the run history on this device open as a second sheet on the right. No final-team cards (the team is on the arena).
extends Control

const TH := preload("res://scripts/ui/theme.gd")
const UV := preload("res://scripts/ui/unit_view.gd")
const SKIN := preload("res://scripts/ui/pop_skin.gd")
const SH := preload("res://scripts/shop.gd")
const SV := preload("res://scripts/save.gd")
const R := preload("res://scripts/rules.gd")
const RB := preload("res://scripts/runboss.gd")

signal new_run
signal extra
signal copy_code
signal watch(i: int)
signal rename # 7e: web .nameEdit on the run end screen

var app: Control
var title: Label
var summary: Label
var extra_hint: Label
var btn_extra: Button
var btn_new: Button
var btn_code: Button
var btn_more: Button
var stat_row: HBoxContainer
var mvp_row: HBoxContainer
var team_row: HBoxContainer
var details: ScrollContainer
var details_plate: PanelContainer # the plate keeps its margins while the list scrolls
var sheet: PanelContainer
var stats_box: VBoxContainer
var hist_box: VBoxContainer
var rep_box: VBoxContainer
var code_msg: Label
var player: Label

static func _n(x: Variant) -> String:
	var f := float(x)
	return str(int(f)) if f == floorf(f) else str(f)

func _h3(t: String) -> Label:
	return TH.label(t, 15, "ink", "display_b")

static func _k(x: Variant) -> String: # 18234 -> "18,234"
	var t := str(int(float(x)))
	var o := ""
	while t.length() > 3:
		o = "," + t.right(3) + o
		t = t.left(t.length() - 3)
	return t + o

func _wrap(t: String, col: String = "ink") -> Label:
	var l := TH.label(t, 13, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

# 339zzg: both sheets = the painted plate of the match result card
func _sheet(c: Control) -> void:
	SKIN.no_box(c, 24, 20, ["panel"])
	SKIN.PB.skin(c, SKIN.PB.info_parts(), 46)

func setup(a: Control) -> void:
	TH.as_dark(_build.bind(a))

func render() -> void:
	TH.as_dark(_render)

func _build(a: Control) -> void:
	theme = TH.build()
	app = a
	name = "RunEnd"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet = PanelContainer.new()
	sheet.name = "EndSheet"
	sheet.anchor_right = 0.44
	sheet.anchor_bottom = 1.0
	sheet.offset_left = 20
	sheet.offset_top = 20
	sheet.offset_bottom = -20
	_sheet(sheet)
	add_child(sheet)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 7)
	sheet.add_child(left)
	title = TH.label("", 26, "ok", "display_b")
	title.name = "EndTitle"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(title)
	summary = _wrap("", "mute")
	summary.name = "EndSummary"
	left.add_child(summary)
	stat_row = HBoxContainer.new() # 3 numbers, each with its word
	stat_row.name = "EndNums"
	stat_row.add_theme_constant_override("separation", 6)
	left.add_child(stat_row)
	mvp_row = HBoxContainer.new() # the run's top damage dealer
	mvp_row.name = "EndMvp"
	mvp_row.add_theme_constant_override("separation", 8)
	left.add_child(mvp_row)
	team_row = HBoxContainer.new() # the team that finished the run
	team_row.name = "EndTeam"
	team_row.add_theme_constant_override("separation", 6)
	left.add_child(team_row)
	extra_hint = _wrap("", "mute")
	extra_hint.name = "EndExtraHint"
	left.add_child(extra_hint)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(sp)
	var small := HBoxContainer.new()
	small.add_theme_constant_override("separation", 6)
	btn_code = Button.new()
	btn_code.name = "EndCode"
	btn_code.text = TH.ui_text("code_copy")
	btn_code.pressed.connect(func() -> void: copy_code.emit())
	small.add_child(btn_code)
	btn_more = Button.new()
	btn_more.name = "EndMore"
	btn_more.text = TH.ui_text("g_end_more")
	btn_more.pressed.connect(func() -> void: show_details(not details.visible))
	small.add_child(btn_more)
	left.add_child(small)
	code_msg = _wrap(TH.ui_text("end_code_hint"), "mute")
	code_msg.name = "EndCodeMsg"
	code_msg.visible = false # shows after a copy (say_code)
	left.add_child(code_msg)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 8)
	player = TH.label("", 13, "mute")
	player.name = "EndPlayer"
	player.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prow.add_child(player)
	var rn := Button.new()
	rn.name = "EndRename"
	rn.text = TH.ui_text("rename")
	rn.pressed.connect(func() -> void: rename.emit())
	prow.add_child(rn)
	left.add_child(prow)
	SKIN.buttons(sheet)
	# bottom-right: the main plate (play on) with the other choice above it
	var acts := VBoxContainer.new()
	acts.name = "EndActs"
	acts.anchor_left = 1.0
	acts.anchor_right = 1.0
	acts.anchor_top = 1.0
	acts.anchor_bottom = 1.0
	acts.offset_left = -236
	acts.offset_right = -20
	acts.offset_top = -120
	acts.offset_bottom = -20
	acts.alignment = BoxContainer.ALIGNMENT_END
	acts.add_theme_constant_override("separation", 8)
	add_child(acts)
	btn_new = Button.new()
	btn_new.name = "EndNew"
	btn_new.text = TH.ui_text("end_new")
	btn_new.pressed.connect(func() -> void: new_run.emit())
	acts.add_child(btn_new)
	btn_extra = Button.new()
	btn_extra.name = "EndExtra"
	btn_extra.text = TH.ui_text("end_extra")
	SKIN.main_btn(btn_extra)
	btn_extra.pressed.connect(func() -> void: extra.emit())
	acts.add_child(btn_extra)
	# details sheet (stats · replays · history), opened by EndMore, over the right half
	details = ScrollContainer.new()
	details.name = "Scroll"
	details.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	SKIN.scrollbar(details)
	details.visible = false
	details_plate = PanelContainer.new()
	details_plate.name = "DetailsPlate"
	details_plate.anchor_left = 0.46
	details_plate.anchor_right = 1.0
	details_plate.anchor_bottom = 1.0
	details_plate.offset_top = 20
	details_plate.offset_right = -20
	details_plate.offset_bottom = -136
	details_plate.visible = false
	_sheet(details_plate)
	details_plate.add_child(details)
	add_child(details_plate)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 5)
	details.add_child(right)
	right.add_child(_h3(TH.ui_text("end_stats")))
	stats_box = VBoxContainer.new()
	stats_box.name = "EndStats"
	right.add_child(stats_box)
	var rt := _h3(TH.ui_text("rep_title", {"n": "0"}))
	rt.name = "EndRepTitle"
	right.add_child(rt)
	rep_box = VBoxContainer.new()
	rep_box.name = "EndReplays"
	rep_box.add_theme_constant_override("separation", 3)
	right.add_child(rep_box)
	right.add_child(_h3(TH.ui_text("end_hist")))
	hist_box = VBoxContainer.new()
	hist_box.name = "EndHistory"
	hist_box.add_theme_constant_override("separation", 2)
	right.add_child(hist_box)

func show_details(on: bool) -> void:
	details.visible = on
	details_plate.visible = on
	btn_more.text = TH.ui_text("g_end_less" if on else "g_end_more")

func _tile(num: String, lab: String, col: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", TH.clear_box(8, 4))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	var n := TH.label(num, 26, col, "display_b")
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var l := TH.label(lab, 13, "mute")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	p.add_child(v)
	return p

func _clear(b: Node) -> void:
	for c in b.get_children():
		b.remove_child(c)
		c.queue_free()

func _name_of(id: Variant) -> String:
	var c: Variant = app.cm.get(id)
	return str(c["name"]) if c is Dictionary else str(id) # 339zzg: no ids on screen (353d C1)

func _render() -> void:
	var P: Dictionary = app.P
	var S: Dictionary = R.RULES()["shop"]
	var last := float(R.js_i32(RB.RUN_STAGE()["settings"].get("lastStage")))
	var won := float(P["wins"]) >= float(S["winsToFinish"])
	var is_extra := SH._truthy(P.get("extra"))
	var can_extra := won and not is_extra and float(P["hearts"]) > 0.0 and float(P["round"]) < last
	var all_rounds := float(P["hearts"]) > 0.0 and float(P["round"]) >= last
	title.text = TH.ui_text("end_all", {"n": _n(P["round"])}) if all_rounds else TH.ui_text("end_extra_done", {"n": _n(P["wins"])}) if is_extra \
		else TH.ui_text("g_end_won", {"n": _n(S["winsToFinish"])}) if won else TH.ui_text("g_end_lost")
	title.add_theme_color_override("font_color", TH.c("ok" if won or all_rounds else "bad"))
	if bool(app.get("gave_up")): # s347 r4 SAMPLE (owner E1): ended by giving up
		title.text = TH.ui_text("g_end_gaveup")
		title.add_theme_color_override("font_color", TH.c("bad"))
	summary.text = TH.ui_text("g_end_sum", {"w": _n(P["wins"]), "n": _n(S["winsToFinish"]), "h": _n(P["hearts"]), "m": _n(S["hearts"]), "r": _n(P["round"])}) \
		+ (TH.ui_text("r_dummy", {"n": _n(app.dummy_dmg)}) if app.dummy_dmg > 0.0 else "")
	btn_extra.visible = can_extra
	player.text = TH.ui_text("player", {"n": app.player_name if app.player_name != "" else TH.ui_text("no_name")})
	extra_hint.visible = can_extra
	extra_hint.text = TH.ui_text("g_end_extra_warn", {"p": _n(float(R.js_i32(RB.RUN_STAGE()["settings"].get("foeExtraPct")))), "l": _n(last)})
	# one main plate: extra matches first when offered, else a new run (the extra button hides, new run takes the plate)
	if can_extra:
		SKIN.un_skin(btn_new)
		btn_new.custom_minimum_size.y = 0
		SKIN.buttons(btn_new.get_parent())
	else:
		SKIN.main_btn(btn_new)
	code_msg.text = TH.ui_text("end_code_hint")
	code_msg.add_theme_color_override("font_color", TH.c("mute"))
	code_msg.visible = false
	show_details(false)
	var st: Dictionary = app.stats
	_clear(stat_row)
	stat_row.add_child(_tile(_n(st["w"]), TH.ui_text("g_end_n_w"), "ok"))
	stat_row.add_child(_tile(_n(st["l"]), TH.ui_text("g_end_n_l"), "bad"))
	stat_row.add_child(_tile(_n(st["best"]), TH.ui_text("g_end_n_best"), "ink"))
	var ranked: Array = (st["dmg"] as Dictionary).keys()
	ranked.sort_custom(func(a, b): return float(st["dmg"][a]) > float(st["dmg"][b]))
	_clear(mvp_row)
	mvp_row.visible = not ranked.is_empty()
	if not ranked.is_empty():
		var c: Variant = app.cm.get(ranked[0])
		if c is Dictionary:
			var mon := UV.make(c, 1, 56)
			mon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			mvp_row.add_child(mon)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -2)
		v.add_child(TH.label(TH.ui_text("g_end_mvp"), 13, "mute"))
		v.add_child(TH.label(TH.ui_text("g_end_mvp_v", {"n": str(c["name"]) if c is Dictionary else str(ranked[0]), "v": _k(st["dmg"][ranked[0]])}), 15, "ink", "body_b"))
		mvp_row.add_child(v)
	_clear(team_row)
	for row in P["board"]:
		for u in row:
			var tc: Variant = app.cm.get(u["id"]) if u is Dictionary else null
			if tc is Dictionary:
				team_row.add_child(UV.make(tc, int(u["level"]), 40, false))
	# run stats
	_clear(stats_box)
	var avg := float(st["timeMs"]) / float(st["matches"]) / 1000.0 if float(st["matches"]) > 0.0 else 0.0
	var lines := [TH.ui_text("end_st1", {"m": _n(st["matches"]), "w": _n(st["w"]), "d": _n(st["d"]), "l": _n(st["l"])}),
		TH.ui_text("end_st2", {"b": _n(st["best"]), "a": "%.1f" % avg})]
	if ranked.is_empty():
		lines.append(TH.ui_text("end_nodmg"))
	else:
		lines.append(TH.ui_text("end_top", {"n": _name_of(ranked[0]), "v": _n(st["dmg"][ranked[0]])}))
		for i in range(1, mini(3, ranked.size())):
			lines.append(TH.ui_text("end_rank", {"i": str(i + 1), "n": _name_of(ranked[i]), "v": _n(st["dmg"][ranked[i]])}))
	for t in lines:
		stats_box.add_child(_wrap("• " + t))
	# replays of this run
	(details.find_child("EndRepTitle", true, false) as Label).text = TH.ui_text("rep_title", {"n": str(app.replays.size())})
	_clear(rep_box)
	if app.replays.is_empty():
		rep_box.add_child(TH.label(TH.ui_text("rep_none"), 13, "mute"))
	for i in app.replays.size():
		var x: Dictionary = app.replays[i]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var res := TH.ui_text("res_w" if R.js_seq(x["w"], 0.0) else "res_l" if R.js_seq(x["w"], 1.0) else "res_d")
		var l := TH.label(TH.ui_text("rep_row", {"r": _n(x["r"]), "res": res, "t": "%.1f" % (float(x["t"]) / 1000.0)}), 13, "ink")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var b := Button.new()
		b.name = "EndWatch%d" % i
		b.text = TH.ui_text("rep_watch")
		b.pressed.connect(func() -> void: watch.emit(i))
		h.add_child(b)
		rep_box.add_child(h)
	SKIN.buttons(rep_box)
	# history on this device
	_clear(hist_box)
	var hist: Array = SV.read_history(SV.load_text(app.history_file))
	if hist.is_empty():
		hist_box.add_child(TH.label(TH.ui_text("end_hist_none"), 13, "mute"))
	for hh in hist:
		var d := Time.get_datetime_dict_from_unix_time(int(float(hh["at"]) / 1000.0) + Time.get_time_zone_from_system()["bias"] * 60)
		var tm := []
		for u in hh["team"]:
			tm.append("%s ★%s" % [_name_of(u["id"]), _n(u["level"])])
		var line := TH.ui_text("end_hrow", {"d": "%d/%d/%d" % [d["day"], d["month"], d["year"] + 543], "res": TH.ui_text("end_h_gaveup" if bool(hh.get("gu", false)) else "end_h_won" if bool(hh["won"]) else "end_h_lost"), # s347 r4: + gave up
			"w": _n(hh["wins"]), "r": _n(hh["rounds"]), "t": ", ".join(PackedStringArray(tm)) if not tm.is_empty() else "-"})
		if hh.get("top") != null:
			line += TH.ui_text("end_htop", {"n": _name_of(hh["top"])})
		hist_box.add_child(_wrap(line))

func say_code(t: String, err: bool = false) -> void:
	code_msg.visible = true
	code_msg.text = t
	code_msg.add_theme_color_override("font_color", TH.as_dark(func() -> Color: return TH.c("bad" if err else "ok"))) # set 417: dark plate in both themes
