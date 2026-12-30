# Set 196 (plan-set196 7a): the screens build headless, read only generated data, and act only through the ported core.
extends RefCounted

const TH := preload("res://scripts/ui/theme.gd")
const SH := preload("res://scripts/shop.gd")
const RR := preload("res://scripts/runrunes.gd")
const R := preload("res://scripts/rules.gd")
const T := preload("res://scripts/team.gd")

var _opts := {}

func setup(opts: Dictionary) -> void:
	_opts = opts

func _src(path: String) -> String:
	return FileAccess.get_file_as_string(path)

func _ui_files() -> Array:
	var out := []
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			out.append("res://scripts/ui/" + f)
	return out

# every ui_text("key") / c("token") used by the UI scripts exists in ui_th.json / colours.json (light + dark)
func test_keys_exist() -> String:
	var ui: Variant = JSON.parse_string(_src("res://data/ui_th.json"))
	var col: Variant = JSON.parse_string(_src("res://data/colours.json"))
	if not (ui is Dictionary and col is Dictionary):
		return "ui_th.json / colours.json unreadable"
	var rx_t := RegEx.create_from_string("ui_text\\(\"([a-z_]+)\"")
	var rx_c := RegEx.create_from_string("(?:TH\\.c|[^a-z_]c)\\(\"([a-z0-9-]+)\"\\)|\"(t-[a-z]+|r-[a-z-]+)\"")
	var miss := []
	for f in _ui_files():
		var s := _src(f)
		for m in rx_t.search_all(s):
			if not ui.has(m.get_string(1)):
				miss.append(f.get_file() + " ui:" + m.get_string(1))
		for m in rx_c.search_all(s):
			var k := m.get_string(1) if m.get_string(1) != "" else m.get_string(2)
			if not (col["light"].has(k) and col["dark"].has(k)):
				miss.append(f.get_file() + " colour:" + k)
	return "ok" if miss.is_empty() else "missing: " + ", ".join(PackedStringArray(miss))

# Thai text renders with the shipped fonts (not a fallback box)
func test_fonts_have_thai() -> String:
	for k in TH.FONT_FILES:
		var f := TH.font(k)
		if not f.has_char("ก".unicode_at(0)) and k != "mono":
			return "font %s has no Thai" % k
		if not f.has_char("A".unicode_at(0)):
			return "font %s did not load" % k
	return "ok"

# every rune a run can offer has its text in labels.json (generated from the web rnDesc)
func test_rune_texts() -> String:
	var desc: Dictionary = TH.labels().get("runeDesc", {})
	var miss := []
	for r in RR.rn_all():
		if str(desc.get(r["id"], "")).strip_edges() == "":
			miss.append(r["id"])
	return "ok" if miss.is_empty() else "no text for runes " + str(miss)

func test_art_tiles() -> String:
	for g in [["rune", "T1"], ["rune", "D"], ["ui", "gold"], ["scene", "shop-floor"], ["unit", "HL-1"]]:
		if TH.art(g[0], g[1]) == null:
			return "art missing %s/%s" % g
	return "ok" if TH.art("rune", "nope") == null else "unknown tile must give null"

func _app() -> Control:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.count_beside = false # set 416e: the fight is counted in one go here
	app.set_meta("no_boot", true)
	app.set_meta("no_hub_names", true) # set 248: names the owner types in the asset hub must not change UI tests
	app.set("forms_file", "user://test-forms.json") # set 339zzc: never the owner's own unlock list
	(_opts["root"] as Window).add_child(app)
	app.build()
	return app

# name: blank / control characters only → error, no submit · a real name → submitted once, cleaned like JS rlName
func test_name_screen() -> String:
	var app := _app()
	var got := []
	var scr: Control = app.name_scr
	for c in scr.submitted.get_connections():
		scr.submitted.disconnect(c["callable"]) # keep the test away from user://prefs.json
	scr.submitted.connect(func(n: String) -> void: got.append(n))
	scr.open("")
	scr.input.text = "  \u200b "
	scr._submit()
	var err_ok: bool = scr.err.visible and got.is_empty()
	scr.input.text = "  นัท\u200b  เทส "
	scr._submit()
	app.queue_free()
	if not err_ok:
		return "blank name must show the error"
	return "ok" if got == ["นัท เทส"] else "submitted %s" % [got]

# offer popup actions = the ported core on the same state (take / flag tribe / reroll / skip)
func test_offer_actions() -> String:
	var app := _app()
	var chars: Array = R.game()["derived"]["characters"]
	var bad := ""
	for step in ["take", "reroll", "skip", "flag"]:
		app.start_new_run(777)
		app.P["rn"]["offer"] = null
		if step == "flag":
			app.P["rn"]["offer"] = {"kind": "win", "ids": ["T8", "T1", "T3"], "rr": 0.0}
		else:
			RR.rn_make_offer(app.P, "win")
		app.render()
		if not app.offer.visible:
			bad = "offer not shown (%s)" % step
			break
		var want: Dictionary = app.P.duplicate(true)
		match step:
			"take":
				SH.take_rune(want, 1, chars)
				app.offer.take.emit(1, null)
			"reroll":
				RR.rn_reroll_offer(want)
				app.offer.reroll.emit()
			"skip":
				RR.rn_skip_offer(want)
				app.offer.skip.emit()
			"flag":
				var t: String = RR.rn_flag_choices(want, T.make_char_map(chars))[2]
				SH.take_rune(want, 0, chars, {}, t)
				app.offer.flag_pick = 0
				app.render()
				if app.offer.find_child("FlagPick", true, false) == null:
					bad = "flag rune must open the tribe picker"
					break
				app.offer.take.emit(0, t)
		if JSON.stringify(app.P) != JSON.stringify(want):
			bad = "state after %s differs from the core" % step
			break
		if step != "reroll" and app.offer.visible:
			bad = "offer still open after %s" % step
			break
	app.queue_free()
	return "ok" if bad == "" else bad

# ---------- 7b: the prep / shop screen (set 197) ----------
const RL := preload("res://scripts/runlog.gd")
const SV := preload("res://scripts/save.gd")

func _app_tmp() -> Control:
	var app := _app()
	app.save_file = "user://test-save.json"
	app.log_file = "user://test-runlog.json"
	app.replays_file = "user://test-replays.json"
	app.history_file = "user://test-history.json"
	app.runcodes_file = "user://test-runcodes.json"
	return app

func _cleanup() -> void:
	for f in ["test-save.json", "test-runlog.json", "test-runlog_prev.json", "test-replays.json", "test-replays_prev.json", "test-history.json", "test-runcodes.json", "test-prefs.json", "test-forms.json"]:
		if FileAccess.file_exists("user://" + f):
			DirAccess.remove_absolute("user://" + f)

# a scripted run through the app commands = the same calls on the core (same state), the journal replays to it, the save reads back
func test_prep_scripted_run() -> String:
	var app := _app_tmp()
	var chars: Array = R.game()["derived"]["characters"]
	app.start_new_run(4242)
	var want := SH.new_run(chars, 4242.0)
	SH.start_round(want, chars)
	var b0 := {"at": "bench", "i": 0.0}
	var b1 := {"at": "bench", "i": 1.0}
	var f00 := {"at": "board", "row": 0.0, "lane": 0.0}
	app.do_buy(0, null)
	SH.buy(want, 0.0, null, chars)
	app.do_buy(1, b1)
	SH.buy(want, 1.0, b1, chars)
	app.do_move(b0, f00)
	SH.move(want, b0, f00, chars)
	app.do_lock(2)
	SH.toggle_lock(want, 2.0)
	app.do_reroll()
	SH.reroll(want, chars)
	app.do_sell(b1)
	SH.sell(want, b1, chars)
	app.do_move(f00, b1)
	SH.move(want, f00, b1, chars)
	var bad := ""
	if JSON.stringify(app.P) != JSON.stringify(want):
		bad = "state after the scripted run differs from the core"
	elif RL.rl_check(app.RLOG) != true:
		bad = "the journal is not valid"
	else:
		var rep: Dictionary = RL.rl_replay(app.RLOG, chars)
		var k := func(x: Dictionary) -> String: return JSON.stringify([x["gold"], x["round"], x["n"], x["uid"], x["hearts"], x["wins"], x["shop"], x["bench"], x["board"], x["rn"]])
		if float(rep["firstBad"]) >= 0.0 or k.call(rep["st"]) != k.call(app.P):
			bad = "the journal does not replay to the shown state (firstBad %s)" % rep["firstBad"]
	if bad == "":
		var txt: Variant = SV.load_text(app.save_file)
		var rd := SV.read_save(txt, app.cm, R.RULES(), app.data_hash)
		if rd["status"] != "ok":
			bad = "save after every action must read back: %s" % [rd]
		elif JSON.stringify(rd["save"]["P"]) != JSON.stringify(want):
			bad = "saved state is not the last state"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# drag: shop → bench = buy · own unit → shop dock = sell · shop → shop refused · a refused action shows its reason (C1 line) · tap opens the card
func test_prep_drag_sell_msg() -> String:
	var app := _app_tmp()
	app.start_new_run(11)
	var prep: Control = app.prep
	var gold0 := float(app.P["gold"])
	var slot := -1
	for i in app.P["shop"].size():
		var id: Variant = app.P["shop"][i]["id"]
		if id != null and float(app.cm[id]["price"]) <= gold0:
			slot = i
			break
	var bad := ""
	if slot < 0:
		bad = "no affordable shop card on seed 11"
	else:
		var sref: Dictionary = prep.cells["s_%d" % slot].ref
		var sid: Variant = app.P["shop"][slot]["id"]
		if prep.cells["s_0"]._can_drop_data(Vector2.ZERO, {"ref": sref}):
			bad = "a shop card must not drop on the shop"
		prep.cells["n_2"]._drop_data(Vector2.ZERO, {"ref": sref})
		if bad == "" and (app.P["bench"][0] == null or app.P["bench"][0]["id"] != sid or float(app.P["gold"]) != gold0 - float(app.cm[sid]["price"])):
			bad = "drop shop → empty bench must buy into the first slot"
		if bad == "" and not prep.cells["s_0"]._can_drop_data(Vector2.ZERO, {"ref": {"at": "bench", "i": 0.0}}):
			bad = "an own unit must be droppable on the shop (sell)"
		if bad == "":
			prep.tapped({"at": "bench", "i": 0.0}, prep.cells["n_0"])
			prep._place_card(prep.cells["n_0"], false)
			if not prep.card.visible: # set 398: the detail panel has no sell button (sell = drag, checked below)
				bad = "tap on an own unit must open the detail panel"
		if bad == "":
			prep._dock_drop(Vector2.ZERO, {"ref": {"at": "bench", "i": 0.0}})
			if app.P["bench"][0] != null or float(app.P["gold"]) != gold0:
				bad = "drop on the dock must sell and give the price back"
		if bad == "":
			app.P["gold"] = 0.0
			var other := 0
			for i in app.P["shop"].size():
				if app.P["shop"][i]["id"] != null:
					other = i
					break
			app.do_buy(other, null)
			if not prep.msg_label.visible or not prep.msg_label.text.contains("เงินไม่พอ"):
				bad = "refused buy must show its reason on the message line (got '%s')" % prep.msg_label.text
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# a rune that must be worn → the rune popup opens right after taking it · wearing it through the picker = the core call
func test_prep_rune_popup() -> String:
	var app := _app_tmp()
	app.start_new_run(5)
	var chars: Array = R.game()["derived"]["characters"]
	var rid := ""
	for r in RR.rn_all():
		if RR.rn_needs_slot(r) and r.get("eff") != "flag":
			rid = r["id"]
			break
	if rid == "":
		app.queue_free()
		return "no rune that needs a slot"
	app.P["rn"]["offer"] = {"kind": "win", "ids": [rid], "rr": 0.0}
	app.render()
	app._on_take(0, null)
	var bad := ""
	if app.popups.kind != "rune" or not app.pop.visible:
		bad = "must-wear rune must open the rune popup (kind '%s')" % app.popups.kind
	elif app.pop.find_child("SlotPick_s", true, false) == null:
		bad = "rune popup has no unit picker"
	else:
		app.do_buy(0, null)
		app.do_move({"at": "bench", "i": 0.0}, {"at": "board", "row": 1.0, "lane": 1.0})
		var want: Dictionary = app.P.duplicate(true)
		RR.rn_place(want, rid, [1.0, 1.0], R.RULES())
		if app.P["board"][1][1] == null:
			bad = "setup: no unit on the board (cannot afford the first card?)"
		else:
			want = app.P.duplicate(true)
			RR.rn_place(want, rid, [1.0, 1.0], R.RULES())
			app.do_place_rune(rid, [1.0, 1.0], false)
			if JSON.stringify(app.P) != JSON.stringify(want) or RR.rn_wear(app.P, rid) != "ok":
				bad = "wearing through the app differs from the core"
	for k in ["runes", "tribes", "shop"]:
		if bad == "":
			app.popups.open(k)
			if not app.pop.visible or app.pop.find_child("Acts", true, false) == null:
				bad = "popup %s did not open" % k
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad


# ---------- 7c: the fight ----------
func _board_one(app: Control) -> void:
	app.do_buy(0, null)
	app.do_move({"at": "bench", "i": 0.0}, {"at": "board", "row": 0.0, "lane": 0.0})

