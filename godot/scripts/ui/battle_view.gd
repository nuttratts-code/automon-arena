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
var flog: Control = null # set 415g: fight_log.gd (made by battle.gd)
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
	events = _opening(res["events"])
	_last_find()
	idx = 0
	_beat_on = false
	_beat_end = -1
	_climbed = {}
	_small_t = {}
	_hurt_t = {}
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
			stage.tint(int(kp[0]), int(kp[1]), int(kp[2]), line if lit else null, _boss_feet(cell) if lit else null)

func _boss_feet(cell: PanelContainer) -> Variant: # 415m: a boss stands in the middle of its cells, its ring lies there too (null = the cell's own slot)
	for v in units.values():
		if v.get("cells") is Array and v.get("cell") == cell:
			var on: Variant = stage.unit("battle", v["uid"])
			return on["feet"] if on != null else null
	return null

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

# 415e (owner D1): a fight number is written in full up to 9999, from 10000 on 15K / 1.2M / 90M (px_num has 0-9 K M . and ×)
static func nfmt(x: float) -> String:
	if x < 10000.0: return fmt(x)
	if x < 1000000.0: return "%dK" % int(x / 1000.0)
	if x < 10000000.0: return ("%.1fM" % (floorf(x / 100000.0) / 10.0)).replace(".0M", "M")
	return "%dM" % int(x / 1000000.0)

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
	var bare: bool = e["k"] in ["cdPct", "cleanse"] or (e["k"] == "buff" and str(e.get("what")) in ["cdSlowPct", "freeze", "stun", "silence"]) # 415s
	if fast or speed >= 8.0 or not e.has("to") or (not bare and float(e.get("amount", 0.0)) <= 0.0):
		return
	var what := str(e.get("what", "")) if e["k"] == "buff" else ("hpCut" if e["k"] == "maxhp" else str(e["k"]))
	if not AFX.BUF.WHAT.has(what) or not units.has(int(e["to"])) or units[int(e["to"])]["down"]:
		return
	if e["k"] == "cleanse" and str(e.get("what")) != "pct": # a new bar of the boss is no cleanse; the others are logged with nothing on it too
		var c: Dictionary = units[int(e["to"])]
		if str(e.get("what")) == "bar" or (float(c["burn"]) <= 0.0 and float(c["shock"]) <= 0.0): return
	if afx != null and is_instance_valid(afx): afx.buf("battle", int(e["to"]), AFX.BUF.WHAT[what])
	if bare: return
	_num(int(e["to"]), float(e["amount"]), "hpCut" if what == "hpCut" else "+" + what) # 415s: something lost = white number

# ---------- 415z: what the fight did not show ----------
var _last: Variant = null # {t, uid}: the last fall, the fight ends with it
var _last_n := 0.0        # real s since its start
var _slow := false
var _soon: Array = []     # pictures that wait: [clock, uid, amount]
var _zero := {}
var _gone := {}           # uid -> clock until which it cannot be hit
const L_EARLY := 200.0    # ms of the fight: camera and slow motion start so long before the fall (clip t415z-zoom3.mp4, passed)
const L_FALL := 550.0     # ms after it that stay slow
const L_SLOW := 0.3
const L_COME := 2.0       # real s of the camera's way
const L_ZOOM := 2.0
const L_WAIT := 1000.0    # ms of the fight from the fall to the result card

func _last_find() -> void:
	_last_off()
	_last = null
	_last_n = 0.0
	_soon = []
	_zero = {}
	_gone = {}
	if events.is_empty() or events[-1]["k"] != "end": return
	for i in range(events.size() - 1, -1, -1):
		if float(events[i]["t"]) < float(events[-1]["t"]) - 1.0: return
		if events[i]["k"] == "down":
			_last = {"t": float(events[i]["t"]), "uid": int(events[i]["who"])}
			return

func _last_on() -> bool: # from a little before the last fall on, never at x8 x16
	return _last != null and speed < 8.0 and not fast and stage != null and is_inside_tree() and _beats.is_empty() and not _beat_on and clock >= float(_last["t"]) - L_EARLY

