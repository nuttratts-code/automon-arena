# Set 198 (plan-set196 7c): the battle picture = web BattleView (src/game/view.js). It only PLAYS the event list that simulate()
# already produced (the result is decided before it starts) — it never computes a rule. Two sides of 3×2 cells, one unit card per
# cell (picture · name · HP + armor bar · numbers · chips), floating damage / heal numbers, ticker lines, speed 1–16, stop, skip.
# Boss units may stand on several cells (cells[]): the card sits on the first, the others get a name tag.
# Tests drive it without a running tree through advance(ms).
extends Control

const TH := preload("res://scripts/ui/theme.gd")
const UV := preload("res://scripts/ui/unit_view.gd")
const R := preload("res://scripts/rules.gd")
const FIELD_2D_OFF := true # set 325 (sample s217/s286): no 2D HP box / numbers / chips / damage numbers on the field — battle_team.gd draws the unit bars + badges

signal time_changed(ms: float)
signal log_line(text: String)
signal ended(winner: Variant, time_ms: float)
signal unit_tapped(uid: int)

const WHY_CLASS := {"reflect": "n-hit", "hit": "n-hit", "counter": "n-hit", "shock": "n-shock", "burn": "n-burn", "storm": "n-storm", "armorBreak": "n-hit", "downSkill": "n-hit"}

var cm: Dictionary = {}
var result: Variant = null
var events: Array = []
var idx := 0
var clock := 0.0
var speed := 1.0
var playing := false
var is_ended := false
var fast := false
var units := {} # uid → unit record (see _add_unit)
var cells := {} # "side:row:lane" → Control
var ver := 0 # bumps on every applied event (the live info panel repaints on change)
var picked: Variant = null
var log: Array = [] # every ticker line so far: {t, text, ids: [uid]}

const AFX := preload("res://scripts/ui/attack_fx.gd") # set 411 sample
const AFX_KIND := {"สายฟ้า": "bolt", "เพลิงเผา": "fire"} # main tribe → attack effect
var afx: Node3D = null
const NUM := preload("res://scripts/ui/dmg_num.gd") # set 411b sample: damage numbers on the hit creature
var nums: Control = null
var _fx_j := 0 # set 411zzb: the same for lightning form 3, which starts earlier (AFX.LEAD3)
var _fx_done := {} # events whose strike has started that way
var _fx_i := 0 # next event the attack effects look at (a little ahead of idx)
var stage: Node3D = null # set 206: app.stage (the 3D arena) — null in bare tests
var _skill_tok := {}

func _init() -> void:
	name = "BattleView"
	mouse_filter = Control.MOUSE_FILTER_PASS

# ---------- load ----------
func load_result(res: Dictionary, charmap: Dictionary) -> void:
	for ch in get_children():
		remove_child(ch) # set 403b (B7): queue_free alone keeps the name "Arena" taken → the new node got another name, place_cells found none
		ch.queue_free()
	cm = charmap
	result = res
	events = res["events"]
	idx = 0
	_climbed = {}
	clock = 0.0
	_fx_i = 0
	_fx_j = 0
	_fx_done = {}
	if nums != null:
		nums.clear()
	if afx != null and is_instance_valid(afx):
		afx.clear()
	is_ended = false
	playing = false
	fast = false
	ver = 0
	log = []
	picked = null
	units = {}
	cells = {}
	_skill_tok = {}
	# set 206: the cells sit on the 3D arena's projected slot rects (place_cells); the units are sprites there (group "battle")
	var row := Control.new()
	row.name = "Arena"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(row)
	if stage != null:
		stage.set_units("battle", [])
		for s0 in 2:
			for r0 in 3:
				for l0 in 2:
					stage.tint(s0, r0, l0, null)
	for s in 2:
		for lane in 2: # far line first: the near line draws (and takes taps) on top where they overlap
			for c in 3:
				var rw := 2 - c if s == 0 else c
				var cell := PanelContainer.new()
				cell.name = "C%d_%d_%d" % [s, rw, lane]
				cell.custom_minimum_size = Vector2.ZERO
				cell.clip_contents = true
				cell.mouse_filter = Control.MOUSE_FILTER_STOP
				_cell_style(cell, false, false)
				var key := "%d:%d:%d" % [s, rw, lane]
				cell.gui_input.connect(_on_cell_input.bind(key))
				row.add_child(cell)
				cells[key] = cell
	place_cells()
	var start: Variant = null
	for e in events:
		if e["k"] == "start":
			start = e
			break
	if start != null:
		for u in start["units"]:
			_add_unit(u)
	time_changed.emit(0.0)

const SKILL_RING := Color("#8f97a3") # 411zu: ring under a creature that uses its skill; was cyan = read as a shield
func _cell_style(cell: PanelContainer, filled: bool, skilling: bool, is_picked: bool = false) -> void:
	var bg := TH.c("panel") if filled else Color(0, 0, 0, 0)
	var line := TH.c("line") if filled else TH.c("arena-line")
	var bw := 1 if filled else 2
	if skilling:
		bg = TH.c("n-skill").lerp(TH.c("panel"), 0.9)
		line = TH.c("n-skill")
		bw = 2
	if is_picked:
		line = TH.c("sel")
		bw = 3
	# set 206: no box on the arena; a skill / picked unit lights its tile's rune rim and gets a thin frame
	var lit := skilling or is_picked
	var st := TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, 3, 3) # s286r35c: the 2D cell frame floated off the units on the v47 camera
	st.draw_center = false
	cell.add_theme_stylebox_override("panel", st)
	if stage != null:
		var kp := str(cell.name).substr(1).split("_")
		if kp.size() == 3:
			if skilling and not is_picked: line = SKILL_RING
			stage.tint(int(kp[0]), int(kp[1]), int(kp[2]), line if lit else null)