# plays the picture to its end through advance() (what _process does each frame) · false = it never ended
func _play_out(app: Control) -> bool:
	for i in 4000:
		if app.battle.view.is_ended:
			return true
		app.battle.view.advance(100.0)
	return app.battle.view.is_ended

# every unit's HP on the picture after the last event = the simulate() result (the view applies events, never rules)
func _hp_match(app: Control, res: Dictionary) -> String:
	for ru in res["units"]:
		var v: Variant = app.battle.view.units.get(int(ru["uid"]))
		if v == null:
			return "unit %s missing on the picture" % ru["uid"]
		if absf(maxf(0.0, float(v["hp"])) - float(ru["hp"])) > 0.001 or bool(v["down"]) != bool(ru["down"]):
			return "unit %s: picture hp %s down %s, result hp %s down %s" % [ru["uid"], v["hp"], v["down"], ru["hp"], ru["down"]]
	return ""

func test_fight_flow() -> String:
	var app := _app_tmp()
	var chars: Array = R.game()["derived"]["characters"]
	app.start_new_run(4242)
	var bad := ""
	# an empty board needs a second press (web confirmEmpty)
	app._on_fight()
	if app.screen != "prep" or not app.confirm_empty:
		bad = "empty board: the first press must only ask to confirm"
	if bad == "":
		_board_one(app)
		var w0: float = app.P["wins"]
		var h0: float = app.P["hearts"]
		app._on_fight()
		if app.screen != "battle" or not app.battle.visible or app.prep.visible:
			bad = "fight did not open the battle screen"
		elif app.replays.size() != 1 or app.pending_end == null:
			bad = "the match was not counted at once (replays %d)" % app.replays.size()
		elif float(app.P["wins"]) + (h0 - float(app.P["hearts"])) != w0 + 1.0:
			bad = "exactly one of wins +1 / hearts −1 must happen"
		elif RL.rl_check(app.RLOG) != true:
			bad = "the journal after a fight is not valid"
	if bad == "":
		var rep: Dictionary = RL.rl_replay(app.RLOG, chars)
		var k := func(x: Dictionary) -> String: return JSON.stringify([x["gold"], x["round"], x["wins"], x["hearts"], x["board"], x["bench"], x["rn"]])
		if float(rep["firstBad"]) >= 0.0 or k.call(rep["st"]) != k.call(app.P):
			bad = "the journal (with the fight) does not replay to the shown state (firstBad %s)" % rep["firstBad"]
	if bad == "":
		var rd := SV.read_save(SV.load_text(app.save_file), app.cm, R.RULES(), app.data_hash)
		if rd["status"] != "ok":
			bad = "save after a fight must read back: %s" % [rd["status"]]
	if bad == "":
		var res: Dictionary = app.battle.view.result
		if not _play_out(app):
			bad = "the picture never reached its end event"
		elif not app.battle.result_box.visible:
			bad = "no outcome card at the end of the match"
		else:
			bad = _hp_match(app, res)
	if bad == "":
		var snap := JSON.stringify(app.P)
		app.watch_replay(0)
		if app.replay_mode == null or app.screen != "battle" or not app.battle.replay_tag.visible:
			bad = "replay did not open"
		else:
			app.battle.skip_now()
			bad = _hp_match(app, app.battle.view.result)
			if bad == "" and JSON.stringify(app.P) != snap:
				bad = "watching a replay changed the run"
	if bad == "":
		app._on_next() # leaves the replay
		if app.screen != "prep" or app.battle.visible:
			bad = "next after a replay must go back to the prep screen"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# skip jumps to the result · auto-skip = every match opens already finished · speed + auto-skip are remembered
func test_fight_prefs() -> String: # set 325 B2: no auto-skip; the speed is remembered, an old autoSkip in prefs is ignored
	var old: Variant = SV.load_text("user://prefs.json") # the test writes the real prefs file: put it back afterwards
	SV.store_text("user://prefs.json", JSON.stringify({"name": "", "speed": 4, "autoSkip": true}))
	var app := _app_tmp()
	app.start_new_run(777)
	_board_one(app)
	app.set_speed(16)
	app._on_fight()
	var bad := ""
	if app.battle.view.is_ended or app.battle.result_box.visible:
		bad = "a match must play from the start (no auto-skip since set 325)"
	if bad == "":
		app.battle.skip_now()
		bad = _hp_match(app, app.battle.view.result)
	if bad == "":
		app._load_prefs()
		var d: Variant = JSON.parse_string(str(SV.load_text("user://prefs.json")))
		if app.speed != 16 or not d is Dictionary or d.has("autoSkip"):
			bad = "speed was not remembered or autoSkip still saved (%s %s)" % [app.speed, d]
	if bad == "":
		app._on_next()
		if app.screen != "prep" and not bool(app.P.get("over", false)):
			bad = "next must open the next round"
	if old is String:
		SV.store_text("user://prefs.json", old)
	elif FileAccess.file_exists("user://prefs.json"):
		DirAccess.remove_absolute("user://prefs.json")
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# an unfinished offer blocks the fight · a rune that does nothing is warned once
func test_fight_guards() -> String:
	var app := _app_tmp()
	app.start_new_run(5)
	_board_one(app)
	app.P["rn"]["offer"] = {"kind": "win", "ids": ["x"], "rr": 0.0}
	app._on_fight()
	var bad := ""
	if app.screen != "prep" or app.pending_end != null:
		bad = "an open rune offer must block the fight"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# ---------- set 199 (plan-set196 7d): result card · live pane · match details · run end ----------
const MX := preload("res://scripts/matchcalc.gd")
const RB := preload("res://scripts/runboss.gd")
const UI_CODE := "res://tests/golden/godot-ui-arun1.txt"

func _find_all(n: Node, nm: String, out: Array) -> Array:
	if String(n.name).begins_with(nm) or str(n.get_meta("tag", "")) == nm: # repeated rows carry a "tag" meta (a repeated sibling name becomes "@Class@12")
		out.append(n)
	for c in n.get_children():
		_find_all(c, nm, out)
	return out

# the result card shows the run state after the match (chips), the match's own facts (recap = result.units) and the match
# details numbers add up to what simulate() counted (dealt / taken per unit)
func test_result_card_details() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	_board_one(app)
	app._on_fight()
	var bad := ""
	var res: Dictionary = app.battle.view.result
	if not (res["units"][0].get("ini") is Dictionary):
		bad = "the shown match must be the detailed one (ini / fin stats)"
	app.battle.skip_now()
	var S: Dictionary = R.RULES()["shop"]
	if bad == "" and not app.battle.result_box.visible:
		bad = "no result card"
	if bad == "":
		var w: Variant = app.last_result["winner"]
		var lost := R.js_seq(w, 1.0)
		var want_title := TH.ui_text("r_lose" if lost else "r_win" if R.js_seq(w, 0.0) else "r_draw")
		if app.battle.res_title.text != want_title:
			bad = "title %s, want %s" % [app.battle.res_title.text, want_title]
		elif app.battle.chip_wins.text != TH.ui_text("r_wins", {"w": R.js_num(float(app.P["wins"])), "n": R.js_num(float(S["winsToFinish"]))}):
			bad = "wins chip: " + app.battle.chip_wins.text
		elif not app.battle.chip_hearts.text.begins_with(R.js_num(float(app.P["hearts"]))) or app.battle.chip_hearts.text.contains("(") != lost:
			bad = "hearts chip: " + app.battle.chip_hearts.text
		elif app.battle.chip_gold_box.visible != (not lost and float(S["winBonus"]) > 0.0):
			bad = "win-bonus chip shown wrongly"
		elif app.battle.res_msgs.get_child_count() != mini(6, (app.pending_end["r"]["msgs"] as Array).size()):
			bad = "messages on the card do not match the match's messages"
	if bad == "":
		var us: Array = (res["units"] as Array).filter(func(u): return int(u["side"]) == 0 and float(u["dealt"]) > 0.0)
		var rows := _find_all(app.battle.recap, "RecapRow", [])
		if rows.size() != mini(3, us.size()):
			bad = "recap rows %d, want %d" % [rows.size(), mini(3, us.size())]
		elif not us.is_empty():
			us.sort_custom(func(a, b): return float(a["dealt"]) > float(b["dealt"]))
			var num: Label = rows[0].get_child(2)
			if num.text != app.battle.fmt_n(float(us[0]["dealt"])):
				bad = "recap top damage %s, want %s" % [num.text, app.battle.fmt_n(float(us[0]["dealt"]))]
	if bad == "" and app.battle.fmt_n(1234567.4) != "1,234,567":
		bad = "fmt_n: " + app.battle.fmt_n(1234567.4)
	# match details: per-unit totals = what the battle itself counted
	if bad == "":
		var m := MX.model(res)
		var owner := {}
		for u in m["units"]:
			owner[int(u["uid"])] = int(u["uid"])
		var sum := [0.0, 0.0]
		for u in m["units"]:
			sum[int(u["side"])] += m["per"][int(u["uid"])]["out_t"]
		if absf(sum[0] - m["tot"][0]) > 0.01 or absf(sum[1] - m["tot"][1]) > 0.01:
			bad = "match details: side totals do not add up"
		for ru in res["units"]:
			var p: Variant = m["per"].get(int(ru["uid"]))
			if bad != "" or p == null:
				continue
			if absf(float(p["in_t"]) - float(ru["taken"])) > 0.5:
				bad = "match details: unit %s took %s, the battle says %s" % [ru["uid"], p["in_t"], ru["taken"]]
			elif absf(float(p["out_t"]) - float(ru["dealt"])) > 0.5:
				bad = "match details: unit %s dealt %s, the battle says %s" % [ru["uid"], p["out_t"], ru["dealt"]]
	if bad == "":
		app.battle.details_pressed.emit()
		if app.popups.kind != "mx" or not app.pop.visible:
			bad = "the match details popup did not open"
		for tab in 4:
			if bad != "":
				break
			app.popups.mx_state["tab"] = tab
			app.popups.refresh()
			var rows := _find_all(app.pop, "MxRow", [])
			if rows.size() != MX.units_of(res).size():
				bad = "details tab %d: %d rows for %d units" % [tab, rows.size(), MX.units_of(res).size()]
		if bad == "":
			app.popups.mx_state["log_open"] = true
			app.popups.refresh()
			var lg := _find_all(app.pop, "MxLog", [])
			var all_lines: int = (lg[0] as Label).text.split("\n").size() if lg.size() == 1 else -1
			if all_lines != app.battle.view.log.size() or all_lines < 2:
				bad = "battle log: %d lines shown, the match has %d" % [all_lines, app.battle.view.log.size()]
			else:
				# a unit that is in some lines but not all of them (4 units fight here, so one exists)
				var uid := -1
				var own := 0
				for ru in res["units"]:
					var c: int = app.battle.view.log.filter(func(l): return (l["ids"] as Array).has(int(ru["uid"]))).size()
					if c > 0 and c < all_lines:
						uid = int(ru["uid"])
						own = c
				if uid < 0:
					bad = "battle log: no unit with only a part of the lines (cannot check the filter)"
				else:
					app.popups.mx_state["who"] = uid
					app.popups.refresh()
					var shown: int = (_find_all(app.pop, "MxLog", [])[0] as Label).text.split("\n").size()
					if shown != own:
						bad = "battle log filter: %d lines for one unit (want %d of %d)" % [shown, own, all_lines]
	if bad == "":
		app._on_next()
		if app.pop.visible or app.screen != "prep":
			bad = "next must close the details and go back to the shop"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# tapping a unit in the fight opens its live details (state on the picture + start stats) · the same unit again / an empty cell closes it
func test_unit_details() -> String: # set 325: a tapped unit's details show in the team board (battle_team.gd), not the old pane
	var app := _app_tmp()
	app.start_new_run(4242)
	_board_one(app)
	app.set_speed(1, false)
	app._on_fight()
	app.battle.view.advance(2500.0)
	app.battle._process(0.0) # makes the team board
	var bad := ""
	var mine: Variant = null
	for v in app.battle.view.units.values():
		if v["side"] == 0:
			mine = v
	var team: Control = app.battle._team
	if mine == null:
		bad = "no unit of yours on the picture"
	elif team == null:
		bad = "no team board on the battle screen"
	elif not mine.has("cdl"):
		bad = "the shown match carries no cooldown events (cdlog)"
	if bad == "":
		app.battle._on_unit_tapped(mine["uid"])
		if app.battle.live.visible or app.battle.view.picked == null or team.picked != int(mine["uid"]):
			bad = "tap must pick the unit in the team board (old pane stays shut)"
	if bad == "":
		app.battle._on_unit_tapped(mine["uid"])
		if team.picked != int(mine["uid"]):
			bad = "tapping the same unit again keeps it picked (s299 r35z12)"
		app.battle._on_unit_tapped(-1)
		if bad == "" and (team.picked != -1 or app.battle.view.picked != null):
			bad = "tapping an empty cell must close the details"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# the last heart lost → run end screen (title, history entry, save gone) · run code by hand when there is no clipboard, and it