func _rate() -> float: # the last moment looks the same at x1 x2 x4
	return 1.0 if _last_on() else speed

func _set_slow(on: bool) -> void:
	if on == _slow: return
	_slow = on
	Engine.time_scale = L_SLOW if on else 1.0

func _last_off() -> void:
	_set_slow(false)
	if stage != null and is_instance_valid(stage) and stage.last_lens != null:
		stage.last_lens = null
		stage._apply_lens()
		stage.moved.emit()

func _exit_tree() -> void:
	_last_off()

func _last_step(delta: float) -> void:
	if not _last_on():
		if _slow or (speed >= 8.0 and _last_n > 0.0): _last_off()
		return
	if not playing and not is_ended: # pause: the picture stands, the rest of the game runs at its own speed
		_set_slow(false)
		return
	_last_n += delta / maxf(0.01, Engine.time_scale)
	_set_slow(not is_ended and clock < float(_last["t"]) + L_FALL)
	var u: Variant = stage.unit("battle", _last["uid"])
	if u == null: return
	var half: Vector2 = stage.vp / 2.0
	if not _last.has("mid"):
		var full: Vector2 = half * (1.0 - 1.0 / L_ZOOM)
		stage.last_lens = null
		_last["mid"] = (stage.on_screen(u["home"] + Vector3(0, 0.45, 0)) as Vector2).clamp(half - full, half + full)
	var x := smoothstep(0.0, 1.0, _last_n / L_COME)
	var s := lerpf(1.0, L_ZOOM, x)
	stage.last_lens = [s, half + ((_last["mid"] as Vector2) - half) / (1.0 - 1.0 / L_ZOOM) * (1.0 - 1.0 / s)]
	stage._apply_lens()
	stage.moved.emit()

func _missed(e: Dictionary) -> void: # a hit that does nothing: the number 0, the body stays still
	if fast or speed >= 8.0 or not units.has(int(e["to"])): return
	if e["k"] == "avoid":
		_num(int(e["to"]), 0.0, "hit", LATER)
		if nums != null and is_instance_valid(nums): nums.food("battle", int(e["to"]), TH.art("rune", _avoid_food()))
		return
	if str(e.get("why")) != "hit": return
	var key := "%s>%s" % [e.get("from"), e["to"]]
	if _zero.has(key) and absf(float(_zero[key]) - float(e["t"])) <= 1.0: return
	_zero[key] = float(e["t"])
	_num(int(e["to"]), 0.0, "hit", LATER)

func _blind(e: Dictionary, i: int) -> Dictionary: # 415z-4: "hits all" while the boss cannot be hit has no target in the log, but it does strike: at the one that blocks it
	for j in range(i + 1, events.size()):
		var x: Dictionary = events[j]
		if float(x["t"]) > float(e["t"]) + 1.0: break
		if x["k"] == "ruleBlock" and str(x.get("why")) == "hit" and x.get("from") != null and int(x["from"]) == int(e["who"]): return e.merged({"target": int(x["to"])}, true)
	return e

func _hide(id: int, until: float) -> void: # cannot be hit = see-through (415z-4, owner A1: B5 and B3, also at the start of their last phase)
	if stage == null or fast or not units.has(id): return
	var q: Array = _gone.get(id, [0.0, false])
	_gone[id] = [maxf(q[0], until), q[1]]

func _avoid_food() -> String:
	return "X4" # the only food with this effect (avoidDeath)

func _soon_step() -> void:
	for q in _soon.duplicate():
		if clock < float(q[0]): continue
		_soon.erase(q)
		if speed >= 8.0 or not units.has(q[1]): continue # WN-2 itself lies there, the picture comes on it (z-5-wn2.jpg)
		if afx != null and is_instance_valid(afx): afx.buf("battle", q[1], AFX.BUF.WHAT["atkUp"])
		_num(q[1], q[2], "+atkUp")
	for id in _gone.keys():
		if clock >= float(_gone[id][0]) or units[id]["down"]:
			_gone.erase(id)
			if stage != null: AFX.BAR.faint(stage, "battle", id, false)
		elif not _gone[id][1] and not (afx != null and is_instance_valid(afx) and AFX.BAR.busy(afx, "battle", id)): # 415z-5: first the whole picture of the phase change, then see-through
			_gone[id][1] = true
			AFX.BAR.faint(stage, "battle", id, true)