# ---------- units ----------
func _char_of(u: Dictionary) -> Dictionary:
	var c: Variant = cm.get(u["id"])
	return c if c is Dictionary else {"id": u["id"], "name": str(u.get("name", u["id"])), "tribe": ""}

func _add_unit(u: Dictionary) -> Dictionary:
	var c := _char_of(u)
	var cell: Control = cells.get("%d:%d:%d" % [int(u["side"]), int(u["row"]), int(u["lane"])])
	var v := {"uid": int(u["uid"]), "side": int(u["side"]), "id": u["id"], "name": str(u.get("name", c["name"])), "level": int(R.js_or0(u.get("level"))), "row": int(u["row"]), "lane": int(u["lane"]),
		"hp": float(u["hp"]), "maxHp": float(u["maxHp"]), "armor": float(u.get("armor", 0.0)), "burn": 0.0, "shock": 0.0, "bars": int(R.js_or0(u.get("bars"))), "barHp": float(R.js_or0(u.get("barHp"))),
		"stat": null, "procs": {}, "down": false, "cells": null, "boss": u.get("boss") == true}
	var m0: Variant = c["multi"][maxi(0, v["level"] - 1)] if c.get("multi") is Array and v["level"] >= 1 and v["level"] - 1 < (c["multi"] as Array).size() else 1
	v["multi"] = float(m0) if R.is_int(m0) else 1.0
	if cell == null:
		units[v["uid"]] = v
		return v
	var card := VBoxContainer.new()
	card.name = "Unit"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_theme_constant_override("separation", 1)
	var shape := Control.new() # set 206: the picture is the unit's sprite on the 3D tile above this spot
	shape.name = "Mon"
	shape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shape.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(shape)
	card.alignment = BoxContainer.ALIGNMENT_END
	var hp_bar := HpBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 9)
	hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_child(hp_bar)
	var nums := TH.label("", 13, "ink")
	nums.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nums.clip_text = true
	nums.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nums.add_theme_stylebox_override("normal", TH.box(Color(TH.c("panel"), 0.82), Color(0, 0, 0, 0), 5, 0, 3, 0))
	card.add_child(nums)
	var chips := TH.label("", 13, "n-burn")
	chips.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chips.clip_text = true
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_theme_stylebox_override("normal", TH.box(Color(TH.c("panel"), 0.82), Color(0, 0, 0, 0), 5, 0, 3, 0))
	card.add_child(chips)
	cell.add_child(card)
	card.visible = not FIELD_2D_OFF
	_cell_style(cell, true, false, picked != null and int(picked) == v["uid"])
	v["card"] = card
	v["cell"] = cell
	v["bar"] = hp_bar
	v["nums"] = nums
	v["chips"] = chips
	units[v["uid"]] = v
	if u.get("cells") is Array:
		_place_cells(v, u["cells"])
	_stage_add(v)
	_paint(v)
	return v

# set 206: the unit's sprite on the arena · a boss on several cells stands in the middle of them, bigger
func _stage_add(v: Dictionary) -> void:
	if stage == null:
		return
	var u := {"id": v["uid"], "side": v["side"], "row": v["row"], "lane": v["lane"], "c": _char_of(v), "form_level": int(v["level"])} # set 393: 3 stars = the form-3 picture
	var cl: Variant = v.get("cells")
	if cl is Array and (cl as Array).size() > 1:
		var at := Vector3.ZERO
		for i in cl:
			at += stage.slot_pos(int(v["side"]), int(i) >> 1, int(i) & 1)
		u["at"] = at / float((cl as Array).size())
		u["big"] = true
	elif v.get("boss", false):
		u["big"] = true
	stage.add_unit("battle", u)
	stage.set_down("battle", v["uid"], v["down"])

# set 206: every cell on its projected slot rect (the camera moved or the field resized)
# s347 r8j SAMPLE (owner A1 E1 B1 F1, 11 Dec): every cell = one zone of a full grid per side (the shop r7b method,
# prep._board_zones) — no overlap, no holes. Was the plain slot_rect box: far boxes' bottom corners lay under the near boxes.
var team_board: Control = null # battle_team.gd (set by battle.gd): the near zones end at its team cards' top (B1)
const R8J_BAR := -3.0 + 6.0 # battle_team._feet_bars: bar top = shadow front edge - HP_H 3 (set 407), bar height HP_H 3 + 3
func place_cells() -> void:
	if stage == null or not has_node("Arena"):
		return
	var o: Vector2 = get_node("Arena").get_global_rect().position
	var g := battle_zones()
	for key in cells:
		var kp: PackedStringArray = str(key).split(":")
		var old: Rect2 = stage.slot_rect(int(kp[0]), int(kp[1]), int(kp[2]))
		var r: Rect2 = g.get(key, old)
		var cell: Control = cells[key]
		cell.position = r.position - o
		cell.size = r.size
		cell.clip_contents = not FIELD_2D_OFF # r8j F1: the rune mark keeps its old spot, outside the zone
		for ch in cell.get_children(): # r8j F1 (owner): the slot rune mark stays where it was (old box top-left) for now
			if ch.name == "RuneMark":
				(ch as Control).position = old.position - r.position

