extends "res://tests/shots.gd"
# set 414e: every spot whose text changed. args: --out <dir> <panel|panel2|shop|fight|menu> (parts run at the same time)
const ST := preload("res://scripts/stage.gd")
const RBX := preload("res://scripts/runboss.gd")
const TT := preload("res://scripts/ui/theme.gd")
var part := ""

func _u(id: String, lv: float, perm := {}) -> Dictionary:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return {"uid": app.P["uid"], "id": id, "level": lv, "perm": perm, "paid": 3.0}

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _team(ids: Array, lv := 2.0) -> void:
	for n in 6: app.P["board"][n / 2][n % 2] = _u(ids[n], lv)

func _panel_state(p: Control, nm: String) -> void: # font the text ended at, lines, scroll?
	var rts := p.find_children("*", "RichTextLabel", true, false).filter(func(x: Node) -> bool: return not x.is_queued_for_deletion())
	for rt in rts:
		print("INFO FIT %s font %d lines %d h %d scroll %s" % [nm, rt.get_theme_font_size("normal_font_size"), rt.get_line_count(), rt.get_content_height(), is_instance_valid(p.get("_long"))])

func _open(p: Control, ctx: Dictionary, vl: int) -> void:
	p.close()
	p.open(ctx, vl)
	var k := 0
	while not (p._built and not p._busy) and k < 200:
		await process_frame
		k += 1

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	out = A[1]
	part = A[2]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	tag = part
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://s414e-%s-%s.json" % [part, k])
	root.add_child(app)
	app.zoom_s = 0.0
	app.player_name = "ทดสอบ"
	await _wait(0.4)
	app.start_new_run(4244)
	app.screen = "prep"
	app.render()
	await _wait(0.8)
	await call("_p_" + part)
	print("DONE ", part)
	_cleanup()
	quit()

func _p_panel() -> void:
	var p: Control = app.prep.dpanel
	app.prep.card.visible = true
	var ids: Array = TT.texts()["skills"].keys()
	for id in ids:
		var best := 1
		var len0 := 0
		for vl in [1, 2, 3]:
			var n := 0
			for g in TT.texts()["skills"][id]:
				if g["lv"] == null or g["lv"].has(float(vl)): n += str(g["trig"]).length() + str(g["body"][vl - 1]).length()
			if n > len0:
				len0 = n
				best = vl
		await _open(p, {"c": app.cm[id], "level": best, "perm": {}, "paid": 3, "shop": false, "gold": 9}, best)
		_panel_state(p, "%s lv%d len %d" % [id, best, len0])
		if id in ["PT-8", "PT-6", "WN-5", "PT-7", "SF-6", "HL-7", "WY-7", "WN-8"]: await _shot("skill-" + id)
	for vl in [1, 2]:
		await _open(p, {"c": app.cm["PT-8"], "level": vl, "perm": {}, "paid": 3, "shop": false, "gold": 9}, vl)
		await _shot("skill-PT-8-lv%d" % vl)

func _p_bossold() -> void: # the same six panels with the old rule wording (fallback path), for the font compare
	TT.texts()["rules"] = {}
	await _p_panel2()

func _p_panel2() -> void:
	var p: Control = app.prep.dpanel
	app.prep.card.visible = true
	var seen := {}
	for r in range(1, 31):
		app.P["round"] = float(r)
		var rb: Variant = app.run_boss_at()
		if rb == null or seen.has(rb["boss"]["id"]) or RBX.is_dummy(rb["boss"]): continue
		seen[rb["boss"]["id"]] = true
	for b in RBX.RUN_STAGE()["bosses"]:
		if not (b is Dictionary) or RBX.is_dummy(b): continue
		var k := 2.0
		var bc: Dictionary = RBX.run_boss_char(b, k, null, false)
		await _open(p, {"c": bc, "level": 1, "perm": {}, "paid": 0, "shop": false, "gold": 0, "boss": {"b": b, "k": k}}, 1)
		_panel_state(p, "boss " + str(b["id"]))
		for rt in p.find_children("*", "RichTextLabel", true, false): print("INFO TXT ", str(b["id"]), " ", (rt as RichTextLabel).get_parsed_text().replace("\n", " / "))
		await _shot("boss-" + str(b["id"]))
	print("INFO bosses in rounds ", seen.keys())