func _boss_break(e: Dictionary, who: Variant, big: bool) -> void:
	if fast or speed >= 8.0 or float(e["t"]) <= 0.0 or afx == null or not is_instance_valid(afx): return
	afx.BAR.add(afx, "battle", int(who), big, afx.BAR.broke(units[int(who)]))

func apply(e: Dictionary) -> void:
	match e["k"]:
		"avoid", "ruleBlock": _missed(e)
		"perm": if str(e.get("key")) == "atk" and not fast and speed < 8.0: _soon.append([float(e["t"]) + maxf(800.0, 300.0 * speed), int(e["to"]), float(e["amount"])]) # after the fall's slash and shake
		"vanish": _hide(int(e["who"]), float(e["t"]) + float(e["ms"]))
		"phase":
			_boss_break(e, e["who"], true)
			for x in e.get("fx", []):
				if str(x["id"]) == "untargetable": _hide(int(e["who"]), float(e["t"]) + float(x["v"]) * 1000.0)
		"cleanse": if str(e.get("what")) == "bar": _boss_break(e, e["to"], false)
	ver += 1
	if flog != null and not fast: # set 415g
		if e["k"] == "dmg": flog.hit(e)
		elif e["k"] == "down": flog.fall(e)
	if e["k"] in ["armor", "heal", "buff", "atkUp", "cdPct", "cleanse", "maxhp"]: _good(e)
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
					if (why in ["hit", "shock", "burn", "reflect"] or _other_dmg(e)) and amount > 0.0: # 415p (owner D1): every damage has its number
						if why not in ["shock", "burn"] and e.get("from") != null: _num_hit(e)
						else: _num(int(e["to"]), amount, why)
					if amount - ab > 0.0 and speed < 8.0 and afx != null and is_instance_valid(afx): # set 411w: life lost = it shakes, whatever the damage
						afx.jerk("battle", int(e["to"]), -1.0 if int(v["side"]) == 0 else 1.0, 0.5 if str(e.get("why")) in ["burn", "shock"] else 1.0)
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
				var before: float = v[k]
				v[k] = float(e["total"])
				_mark_jump(v, k, before, _small_put(e))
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
				var cw := str(e.get("what", ""))
				if cw == "bar": v["slowM"] = 1.0 # 415w: a new bar takes away what others put on the boss (battle.gd _boss_bar_cleanse)
				if cw == "bar" or (cw == "" and not e.has("r")): v["haltL"] = 0.0 # a boss's own cleanse (r = its rule) takes burn and shock only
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
			var bv: Variant = units.get(int(e["to"]))
			if bv != null: # 415w: no skills + cooldown stop = ms that are left at the time T · slower multiplies and stays until the end
				match str(e.get("what")):
					"stun": # the chip comes with the picture, also while the clock stands still in the opening (the "cdl" list says the same time later)
						if float(bv.get("stunT", 0.0)) + float(bv.get("stunL", 0.0)) < float(e["t"]) + float(e["amount"]):
							if bv.has("cdl"): bv["cdl"] = float(bv["cdl"]) + float(e["t"]) + float(e["amount"]) - maxf(float(e["t"]), float(bv.get("stunT", 0.0)) + float(bv.get("stunL", 0.0))) # until the next "cdl" list
							bv["stunL"] = float(e["amount"])
							bv["stunT"] = float(e["t"])
					"silence":
						bv["silL"] = float(e["amount"])
						bv["silT"] = float(e["t"])
					"freeze": # several add up
						var on := float(bv.get("haltT", 0.0)) + float(bv.get("haltL", 0.0)) > float(e["t"])
						var was := maxf(1.0, float(bv.get("cdl", 0.0)) - (float(e["t"]) - float(bv.get("cdlT", 0.0))))
						bv["haltN"] = (float(bv.get("haltN", 0.0)) if on else 0.0) + float(e["amount"]) / 1000.0
						bv["haltX"] = (float(bv.get("haltX", 1.0)) if on else 1.0) * (was + float(e["amount"])) / was # 415y: how much longer this cooldown is now
						bv["haltL"] = was + float(e["amount"]) # it is over with the next strike, as in battle.gd
						bv["haltT"] = float(e["t"])
						if bv.has("cdl"): bv["cdl"] = float(bv["cdl"]) + float(e["amount"]) # until the next "cdl" list
					"cdSlowPct": bv["slowM"] = float(bv.get("slowM", 1.0)) * (1.0 + float(e["amount"]) / 100.0)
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
				v["haltL"] = 0.0 # 415w: who comes back starts a new cooldown; no skills and slower go on (battle.gd _revive_unit)
				v["hp"] = 0.0
				v["armor"] = 0.0
				v["burn"] = 0.0
				v["shock"] = 0.0
				if not fast and afx != null and is_instance_valid(afx): afx.fall("battle", int(e["who"]), -1.0 if int(v["side"]) == 0 else 1.0) # 415n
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
	_last_step(delta)
	if playing:
		advance(delta * 1000.0 * _rate())