# s347 r8j: the battle tap grid, canvas px (same space as slot_rect). Feet = slot_pos on screen. In a line: borders halfway
# between neighbouring feet, the outer zones half a gap past the end feet. Line border = just under the far line's bars
# (+ 2), then moved down by 20 % of the near zone's height (owner A1 E1: the far line takes the near zone's top 20 %).
# Far zone = one line step tall above the first border · near zone = to half a step under the near feet, ending at the team cards (B1).
func battle_zones() -> Dictionary:
	var out := {}
	if stage == null:
		return out
	var ST3D: Script = stage.get_script()
	for s in 2:
		var f := {}
		for lane in 2:
			for row in 3:
				f[Vector2i(row, lane)] = stage.on_screen(ST3D.slot_pos(s, row, lane))
		var step: float = f[Vector2i(0, 1)].y - f[Vector2i(0, 0)].y
		var cut0: float = stage.on_screen(ST3D.slot_pos(s, 0, 0) + Vector3(0, ST3D._shadow_lift, 0.40)).y + R8J_BAR + 2.0 # = the bar's shadow front edge
		var y_end: float = f[Vector2i(0, 1)].y + step / 2.0
		if team_board != null and is_instance_valid(team_board) and team_board.is_visible_in_tree() and team_board.has_method("cards_top"):
			y_end = minf(y_end, team_board.cards_top())
		var cut: float = cut0 + (y_end - cut0) * 0.2
		for lane in 2:
			var rows := [2, 1, 0] if s == 0 else [0, 1, 2] # left → right on screen
			var xs := []
			for row in rows:
				xs.append(f[Vector2i(row, lane)].x)
			var gap: float = (xs[2] - xs[0]) / 2.0
			var y0: float = cut0 - step if lane == 0 else cut
			var y1: float = cut if lane == 0 else y_end
			for i in 3:
				var x0: float = (xs[i] - gap / 2.0) if i == 0 else (xs[i - 1] + xs[i]) / 2.0
				var x1: float = (xs[i] + gap / 2.0) if i == 2 else (xs[i] + xs[i + 1]) / 2.0
				out["%d:%d:%d" % [s, rows[i], lane]] = Rect2(x0, y0, x1 - x0, y1 - y0)
	return out

# a boss standing on several cells: the card on the first (407z, owner E1: no name labels on the others)
func _place_cells(v: Dictionary, cl: Array) -> void:
	v["cells"] = cl.duplicate()
	var at := func(i: int) -> Variant: return cells.get("%d:%d:%d" % [v["side"], i >> 1, i & 1])
	var first: Variant = at.call(int(cl[0]))
	if first != null and first != v.get("cell") and v.has("card"):
		var old: Control = v["cell"]
		old.remove_child(v["card"])
		first.add_child(v["card"])
		_cell_style(old, false, false)
		_cell_style(first, true, false)
		v["cell"] = first
		v["row"] = int(cl[0]) >> 1
		v["lane"] = int(cl[0]) & 1
	for i in cl.slice(1):
		var c: Variant = at.call(int(i))
		if c == null:
			continue
		_cell_style(c, true, false)

static func bar_color(k: int) -> Color:
	if k == 1:
		return TH.c("hp")
	var h := fmod(float(k - 1) * 137.5, 360.0) / 360.0
	return Color.from_hsv(h, 0.7 if k % 2 == 1 else 0.6, 0.82 if k % 3 != 0 else 0.66)

static func fmt(x: float) -> String:
	return R.js_num(x)

func _paint(v: Dictionary) -> void:
	if not v.has("bar"):
		return
	var hp := maxf(0.0, v["hp"])
	var bar: Control = v["bar"]
	bar.armor_frac = minf(1.0, v["armor"] / maxf(1.0, v["maxHp"]))
	bar.down = v["down"]
	if v["bars"] > 1 and v["barHp"] > 0.0: # a boss with several bars: the bar shows the current one, a colour per bar
		var k := maxi(1, mini(v["bars"], int(ceil(hp / v["barHp"]))))
		bar.frac = clampf((hp - float(k - 1) * v["barHp"]) / v["barHp"], 0.0, 1.0) if hp > 0.0 else 0.0
		bar.fill = bar_color(k)
		bar.under = bar_color(k - 1) if k > 1 else TH.c("hp-bg")
	else:
		bar.frac = clampf(hp / maxf(1.0, v["maxHp"]), 0.0, 1.0)
		bar.fill = TH.c("hp")
		bar.under = TH.c("hp-bg")
	bar.queue_redraw()
	var t := "%s/%s" % [fmt(hp), fmt(v["maxHp"])]
	if v["armor"] > 0.0:
		t += " +%s" % fmt(v["armor"])
	if v["bars"] > 1:
		t += " " + TH.ui_text("bar_n", {"k": str(maxi(1, mini(v["bars"], int(ceil(hp / v["barHp"]))))) if hp > 0.0 else "0", "n": str(v["bars"])})
	v["nums"].text = t
	var ch := []
	if v["multi"] > 1.0:
		ch.append("×" + fmt(v["multi"]))
	if v["burn"] > 0.0:
		ch.append(TH.ui_text("burn_n", {"n": fmt(v["burn"])}))
	if v["shock"] > 0.0:
		ch.append(TH.ui_text("shock_n", {"n": fmt(v["shock"])}))
	v["chips"].text = " ".join(PackedStringArray(ch))
	v["chips"].visible = v["chips"].text != ""
	v["card"].modulate = Color(1, 1, 1, 0.35) if v["down"] else Color.WHITE
	if stage != null:
		stage.set_down("battle", v["uid"], v["down"])