# reads back · replay from the run end comes back to it · a cleared run can go on with extra matches (journal still replays)
func test_run_end() -> String:
	var app := _app_tmp()
	var chars: Array = R.game()["derived"]["characters"]
	app.player_name = "ทดสอบ"
	app.clip_ok = false
	app.start_new_run(77)
	_board_one(app)
	app._on_fight() # match 1 (kept as a replay)
	app.battle.skip_now()
	app._on_next()
	if app.P["rn"].get("offer") is Dictionary:
		app._on_offer_skip()
	var bad := ""
	# force the end: one heart left, the second chance already used, an empty board loses at once
	app.P["hearts"] = 1.0
	app.P["sc"] = 1.0
	app.P["board"] = [[null, null], [null, null], [null, null]]
	app._on_fight()
	app._on_fight()
	if app.screen != "battle" or not bool(app.P["over"]):
		bad = "losing the last heart must end the run (over %s)" % [app.P["over"]]
	if bad == "":
		app.battle.skip_now()
		var nx := app.battle.btn_next.get_node("Text") as Label # set 398: painted button, its words are a child label
		if nx.text != TH.ui_text("n_end"):
			bad = "next button on the last match: " + nx.text
		app._on_next()
		if bad == "" and (app.screen != "runEnd" or not app.run_end.visible or app.battle.visible or app.prep.visible):
			bad = "the run end screen did not open"
		elif bad == "" and app.run_end.title.text != TH.ui_text("g_end_lost"):
			bad = "run end title: " + app.run_end.title.text
		elif bad == "" and app.run_end.btn_extra.visible:
			bad = "extra matches offered on a lost run"
		elif bad == "" and FileAccess.file_exists(app.save_file):
			bad = "the save must be removed when the run is over"
		elif bad == "" and SV.read_history(SV.load_text(app.history_file)).size() != 1:
			bad = "the run must be in the history once"
		elif bad == "" and _find_all(app.run_end, "EndWatch", []).size() != app.replays.size():
			bad = "replay rows on the run end screen"
	if bad == "":
		app.run_end.copy_code.emit()
		var box := _find_all(app.pop, "RunCodeText", [])
		if app.popups.kind != "runcode" or box.size() != 1:
			bad = "no clipboard: the run code must open in a box"
		else:
			var code: String = (box[0] as TextEdit).text
			var rd := SV.parse_run_code(code, app.cm, R.RULES())
			if rd.has("error"):
				bad = "the run code does not read back: " + str(rd["error"])
			elif (rd["runs"] as Array).size() != 1 or (rd["runs"][0]["list"] as Array).size() != app.replays.size() or str(rd.get("nm", "")) != "ทดสอบ" or (rd["logs"] as Array).size() != 1:
				bad = "run code content: runs %d · logs %d · name %s" % [(rd["runs"] as Array).size(), (rd["logs"] as Array).size(), rd.get("nm")]
			elif DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(UI_CODE.get_base_dir())):
				var f := FileAccess.open(UI_CODE, FileAccess.WRITE) # CI reads it with the JS Balance Room reader
				if f != null:
					f.store_string(code)
					f.close()
		app.popups.close()
	if bad == "":
		app.run_end.watch.emit(0)
		if app.screen != "battle" or app.replay_mode == null:
			bad = "replay from the run end did not open"
		else:
			app.battle.skip_now()
			app._on_next()
			if app.screen != "runEnd" or not app.run_end.visible:
				bad = "leaving a replay must come back to the run end screen"
	if bad == "":
		app.run_end.new_run.emit()
		if app.screen != "prep" or app.run_end.visible or bool(app.P["over"]) or float(app.P["round"]) != 1.0:
			bad = "new run from the run end screen"
	# a cleared run: extra matches
	if bad == "":
		var S: Dictionary = R.RULES()["shop"]
		app.start_new_run(78)
		_board_one(app)
		# the state right after the clearing win (set directly: which seed wins is not this test's business)
		app.P["wins"] = float(S["winsToFinish"])
		app.P["round"] = 9.0
		app.P["over"] = true
		app.clear_at = 123456.0
		SV.store_text(app.history_file, SV.js_json(SV.push_history([], SV.history_entry(app.P, app.stats, app.clear_at))))
		app.screen = "runEnd"
		app.render()
		if app.run_end.title.text != TH.ui_text("g_end_won", {"n": R.js_num(float(S["winsToFinish"]))}) or not app.run_end.btn_extra.visible or not app.run_end.extra_hint.visible:
			bad = "a cleared run must offer extra matches (title %s)" % app.run_end.title.text
		else:
			app.run_end.extra.emit()
			if app.screen != "prep" or not app.prep.visible or app.run_end.visible or bool(app.P["over"]) or not SH._truthy(app.P.get("extra")):
				bad = "extra matches did not continue the run"
			elif not FileAccess.file_exists(app.save_file) or SV.read_save(SV.load_text(app.save_file), app.cm, R.RULES(), app.data_hash)["status"] != "ok":
				bad = "the continued run must be saved again"
			elif not SV.read_history(SV.load_text(app.history_file)).is_empty():
				bad = "the cleared run's history entry must wait until the run really ends"
			elif app.RLOG["ev"][-2][0] != "ex" and app.RLOG["ev"][-1][0] != "ex" and app.RLOG["ev"][-3][0] != "ex":
				bad = "the journal has no 'ex' entry for the extra matches"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# ---------- set 200 (plan-set196 7e) ----------
# a saved run opens the resume screen; เล่นต่อ = the same state (mid-round save → that round as it was, set 184) with its journal and replays;
# after a match (op false) เล่นต่อ starts the next round · a broken save → new run + notice · rename on the resume screen goes on the journal
func test_resume() -> String:
	var a1 := _app_tmp()
	a1.player_name = "ผู้ทดสอบ"
	a1.start_new_run(91)
	_board_one(a1)
	var want := SV.js_json(a1.P)
	var ev_n: int = (a1.RLOG["ev"] as Array).size()
	a1.queue_free()
	var app := _app_tmp()
	app.prefs_file = "user://test-prefs.json"
	app.player_name = "ผู้ทดสอบ"
	app.boot()
	var bad := ""
	if app.screen != "resume" or not app.resume_scr.visible or app.prep.visible:
		bad = "a saved run must open the resume screen (screen %s)" % app.screen
	elif app.resume_scr.info.text != TH.ui_text("rs_info_open", {"r": "1", "w": "0", "t": R.js_num(float(R.RULES()["shop"]["winsToFinish"])),
			"h": R.js_num(float(R.RULES()["shop"]["hearts"])), "g": R.js_num(float(app.resume_save["P"]["gold"])), "l": R.js_num(SH.lv_for_round(1.0))}):
		bad = "resume line: " + app.resume_scr.info.text
	if bad == "":
		app.resume_scr.rename.emit()
		if not app.name_scr.visible:
			bad = "rename on the resume screen must open the name screen"
		else:
			app._on_name("ชื่อใหม่")
			if not app.resume_scr.visible or app.name_scr.visible or app.resume_scr.player.text != TH.ui_text("player", {"n": "ชื่อใหม่"}):
				bad = "after rename the resume screen must come back with the new name"
	if bad == "":
		app.resume_scr.go.emit()
		if app.screen != "prep" or not app.prep.visible or app.resume_scr.visible:
			bad = "เล่นต่อ must open the prep screen"
		elif SV.js_json(app.P) != want:
			bad = "เล่นต่อ (mid-round save) must give the same state, not a new round"
		elif app.RLOG == null or (app.RLOG["ev"] as Array).size() != ev_n:
			bad = "the journal must be picked up again (it replays to the saved state)"
		elif str(app.RLOG.get("nm", "")) != "ชื่อใหม่":
			bad = "the new name must go on the run's journal"
	# after a match: the save has op false → เล่นต่อ starts the next round
	if bad == "":
		app._on_fight()
		app.battle.skip_now()
		var rnd := float(app.P["round"])
		var app2 := _app_tmp()
		app2.player_name = "x"
		app2.boot()
		if app2.screen != "resume" or not app2.resume_scr.info.text.begins_with(TH.ui_text("rs_info_closed", {"r": R.js_num(rnd + 1.0), "w": "", "t": "", "h": "", "g": "", "l": ""}).split(", ")[0]):
			bad = "after a match the resume line must name the next round: " + app2.resume_scr.info.text
		else:
			app2.resume_scr.go.emit()
			if float(app2.P["round"]) != rnd + 1.0 or not SH._truthy(app2.P.get("op")):
				bad = "เล่นต่อ after a match must start round %s (got %s)" % [rnd + 1.0, app2.P["round"]]
		app2.queue_free()
	# a broken save: removed, new run, red notice
	if bad == "":
		SV.store_text(app.save_file, "{broken")
		var app3 := _app_tmp()
		app3.player_name = "x"
		app3.boot()
		if app3.screen != "prep" or float(app3.P["round"]) != 1.0 or app3.prep.msg_label.text.find(TH.ui_text("nt_save_bad")) < 0:
			bad = "a broken save must start a new run with the notice (msg %s)" % app3.prep.msg_label.text
		app3.queue_free()
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 414f (B1): a fight with an extra-hit skill has hits marked "sub": 1 (a number): the match details still count every unit
func test_details_extra_hits() -> String:
	var app := _app_tmp()
	app.start_new_run(4244)
	var ids := ["PL-4", "SF-7", "PL-6", "SF-8", "PT-8", "HL-5"]
	for n in 6:
		app.P["uid"] = float(app.P["uid"]) + 1.0
		app.P["board"][n / 2][n % 2] = {"uid": app.P["uid"], "id": ids[n], "level": 2.0, "perm": {}, "paid": 3.0}
	app.P["round"] = 6.0
	app.render()
	app._on_fight()
	var bad := ""
	var res: Dictionary = app.battle.view.result
	var want := 0
	for e in res["events"]:
		if e.get("why") == "hit" and e.has("sub"):
			want += 1
	if want == 0:
		bad = "this fight has no extra hit, pick another team"
	var m: Variant = MX.model(res)
	if bad == "" and not (m is Dictionary):
		bad = "the match details stopped on an extra hit"
	if bad == "":
		var got := 0.0
		for ru in res["units"]:
			var p: Dictionary = m["per"][int(ru["uid"])]
			got += float(p["subs"])
			if bad == "" and absf(float(p["in_t"]) - float(ru["taken"])) > 0.5:
				bad = "unit %s took %s, the battle says %s" % [ru["uid"], p["in_t"], ru["taken"]]
		if bad == "" and int(got) != want:
			bad = "extra hits %d, want %d" % [int(got), want]
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# gear = pause menu (s347): give up asks first · Log / rename open · ? = symbols with every tribe + rarity · card คำศัพท์ = glossary
func test_menu_legend_gloss() -> String:
	var app := _app_tmp()
	app.prefs_file = "user://test-prefs.json"
	app.player_name = "x"
	app.start_new_run(93)
	var seed0 := float(app.P["seed"])
	var bad := ""
	app.prep.btn_menu.pressed.emit()
	if not app.sysm.visible or not app.sysm.boxes["pause"].visible:
		bad = "the gear must open the pause menu"
	if bad == "": # set 398: s347 pause menu — give up asks first, "no" goes back, the run is untouched
		(app.sysm.boxes["pause"].find_child("GiveUp", true, false) as Button).pressed.emit()
		if not app.sysm.boxes["giveup"].visible or app.sysm.boxes["pause"].visible or bool(app.P["over"]):
			bad = "give up must only ask to confirm"
		else:
			(app.sysm.boxes["giveup"].find_child("No", true, false) as Button).pressed.emit()
			if not app.sysm.boxes["pause"].visible or bool(app.P["over"]) or float(app.P["seed"]) != seed0:
				bad = "no must go back to the pause menu with the same run"
	if bad == "":
		app.sysm._pick("rename")
		if not app.name_scr.visible:
			bad = "menu rename must open the name screen"
		else:
			app._on_name("ชื่อเมนู")
			if app.name_scr.visible or app.screen != "prep" or str(app.RLOG.get("nm", "")) != "ชื่อเมนู":
				bad = "rename from the menu must go back to the run and onto its journal"
	if bad == "":
		app.prep.btn_legend.pressed.emit()
		var t := _find_all(app.pop, "LegendTribes", [])
		var r := _find_all(app.pop, "LegendRarity", [])
		if app.popups.kind != "legend" or t.size() != 1 or t[0].get_child_count() != TH.TRIBE_SHAPE.size() or r.size() != 1 or r[0].get_child_count() != 5:
			bad = "symbols popup: every tribe and rarity"
	if bad == "": # set 414f P2: menu → symbols → glossary → symbols, closing goes back to the menu · from elsewhere it only closes
		app.popups.close()
		if app.sysm.visible:
			bad = "symbols opened outside the menu must not open the menu when closed"
		app.sysm.open_pause()
		(app.sysm.boxes["pause"].find_child("Symbols", true, false) as Button).pressed.emit()
		var seen := [app.popups.kind, app.sysm.visible]
		for b in ["ToGloss", "ToLegend", "ToGloss"]:
			_find_all(app.pop, b, [])[0].pressed.emit()
			seen.append(app.popups.kind)
		_find_all(app.pop, "PopClose", [])[0].pressed.emit()
		if bad == "" and (seen != ["legend", false, "gloss", "legend", "gloss"] or app.pop.visible or not app.sysm.visible or not app.sysm.boxes["pause"].visible):
			bad = "menu symbols / glossary: %s, back in the menu %s" % [seen, app.sysm.visible]
		app.sysm.close_all()
	if bad == "":
		app.popups.close()
		app.do_buy(0, null)
		app.prep.tapped({"at": "bench", "i": 0.0}, app.prep.cells["bench:0"] if app.prep.cells.has("bench:0") else app.prep)
		if not app.prep.card.visible:
			bad = "tap must open the detail panel"
		app.popups.open("gloss")
		var lst := _find_all(app.pop, "GlossList", [])
		if bad == "" and (app.popups.kind != "gloss" or lst.size() != 1 or lst[0].get_child_count() != (TH.texts()["glossary"] as Array).size()):
			bad = "คำศัพท์ must list the whole glossary"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# Log (offline): a left run goes into runcodes.json with its own code · copy = one code per run on this game's values, newest first,