# the clock moves ms forward (what _process does each frame)
# set 416g (speed, same look): the places of all new numbers of one picture are worked out once
var _many := false
func _many_done() -> void:
	_many = false
	if nums != null and is_instance_valid(nums): nums.flush()

# set 416g (speed): what happens within 1 ms of t, read once per moment, before: by every number and every small shot again
var _mom := {}
func _moment(t: float) -> Dictionary:
	var i := clampi(idx, 0, events.size() - 1)
	if not _mom.is_empty() and _mom["t"] == t and i >= int(_mom["a"]) and i < int(_mom["b"]) and is_same(_mom["ev"], events): return _mom
	var j := i
	while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
	var a := j
	var dmg := {} # why -> from, to -> amounts above 0
	var hit := {} # from, to of every hit
	var put := {} # from, to of every burn / shock
	var own := {} # who sets a target
	var aim := {} # who, target
	while j < events.size() and float(events[j]["t"]) <= t + 1.0:
		var x: Dictionary = events[j]
		j += 1
		match x["k"]:
			"dmg":
				if x.get("from") == null: continue
				var w := str(x.get("why"))
				var p := Vector2i(int(x["from"]), int(x["to"]))
				if w == "hit": hit[p] = true
				if float(x["amount"]) <= 0.0: continue
				if not dmg.has(w): dmg[w] = {}
				if not dmg[w].has(p):
					var l: Array[float] = []
					dmg[w][p] = l
				dmg[w][p].append(float(x["amount"]))
			"burn", "shock":
				if x.get("from") != null: put[Vector2i(int(x["from"]), int(x["to"]))] = true
			"set":
				if x.get("target") == null: continue
				own[int(x["who"])] = true
				aim[Vector2i(int(x["who"]), int(x["target"]))] = true
	var m := {"t": t, "a": a, "b": j, "ev": events, "dmg": dmg, "hit": hit, "put": put, "own": own, "aim": aim}
	_mom = m if a < j and float(events[a]["t"]) >= t - 1.0 else {}
	return m

func advance(ms: float) -> void:
	if not playing or result == null:
		return
	_many = true
	if _open_step(ms / 1000.0 / maxf(speed, 0.01)): # 415s: the clock stands at 0.0 until the beats are over
		_many_done()
		time_changed.emit(clock)
		return
	clock += ms
	_fx_ahead()
	while idx < events.size() and float(events[idx]["t"]) <= clock:
		if events[idx]["k"] == "end" and _last_on() and clock < float(_last["t"]) + L_WAIT: break # 415z: the card waits
		apply(events[idx])
		idx += 1
	_soon_step()
	_many_done()
	if flog != null: flog.flush() # set 415g: one attack = one row
	time_changed.emit(minf(clock, float(result["timeMs"])))