# ---------- floats ----------
func _float(v: Dictionary, text: String, cls: String) -> void:
	if FIELD_2D_OFF:
		return
	if fast or not v.has("cell"):
		return
	var cell: Control = v["cell"]
	var olds := cell.get_children().filter(func(n): return n.name.begins_with("Float"))
	if olds.size() >= 3: # fast speeds: at most 3 numbers per cell, they vanish quicker
		olds[0].queue_free()
	var l := TH.label(text, 14, cls, "display")
	l.name = "Float"
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.top_level = false
	l.set_anchors_preset(Control.PRESET_CENTER_TOP)
	l.position = Vector2(0, 8)
	l.add_theme_color_override("font_outline_color", TH.c("panel"))
	l.add_theme_constant_override("outline_size", 4)
	cell.add_child(l)
	if not is_inside_tree():
		l.queue_free()
		return
	var dur := 0.9 / minf(speed, 4.0 if speed >= 8.0 else 2.0)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", -18.0, dur)
	tw.tween_property(l, "modulate:a", 0.0, dur)
	tw.chain().tween_callback(l.queue_free)

func _tag_proc(v: Dictionary) -> void: # a skill fired: the cell glows for a moment (web .skilling)
	if fast or not v.has("cell") or not is_inside_tree():
		return
	var cell: PanelContainer = v["cell"]
	var tok := int(_skill_tok.get(v["uid"], 0)) + 1
	_skill_tok[v["uid"]] = tok
	_cell_style(cell, true, true, picked != null and int(picked) == v["uid"])
	if stage != null:
		stage.flash("battle", v["uid"])
	await get_tree().create_timer(1.4 / minf(speed, 4.0)).timeout
	if is_instance_valid(cell) and int(_skill_tok.get(v["uid"], 0)) == tok:
		_cell_style(cell, true, false, picked != null and int(picked) == v["uid"])

# ---------- one event ----------
func _nm(uid: Variant) -> String:
	var v: Variant = units.get(int(uid)) if uid != null else null
	if v == null:
		return "?"
	var c := _char_of(v)
	return (TH.ui_text("side_you") if v["side"] == 0 else TH.ui_text("side_foe")) + " " + str(c["name"])

func _say(s: String, e: Dictionary) -> void:
	var ids := []
	for key in ["who", "to", "from", "target"]:
		if e.get(key) != null and not ids.has(int(e[key])):
			ids.append(int(e[key]))
	log.append({"t": float(e["t"]), "text": s, "ids": ids}) # 7d: the battle log of the match details popup (filter by unit)
	log_line.emit(TH.ui_text("t_sec", {"t": "%.1f" % (float(e["t"]) / 1000.0)}) + " " + s)

func _set_stat(v: Variant, k: String, val: float) -> void:
	if v != null:
		v[k] = val

# set 411zc: shield, buffs, heal = a picture (one per colour) + a number in its colour. Bad states: none yet. 411zg: cooldown + cleanse = the picture only, no number
func _good(e: Dictionary) -> void:
	var bare: bool = e["k"] in ["cdPct", "cleanse"]
	if fast or speed >= 8.0 or not e.has("to") or (not bare and float(e.get("amount", 0.0)) <= 0.0):
		return
	var what := str(e.get("what", "")) if e["k"] == "buff" else str(e["k"])
	if not AFX.BUF.WHAT.has(what) or not units.has(int(e["to"])) or units[int(e["to"])]["down"]:
		return
	if e["k"] == "cleanse" and str(e.get("what")) != "pct": # a new bar of the boss is no cleanse; the others are logged with nothing on it too
		var c: Dictionary = units[int(e["to"])]
		if str(e.get("what")) == "bar" or (float(c["burn"]) <= 0.0 and float(c["shock"]) <= 0.0): return
	if afx != null and is_instance_valid(afx): afx.buf("battle", int(e["to"]), AFX.BUF.WHAT[what])
	if bare: return
	_num(int(e["to"]), float(e["amount"]), "+" + what)