func _p_shop() -> void:
	var pr: Control = app.prep
	_team(["HL-2", "PT-8", "SF-4", "WY-3", "PL-5", "WN-1"])
	app.P["bench"][0] = _u("HL-1", 1.0)
	app.P["bench"][1] = _u("SF-6", 2.0)
	app.P["round"] = 6.0
	app.P["gold"] = 31.0
	app.render()
	await _wait(0.5)
	pr.show_msg(["ร้านขึ้นเป็นระดับ 3"], false)
	await _wait(0.4)
	await _shot("msg1")
	pr.show_msg(["ร้านขึ้นเป็นระดับ 3", "ม้านั่งเต็ม ขายหรือรวมร่างก่อน", "รายได้ +6", "SF-4: ตัวเผ่าสายฟ้าตัวถัดไปที่ซื้อ จะได้ช็อตต่อฮิต +4 ถาวร"], false)
	await _wait(0.4)
	await _shot("msg3")
	pr.hide_msg()
	await _wait(0.4)
	pr.drag_started({"at": "board", "row": 0.0, "lane": 1.0})
	await _wait(0.3)
	await _shot("sell")
	pr.drag_ended()
	for w in ["Lives", "Wins"]:
		var rb0: Node = null
		for n in app.find_children("*", "", true, false):
			if n.has_method("_tip") and n.get_node_or_null(w) != null: rb0 = n
		if rb0 != null:
			rb0.set_process(false)
			rb0._tip(w)
			await _shot("round-" + w)
			rb0._tip("")
			rb0.set_process(true)
	for id in ["X8", "U4", "X7", "X2"]:
		app.P["rn"]["bag"] = {id: 1.0}
		app.render()
		app.popups.open("rune", id)
		await _wait(0.2)
		await _shot("food-" + id)
	app.P["rn"]["bag"] = {"X8": 1.0, "U4": 1.0, "T1": 1.0, "X7": 1.0, "C8": 1.0}
	app.render()
	app.popups.open("runes")
	await _wait(0.2)
	await _shot("foods")
	app.popups.close()
	app.P["rn"]["bag"] = {}
	app.popups.open("diff")
	await _wait(0.2)
	await _shot("foe")
	app.P["rn"]["bag"] = {"X9": 1.0}
	app.popups.open("diff")
	await _wait(0.2)
	await _shot("foe-mini")
	app.P["rn"]["bag"] = {}
	for r in range(6, 31):
		app.P["round"] = float(r)
		if app.run_boss_at() != null: break
	app.render()
	app.popups.open("diff")
	await _wait(0.2)
	await _shot("foe-boss")
	app.popups.close()
	app.P["round"] = 6.0
	app.P["rn"]["offer"] = {"kind": "win", "ids": ["X8", "U4", "X7"], "rr": 0.0}
	app.render()
	await _wait(0.5)
	await _shot("offer")

func _p_fight() -> void:
	_team(["PL-4", "SF-7", "PL-6", "SF-8", "PT-8", "HL-5"] if part == "fight" else ["PL-4", "SF-2", "HL-3", "SF-8", "PT-4", "HL-5"])
	app.P["round"] = 6.0
	app.P["rn"]["bag"] = {"X8": 1.0, "U4": 1.0, "T1": 1.0, "C8": 1.0, "X10": 1.0, "S5": 1.0}
	app.P["rn"]["at"] = {"U4": app.P["board"][0][0]["uid"]}
	app.render()
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	await _wait(0.4)
	var view: Node = app.battle.view
	var p: Control = app.battle._panel()
	var got := 0
	for step in 14:
		if view.is_ended or got >= 3: break
		view.advance(1200.0)
		await _frames()
		if step == 2: await _shot("fight")
		var best: Variant = null
		var most := 0
		for uid in view.units:
			var v: Dictionary = view.units[uid]
			if v.get("down") == true: continue
			var n: int = view.team_board._effects(v).size() + view.team_board._row1(v).size()
			if n > most:
				most = n
				best = uid
		if best != null and most >= 2:
			got += 1
			app.battle._on_unit_tapped(best)
			await _wait(0.4)
			await _shot("states-%d" % got)
			if got == 1:
				p._page = 2
				p._lay()
				await _shot("panel-page2")
				p._page = 1
			app.battle.unpick()
	for uid in view.units:
		if int(view.units[uid]["side"]) == 0 and view.units[uid].get("down") != true:
			app.battle._on_unit_tapped(uid)
			await _wait(0.4)
			if not p._foods.is_empty():
				p._foodon = true
				p._lay()
				await _shot("panel-food")
				break
	app.battle.unpick()
	app.battle.skip_now()
	await _wait(0.3)
	await _shot("result")
	for tab in 4:
		app.popups.mx_state["tab"] = tab
		app.popups.open("mx")
		await _wait(0.15)
		await _shot("mx-%d" % tab)
	app.popups.close()