# 415s (owner E2 F1 D2): a fight opens in beats, one after the other, both sides together: tribes, foods, skills at the start; then the clock runs.
# Each beat waits until its pictures are over; without a picture it does not wait. x8 x16 have no pictures = no beats.
const BEAT_MAX := 3.0  # real s: a beat never lasts longer, whatever happens to its pictures
var _beats: Array = [] # where in events the beats still to come end
var _beat_end := -1    # the running beat ends here, -1 = no opening
var _beat_on := false
var _beat_t := 0.0
func _open_step(dt: float) -> bool: # true = the opening is still going on
	if _beats.is_empty() and not _beat_on: return false
	if stage == null or not is_inside_tree() or speed >= 8.0: # all at once, by the usual way
		_beats = []
		_beat_on = false
		_beat_end = -1
		return false
	_fx_make()
	afx.rate = speed
	if _beat_on:
		_beat_t += minf(dt, 0.1)
		if _beat_t < BEAT_MAX and (_pictures() or _beat_t < AFX.BUF.LAST / (speed * AFX.BUF.speed(speed))): return true # at least as long as a buff's picture: the total of burn / shock jumps after its light
		_beat_on = false
	while not _beats.is_empty():
		_beat_end = _beats.pop_front()
		_fx_ahead()
		while idx < _beat_end:
			apply(events[idx])
			idx += 1
		if flog != null: flog.flush()
		if _pictures():
			_beat_on = true
			_beat_t = 0.0
			return true
	_beat_end = -1
	return false

func _pictures() -> bool:
	return not (afx.bufs.is_empty() and afx.live.is_empty() and afx.hits.is_empty() and afx.revs.is_empty() and afx.falls.is_empty())

func _fx_due(i: int, lead: float) -> bool: # during a beat only what belongs to it (or came before)
	return i < events.size() and (i < _beat_end if _beat_end >= 0 else float(events[i]["t"]) <= clock + lead * 1000.0)

# the events of time 0 in the order of the beats (a copy, the result stays as it is). In a list that has this order already nothing moves
const HURTS := ["cdSlowPct", "freeze", "stun", "silence"]
func _opening(list: Array) -> Array:
	_beats = []
	var n := 0
	while n < list.size() and float(list[n]["t"]) <= 0.0: n += 1
	var fed := {} # creatures that get a shield from a food: their food debuffs wait for it (owner D2)
	for i in n:
		if list[i]["k"] == "armor" and _src(list[i]) == "rune": fed[int(list[i]["to"])] = true
	var g := [[], [], [], [], []] # at once · tribes · foods · food debuffs that wait · skills
	var on := {} # creature -> the beats something happens to it in
	var stats := []
	for i in n:
		var e: Dictionary = list[i]
		if e["k"] == "stat":
			stats.append(e)
			continue
		var b := 4
		if e["k"] in ["start", "phase", "cdl"] or e.has("r"): b = 0
		elif e["k"] == "revive": b = 4 # by a tribe too: it answers a fall
		elif _src(e) == "tribe" or str(e.get("why")) == "tribe": b = 1
		elif _src(e) == "rune" or (e["k"] == "proc" and e.get("si") == null):
			b = 3 if e.get("to") != null and fed.has(int(e["to"])) and (e["k"] == "maxhp" or str(e.get("what")) in HURTS) else 2
		g[b].append(e)
		if e.get("to") != null: on.get_or_add(int(e["to"]), {})[b] = true
	for e in stats: # the values under a creature change with the beat that changed them
		var at: Array = on.get(int(e["to"]), {}).keys().filter(func(x: int) -> bool: return x >= 2)
		at.sort()
		if at.is_empty(): at = [0]
		for b in at:
			var c: Dictionary = e
			if b != at[-1]:
				c = e.duplicate()
				c["s"] = (e["s"] as Dictionary).duplicate()
				for k in ["maxHp", "cdMs", "cdMult"]: (c["s"] as Dictionary).erase(k)
			g[b].append(c)
	for i in g[0].size(): # 415y-2: the list of time 0 knows the stun already; here it comes with its own picture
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
		out.append_array(g[b])
		_beats.append(out.size())
	if _beats.size() < 2: _beats = []
	_set_hp(list, out, n)
	out.append_array(list.slice(n))
	return out