func apply(e: Dictionary) -> void:
	ver += 1
	if e["k"] in ["armor", "heal", "buff", "atkUp", "cdPct", "cleanse"]: _good(e)
	var k: String = e["k"]
	match k:
		"stat":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				var st: Dictionary = v["stat"] if v["stat"] is Dictionary else {}
				st = st.duplicate()
				st.merge(e["s"], true)
				v["stat"] = st
		"cdl": # s268r32 sample: real cooldown left per unit
			var m: Dictionary = e.get("m", {})
			for kk in m:
				var cu: Variant = units.get(int(kk))
				if cu != null:
					cu["cdl"] = float(m[kk]); cu["cdlT"] = float(e["t"])
					var sm: Dictionary = e.get("s", {}) # s286r35
					cu["stunL"] = float(sm.get(kk, 0.0)); cu["stunT"] = float(e["t"])
		"set":
			var a: Variant = units.get(int(e["who"]))
			if a != null:
				a["lastAct"] = float(e["t"])
				var hits: Variant = e.get("hits")
				if R.is_int(hits) and float(hits) >= 1.0 and float(hits) != a["multi"]:
					a["multi"] = float(hits)
					_paint(a)
				if e.get("target") != null:
					_say(TH.ui_text("t_set", {"a": _nm(e["who"]), "b": _nm(e["target"]), "n": fmt(float(e["n"])), "h": fmt(float(hits))}), e)
				if not fast and is_inside_tree() and a.has("card") and (a["card"] as Control).is_inside_tree():
					_lunge(a, units.get(int(e["target"])) if e.get("target") != null else null)
		"dmg":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				var amount := float(e["amount"])
				var ab := float(e.get("absorbed", 0.0))
				v["armor"] = float(v["armor"]) - ab
				v["hp"] = float(v["hp"]) - (amount - ab)
				if not fast:
					_float(v, "-" + fmt(amount), WHY_CLASS.get(e.get("why"), "n-hit"))
					var why := str(e.get("why", "")) # set 411v: hit white, shock yellow, burn red; reflect = hit (411zg); the others (storm, counter …) still none
					if why in ["hit", "shock", "burn", "reflect"] and amount > 0.0:
						if why in ["hit", "reflect"] and e.get("from") != null: _num_hit(e)
						else: _num(int(e["to"]), amount, why)
					if amount - ab > 0.0 and speed < 8.0 and afx != null and is_instance_valid(afx): # set 411w: life lost = it shakes, whatever the damage
						afx.jerk("battle", int(e["to"]), -1.0 if int(v["side"]) == 0 else 1.0)
				_say(TH.ui_text("t_dmg", {"to": _nm(e["to"]), "why": TH.ui_dyn("why_" + str(e.get("why", ""))), "n": fmt(amount)}) + (TH.ui_text("t_absorb", {"n": fmt(ab)}) if ab > 0.0 else ""), e)
				_paint(v)
		"chainAbsorb":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				v["armor"] = maxf(0.0, float(v["armor"]) - float(e["amount"]))
				_paint(v)
		"armor":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				v["armor"] = float(v["armor"]) + float(e["amount"])
				_float(v, TH.ui_text("f_armor", {"n": fmt(float(e["amount"]))}), "n-armor")
				_say(TH.ui_text("t_armor", {"to": _nm(e["to"]), "n": fmt(float(e["amount"]))}), e)
				_paint(v)
		"burnLeft":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				v["burn"] = float(e["total"])
				_paint(v)
		"burn", "shock":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				v[k] = float(e["total"])
				_mark_jump(v, k)
				_say(TH.ui_text("t_stat", {"w": TH.ui_text("burn_w" if k == "burn" else "shock_w"), "to": _nm(e["to"]), "n": fmt(float(e["amount"])), "t": fmt(float(e["total"]))}), e)
				_paint(v)
		"heal":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				v["hp"] = float(v["hp"]) + float(e["amount"])
				_float(v, "+" + fmt(float(e["amount"])), "n-heal")
				_say(TH.ui_text("t_heal", {"to": _nm(e["to"]), "n": fmt(float(e["amount"]))}), e)
				_paint(v)
		"bossMove":
			var v: Variant = units.get(int(e["who"]))
			if v != null:
				_place_cells(v, [e["slot"]])
		"phase":
			var v: Variant = units.get(int(e["who"]))
			if v != null and e.get("cells") is Array:
				_place_cells(v, e["cells"])
		"proc":
			var v: Variant = units.get(int(e["who"]))
			if v != null:
				if e.get("si") != null:
					var si := int(e["si"])
					v["procs"][si] = int(v["procs"].get(si, 0)) + 1
				_tag_proc(v)
		"maxhp":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				v["maxHp"] = float(e["maxHp"])
				v["hp"] = minf(float(v["hp"]), float(e["hp"]))
				var am := float(e["amount"])
				_float(v, TH.ui_text("f_maxhp_up" if am < 0.0 else "f_maxhp_dn", {"n": fmt(absf(am))}), "n-heal" if am < 0.0 else "n-hit")
				_paint(v)
		"cleanse":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				match str(e.get("what")):
					"pct":
						v["burn"] = float(e["burn"])
						v["shock"] = float(e["shock"])
					"bar":
						v["burn"] = 0.0
						v["shock"] = 0.0
						_float(v, TH.ui_text("f_newbar"), "n-heal")
					_:
						v["burn"] = 0.0
						if str(e.get("what")) != "burn":
							v["shock"] = 0.0
				_paint(v)
		"buff":
			if str(e.get("what")) == "hpUp":
				var v: Variant = units.get(int(e["to"]))
				if v != null:
					v["maxHp"] = float(v["maxHp"]) + float(e["amount"])
					v["hp"] = float(v["hp"]) + float(e["amount"])
					_paint(v)
		"down":
			var v: Variant = units.get(int(e["who"]))
			if v != null:
				v["down"] = true
				v["hp"] = 0.0
				v["armor"] = 0.0
				v["burn"] = 0.0
				v["shock"] = 0.0
				_say(TH.ui_text("t_down", {"who": _nm(e["who"])}), e)
				_paint(v)
		"revive":
			var v: Variant = units.get(int(e["who"]))
			if v != null:
				v["hp"] = float(e["hp"])
				v["armor"] = 0.0
				v["burn"] = 0.0
				v["shock"] = 0.0
				v["down"] = false
				if not fast and afx != null and is_instance_valid(afx): afx.revive("battle", int(e["who"]), speed >= 8.0) # 411zi
				if not fast: _num(int(e["who"]), float(e["hp"]), "+revive") # green, as a heal (owner E1)
				_float(v, TH.ui_text("f_revive"), "n-heal")
				_say(TH.ui_text("t_revive", {"who": _nm(e["who"]), "n": fmt(float(e["hp"]))}), e)
				_paint(v)
		"summon":
			var o: Variant = units.get(int(e["from"]))
			if o != null and o.has("card") and is_instance_valid(o["card"]):
				(o["card"] as Node).queue_free()
			if o != null and stage != null:
				stage.remove_unit("battle", o["uid"])
			var nv := _add_unit(e["unit"])
			_float(nv, TH.ui_text("f_summon"), "n-heal")
			_say(TH.ui_text("t_summon", {"from": _nm(e["from"]), "who": _nm(e["who"])}), e)
		"steal":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				v["shock"] = float(e["total"])
				_paint(v)
		"end":
			is_ended = true
			playing = false
			ended.emit(e.get("winner"), float(result["timeMs"]))