# each reads back with the Balance Room reader · a broken runcodes.json is ignored
func test_log_codes() -> String:
	var app := _app_tmp()
	app.player_name = "ล็อก"
	app.clip_ok = false
	app.start_new_run(95)
	_board_one(app)
	var at1 := float(app.RLOG["at"])
	app.start_new_run(96) # run 95 is left → archived
	_board_one(app)
	var bad := ""
	var rows: Array = app.log_rows()
	if rows.size() != 2:
		bad = "Log must list the left run and the live one (got %d)" % rows.size()
	elif float(rows[1]["at"]) != at1 or float(rows[1]["round"]) != 1.0 or bool(rows[1]["over"]):
		bad = "archived row: at %s round %s" % [rows[1]["at"], rows[1]["round"]]
	if bad == "":
		app._on_menu("log")
		var tbl := _find_all(app.pop, "LogList", [])
		if app.popups.kind != "log" or tbl.size() != 1 or tbl[0].get_child_count() != 8 * 3:
			bad = "Log popup table: header + 2 rows"
	if bad == "":
		app.copy_all_codes()
		var box := _find_all(app.pop, "LogAllOut", [])
		if box.size() != 1:
			bad = "no clipboard: the codes must open in a box"
		else:
			var codes := (box[0] as TextEdit).text.split("\n\n")
			if codes.size() != 2:
				bad = "2 codes expected, got %d" % codes.size()
			for c in codes:
				var rd := SV.parse_run_code(c, app.cm, R.RULES())
				if bad == "" and (rd.has("error") or (rd["logs"] as Array).size() != 1 or str(rd.get("nm", "")) != "ล็อก"):
					bad = "a Log code does not read back as one run: " + str(rd.get("error", ""))
	if bad == "":
		SV.store_text(app.runcodes_file, "[{\"at\":\"x\"},5,{broken")
		if app._read_runcodes().size() != 0:
			bad = "a broken runcodes.json must read as empty"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# rune ทำนาย: the diff popup shows the next enemy as a mini board — every unit of next_foe() in its cell
func test_diff_foe_mini() -> String:
	var app := _app_tmp()
	app.player_name = "x"
	app.start_new_run(97)
	_board_one(app)
	app.P["rn"]["bag"]["X9"] = 1.0 # set 128: rune ทำนาย (scout)
	var bad := ""
	if not RR.rn_fx(app.P).get("scout", false):
		bad = "test setup: X9 must give scout"
	var foe: Variant = app.next_foe()
	if bad == "" and foe != null:
		app.popups.open("diff")
		var mini := _find_all(app.pop, "FoeMini", [])
		if mini.size() != 1:
			bad = "no enemy mini board with scout"
		else:
			for e in foe["team"]:
				var cell := _find_all(mini[0], "Fm%d%d" % [int(e["row"]), int(e["lane"])], [])
				var c: Dictionary = app.cm[e["id"]]
				if cell.size() != 1 or _find_text(cell[0], str(c["name"])) == false:
					bad = "enemy %s missing in its cell" % e["id"]
	app.popups.close()
	app.P["rn"]["bag"].erase("X9")
	app.popups.open("diff")
	if bad == "" and not _find_all(app.pop, "FoeMini", []).is_empty():
		bad = "no scout rune → text line, no mini board"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

func _find_text(n: Node, t: String) -> bool:
	if n is Label and (n as Label).text == t:
		return true
	for c in n.get_children():
		if _find_text(c, t):
			return true
	return false

# 7f2 (set 202): the card shows what the held runes add at match start (web runeBonusAt) · merge targets of the open card get the gold frame ·
# a drag leaves the picked-up cell faint and a cancelled drag brings it back
func test_card_rune_merge_drag() -> String:
	var app := _app_tmp()
	app.start_new_run(7)
	var prep: Control = app.prep
	var ids := []
	for c in app.chars:
		if float(c["price"]) <= 3.0:
			ids.append(c["id"])
	var id: Variant = ids[0]
	var uid := 900.0
	for row in 3:
		for lane in 2:
			app.P["board"][row][lane] = {"uid": uid, "id": id, "level": 1.0, "perm": {}, "paid": 3.0}
			uid += 1.0
	app.P["uid"] = uid
	app.P["rn"]["bag"] = {"X5": 1.0} # ป้อมปราการ: front row HP +% · attack −%
	app.render()
	var bad := ""
	var hit: Variant = null
	for row in 3:
		for lane in 2:
			var rb: Variant = app.rune_bonus_at({"at": "board", "row": float(row), "lane": float(lane)})
			if rb is Dictionary and float(rb["maxHp"]) > 0.0 and float(rb["atk"]) < 0.0:
				hit = {"at": "board", "row": float(row), "lane": float(lane)}
	if hit == null:
		bad = "rune X5 must show HP + and attack − on a front unit (rune_bonus_at)"
	if bad == "" and app.rune_bonus_at({"at": "bench", "i": 0.0}) != null:
		bad = "bench units get no rune numbers (runes work on the board only)"
	if bad == "":
		prep.tapped(hit, prep.cells[prep._key(hit)])
		# set 398: the detail panel adds the rune numbers into its stats (no purple +rune labels any more)
		var cu: Dictionary = {"c": app.cm[id], "level": 1.0, "perm": {}, "rb": app.rune_bonus_at(hit)}
		var with_r: Dictionary = prep.dpanel._stats(cu, 1)
		cu["rb"] = null
		if not prep.card.visible or str(with_r) == str(prep.dpanel._stats(cu, 1)):
			bad = "the detail panel of that unit must count the rune numbers"
	if bad == "":
		# every board unit is the same Lv1 kind → the open card's unit has merge targets → gold frames on the others
		var framed := 0
		for k in prep.cells:
			if prep.cells[k].mergeable:
				framed += 1
		if framed == 0 or prep.cells[prep._key(hit)].mergeable:
			bad = "open card of a mergeable unit must frame its merge targets in gold (not itself) · framed %d" % framed
	if bad == "":
		prep.tapped({"at": "bench", "i": 4.0}, prep.cells["n_4"]) # empty cell closes the card
		for k in prep.cells:
			if prep.cells[k].mergeable:
				bad = "closing the card must clear the gold frames"
				break
	if bad == "":
		var src: Control = prep.cells[prep._key(hit)]
		var m0: Color = src.modulate
		prep.drag_started(hit)
		if src.modulate.a > 0.5:
			bad = "the dragged cell must be empty"
		prep.drag_ended()
		if bad == "" and src.modulate != m0:
			bad = "a cancelled drag must restore the cell"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 207 P0 (owner bug after set 206): while dragging, only the cell under the pointer shows "drop ok";