static func _src(e: Dictionary) -> String:
	return str((e["d"] as Dictionary).get("src", "")) if e.get("d") is Dictionary else ""

# a max HP cut carries the life after it: in another order that is counted again
func _set_hp(was: Array, now: Array, n: int) -> void:
	var a := []
	var b := []
	for i in n:
		if was[i]["k"] == "maxhp" or str(was[i].get("what")) == "hpUp": a.append(was[i])
	for i in now.size():
		if now[i]["k"] == "maxhp" or str(now[i].get("what")) == "hpUp": b.append(i)
	var moved := false
	for i in b.size(): moved = moved or not is_same(now[b[i]], a[i])
	if not moved: return
	var full := {} # every change is a plain plus or minus, so the last one ends where the fight ends
	for e in was[0].get("units", []): full[int(e["uid"])] = float(e["maxHp"])
	for i in now.size():
		var e: Dictionary = now[i]
		if e["k"] == "buff" and str(e.get("what")) == "hpUp": full[int(e["to"])] += float(e["amount"])
		if e["k"] != "maxhp": continue
		var to := int(e["to"])
		full[to] -= float(e["amount"])
		var c := e.duplicate()
		c["maxHp"] = full[to]
		c["hp"] = full[to]
		now[i] = c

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
	nums.rate = _rate()
	nums.later = _many
	var old: Variant = nums.same_beat(id, why) # set 411v
	if old != null:
		old["sum"] = float(old["sum"]) + amount
		old["n"].text = nfmt(old["sum"])
		nums.grow(old, _num_size(id, old["sum"], why))
		return
	nums.pop("battle", id, nfmt(amount), why, _num_size(id, amount, why), wait)
	if not nums.live.is_empty(): nums.live[-1]["sum"] = amount

# 415n (owner A1 + B1, replaces the 0.12 s jump of 411zzp): burn / shock put on = the total at the creature's marks waits until the strike's light is gone,
# then jumps big and stays so for a moment. The old total stands until then; several puts during the wait = one jump. At x8 x16 there is no strike = no wait.
# Drawn and counted by battle_team.gd (_run_jumps, _marks_of). Going down (burnLeft, steal, hits) = no jump.
const MARK_WAIT := 0.35
func _mark_jump(v: Dictionary, kind: String, before: float, later: float = 0.0) -> void: # later (415p): the small ball is still on its way
	if fast: return   # skip to the end
	var q: Dictionary = v.get_or_add("mk_" + kind, {"shown": before, "wait": -1.0, "hold": -1.0})   # wait = time left, hold = time since the jump, -1 = none
	if float(q["wait"]) >= 0.0: return
	if speed < 8.0: q["wait"] = MARK_WAIT + later
	elif float(q["hold"]) < 0.0: q["wait"] = 0.0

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
	NUM.prepare()
	if flog != null: flog._fit()