# the attacker steps toward its target once per set (a multi-hit is still one lunge)
func _lunge(a: Dictionary, t: Variant) -> void:
	var card: Control = a["card"]
	var dir := Vector2(16.0 if a["side"] == 0 else -16.0, 0.0)
	if t != null and t.has("cell") and a.has("cell"):
		var d: Vector2 = (t["cell"] as Control).global_position - (a["cell"] as Control).global_position
		if d.length() > 1.0:
			dir = d.normalized() * 14.0
	var tw := card.create_tween()
	var ms := 0.26 / maxf(speed, 0.5)
	if afx != null and is_instance_valid(afx) and afx.running(int(a["uid"])): # set 411c: it is already standing at the target
		return
	if stage != null:
		stage.lunge("battle", a["uid"], t["uid"] if t != null else null, ms)
	tw.tween_property(card, "position", dir, ms * 0.4)
	tw.tween_property(card, "position", Vector2.ZERO, ms * 0.6)

# ---------- playing ----------
func play() -> void:
	if is_ended:
		return
	playing = true
	set_process(true)

func pause() -> void:
	playing = false

func _process(delta: float) -> void:
	if playing:
		advance(delta * 1000.0 * speed)

# the clock moves ms forward (what _process does each frame)
func advance(ms: float) -> void:
	if not playing or result == null:
		return
	clock += ms
	_fx_ahead()
	while idx < events.size() and float(events[idx]["t"]) <= clock:
		apply(events[idx])
		idx += 1
	time_changed.emit(minf(clock, float(result["timeMs"])))

# set 411b sample: the number of a hit, x8 / x16 = none (same limit as the attack effects)
func _num(id: int, amount: float, why: String, wait: float = 0.0) -> void:
	if stage == null or speed >= 8.0 or not is_inside_tree():
		return
	if nums == null or not is_instance_valid(nums):
		nums = NUM.new()
		if team_board != null and is_instance_valid(team_board): # 411zzo (owner H1): in front of the buff tags, under the panels and the result card
			team_board.add_sibling(nums)
		else:
			add_child(nums)
	nums.stage = stage
	nums.rate = speed
	var old: Variant = nums.same_beat(id, why) # set 411v
	if old != null:
		old["sum"] = float(old["sum"]) + amount
		old["n"].text = fmt(old["sum"])
		nums.grow(old, _num_size(id, old["sum"], why))
		return
	nums.pop("battle", id, fmt(amount), why, _num_size(id, amount, why), wait)
	if not nums.live.is_empty(): nums.live[-1]["sum"] = amount

# 411zzp (owner A1 B1 C1 D2): burn / shock put on = the total at the creature's marks jumps, the first time too, every time and at every speed.
# Drawn by battle_team.gd (_marks_of), which also takes the entries out again. Going down (burnLeft, steal, hits) = no jump.
func _mark_jump(v: Dictionary, kind: String) -> void:
	if fast: return   # skip to the end
	var q: Array = v.get_or_add("jump_" + kind, [])
	q.append({"total": v[kind], "t": -1.0})   # -1 = not drawn yet
	if q.size() > 4: q.pop_front()

# 411zzo (owner A1 B1 C1 D1): px per dot of a number = the share of the target's full life it takes (a boss with several bars: of one bar), whatever the form of the attacker
const NUM_MID := 0.05
const NUM_BIG := 0.15
func _num_size(id: int, amount: float, why: String) -> int:
	if why == "burn": return 2
	var v: Variant = units.get(id)
	if v == null or why.begins_with("+"): return 3
	var full: float = v["barHp"] if v["bars"] > 1 and v["barHp"] > 0.0 else v["maxHp"]
	var part := amount / maxf(1.0, full)
	return 5 if part >= NUM_BIG else (4 if part >= NUM_MID else 3)