# arena cells draw no 2D frame (the tile rim shows it); the picked-up unit's sprite is dimmed until drop / cancel
func test_drag_one_hover() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	_board_one(app)
	app.prep.render()
	var prep: Control = app.prep
	var bad := ""
	var from := {"at": "board", "row": 0.0, "lane": 0.0}
	var data := {"ref": from}
	prep.drag_started(from)
	var spr: Variant = app.stage.unit("prep", "b_0_0")
	if spr == null or spr["spr"].layers != 0 or spr["shadow"].layers != 0: # 339zzl (owner B1): its tile is empty while it is held
		bad = "the picked-up unit must leave its tile while dragging"
	var a: Control = prep.cells["b_1_0"]
	var b: Control = prep.cells["b_2_1"]
	a._can_drop_data(Vector2.ZERO, data)
	b._can_drop_data(Vector2.ZERO, data)
	if bad == "" and (a.drop_ok or not b.drop_ok):
		bad = "only the last hovered cell may show drop ok (a %s · b %s)" % [a.drop_ok, b.drop_ok]
	if bad == "":
		var st: StyleBoxFlat = b.get_theme_stylebox("panel")
		if st != null and (st.border_width_top > 0 or st.draw_center and st.bg_color.a > 0.0):
			bad = "arena cells draw no 2D frame (the tile rim shows the state)"
	if bad == "":
		prep._unhover_if_left(Vector2(-500, -500))
		if b.drop_ok:
			bad = "leaving the cell (pointer elsewhere) must clear its drop ok"
	prep.drag_ended()
	if bad == "" and spr != null and (spr["spr"].layers == 0 or spr["shadow"].layers == 0):
		bad = "a cancelled drag must bring the unit back"
	for k in prep.cells:
		if bad == "" and prep.cells[k].drop_ok:
			bad = "no cell keeps drop ok after the drag (%s)" % k
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 207 (user B2) · set 323 (owner G1 + A1): the prep layout lives ONLY in scenes/prep_layout.tscn + the shop theme (owner edits
# them in the Godot editor); code never moves the shop parts, there is no reset tool / code layout, and a part the owner deleted only
# disappears (stand-in), the screen still renders and plays
func test_prep_layout_scene() -> String:
	var ps: Variant = load("res://scenes/prep_layout.tscn")
	if not ps is PackedScene:
		return "scenes/prep_layout.tscn must exist"
	if FileAccess.file_exists("res://tools/make_prep_layout.gd"):
		return "the scene-overwriting reset tool stays deleted (set 323 A1)"
	var Prep: GDScript = load("res://scripts/ui/prep.gd")
	var tmp: Control = Prep.new()
	var code_lay := tmp.has_method("build_layout") or tmp.has_method("_space321")
	tmp.free()
	if code_lay:
		return "prep.gd must not lay the screen out in code (build_layout / _space321)"
	var app := _app_tmp()
	app.start_new_run(4242)
	_board_one(app)
	app.prep.render()
	var lay: Control = app.prep.get_node("Layout")
	var bad := ""
	if not (lay.theme is Theme) or not lay.theme.resource_path.ends_with("shop_theme.tres"):
		bad = "the layout root carries data/ui_shop/shop_theme.tres"
	for nm in ["Top", "Field", "Tray", "HudButtons", "Bench", "ShopOdds", "Reroll", "Lock", "Dock", "Shop", "Fight", "TribeRow",
			"ShopPlate", "OddsTag", "BenchTray", "Info", "ChipGold", "ChipWins", "ChipHearts", "HudTitle"]:
		if bad == "" and app.prep.find_child(nm, true, false) == null:
			bad = "the loaded layout lost %s" % nm
	# set 208 (user B1): the owner drags every big part — none may sit inside an auto row (a Container locks position + size)
	for nm in ["Info", "ChipGold", "HudButtons", "MsgBar", "Bench", "ShopOdds", "Reroll", "Lock", "Dock", "Fight", "TribeRow"]:
		var n: Node = app.prep.find_child(nm, true, false)
		if bad == "" and n != null and n.get_parent() is Container:
			bad = "%s sits in an auto row (%s) — the owner cannot drag it" % [nm, n.get_parent().name]
	# after render the shop parts keep exactly the offsets saved in the scene (G1: code fills data only)
	var ref: Control = (ps as PackedScene).instantiate()
	for path in ["Top/ShopPlateFill", "Top/ShopPlate", "Top/OddsClip/OddsTagFill", "Top/OddsClip/OddsTag", "Top/ChipGold", "Top/Reroll", "Top/Reroll/Row", "Top/Lock", "Top/Dock",
			"Tray/BenchTray", "Tray/Bench", "Tray/Info", "Tray/Fight"]: # TribeRow grows with the tribe count · FightTitle + Swords are centred by the text width (339zs, prep.gd _fit_fight)
		var a := lay.get_node_or_null(path) as Control
		var b := ref.get_node_or_null(path) as Control
		if bad == "" and (a == null or b == null):
			bad = "%s missing" % path
		elif bad == "":
			for side in ["offset_left", "offset_top", "offset_right", "offset_bottom"]:
				if absf(float(a.get(side)) - float(b.get(side))) > 0.001:
					bad = "code moved %s (%s %s → %s)" % [path, side, b.get(side), a.get(side)]
					break
	ref.free()
	# a copy with parts deleted
	var p2: Control = Prep.new()
	var lay2: Control = (ps as PackedScene).instantiate()
	for nm in ["Reroll", "TribeRow", "ShopOdds", "DiffBtn", "Lock"]:
		var n: Node = lay2.find_child(nm, true, false)
		n.get_parent().remove_child(n)
		n.free()
	p2.app = app
	p2.add_child(lay2)
	p2._style_tree(lay2)
	p2._bind(lay2)
	p2.card = load("res://scripts/ui/unit_card.gd").new()
	p2.add_child(p2.card)
	p2._build_menu()
	p2.render()
	if bad == "" and (p2.btn_reroll.get_parent() != null or p2.tribe_btn.get_parent() != null or p2.btn_lock.get_parent() != null):
		bad = "deleted parts get stand-ins outside the tree"
	if bad == "" and p2.cells.size() != 6 + 5 + int(R.RULES()["shop"]["bench"]) + 1: # board + shop + bench + the extra slot
		bad = "cells are still made without those parts (%d)" % p2.cells.size()
	p2.free()
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 205 (user E1/A1) · set 206 (3D, C1): the shared arena camera move — pure helpers + the screens still hold their named parts
func test_arena_move() -> String:
	var AR := load("res://scripts/ui/arena.gd")
	if AR.ease_k(0.0) != 0.0 or AR.ease_k(1.0) != 1.0 or absf(AR.ease_k(0.5) - 0.5) > 0.0001 or AR.ease_k(2.0) != 1.0:
		return "ease_k must run 0 → 1, half at the middle, clamped"
	var inner := VBoxContainer.new()
	var h: Control = AR.hold(inner, "Top")
	AR.slide(h, 30.0)
	if inner.position.y != 30.0 or float(h.get_meta("dy")) != 30.0:
		h.free()
		return "slide must move the held part"
	h.free()
	var app := _app()
	var bad := ""
	if app.world == null or app.world.blocker.get_parent() != app or app.world.visible or app.world.blocker.visible:
		bad = "World + its blocker must be in the app and hidden while idle"
	elif app.zoom_s != 0.0:
		bad = "headless runs must move instantly (zoom_s 0)"
	elif app.prep.top_hold.name != "Top" or app.prep.tray_hold.name != "Tray" or app.prep.find_child("Board", true, false) == null \
			or app.prep.find_child("Bench", true, false) == null or app.prep.find_child("Dock", true, false) == null or app.prep.field.name != "Field":
		bad = "prep lost a named part (Top/Tray/Board/Bench/Dock/Field)"
	elif app.battle.field.name != "Field" or app.battle.top_hold.find_child("Clock", true, false) == null or app.battle.top_hold.find_child("SpeedCycle", true, false) == null or app.battle.find_child("Skip", true, false) != null:
		bad = "battle lost a named part (Field / Clock + SpeedCycle in Top; no Skip since set 325 B2)"
	app.queue_free()
	return "ok" if bad == "" else bad

# set 206 (user A2/C1): the 3D arena — projection = Camera3D math, the fitted camera frames the board inside its target,
# prep pose shows your half (enemy off to the right), battle pose shows both; units become sprites; cells sit on projected slots
func test_unit_shadows() -> String: # set 240: asset-hub shadow file — validated, clamped, feet only on the matching texture size
	var ST := load("res://scripts/ui/stage3d.gd")
	ST.load_shadows({"lift": 9, "units": {"WN-1": {"feet": [0.25, 0.8], "size": [200, 100], "oval": {"dx": 5, "w": 0.5, "h": "x", "a": 0.4}, "cast": {"len": 1.2}}, "BAD": "nope"}})
	var s: Dictionary = ST.unit_shadow("WN-1")
	if not (is_equal_approx(s["dx"], 1.0) and is_equal_approx(s["w"], 0.5) and is_equal_approx(s["h"], 0.45) and is_equal_approx(s["a"], 0.0) and is_equal_approx(s["len"], 1.2)):
		return "oval/cast values must be clamped, bad ones fall back to defaults, oval strength always 0 (owner rule): %s" % str(s)
	if ST.unit_shadow("BAD") != ST.SHADOW_DEF or ST.unit_shadow("HL-1") != ST.SHADOW_DEF:
		return "a broken or missing unit entry must use the default shadow"
	if ST.feet_shift(s, Vector2i(32, 32), 1.7, false) != Vector3.ZERO:
		return "feet must not move a sprite whose texture size differs from the one the owner set it on"
	var sh: Vector3 = ST.feet_shift(s, Vector2i(200, 100), 1.7, false)
	if not (is_equal_approx(sh.x, 0.25 * 3.4) and sh.y < 0.0):
		return "feet at x 25 %% must shift the sprite right by a quarter of its width and down to the ground line: %s" % str(sh)
	if not is_equal_approx(ST.feet_shift(s, Vector2i(200, 100), 1.7, true).x, -sh.x):
		return "the flipped (enemy) sprite must mirror the feet shift"
	ST.load_shadows({})
	if ST.unit_shadow("WN-1") != ST.SHADOW_DEF:
		return "an empty file must reset to defaults"
	ST.load_shadows() # back to the real data file for the tests that follow
	return "ok"

func test_stage3d() -> String:
	var ST := load("res://scripts/ui/stage3d.gd")
	var vp := Vector2(854, 480)
	var xf := Transform3D(ST.cam_basis(), Vector3(0, 9, 14))
	var fwd: Vector3 = -ST.cam_basis().z
	var mid: Vector2 = ST.project(xf.origin + fwd * 10.0, xf, vp)
	if mid.distance_to(vp / 2.0) > 0.01:
		return "a point straight ahead must land in the screen centre (%s)" % str(mid)
	var near: Vector2 = ST.project(ST.slot_pos(0, 0, 1), xf, vp)
	var far: Vector2 = ST.project(ST.slot_pos(0, 0, 0), xf, vp)
	if not (near.y > far.y):
		return "lane 1 (near) must draw below lane 0 (far)"
	if not (ST.project(ST.slot_pos(0, 2, 0), xf, vp).x < ST.project(ST.slot_pos(0, 0, 0), xf, vp).x):
		return "your back column must sit left of your front column"
	var tgt := Rect2(10, 60, 834, 300)
	var pr: Transform3D = ST.fit_pose(ST.side_points([0]), tgt, vp)
	var r: Rect2 = ST.rect_of(ST.side_points([0]), pr, vp)
	if not tgt.grow(1.5).encloses(r) or (absf(r.size.x - tgt.size.x) > 2.0 and absf(r.size.y - tgt.size.y) > 2.0):
		return "fit_pose must fill the target on one axis and stay inside it: %s in %s" % [str(r), str(tgt)]
	if pr.basis != ST.cam_basis():
		return "the camera never turns (angle A, user C1)"
	var foe: Rect2 = ST.rect_of(ST.side_points([1]), pr, vp)
	if foe.get_center().x < tgt.end.x:
		return "in the prep pose the enemy half sits right of your half, mostly past the board target: foe %s mine %s" % [str(foe), str(r)]
	var bt: Transform3D = ST.fit_pose(ST.side_points([0, 1]), tgt, vp)
	if not tgt.grow(1.5).encloses(ST.rect_of(ST.side_points([0, 1]), bt, vp)):
		return "the battle pose must hold both halves"
	if (bt.origin - ST.side_points([0, 1])[0]).length() <= (pr.origin - ST.side_points([0])[0]).length() * 0.9 and bt.origin.z <= pr.origin.z:
		return "the battle pose must stand farther back than the prep pose (dolly out)"
	var app := _app_tmp()
	var bad := ""
	app.start_new_run(4242)
	_board_one(app)
	app.prep.render()
	if app.stage == null or app.stage.get_parent() != app or app.stage.cam == null:
		bad = "the app must hold the Stage with its camera"
	elif app.stage.count("prep") != 1:
		bad = "one board unit = one sprite in the prep group (got %d)" % app.stage.count("prep")
	elif app.prep.cells["b_0_0"].find_child("Mon", true, false) != null or app.prep.cells["b_0_0"].find_child("TextureRect", true, false) != null:
		bad = "a board cell draws nothing of its own (set 212: the sprite + its 3D foot marks are the unit)"
	elif (app.stage.unit("prep", "b_0_0")["spr"].find_child("FootStars", false, false) != null) != app.stage.FLOOR_MARKS:
		bad = "foot stars + tribe shape follow FLOOR_MARKS (set 325 B1: off = flat ground)"
	elif app.prep.cells["n_0"].stage_slot.size() != 0:
		bad = "bench cells stay 2D (no stage slot)"
	if bad == "":
		app.refit_stage()
		app.stage.set_k(0.0)
		var c0: Control = app.prep.cells["b_0_0"]
		var want: Rect2 = app.stage.slot_rect(0, 0, 0)
		if app.size.x > 4.0 and c0.get_global_rect().position.distance_to(want.position) > 1.0:
			bad = "the board cell must sit on its projected slot rect"
	if bad == "": # set 207 P1: prep pose = only your half; the enemy tiles rise in with the dolly
		if app.stage.foe_tiles.size() != (12 if app.stage.FLOOR_MARKS else 6) or app.stage.foe_tiles.any(func(it): return it[0].visible):
			bad = "at the prep pose the 6 enemy rims (+ 6 tiles when FLOOR_MARKS) must be hidden (%d)" % app.stage.foe_tiles.size()
		app.stage.set_k(1.0)
		if bad == "" and app.stage.foe_tiles.any(func(it): return absf(it[0].position.y - float(it[1])) > 0.0001 or it[0].visible == it[0].name.begins_with("Rim")):
			bad = "at the battle pose the enemy tiles stand in place (their rims stay hidden until a state lights them, set 212 C1)"
		app.stage.set_k(0.0)
	if bad == "":
		app._on_fight()
		var n_battle: int = app.stage.count("battle")
		var n_units: int = app.battle.view.units.size()
		if n_battle != n_units or n_battle < 2:
			bad = "every battle unit (both sides) needs a sprite (%d sprites, %d units)" % [n_battle, n_units]
		elif app.stage.shown != "battle":
			bad = "the battle screen shows the battle group"
	app.queue_free()
	return "ok" if bad == "" else bad

# set 325 (plan-set325 step 2): the code numbers = the r38 arena scene (GameCam + 12 Slots markers); prep lens fits PREP_BAND
func test_stage_r38() -> String:
	var ST := load("res://scripts/ui/stage3d.gd")
	if not ResourceLoader.exists(ST.ARENA):
		return "the r38 arena scene must exist (%s)" % ST.ARENA
	var ar: Node3D = (load(ST.ARENA) as PackedScene).instantiate()
	var bad := ""
	var gc := ar.get_node_or_null("GameCam") as Camera3D
	if gc == null:
		bad = "the arena keeps its GameCam (editor helper)"
	elif gc.position.distance_to(ST.BATTLE_POS) > 0.001 or absf(gc.fov - ST.FOV) > 0.001 or absf(rad_to_deg(-gc.rotation.x) - ST.PITCH) > 0.01:
		bad = "GameCam must match BATTLE_POS / FOV / PITCH (%s fov %s pitch %s)" % [str(gc.position), str(gc.fov), str(rad_to_deg(-gc.rotation.x))]
	for s in 2:
		for row in 3:
			for lane in 2:
				var m := ar.get_node_or_null("Slots/S%d_%d_%d" % [s, row, lane]) as Node3D
				if bad == "" and (m == null or m.position.distance_to(ST.slot_pos(s, row, lane)) > 0.001):
					bad = "slot marker S%d_%d_%d must sit on slot_pos" % [s, row, lane]
	ar.free()
	if bad == "":
		var vp := Vector2(854, 480)
		var pl: Array = ST.prep_lens(vp)
		var r: Rect2 = ST.rect_of(ST.side_points([0]), Transform3D(ST.cam_basis(), pl[0]), vp, pl[1], pl[2])
		var tgt := Rect2(ST.PREP_BAND.position * vp, ST.PREP_BAND.size * vp)
		# the crop is clamped inside the battle view (no card edge, same as the v47 sample), so the half may sit left of the band
		var fill := absf(r.size.x - tgt.size.x) <= 2.0 or absf(r.size.y - tgt.size.y) <= 2.0
		if float(pl[1]) < 1.0 or not fill or not Rect2(Vector2.ZERO, vp).encloses(r):
			bad = "the prep lens must zoom in, fill PREP_BAND on one axis and stay on screen: %s band %s (x%s)" % [str(r), str(tgt), str(pl[1])]
	return "ok" if bad == "" else bad

# set 325 step 4 (owner C1 + hub rule set 268): arena units use the hub picture, size k, flip, feet, idle order (every frame the same time, art-style V3.8)
func test_stage_hub_units() -> String:
	var ST := load("res://scripts/ui/stage3d.gd")
	# idle order: 8 frames x 150 ms, every frame held ms (set 396, art-style V3.8); ping-pong 1..n..2
	var seq := []
	for i in 12:
		seq.append(ST.idle_frame(8, 150.0, false, 0.001 + 0.15 * i))
	if seq != [0, 1, 2, 3, 4, 5, 6, 7, 0, 1, 2, 3]:
		return "idle order, equal hold: %s" % str(seq)
	var pp := []
	for i in 9:
		pp.append(ST.idle_frame(4, 100.0, true, 0.001 + 0.1 * i))
	if pp != [0, 1, 2, 3, 2, 1, 0, 1, 2]:
		return "ping-pong order: %s" % str(pp)
	var st: Node3D = ST.new()
	st.build()
	var bad := ""
	for cid in ["HL-1", "HL-3"]:
		var m: Dictionary = ST.stage_meta(cid)
		var us: Dictionary = ST.unit_shadow(cid)
		if m.is_empty() or float(us["k"]) <= 0.0:
			bad = "%s needs an arena picture + hub size (units_stage.json / unit_shadows.json scale)" % cid
			break
		st.add_unit("battle", {"id": cid, "side": 1, "row": 0, "lane": 0, "c": {"id": cid, "tribe": ""}})
		var s: Sprite3D = st.unit("battle", cid)["spr"]
		if s.hframes != int(m["n"]) or absf(s.pixel_size - ST.wpp() * float(us["k"])) > 0.000001:
			bad = "%s: frames %d (want %d) pixel %f (want %f)" % [cid, s.hframes, int(m["n"]), s.pixel_size, ST.wpp() * float(us["k"])]
		elif s.flip_h != (true != bool(us["mirror"])):
			bad = "%s: the enemy faces left unless the hub flip is on" % cid
		elif st.arena_loaded and st.unit("battle", cid)["shadow"].get_node_or_null("SunShadow") == null:
			bad = "%s: a sun shadow must lie under the unit on the r38 arena" % cid
	st.free()
	return "ok" if bad == "" else bad

# set 212 (note 12 + C1): tile rims hidden at rest, all own-side rims while a unit is dragged, a lit rim always shows
func test_rims_drag_only() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	_board_one(app)
	app.prep.render()
	var st: Node3D = app.stage
	var own := func() -> Array: return st.rims.keys().filter(func(k): return str(k).begins_with("0:") and k != st.XK).map(func(k): return st.rims[k])
	var bad := ""
	if own.call().size() != 6 or own.call().any(func(m): return m.visible):
		bad = "own rims must be hidden at rest"
	app.prep.drag_started({"at": "board", "row": 0.0, "lane": 0.0})
	if bad == "" and own.call().any(func(m): return not m.visible):
		bad = "every own rim shows while a unit is dragged"
	app.prep.drag_ended()
	if bad == "" and own.call().any(func(m): return m.visible):
		bad = "rims hide again after the drag"
	st.tint(0, 1, 1, Color.RED)
	if bad == "" and not st.rims["0:1:1"].visible:
		bad = "a lit rim shows without a drag"
	st.tint(0, 1, 1, null)
	if bad == "" and st.rims["0:1:1"].visible:
		bad = "an unlit rim hides again"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 213 (R1+R2): next-round gold on the gold chip · "drop here to sell +N" over the shop only while an own unit is dragged ·
# HUD buttons = Kenney pixel icon + number · set 323: reroll / lock / Fight = painted frames (NineFrame) from the theme pieces
# 339zza: the plate's gold line + edge are read from the picture itself, so a new shop panel picture cannot move them unnoticed
# (339zp did: the card shadow ran past the gold line again, the detail panel slid 40 px down)
func _shop_plate_edge_bad(app: Node) -> String:
	var p: Control = app.prep
	var sp := p.find_child("ShopPlate", true, false) as Control
	var img := Image.load_from_file(ProjectSettings.globalize_path((sp.get("texture") as Texture2D).resource_path))
	var h := img.get_height()
	var x := img.get_width() / 2
	var edge := h # first row under the plate (from here down only the soft shadow)
	while edge > 0 and img.get_pixel(x, edge - 1).a < 0.97:
		edge -= 1
	var line := edge # top row of the gold line: yellow rows right above the dark rim
	var seen := false
	for y in range(edge - 1, edge - 40, -1):
		var c := img.get_pixel(x, y)
		if c.r > c.b + 0.01 and c.r > 0.1:
			seen = true
			line = y
		elif seen and c.r < c.b:
			break
	if not seen:
		return "shop panel picture: no gold line found above its bottom edge"
	# both in picture rows (this test has no window, so no screen pixels)
	var fr: Rect2 = sp.call("frame_rect")
	var per := fr.size.y / float(h)
	var cut: float = (float(p.get_node("ShopCard3D").call("line_ui")) - fr.position.y) / per
	if cut > line + 0.5 or cut < line - 4.0:
		return "a lifted shop card's shadow must stop at the gold line: cut at picture row %.1f, line at %d" % [cut, line]
	var end: float = (float(p.dpanel._shop_end(sp)) - sp.get_global_rect().position.y - fr.position.y) / per
	if absf(end - edge) > 4.0:
		return "the detail panel must hang from the shop plate's own edge: picture row %.1f, edge at %d" % [end, edge]
	return ""

func test_prep_set213_parts() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	_board_one(app)
	app.prep.render()
	var p: Control = app.prep
	var bad := ""
	if not p.next_gold.text.contains(TH.ui_text("g_next_gold", {"g": ""}).strip_edges()):
		bad = "gold chip must show the next-round income: '%s'" % p.next_gold.text
	elif p.sell_hint.visible:
		bad = "sell hint must be hidden at rest"
	if bad == "":
		p.drag_started({"at": "board", "row": 0.0, "lane": 0.0})
		if not p.sell_hint.visible or not p._sell_lbl2.text.contains("+"):
			bad = "sell hint must show with the refund while an own unit is dragged"
		var edge: Image = p._sell_edge.texture.get_image()
		if edge.get_pixel(edge.get_width() / 2, edge.get_height() / 2).a > 0.02:
			bad = "sell zone border copy must be see-through in the middle (the shop shows behind it)"
		p.drag_ended()
		if bad == "" and p.sell_hint.visible:
			bad = "sell hint hides after the drag"
	if bad == "": # 339zz: a bought shop slot = no line, the paw on its centre
		var was: Dictionary = app.P["shop"][0]
		app.P["shop"][0] = {"id": null, "locked": false}
		app.render()
		var es := (p.cells["s_0"] as Control).find_child("EmptySlot", true, false) as Panel
		var paw := es.get_node_or_null("Paw") as TextureRect if es != null else null
		if paw == null or paw.texture == null:
			bad = "bought shop slot must show the paw"
		elif (es.get_theme_stylebox("panel") as StyleBoxFlat).border_width_left != 0:
			bad = "bought shop slot must have no line"
		elif absf(paw.offset_left + paw.offset_right) > 0.01 or absf(paw.offset_top + paw.offset_bottom) > 0.01:
			bad = "bought shop slot: the paw must sit on the slot's centre"
		app.P["shop"][0] = was
		app.render()
	if bad == "":
		bad = _shop_plate_edge_bad(app)
	if bad == "":
		for path in ["Reroll/Frame", "Lock/Frame", "Fight/Frame"]:
			var f := p.find_child(path.get_slice("/", 0), true, false)
			var fr: Node = f.get_node_or_null(path.get_slice("/", 1)) if f != null else null
			if not (fr is NineFrame) or (fr as NineFrame).texture == null:
				bad = "%s must be a painted NineFrame with its picture" % path
				break
	if bad == "":
		for k in ["rune", "enemy", "legend", "atk", "hp", "cd"]:
			if TH.uicon(k) == null:
				bad = "pixel icon data/ui_icons/%s.png must load" % k
				break
	if bad == "" and (p.btn_runes.icon == null or p.btn_runes.text.contains(TH.ui_text("rune"))):
		bad = "rune button = icon + number (the word moves to the tooltip)"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 323 (sample r36h B1): the Lock button locks / unlocks the whole shop; the padlock picture follows the shop state on every
# render (note 300 bug: it went stale) · a locked card gets the gold ring · lock_tapped still toggles one slot
func test_shop_lock_all() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	app.prep.render()
	var p: Control = app.prep
	var bad := ""
	var open_t: String = p.lock_icon.texture.resource_path
	if not open_t.ends_with("icon_lock_open_s336t.png"):
		bad = "a fresh shop shows the open padlock (%s)" % open_t
	if bad == "":
		p.btn_lock.pressed.emit()
		for s in app.P["shop"]:
			if s.get("id") != null and not bool(s.get("locked", false)):
				bad = "the Lock button locks every card"
		if bad == "" and not p.lock_icon.texture.resource_path.ends_with("icon_lock_s336t.png"):
			bad = "all locked → closed padlock"
	if bad == "":
		var cell: Control = p.cells["s_1"]
		var sb: Variant = cell.get_theme_stylebox("panel")
		if sb is StyleBoxFlat and (sb as StyleBoxFlat).border_width_top >= 2 and (sb as StyleBoxFlat).border_color.a > 0.0:
			bad = "a locked shop card draws no ring (set 325 step 8, owner D4)"
	if bad == "":
		p.btn_lock.pressed.emit()
		for s in app.P["shop"]:
			if bool(s.get("locked", false)):
				bad = "a second press unlocks every card"
	if bad == "":
		app.do_lock(0) # locked card by card → the padlock keeps the button's own state (s339t A1), open here
		for i in range(1, app.P["shop"].size()):
			if app.P["shop"][i].get("id") != null:
				app.do_lock(i)
		p.render()
		if not p.lock_icon.texture.resource_path.ends_with("icon_lock_open_s336t.png"):
			bad = "cards locked one by one must not close the padlock"
	if bad == "":
		p.lock_tapped({"at": "shop", "i": 1.0})
		if bool(app.P["shop"][1].get("locked", false)):
			bad = "lock_tapped toggles that one slot"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 212 · set 323 (sample r36h): tribe column = one painted row per tribe on the team (coin + count), reached tribes first, a divider,
# then the not-yet-reached ones greyed · bench = 5 sockets: "+" when empty, hub picture + stars when filled
func test_tribe_row_bench_list() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	var bad := ""
	app.prep.render()
	if app.prep.tribe_btn.visible:
		bad = "no units → no tribe rows"
	_board_one(app)
	app.prep.render()
	var rows: Array = app.prep.tribe_chips.get_children()
	if bad == "" and (not app.prep.tribe_btn.visible or rows.is_empty()):
		bad = "a unit on the board shows its tribe row"
	if bad == "":
		var l: Label = rows[0].get_node_or_null("Box/Count")
		if l == null or l.text != "1" or not str(rows[0].name).begins_with("R_"):
			bad = "row = R_<tribe> with the count (got %s)" % (l.text if l != null else "none")
		elif rows[0].get_node_or_null("Emblem") == null or not str((rows[0].get_node("Emblem") as TextureRect).texture.resource_path).ends_with("_0.png"):
			bad = "1 unit = tribe not reached → the dark (tier 0) emblem"
	if bad == "" and (app.prep.next_step(99.0) != float(R.RULES()["tribeSteps"][-1])):
		bad = "past the top step the next step stays the top step"
	# set 339q (owner A1, s339o): bench = hand of shop cards — an empty slot is hidden, a filled one is a shop card + "ม้านั่ง n/m"
	var h: Control = app.prep.bench_hand
	var c0: Control = app.prep.cells["n_0"]
	if bad == "" and (h == null or c0.get_parent() != h or c0.visible):
		bad = "the bench is the card hand and an empty slot is hidden"
	if bad == "" and (h.get_node_or_null("BenchDrop") == null or not app.prep._bench_can_drop(Vector2.ZERO, {"ref": {"at": "shop", "i": 1.0}})):
		bad = "the hand area takes a drop while the bench has a free slot"
	app.do_buy(1, null) # slot 0 was bought by _board_one
	var sc: Control = c0.get_node_or_null("ShopCard")
	if bad == "" and (not c0.visible or sc == null or not sc.visible or (sc.get_node("Card/ClipMask/Pic") as PicBox).texture == null):
		bad = "a filled bench slot shows the shop card with the picture"
	h._process(0.0)
	var cnt := h.get_node("BenchCount") as Label
	if bad == "" and cnt.text != "ม้านั่ง 1/%d" % int(R.RULES()["shop"]["bench"]):
		bad = "count under the hand = ม้านั่ง 1/<bench> (got %s)" % cnt.text
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 339f (plan-set339 step 6, owner r5 K1 + C1): tribe column closed = emblems only; tap the strip → open rows (count box only
# for reached tribes, name, steps); tap a row → that tribe's popup + the column closes; a tap elsewhere closes it; tribes with 0
# units are not listed (E1); reached tribes first, then the divider, then the rest
func test_tribe_column_toggle() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	var p: Control = app.prep
	var bad := ""
	_board_one(app)
	app.do_buy(1, null)
	p.render()
	var rows: Array = p.tribe_chips.get_children()
	var have := 0
	for t in T.count_tribes(SH.team_entries(app.P), app.cm).values():
		if float(t) > 0.0:
			have += 1
	var nrows := rows.filter(func(r): return str(r.name).begins_with("R_")).size()
	if nrows != have:
		bad = "one row per tribe with units (%d rows, %d tribes)" % [nrows, have]
	if bad == "" and (p.tribes_open or (rows[0].get_node("Name") as CanvasItem).visible or (rows[0].get_node("Plate") as CanvasItem).visible):
		bad = "closed column = emblems only"
	if bad == "":
		p.tribe_btn.pressed.emit()
		rows = p.tribe_chips.get_children()
		if not p.tribes_open or not (rows[0].get_node("Name") as CanvasItem).visible or not (rows[0].get_node("Steps") as CanvasItem).visible:
			bad = "tap the strip → open rows with name + steps"
		elif (rows[0].get_node("Box") as CanvasItem).visible:
			bad = "a not-reached tribe has no count box"
	if bad == "":
		var got := [""]
		p.open_tribe.connect(func(t: String) -> void: got[0] = t)
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		var want := str(rows[0].name).trim_prefix("R_")
		(rows[0] as Control).gui_input.emit(ev)
		if got[0] != want or p.tribes_open:
			bad = "tap an open row → popup of that tribe (%s, got %s) and the column closes" % [want, got[0]]
	if bad == "":
		p.tribes_open = true
		p.render()
		var ev2 := InputEventMouseButton.new()
		ev2.button_index = MOUSE_BUTTON_LEFT
		ev2.pressed = true
		ev2.global_position = Vector2(600, 300)
		p._input(ev2)
		if p.tribes_open:
			bad = "a tap outside the open column closes it"
	app.queue_free()
	_cleanup()
	return "ok" if bad == "" else bad

# set 212 (security part 4): shipped data files carry no dev notes ("_note" / "about" keys) · tone.json only overrides known tokens
func test_data_no_dev_notes() -> String:
	for f in DirAccess.get_files_at("res://data"):
		if not f.ends_with(".json"):
			continue
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + f))
		if d is Dictionary:
			for k in d:
				if str(k).begins_with("_") or str(k) == "about":
					return "data/%s ships a dev note key '%s'" % [f, k]
	var tone: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/tone.json"))
	var col: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/colours.json"))
	for m in ["light", "dark"]:
		for k in tone[m]:
			if not col[m].has(k) or not Color.html_is_valid(str(tone[m][k])):
				return "tone.json %s.%s must override an existing colour token with a valid colour" % [m, k]
	return "ok"