func _fx_ahead() -> void:
	if fast or stage == null or not is_inside_tree():
		return
	_fx_make() # 411zi: at x8 / x16 too, for the short light of a revive
	afx.rate = _rate()
	if speed >= 8.0: # x8 / x16: no attack effects. 411zzc (owner E1): what passes meanwhile is over, it must not start all at once when the speed goes down
		while _fx_i < events.size() and float(events[_fx_i]["t"]) <= clock + AFX.LEAD * 1000.0: _fx_i += 1
		_fx_j = maxi(_fx_j, _fx_i)
		return
	_fx_early()
	var back := {}
	var carry := {}
	var plain := [] # 411za: plain hits are planned after the big strikes of the same moment (who stands where)
	while _fx_due(_fx_i, AFX.LEAD):
		var e: Dictionary = events[_fx_i]
		_fx_i += 1
		if e["k"] == "dmg" and str(e.get("why")) == "reflect" and e.get("from") != null and float(e["amount"]) > 0.0: # 411zg (owner E): the plain hit's picture on the attacker
			var bk := "%d>%d@%d" % [int(e["from"]), int(e["to"]), int(e["t"])]
			if not back.has(bk): back[bk] = [int(e["from"]), int(e["to"]), 0, _hit_steps(_fx_i - 1, int(e["from"]), "reflect")]
			back[bk][2] += 1
		_small_hurt(e)
		if _other_dmg(e): # 415p (owner D1)
			var wk := "%s %d>%d@%d" % [e["why"], int(e["from"]), int(e["to"]), int(e["t"])]
			if not back.has(wk): back[wk] = [int(e["from"]), int(e["to"]), 0, _hit_steps(_fx_i - 1, int(e["from"]), str(e["why"]))]
			back[wk][2] += 1
		if e["k"] == "carry" and e.get("target") != null: # 415z: a friend's follow-up hit has the plain hit's lean and slash
			var ck := "carry %d>%d@%d" % [int(e["who"]), int(e["target"]), int(e["t"])]
			if not carry.has(ck): carry[ck] = [int(e["who"]), int(e["target"]), 0, _hit_steps(_fx_i - 1, int(e["who"]), "hit")]
			carry[ck][2] += 1
		if e["k"] == "set" and e.get("target") == null: e = _blind(e, _fx_i - 1)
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
		for o in puts: # 415p (owner A1): back row, lane … = not hit by it, the same strike as the others
			if o != int(e["target"]) and not also.has(o) and _put_when(e["who"], puts[o]) not in ["hitTaken", "selfDown"]: afx.hit("battle", int(e["who"]), o, 1, false, puts[o])
		also.erase(int(e["target"]))
		for o in also:
			if puts.has(o): afx.hit("battle", int(e["who"]), o, 1, false, puts[o])
	for p in plain: afx.plain("battle", p[0], p[1], p[2], true, false, p[3])
	for p in carry.values(): afx.plain("battle", p[0], p[1], {p[1]: p[2]}, true, false, p[3])
	for p in back.values(): afx.plain("battle", p[0], p[1], {p[1]: p[2]}, false, true, p[3])

# 415p (owner D1): a damage that is no hit, shock, burn or reflect, and somebody did it
func _other_dmg(e: Dictionary) -> bool:
	return e["k"] == "dmg" and str(e.get("why")) not in ["hit", "shock", "burn", "reflect"] and e.get("from") != null and float(e["amount"]) > 0.0

# 415p: when does this creature's own skill put burn / shock on ("" = no such skill: a boss rule, a food)
const PUT_DO := {"fire": ["burn", "burnOf", "burnPctArmor", "spreadBurn"], "bolt": ["shock", "shockOf", "moveShock"]}
func _put_when(who: Variant, kind: String) -> String:
	var a: Variant = units.get(int(who))
	if a == null or a["boss"]: return ""
	for s in _char_of(a).get("skills", []):
		if str(s.get("do")) in PUT_DO[kind]: return str(s.get("when"))
	return ""

# 415p, 415u (owner F1 G2 H2): burn / shock put on without an attack of its own = the full strike of the form (the small one means "loses life" now).
# The tribe effect at the start: its step 2 / 4 / 6 = form 1 / 2 / 3, it comes up at every foe, nobody casts it. When hit, when it falls: the creature's own form.
# Starts when it happens, so it is seen after the hit that caused it. Returns s until it lands
var _small_t := {}
func _small_put(e: Dictionary) -> float:
	if fast or speed >= 8.0 or stage == null or afx == null or not is_instance_valid(afx) or units[int(e["to"])]["down"]: return 0.0
	var kind: String = "fire" if e["k"] == "burn" else "bolt"
	var from: Variant = e.get("from")
	var t := float(e["t"])
	var lv := 1
	var all := from == null # nobody's, or a fall: every foe gets the same picture, the limit of big ones does not count
	if from == null: lv = _tribe_form(1 - int(units[int(e["to"])]["side"]), kind)
	else:
		var when := _put_when(from, kind)
		var mo := _moment(t) # the same beat as _fx_beat
		var pair := Vector2i(int(from), int(e["to"]))
		if mo["aim"].has(pair) or mo["hit"].has(pair): return 0.0
		if mo["own"].has(int(from)) and when not in ["hitTaken", "selfDown"]: return 0.0 # A1 has drawn it
		all = when == "selfDown"
		if units.has(int(from)): lv = clampi(int(units[int(from)]["level"]), 1, 3)
	var key := "%s %s>%d" % [kind, from, int(e["to"])]
	if not _small_t.has(key) or absf(float(_small_t[key]) - t) > 1.0: afx.put_on("battle", from, int(e["to"]), kind, lv, all) # several of one moment = one
	_small_t[key] = t
	return AFX.lead(lv, kind)