# set 411 sample: the strike starts LEAD s (real time) before its event, so it lands when the number appears
func _fx_make() -> void:
	if afx == null or not is_instance_valid(afx):
		afx = AFX.new()
		afx.stage = stage
		stage.add_child(afx)

func fx_prepare() -> void: # 411zzn (owner): while the game loads, so that the first fight does not stop. The same node then serves every fight
	if stage == null or not is_inside_tree() or (afx != null and is_instance_valid(afx)):
		return
	_fx_make()
	afx.prepare()

func _fx_ahead() -> void:
	if fast or stage == null or not is_inside_tree():
		return
	_fx_make() # 411zi: at x8 / x16 too, for the short light of a revive
	afx.rate = speed
	if speed >= 8.0: # x8 / x16: no attack effects. 411zzc (owner E1): what passes meanwhile is over, it must not start all at once when the speed goes down
		while _fx_i < events.size() and float(events[_fx_i]["t"]) <= clock + AFX.LEAD * 1000.0: _fx_i += 1
		_fx_j = maxi(_fx_j, _fx_i)
		return
	_fx_early()
	var back := {}
	var plain := [] # 411za: plain hits are planned after the big strikes of the same moment (who stands where)
	while _fx_i < events.size() and float(events[_fx_i]["t"]) <= clock + AFX.LEAD * 1000.0:
		var e: Dictionary = events[_fx_i]
		_fx_i += 1
		if e["k"] == "dmg" and str(e.get("why")) == "reflect" and e.get("from") != null and float(e["amount"]) > 0.0: # 411zg (owner E): the plain hit's picture on the attacker
			var bk := "%d>%d@%d" % [int(e["from"]), int(e["to"]), int(e["t"])]
			if not back.has(bk): back[bk] = [int(e["from"]), int(e["to"]), 0, _hit_steps(_fx_i - 1, int(e["from"]), "reflect")]
			back[bk][2] += 1
		if e["k"] != "set" or e.get("target") == null:
			continue
		var a: Variant = units.get(int(e["who"]))
		if a == null:
			continue
		var beat := _fx_beat(e, a, _fx_i - 1)
		var also: Dictionary = beat[0]
		var puts: Dictionary = beat[1]
		var lv := clampi(int(a["level"]), 1, 3) # set 411d: strength = the attacker's form; 411z (owner J2): at x4 too
		if puts.has(int(e["target"])) and not _fx_done.has(_fx_i - 1): afx.hit("battle", int(e["who"]), int(e["target"]), lv, true, puts[int(e["target"])]) # the run: x4 too since 411zb (owner C2; x8 never gets here)
		var bare := {} # 411za: hit, but nothing put on
		for o in also:
			if not puts.has(o): bare[o] = also[o]
		if not bare.is_empty(): plain.append([int(e["who"]), int(e["target"]), bare, _hit_steps(_fx_i - 1, int(e["who"]), "hit")])
		also.erase(int(e["target"]))
		for o in also:
			if puts.has(o): afx.hit("battle", int(e["who"]), o, 1, false, puts[o])
	for p in plain: afx.plain("battle", p[0], p[1], p[2], true, false, p[3])
	for p in back.values(): afx.plain("battle", p[0], p[1], {p[1]: p[2]}, false, true, p[3])

# 411zzq (owner D1): target -> size of the slash = the step of the number it gets (all hits of this attack on it together)
func _hit_steps(i: int, from: int, why: String) -> Dictionary:
	var sum := {}
	var t := float(events[i]["t"])
	var j := i
	while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
	while j < events.size() and float(events[j]["t"]) <= t + 1.0:
		var x: Dictionary = events[j]
		if x["k"] == "dmg" and str(x.get("why")) == why and x.get("from") != null and int(x["from"]) == from:
			sum[int(x["to"])] = float(sum.get(int(x["to"]), 0.0)) + float(x["amount"])
		j += 1
	for id in sum: sum[id] = clampi(_num_size(id, sum[id], why) - 3, 0, 2)
	return sum

# what the attack of event i does: [target -> how often it is hit, target -> what is put on it]
func _fx_beat(e: Dictionary, a: Dictionary, i: int) -> Array:
	# every event of one beat has the same time: look at the whole beat for the others an attack hits
	var also := {} # an attack that hits several: the others get the form 1 strike
	var puts := {} # set 411v (owner B1): target -> what this attack puts on it; nothing put on = no big strike, whatever the tribe
	var j := i
	while j > 0 and float(events[j - 1]["t"]) >= float(e["t"]) - 1.0: j -= 1
	while j < events.size() and float(events[j]["t"]) <= float(e["t"]) + 1.0:
		var x: Dictionary = events[j]
		if x["k"] == "dmg" and str(x.get("why")) == "hit" and x.get("from") != null and int(x["from"]) == int(e["who"]):
			also[int(x["to"])] = int(also.get(int(x["to"]), 0)) + 1
		if (x["k"] == "burn" or x["k"] == "shock") and x.get("from") != null and int(x["from"]) == int(e["who"]):
			var kk: String = "fire" if x["k"] == "burn" else "bolt"
			if not puts.has(int(x["to"])) or kk == AFX_KIND.get(str(_char_of(a).get("tribe"))): puts[int(x["to"])] = kk
		j += 1
	return [also, puts]