func _p_fight2() -> void: # no extra-hit skill: match details
	await _p_fight()

func _p_menu() -> void:
	app.sysm.open_pause()
	await _wait(0.4)
	await _shot("pause")
	app.sysm._show("settings")
	await _wait(0.3)
	await _shot("settings")
	app.sysm._show("giveup")
	await _wait(0.3)
	await _shot("giveup")
	app.sysm.close_all()
	for k in ["legend", "gloss"]:
		app.popups.open(k)
		await _wait(0.2)
		await _shot(k)
	app.popups.close()
	app._on_menu("log")
	await _wait(0.2)
	await _shot("log")
	app.popups.close()
	app._on_menu("credits")
	await _wait(0.3)
	await _shot("credits")
	app.get_child(app.get_child_count() - 1).call("close")
	await _frames()
	app.name_scr.open("")
	await _wait(0.2)
	await _shot("name")
	app.name_scr.visible = false
	app.save_run()
	app.boot()
	await _wait(0.3)
	await _shot("resume")
	app.resume_scr.visible = false
	app.screen = "prep"
	app.render()
	app.give_up()
	await _wait(0.4)
	await _shot("runend")

# pictures only (step 1.6 + the fight clock): the game files are not changed, the variant lives in this run
func _menu_with(keys: Array) -> Node: # sys_menu.gd with extra rows after Settings, its pages opened as a popup
	var s := GDScript.new()
	var row := ""
	for k in keys: row += '\n\t\t["%s", func() -> void: _pick("%s")],' % [k, k]
	var src := FileAccess.get_file_as_string("res://scripts/ui/sys_menu.gd")
	if keys.size() == 2: # nine rows do not fit under the shop at 29: rows 27 units high (60 px instead of 64)
		src = src.replace("const ROW_H := 29.0", "const ROW_H := 27.0")
	s.source_code = src.replace('["s347_settings", func() -> void: _show("settings")],', '["s347_settings", func() -> void: _show("settings")],' + row)
	s.reload()
	var m: Control = s.new()
	var old: Control = app.sysm
	old.get_parent().add_child(m)
	m.theme = old.theme
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.setup(app)
	return m

func _p_mock1() -> void:
	var m: Node = _menu_with(["lg_t", "gl_t"])
	m.open_pause()
	await _wait(0.4)
	await _shot("menu")
	print("INFO box ", m.boxes["pause"].position, m.boxes["pause"].size, " screen ", m.size)

func _p_mock2() -> void:
	var m: Node = _menu_with(["lg_t"])
	m.open_pause()
	await _wait(0.4)
	await _shot("menu")
	m.close_all()
	for q in [["legend", "gl_t"], ["gloss", "lg_t"]]:
		app.popups.open(q[0])
		app.pop.show_nodes(app.popups.call("_" + q[0]), [app.popups._btn(TT.ui_text(q[1]), func() -> void: pass, "Way")])
		await _wait(0.3)
		if q[0] == "gloss": app.pop._scroll.scroll_vertical = 100000
		await _shot(q[0])

func _p_clock() -> void:
	_team(["PL-4", "SF-2", "HL-3", "SF-8", "PT-4", "HL-5"])
	app.P["round"] = 6.0
	app.render()
	app.set_speed(1, false)
	app._on_fight()
	await _wait(0.4)
	app.battle.view.advance(12000.0)
	await _frames()
	app.battle.btn_stop.set_pressed_no_signal(true)
	app.battle._on_stop()
	var c: Label = app.battle.clock
	var pl: Control = c.get_parent()
	c.text = TT.ui_text("t_sec", {"t": "48.8"})
	print("INFO clock text ", c.get_minimum_size(), " plate ", pl.size)
	await _shot("now")
	c.add_theme_font_size_override("font_size", 13)
	await _shot("small")
	c.add_theme_font_size_override("font_size", 16)
	pl.custom_minimum_size.x = 98
	await _wait(0.2)
	await _shot("wide")