# set 339 (owner A2c): rune แผงใหญ่ → 6–8 shop slots: one cell per entry, reroll / lock icon-only (70 units, 70-unit frame bakes),
# cards shrink evenly from 7 slots; back to 5 → the scene's own spots and full-size cards return
func test_shop_icon_only_above_5() -> String:
	var app := _app_tmp()
	app.start_new_run(4242)
	var p: Control = app.prep
	var base: Array = app.P["shop"].duplicate(true)
	var rr: Control = p.btn_reroll
	var w5 := rr.offset_right - rr.offset_left
	var row := rr.get_node("Row") as Control
	for n in [7, 5]:
		var sh: Array = []
		for k in n:
			sh.append((base[k % base.size()] as Dictionary).duplicate(true))
		app.P["shop"] = sh
		p.render()
		if p.shop_row.get_child_count() != n:
			return "%d shop entries → %d cells" % [n, p.shop_row.get_child_count()]
		var w := rr.offset_right - rr.offset_left
		if n > 5:
			if row.visible or absf(w - 70.0) > 0.01:
				return "7 slots: reroll should be icon-only 70 units (row %s, width %s)" % [row.visible, w]
			var fr: Variant = (rr.get_node("Frame") as Control).get("texture")
			if fr == null or not str((fr as Texture2D).resource_path).ends_with("m339_reroll_icon_border.png"):
				return "7 slots: reroll frame is not the 70-unit bake"
			var c := p.shop_row.get_child(n - 1) as Control
			c.size = Vector2(90, 92) # what the row gives a cell at 7 slots
			var cd := c.get_node("ShopCard/Card") as Control
			if cd.scale.x >= 1.0:
				return "7 slots: the last card did not shrink (scale %s)" % cd.scale.x
		else:
			if not row.visible or absf(w - w5) > 0.01:
				return "back to 5 slots: reroll did not get its scene width back (%s vs %s)" % [w, w5]
			var cd := p.shop_row.get_child(0).get_node("ShopCard/Card") as Control
			if cd.scale != Vector2.ONE:
				return "back to 5 slots: card still scaled"
	return "ok"