# set 411zzb (owner d): lightning form 3 starts LEAD3 s before its event, every other strike LEAD s
func _fx_early() -> void:
	while _fx_j < events.size() and float(events[_fx_j]["t"]) <= clock + AFX.LEAD3 * 1000.0:
		var i := _fx_j
		var e: Dictionary = events[i]
		_fx_j += 1
		if i < _fx_i or e["k"] != "set" or e.get("target") == null: continue
		var a: Variant = units.get(int(e["who"]))
		if a == null or int(a["level"]) < 3 or _fx_beat(e, a, i)[1].get(int(e["target"])) != "bolt": continue
		_fx_done[i] = true
		afx.hit("battle", int(e["who"]), int(e["target"]), 3, true, "bolt", maxf(0.0, (float(e["t"]) - clock) / 1000.0))

# set 411za (owner T2): several hits of one attack on one creature = one number that climbs to their sum, one step per slash
const LATER := 0.10 # 411zzq (owner B1): the number of a plain hit (and of a reflect, the same picture) comes this much after the hit, so the slash is seen first
var _climbed := {}
func _num_hit(e: Dictionary) -> void:
	if speed >= 8.0: return # 411zc: no number there, and it must not climb on one left from before
	var why := str(e["why"])
	var key := "%s %d>%d" % [why, int(e["from"]), int(e["to"])]
	var t := float(e["t"])
	if _climbed.has(key) and absf(float(_climbed[key]) - t) <= 1.0: return
	var all: Array[float] = []
	var wait := LATER
	var j := clampi(idx, 0, events.size() - 1)
	while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
	while j < events.size() and float(events[j]["t"]) <= t + 1.0:
		var x: Dictionary = events[j]
		if x["k"] == "dmg" and str(x.get("why")) == why and x.get("from") != null and int(x["from"]) == int(e["from"]) and int(x["to"]) == int(e["to"]) and float(x["amount"]) > 0.0: all.append(float(x["amount"]))
		if why == "hit" and (x["k"] == "burn" or x["k"] == "shock") and x.get("from") != null and int(x["from"]) == int(e["from"]) and int(x["to"]) == int(e["to"]): wait = 0.0 # a big strike: as before
		j += 1
	if all.size() < 2:
		_num(int(e["to"]), float(e["amount"]), why, wait)
		return
	_climbed[key] = t
	_climb(int(e["to"]), all, why, wait)

func _climb(id: int, all: Array[float], why: String = "hit", wait: float = 0.0) -> void:
	var n := AFX.HIT.shown(all.size())
	var sum := 0.0
	var steps := []
	var done := 0
	for i in n:
		var upto := int(round(float(all.size()) * (i + 1) / n))
		while done < upto:
			sum += all[done]
			done += 1
		steps.append(fmt(sum))
	_num(id, sum, why, wait)
	if nums != null and not nums.live.is_empty(): nums.climb(nums.live[-1], steps, AFX.HIT.GAP)

func skip() -> void:
	if nums != null:
		nums.clear()
	if afx != null and is_instance_valid(afx):
		afx.clear()
	_fx_i = events.size()
	_fx_j = _fx_i
	if result == null or is_ended:
		return
	pause()
	fast = true
	while idx < events.size():
		apply(events[idx])
		idx += 1
	fast = false
	time_changed.emit(float(result["timeMs"]))

func unit_at_cell(key: String) -> Variant:
	for v in units.values():
		if v.has("card") and is_instance_valid(v["card"]) and v["card"].is_inside_tree():
			if "%d:%d:%d" % [v["side"], v["row"], v["lane"]] == key:
				return v
			for i in (v["cells"] if v["cells"] is Array else []):
				if "%d:%d:%d" % [v["side"], int(i) >> 1, int(i) & 1] == key:
					return v
	return null

func _on_cell_input(ev: InputEvent, key: String) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var v: Variant = unit_at_cell(key)
		if v != null:
			unit_tapped.emit(int(v["uid"]))
		else:
			unit_tapped.emit(-1) # an empty cell: the live pane closes (web "แตะที่อื่น = ปิด")

func set_picked(uid: Variant) -> void:
	picked = uid
	for v in units.values():
		if v.has("cell") and is_instance_valid(v["cell"]):
			_cell_style(v["cell"], true, false, uid != null and int(uid) == v["uid"])

# ---------- the HP bar ----------
class HpBar extends Control:
	var frac := 1.0
	var armor_frac := 0.0
	var fill := Color.GREEN
	var under := Color.DIM_GRAY
	var down := false
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, under)
		draw_rect(Rect2(0, 0, size.x * frac, size.y), fill)
		draw_rect(Rect2(0, 0, size.x * frac, 1), fill.lightened(0.35))
		draw_rect(r, Color(0.50, 0.56, 0.62), false, 1.0)
		if armor_frac > 0.0:
			draw_rect(Rect2(0, 0, size.x * armor_frac, 3), Color(0.43, 0.5, 0.57))