func _tribe_form(side: int, kind: String) -> int:
	for e in events:
		if e["k"] != "start": continue
		var g: Dictionary = (e["tribes"] as Array)[side]
		for name_ in g:
			if AFX_KIND.get(name_) == kind: return clampi(roundi(float(g[name_]) / 2.0), 1, 3)
	return 1

# 415u (owner C1): life lost to burn or shock = a small flare / a small bolt, on time with its number. All of one moment on one creature = one
var _hurt_t := {}
func _small_hurt(e: Dictionary) -> void:
	if e["k"] != "dmg" or str(e.get("why")) not in ["burn", "shock"] or float(e["amount"]) - float(e.get("absorbed", 0.0)) <= 0.0: return
	var id := int(e["to"])
	if not units.has(id) or units[id]["down"]: return
	var key := "%s %d" % [e["why"], id]
	if _hurt_t.has(key) and absf(float(_hurt_t[key]) - float(e["t"])) <= 1.0: return
	_hurt_t[key] = float(e["t"])
	afx.small("battle", id, "fire" if e["why"] == "burn" else "bolt")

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
		if ((x["k"] in ["dmg", "ruleBlock"] and str(x.get("why")) == "hit") or x["k"] == "avoid") and x.get("from") != null and int(x["from"]) == int(e["who"]): # 415z: a hit that does nothing has its lean and slash too
			also[int(x["to"])] = int(also.get(int(x["to"]), 0)) + 1
		if (x["k"] == "burn" or x["k"] == "shock") and x.get("from") != null and int(x["from"]) == int(e["who"]):
			var kk: String = "fire" if x["k"] == "burn" else "bolt"
			if not puts.has(int(x["to"])) or kk == AFX_KIND.get(str(_char_of(a).get("tribe"))): puts[int(x["to"])] = kk
		j += 1
	return [also, puts]

# set 411zzb (owner d): lightning form 3 starts LEAD3 s before its event, every other strike LEAD s
func _fx_early() -> void:
	while _fx_due(_fx_j, AFX.LEAD3):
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
	var wait := LATER
	var mo := _moment(t)
	var pair := Vector2i(int(e["from"]), int(e["to"]))
	var none: Array[float] = []
	var all: Array[float] = mo["dmg"][why].get(pair, none) if mo["dmg"].has(why) else none
	if why == "hit" and mo["put"].has(pair): wait = 0.0 # a big strike: as before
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
		steps.append(nfmt(sum))
	_num(id, sum, why, wait)
	if nums != null and not nums.live.is_empty(): nums.climb(nums.live[-1], steps, AFX.HIT.GAP)

func skip() -> void:
	_last_off()
	_last = null
	_soon = []
	for id in _gone: AFX.BAR.faint(stage, "battle", id, false)
	_gone = {}
	if flog != null:
		flog.clear()
	if nums != null:
		nums.clear()
	if afx != null and is_instance_valid(afx):
		afx.clear()
	_fx_i = events.size()
	_fx_j = _fx_i
	_beats = []
	_beat_on = false
	_beat_end = -1
	if result == null or is_ended:
		return
	pause()
	fast = true
	while idx < events.size():
		apply(events[idx])
		idx += 1
	for v in units.values(): # 415n: after a skip the bars and marks just show the end
		for k in ["trail", "mk_burn", "mk_shock"]: v.erase(k)
		v["cj"] = null # 415w: chips too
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