# set 339e (plan-set339 step 4): the gui327 shop card — stat chips in owner order (px12s icon + px_num digits, 0 = hidden,
# hits only when > 1), outlined tribe glyph, 2nd glyph for a dual tribe, 1.2K short numbers, no old pills
func test_shop_card_chips() -> String:
	var SC: GDScript = load("res://scripts/ui/shop_card.gd")
	for pr in [[1250, "1.2K"], [1000, "1K"], [12500, "12K"], [1500000, "1.5M"], [999, "999"], [2.5, "2.5"]]:
		if SC._n(pr[0]) != pr[1]:
			return "_n(%s) = %s, want %s" % [pr[0], SC._n(pr[0]), pr[1]]
	var card: Control = (load("res://scenes/shop_card.tscn") as PackedScene).instantiate()
	card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	card.size = Vector2(107, 92)
	var c := {"id": "x", "name": "Testname", "tribe": "เพลิงเผา", "extraTribes": ["สายฟ้า"], "rarity": "ตำนาน", "price": 5}
	card.fill(c, {"hp": 1250, "atk": 4, "multi": 1, "burn": 3, "shock": 0, "armor": 0, "heal": 0}, false, false, false)
	var chips := card.get_node("Card/Chips")
	var names := []
	for ch in chips.get_children():
		names.append(str(ch.name).trim_prefix("Px_"))
	if names != ["Chip_hp", "Chip_atk", "Chip_burn"]:
		card.free()
		return "chips %s, want hp atk burn (multi 1 and 0 stats hidden)" % [names]
	var num: Variant = chips.get_child(0).find_child("Num", true, false).get("text")
	var g2 := card.get_node("Card/Glyph2") as TextureRect
	var fr := card.get_node("Card/Frame") as TextureRect
	var bad := ""
	if num != "1.2K":
		bad = "hp chip reads %s, want 1.2K" % num
	elif not g2.visible or not str(g2.texture.resource_path).ends_with("glyphol_bolt.png"):
		bad = "dual tribe: 2nd glyph missing"
	elif not str(fr.texture.resource_path).ends_with("card_frame_r-legend.png"):
		bad = "rarity frame not set"
	elif card.get_node_or_null("Card/Pills") != null:
		bad = "old pill column still in the card"
	card.free()
	return bad if bad != "" else "ok"

# set 339zze (owner A1 B1 C1): while the bench has a free slot, letting go over any bench card ADDS the held one; only a card it
# can merge with now merges. A full bench still swaps, and a bench card dragged onto a board unit still swaps.
func test_bench_add_drop() -> String:
	_cleanup()
	var app := _app_tmp()
	app.start_new_run(4242)
	var bad := _bench_add_bad(app)
	app.queue_free()
	_cleanup()
	return bad if bad != "" else "ok"

func _bench_add_set(app: Control, bench: Array, board: Array) -> void: # ids, "" = empty · board = row 1 lane 0, row 0 lane 0
	var P: Dictionary = app.P
	for i in 6:
		P["bench"][i] = {"uid": 901.0 + i, "id": bench[i], "level": 1.0, "paid": 3.0, "perm": {}} if str(bench[i]) != "" else null
	for r in 3:
		for l in 2:
			P["board"][r][l] = null
	for i in 2:
		if str(board[i]) != "":
			P["board"][1 - i][0] = {"uid": 951.0 + i, "id": board[i], "level": 1.0, "paid": 3.0, "perm": {}}
	P["gold"] = 99.0
	P["uid"] = 990.0
	app.prep.render()

func _bench_add_ids(app: Control) -> Array:
	return app.P["bench"].map(func(u): return "" if u == null else "%s:%d" % [u["id"], int(u["level"])])

func _bench_add_drag(app: Control, from: Dictionary, to: String) -> bool: # through the cell itself, as Godot calls it → ring lit?
	var cell: Control = app.prep.cells[to]
	var data := {"ref": from}
	app.prep.drag_started(from)
	var ok: bool = cell._can_drop_data(Vector2.ZERO, data)
	var ring: bool = cell.drop_ok
	if ok:
		cell._drop_data(Vector2.ZERO, data)
	app.prep.drag_ended()
	return ring

func _bench_add_bad(app: Control) -> String:
	var P: Dictionary = app.P
	var f10 := {"at": "board", "row": 1.0, "lane": 0.0}
	var five := ["WN-2", "WN-7", "PT-1", "SF-6", "HL-1", ""]
	var l5 := ["WN-2:1", "WN-7:1", "PT-1:1", "SF-6:1", "HL-1:1"]
	# board unit over another card, slot 6 free
	_bench_add_set(app, five, ["PL-5", ""])
	var ring := _bench_add_drag(app, f10, "n_2")
	if _bench_add_ids(app) != ["WN-2:1", "WN-7:1", "PL-5:1", "PT-1:1", "SF-6:1", "HL-1:1"] or P["board"][1][0] != null: # 339zzm
		return "board unit over a card, slot 6 free: bench %s, board %s (want it in that place)" % [_bench_add_ids(app), P["board"][1][0]]
	if ring:
		return "adding lights the one card under the pointer"
	# the free slot is in the middle
	_bench_add_set(app, ["WN-2", "", "PT-1", "SF-6", "HL-1", "WN-7"], ["PL-5", ""])
	_bench_add_drag(app, f10, "n_5")
	if _bench_add_ids(app) != ["WN-2:1", "PT-1:1", "SF-6:1", "HL-1:1", "PL-5:1", "WN-7:1"]:
		return "free slot in the middle: bench %s" % [_bench_add_ids(app)]
	# the same kind, only 2 copies: added, not refused
	_bench_add_set(app, five, ["PT-1", ""])
	_bench_add_drag(app, f10, "n_2")
	if _bench_add_ids(app) != ["WN-2:1", "WN-7:1", "PT-1:1", "PT-1:1", "SF-6:1", "HL-1:1"]:
		return "2 copies: bench %s (want it added)" % [_bench_add_ids(app)]
	# 3 copies: on its own kind = merge (ring on that card), on another card = added
	_bench_add_set(app, five, ["PT-1", "PT-1"])
	ring = _bench_add_drag(app, f10, "n_2")
	var lv: Array = SH.all_units(P).filter(func(x): return x["u"]["id"] == "PT-1").map(func(x): return int(x["u"]["level"]))
	if lv != [2] or P["bench"][2] != null or P["bench"][5] != null: # the merged unit goes to the board (owner 7 Dec, s342zf)
		return "3 copies on the same card: PT-1 levels %s, bench %s (want one level 2 on the board)" % [lv, _bench_add_ids(app)]
	if not ring:
		return "a merge does not light its card"
	_bench_add_set(app, five, ["PT-1", "PT-1"])
	_bench_add_drag(app, f10, "n_3")
	if _bench_add_ids(app) != ["WN-2:1", "WN-7:1", "PT-1:1", "PT-1:1", "SF-6:1", "HL-1:1"]:
		return "3 copies on another card: bench %s (want it added)" % [_bench_add_ids(app)]
	# shop card over another card = bought into the free slot
	_bench_add_set(app, five, ["", ""])
	P["shop"][0] = {"id": "PL-5", "locked": false}
	_bench_add_drag(app, {"at": "shop", "i": 0.0}, "n_1")
	if P["bench"][1]["id"] != "PL-5" or P["gold"] >= 99.0 or P["bench"][2]["id"] != "WN-7":
		return "shop card over a card: bench %s, gold %s (want PL-5 bought into that place)" % [_bench_add_ids(app), P["gold"]]
	# 339zzm: bench card over a bench card = insert, both ways · the run log plays the same moves again
	_bench_add_set(app, five, ["PL-5", ""])
	P["shop"][0] = {"id": "WY-8", "locked": false}
	var start: Dictionary = P.duplicate(true)
	var n0: int = app.RLOG["ev"].size() if app.RLOG != null else -1
	_bench_add_drag(app, {"at": "bench", "i": 0.0}, "n_3")
	if _bench_add_ids(app) != ["WN-7:1", "PT-1:1", "SF-6:1", "WN-2:1", "HL-1:1", ""]:
		return "first card dragged onto the 4th: bench %s" % [_bench_add_ids(app)]
	_bench_add_drag(app, {"at": "bench", "i": 4.0}, "n_1")
	if _bench_add_ids(app) != ["WN-7:1", "HL-1:1", "PT-1:1", "SF-6:1", "WN-2:1", ""]:
		return "5th card dragged onto the 2nd: bench %s" % [_bench_add_ids(app)]
	_bench_add_drag(app, {"at": "shop", "i": 0.0}, "n_0")
	var RL := preload("res://scripts/runlog.gd")
	if n0 < 0 or app.RLOG["ev"].size() != n0 + 3:
		return "3 inserts made %s log lines" % (app.RLOG["ev"].size() - n0 if n0 >= 0 else "no log, 0")
	if RL.rl_check(app.RLOG) is String:
		return "the run log refuses an insert: %s" % RL.rl_check(app.RLOG)
	for e in app.RLOG["ev"].slice(n0):
		RL.rl_apply(start, e, app.chars)
	if JSON.stringify(start["bench"]) != JSON.stringify(P["bench"]) or start["gold"] != P["gold"]:
		return "the run log plays the inserts differently: %s, want %s" % [start["bench"], P["bench"]]
	# red = sale: never an add
	_bench_add_set(app, five, ["PL-5", ""])
	app.prep._drag_sell = true
	var sell_ok: bool = app.prep.can_drop(f10, {"at": "bench", "i": 2.0})
	app.prep._drag_sell = false
	if sell_ok:
		return "a red (sale) drag is taken by the bench"
	# full bench: swap as before, no buy
	_bench_add_set(app, ["WN-2", "WN-7", "PT-1", "SF-6", "HL-1", "WY-8"], ["PL-5", ""])
	ring = _bench_add_drag(app, f10, "n_2")
	if P["bench"][2]["id"] != "PL-5" or P["board"][1][0] == null or P["board"][1][0]["id"] != "PT-1" or not ring:
		return "full bench: no swap (bench %s, ring %s)" % [_bench_add_ids(app), ring]
	P["shop"][0] = {"id": "HL-7", "locked": false}
	ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "n_1")
	if P["bench"][1]["id"] != "WN-7" or P["gold"] != 99.0:
		return "full bench: the shop card was bought"
	if ring:
		return "full bench: a shop card over another card is marked as taken, but the drop is refused"
	# 339zzk (owner C1): the floor ring of a taken tile lights for a shop card only when it merges there
	ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_1_0")
	if ring or P["gold"] != 99.0:
		return "shop card over another board unit: tile lit %s, gold %s (want not lit, not bought)" % [ring, P["gold"]]
	P["shop"][0] = {"id": "PT-1", "locked": false}
	_bench_add_set(app, ["WN-2", "WN-7", "HL-7", "SF-6", "HL-1", "WY-8"], ["PT-1", ""])
	ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_1_0")
	if ring or P["board"][1][0]["level"] != 1.0:
		return "shop card over the same kind, 2 copies only: tile lit %s" % ring
	P["shop"][0] = {"id": "PT-1", "locked": false}
	_bench_add_set(app, ["PT-1", "WN-7", "HL-7", "SF-6", "HL-1", "WY-8"], ["PT-1", ""])
	ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_1_0")
	if not ring or P["board"][1][0]["level"] != 2.0:
		return "shop card = the 3rd copy over a board unit: tile lit %s, level %s (want lit + level 2)" % [ring, P["board"][1][0]["level"]]
	P["shop"][0] = {"id": "HL-7", "locked": false}
	ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_0_0")
	if not ring or P["board"][0][0] == null or P["board"][0][0]["id"] != "HL-7":
		return "shop card over an empty tile: tile lit %s (want lit + bought)" % ring
	# from the bench: onto a board unit = swap as before · onto another card = insert (339zzm)
	_bench_add_set(app, five, ["PL-5", ""])
	_bench_add_drag(app, {"at": "bench", "i": 1.0}, "b_1_0")
	if P["board"][1][0]["id"] != "WN-7" or P["bench"][1] == null or P["bench"][1]["id"] != "PL-5":
		return "bench card onto a board unit: no swap (bench %s)" % [_bench_add_ids(app)]
	_bench_add_set(app, five, ["", ""])
	_bench_add_drag(app, {"at": "bench", "i": 0.0}, "n_4")
	if _bench_add_ids(app) != ["WN-7:1", "PT-1:1", "SF-6:1", "HL-1:1", "WN-2:1", ""]:
		return "bench card onto the last bench card: not put there (bench %s)" % [_bench_add_ids(app)]
	return ""

# set 339zzd (owner E1 + F2): the bench has 6 slots — the 6th card is a real slot, a 7th buy is refused, and a run saved
# with 5 slots is not loaded (its data hash is another one; even with the right hash the bench length stops it)
func test_bench_six() -> String:
	_cleanup()
	var app := _app_tmp()
	app.start_new_run(4242)
	var bad := _bench_six_bad(app)
	app.queue_free()
	_cleanup()
	return bad if bad != "" else "ok"

func _bench_six_bad(app: Control) -> String:
	var P: Dictionary = app.P
	if int(R.RULES()["shop"]["bench"]) != 6 or P["bench"].size() != 6 or app.B["bench"].size() != 6:
		return "bench = %s slots, the run has %d, the bot %d (want 6)" % [R.RULES()["shop"]["bench"], P["bench"].size(), app.B["bench"].size()]
	if not app.prep.cells.has("n_5") or app.prep.cells.has("n_6"):
		return "the prep screen has not exactly 6 bench cells"
	for i in 5:
		P["bench"][i] = {"uid": 901.0 + i, "id": ["WN-2", "WN-7", "PT-1", "SF-6", "HL-1"][i], "level": 1.0, "paid": 3.0, "perm": {}}
	P["gold"] = 99.0
	P["uid"] = 990.0
	app.prep.render()
	if not app.prep._bench_can_drop(Vector2.ZERO, {"ref": {"at": "shop", "i": 0.0}}):
		return "5 cards on the bench: the 6th slot takes no drop"
	var id := str(P["shop"][0]["id"])
	app.do_buy(0, null)
	if P["bench"][5] == null or str(P["bench"][5]["id"]) != id:
		return "the 6th buy did not land in slot 6"
	var h: Control = app.prep.bench_hand
	h._process(0.0)
	var l: Array = h.cards()
	if l.size() != 6 or (h.get_node("BenchCount") as Label).text != TH.ui_text("g_bench_n").format({"n": 6, "m": 6}):
		return "hand shows %d cards, count %s (want 6 and 6/6)" % [l.size(), (h.get_node("BenchCount") as Label).text]
	if app.prep._bench_can_drop(Vector2.ZERO, {"ref": {"at": "shop", "i": 1.0}}):
		return "a full bench still takes a drop"
	var g: float = P["gold"]
	var r: Variant = app.do_buy(1, null)
	if (r is Dictionary and R.js_seq(r.get("ok"), true)) or P["gold"] != g or P["shop"][1]["id"] == null:
		return "a 7th unit was bought with a full bench"
	# the save: 6 slots read back, 5 slots refused both ways
	var six := SV.make_save(P, app.B, app.stats, app.started_at, app.data_hash)
	var a := SV.read_save(six, app.cm, R.RULES(), app.data_hash)
	if a["status"] != "ok":
		return "a 6-slot save does not read back: %s" % [a]
	var P5: Dictionary = P.duplicate(true)
	var B5: Dictionary = app.B.duplicate(true)
	P5["bench"].resize(5)
	B5["bench"].resize(5)
	var same := SV.read_save(SV.make_save(P5, B5, app.stats, app.started_at, app.data_hash), app.cm, R.RULES(), app.data_hash)
	if same["status"] != "bad":
		return "a 5-slot bench passes as a 6-slot save (%s)" % same["status"]
	var r5: Dictionary = R.RULES().duplicate(true)
	r5["shop"]["bench"] = 5.0
	var chars: Array = R.game()["derived"]["characters"]
	if SV.data_hash(chars, r5) == SV.data_hash(chars, R.RULES()):
		return "the data hash does not see the bench size"
	return ""

# set 339zzc (owner B2 C1 D1): ★★★ = the form-3 picture on the bench card, in the hand and in the detail panel; a form 3 this
# player never had = its dark shape (panel only); a shop card stays form 1, also with the gold word UPGRADE (up_lv 3, no stars)
func _pic_name(card: Node) -> String:
	var t: Texture2D = (card.get_node("Card/ClipMask/Pic") as PicBox).texture
	return t.resource_path.get_file() if t != null else "none"

func test_form3_cards() -> String:
	for c in R.game()["derived"]["characters"]: # every creature of the game has both pictures, the shape 1 px bigger on each side
		var id := str(c["id"])
		var a := load("res://data/units/%s_f3.png" % id) as Texture2D if ResourceLoader.exists("res://data/units/%s_f3.png" % id) else null
		var b := load("res://data/units/%s_f3_sil.png" % id) as Texture2D if ResourceLoader.exists("res://data/units/%s_f3_sil.png" % id) else null
		if a == null or b == null or b.get_size() != a.get_size() + Vector2(2, 2):
			return "%s: form-3 picture or its dark shape missing / wrong size" % id
	_cleanup()
	var app := _app_tmp()
	app.start_new_run(4242)
	var bad := _form3_bad(app)
	app.queue_free()
	_cleanup()
	return bad if bad != "" else "ok"

func _form3_bad(app: Control) -> String:
	var P: Dictionary = app.P
	P["bench"][0] = {"uid": 901.0, "id": "WN-2", "level": 2.0, "paid": 9.0, "perm": {}}
	P["bench"][1] = {"uid": 902.0, "id": "WY-8", "level": 3.0, "paid": 27.0, "perm": {}}
	app.prep.render()
	var n0 := _pic_name(app.prep.cells["n_0"].get_node("ShopCard"))
	var n1 := _pic_name(app.prep.cells["n_1"].get_node("ShopCard"))
	if n0 != "WN-2.png" or n1 != "WY-8_f3.png":
		return "bench ★★ + ★★★ show %s + %s, want WN-2.png + WY-8_f3.png" % [n0, n1]
	var pb := app.prep.cells["n_1"].get_node("ShopCard/Card/ClipMask/Pic") as PicBox
	if pb.place != Vector3(4, 0, 1) or not pb.flip_h: # hub: card_f3 + units_f3 mirror of WY-8 (its form 1 has neither)
		return "bench ★★★: the hub placement + facing of form 3 are not used (%s, flip %s)" % [pb.place, pb.flip_h]
	var dc: Control = load("res://scripts/ui/drag_card.gd").new()
	dc.set("_lvl", 3)
	dc._build_mon("WY-8")
	var dn: String = (dc.pic_tex() as Texture2D).resource_path.get_file()
	dc.free()
	if dn != "WY-8_f3.png":
		return "a ★★★ in the hand shows %s, want WY-8_f3.png" % dn
	# the unlock list: from zero, own ★★★ only, kept in the file, a broken file = empty
	if not app.has_method("f3_open"):
		return "no unlock list"
	app.set("forms_file", "user://test-forms.json")
	app.set("_forms_of", "")
	if app.f3_open("WY-8") or app.f3_open("WN-2"):
		return "the unlock list must start empty"
	var card: Control = (load("res://scenes/shop_card.tscn") as PackedScene).instantiate()
	card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	card.size = Vector2(107, 92)
	(card.get_node("Card/ClipMask/Pic") as Control).size = Vector2(91, 66) # no layout pass in this test
	var c: Dictionary = app.cm["WY-8"]
	var v: Dictionary = app.prep.card_vals(c, 3)
	card.fill(c, v, false, false, true, 3, false) # gold UPGRADE = a shop card
	var up := _pic_name(card)
	card.fill(c, v, false, false, true, 3, true)
	var f3 := _pic_name(card)
	var r3: Rect2 = (card.get_node("Card/ClipMask/Pic") as PicBox).pic_rect()
	card.fill(c, v, false, false, true, 3, true, false, false, true)
	var sil := _pic_name(card)
	var rs: Rect2 = (card.get_node("Card/ClipMask/Pic") as PicBox).pic_rect()
	var art: Vector2 = r3.size / (card.get_node("Card/ClipMask/Pic") as PicBox).texture.get_size() # not the real art px, only a bound
	card.free()
	if up != "WY-8.png" or f3 != "WY-8_f3.png" or sil != "WY-8_f3_sil.png":
		return "card pictures: UPGRADE %s · ★★★ %s · locked %s" % [up, f3, sil]
	if not rs.get_center().is_equal_approx(r3.get_center()) or rs.size.x <= r3.size.x or rs.size.x > r3.size.x + art.x * 4.0:
		return "the dark shape does not stand where the picture will: %s vs %s" % [rs, r3]
	var ctx := {"c": c, "level": 1, "shop": true}
	if not app.prep.dpanel._sil(ctx, 3) or app.prep.dpanel._sil(ctx, 2):
		return "panel, never unlocked: ★★★ = dark shape, ★★ = the picture"
	if app.prep.dpanel._sil({"c": c, "level": 1, "boss": {}}, 3):
		return "the boss card has no dark shape"
	var kb: String = app.prep.dpanel._kb(ctx, [])
	app.render() # the own ★★★ on the bench counts now
	if not app.f3_open("WY-8") or app.f3_open("WN-2") or app.prep.dpanel._sil(ctx, 3):
		return "an own ★★★ unlocks its form 3 (and only that one)"
	if app.prep.dpanel._kb(ctx, []) == kb:
		return "an open panel must redraw when the form is unlocked"
	var txt: Variant = SV.load_text("user://test-forms.json")
	if txt != "{\"v\":1,\"f3\":[\"WY-8\"]}":
		return "unlock file reads %s" % [txt]
	P["bench"][1] = null
	app.start_new_run(77) # another run, read back from the file
	app.set("_forms_of", "")
	if not app.f3_open("WY-8"):
		return "the unlock list must stay for the next run"
	for t in ["{broken", "[]", "{\"f3\":5}", "{\"f3\":[5,null,\"NO-1\",{\"id\":\"WY-8\"}]}"]:
		SV.store_text("user://test-forms.json", t)
		app.set("_forms_of", "")
		if app.f3_open("WY-8") or app.f3_open("NO-1"):
			return "a broken unlock file must read as empty: %s" % t
	return ""

# set 342 (owner A1 C1): hub card tab placement — (0, 0, 1) = the old auto fit; x, y move the bottom centre; k scales around it
func test_pic_box_place() -> String:
	var p := PicBox.new()
	p.size = Vector2(91.08, 66.0)
	var img := Image.create(38, 33, false, Image.FORMAT_RGBA8)
	p.texture = ImageTexture.create_from_image(img)
	var a := p.pic_rect()
	if not a.is_equal_approx(Rect2(8, 0, 76, 66)):
		p.free()
		return "auto fit changed: %s" % a
	p.place = Vector3(3, -2, 1.5)
	var b := p.pic_rect()
	var want := Rect2(8 + 38 + 3 - 57, 66 - 2 - 99, 114, 99)
	p.free()
	if not b.is_equal_approx(want):
		return "placed rect %s, want %s" % [b, want]
	var SC: GDScript = load("res://scripts/ui/shop_card.gd")
	var v: Vector3 = SC.card_of("NO-SUCH")
	return "ok" if v == Vector3(0, 0, 1) else "absent id must give the auto fit, got %s" % v
