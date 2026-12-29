# Set 403b: the bugs of claude/review-2026-12-23-sample-code.md, played with real mouse and key events (helpers + start-up: click.gd).
#   <godot> --path <game> -s res://tests/click403.gd -- [--only B3,B7] [--shots <dir>]      needs a window (B5 reads the picture)
# Each part failed on the code before the fix. Last line: "CLICK TEST: PASS n/n" or "CLICK TEST: FAIL f/n".
extends "res://tests/click.gd"

const SH := preload("res://scripts/shop.gd")

func _pages() -> void:
	var a := OS.get_cmdline_user_args()
	var only: PackedStringArray = a[a.find("--only") + 1].split(",") if a.has("--only") else PackedStringArray()
	app.player_name = "ทดสอบ"
	var parts := {"B3": _b3, "B4": _b4, "B5": _b5, "B6": _b6, "B6o": _b6o, "B7": _b7, "B9": _b9, "B12": _b12}
	for k in parts:
		if only.is_empty() or only.has(k):
			var n0 := fails.size()
			await (parts[k] as Callable).call()
			print("INFO %s: %d failed check(s)" % [k, fails.size() - n0])

func _unit(id: String, lv: float = 1.0) -> Dictionary:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return {"uid": app.P["uid"], "id": id, "level": lv, "perm": {}, "paid": 3.0}

func _new(gold: float = 50.0) -> void:
	app.popups.close()
	app.battle.visible = false
	app.start_new_run(4242)
	app.P["gold"] = gold
	app.P["rn"]["offer"] = null
	app.screen = "prep"
	app.render()
	await _fr(20)

func _key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame
	await _fr(4)

func _mid(k: String) -> Vector2:
	return _rect(app.prep.cells[k]).get_center()

func _bare() -> Vector2: # bare ground right of the board tiles
	var r := _rect(app.prep.bench_drop)
	return Vector2(r.end.x, r.position.y - 90.0)

func _dragging() -> bool:
	return root.gui_is_dragging()

# ---------- B3: a worn rune stays on a unit that stands on the overflow slot ----------
func _b3() -> void:
	await _new()
	var ids := ["WN-2", "SF-6", "PL-5", "PT-1", "WY-8", "HL-7"]
	for i in 6:
		app.P["board"][i >> 1][i & 1] = _unit(ids[i])
	for i in 3:
		app.P["bench"][i] = _unit("HL-1")
	var wearer: Variant = app.P["bench"][0]["uid"]
	app.P["rn"]["bag"]["U5"] = 1.0
	app.P["rn"]["at"]["U5"] = wearer
	app.render()
	await _fr(10)
	app.do_move({"at": "bench", "i": 0.0}, {"at": "bench", "i": 1.0})
	await create_timer(1.5).timeout
	var xs: Variant = app.P.get("xs")
	check(xs is Dictionary and float(xs["level"]) == 2.0, "B3: the merge result must stand on the overflow slot (set-up) %s" % [xs])
	if not (xs is Dictionary):
		return
	check(app.P["rn"]["at"].get("U5") == xs["uid"], "B3: merge onto the overflow slot: the rune came off (at %s, unit %s)" % [app.P["rn"]["at"], xs["uid"]])
	app.P["rn"]["at"]["U5"] = xs["uid"]
	app.do_sell({"at": "board", "row": 2.0, "lane": 1.0})
	await _fr(10)
	check(app.P["rn"]["at"].get("U5") == xs["uid"], "B3: another unit is sold: the rune of the overflow unit came off (at %s)" % [app.P["rn"]["at"]])
	app.do_move({"at": "xslot"}, {"at": "board", "row": 2.0, "lane": 1.0})
	await _fr(10)
	check(app.P["board"][2][1] != null and app.P["rn"]["at"].get("U5") == app.P["board"][2][1]["uid"], "B3: moved to the board: the rune must still be worn")
	app.do_sell({"at": "board", "row": 2.0, "lane": 1.0})
	await _fr(10)
	check(not app.P["rn"]["at"].has("U5"), "B3: the wearer itself is sold: the rune must come off")

# ---------- fights ----------
func _fight() -> bool:
	await _click(app.prep.btn_fight)
	await create_timer(2.5).timeout
	check(app.screen == "battle" and app.battle.is_visible_in_tree(), "set-up: a click on Fight must start the fight")
	return app.screen == "battle"

func _to_shop() -> void:
	app.battle.skip_now()
	await create_timer(1.5).timeout
	await _click(app.battle.btn_next)
	await create_timer(1.5).timeout
	app.P["rn"]["offer"] = null
	app.render()
	await _fr(10)
	check(app.screen == "prep", "set-up: next round must open the shop")

func _team3() -> void:
	app.P["board"][0][0] = _unit("WN-2")
	app.P["board"][1][1] = _unit("SF-6")
	app.P["board"][2][0] = _unit("HL-1")
	app.render()
	await _fr(10)

# ---------- B4: the rune count button of a fight shows the names ----------
func _b4() -> void:
	await _new()
	await _team3()
	for id in ["S1", "T6", "S7"]:
		app.P["rn"]["bag"][id] = 1.0
	app.render()
	if not await _fight():
		return
	var b: Node = app.battle
	app.battle.view.pause()
	var names: Array = b.last_runes[0]["team"]
	check(names.size() == 3 and b.rn_l.is_visible_in_tree(), "B4 set-up: three team runes, button visible %s" % [names])
	var many: Array = []
	for i in 14:
		many.append(names[i % 3] + (" ×%d" % (i + 2)))
	b._place_runes([b.last_runes[0], {"team": many, "slot": {}}]) # a long list on the enemy side
	await _fr(4)
	for side in 2:
		var btn: Button = [b.rn_l, b.rn_r][side]
		await _click(btn)
		var pl: Variant = b.get("rune_plate")
		var up: bool = pl is Control and (pl as Control).is_visible_in_tree()
		check(up, "B4: side %d: a tap on the button shows nothing" % side)
		await _shot("b4-%d" % side)
		if not up:
			continue
		var txt := ""
		for l in (pl as Control).find_children("*", "Label", true, false):
			if (l as Label).visible:
				txt += (l as Label).text + " "
		for nm in ([names, many][side] as Array):
			check(txt.contains(nm), "B4: side %d: '%s' is missing in '%s'" % [side, nm, txt])
		check(Rect2(Vector2.ZERO, root.get_visible_rect().size).encloses(_rect(pl)), "B4: side %d: the plate leaves the screen %s" % [side, _rect(pl)])
		check(_rect(pl).position.y >= _rect(btn).end.y, "B4: side %d: the plate must hang under its button" % side)
		await _click(btn)
		check(not (pl as Control).is_visible_in_tree(), "B4: side %d: a second tap closes it" % side)
		await _click(btn)
		check((pl as Control).is_visible_in_tree(), "B4: side %d: a third tap opens it again" % side)
		await _tap(root.get_visible_rect().size * Vector2(0.5, 0.3))
		check(not (pl as Control).is_visible_in_tree(), "B4: side %d: a tap elsewhere closes it" % side)
	await _click(b.rn_l)
	await _click(b.rn_r)
	var pl2: Variant = b.get("rune_plate")
	check(pl2 is Control and pl2.visible and absf(_rect(pl2).end.x - _rect(b.rn_r).end.x) < 2.0, "B4: the other button moves the plate to its own side")
	app.battle.view.play()
	await _to_shop()
	check(not (pl2 is Control and pl2.is_visible_in_tree()), "B4: no plate left in the shop")

# ---------- B5: phone upright → the notice is on top of every screen ----------
func _b5() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await _new()
	var was := root.size
	root.size = Vector2i(500, 900)
	await _fr(12)
	await _shot("b5-notice")
	var ref := root.get_texture().get_image()
	check(app.rotate_box.visible, "B5 set-up: upright = the notice is on")
	var opens := {
		"name": func() -> void: app.ask_name(func() -> void: app.render()),
		"resume": func() -> void:
			app.save_run()
			app.boot(),
		"offer": func() -> void:
			RR.rn_make_offer(app.P, "win")
			app.render(),
		"popup": func() -> void: app.popups.open("legend"),
		"pause": func() -> void: app.sysm.open_pause(),
		"credits": func() -> void: app._on_menu("credits")}
	for k in opens:
		(opens[k] as Callable).call()
		await _fr(12)
		var im := root.get_texture().get_image()
		var bad := 0
		var n := 0
		for y in range(0, im.get_height(), 9):
			for x in range(0, im.get_width(), 9):
				n += 1
				var c := im.get_pixel(x, y)
				var d := ref.get_pixel(x, y)
				if absf(c.r - d.r) + absf(c.g - d.g) + absf(c.b - d.b) > 0.06:
					bad += 1
		check(bad * 100 <= n, "B5: %s: %d %% of the notice is covered" % [k, bad * 100 / n])
		await _shot("b5-" + k)
		await _move(root.get_visible_rect().size * 0.5)
		var h := root.gui_get_hovered_control()
		check(h != null and (h == app.rotate_box or app.rotate_box.is_ancestor_of(h)), "B5: %s: taps reach %s under the notice" % [k, _path(h)])
		app.name_scr.visible = false
		app.resume_scr.visible = false
		app.popups.close()
		app.sysm.close_all()
		app.P["rn"]["offer"] = null
		var cr := app.get_node_or_null("Credits")
		if cr != null:
			cr.call("close")
		app.screen = "prep"
		app.render()
		await _fr(4)
	root.size = was
	await _fr(12)
	check(not app.rotate_box.visible, "B5: turned back = the notice is gone")

# ---------- B6: no keyboard shortcut while something is held or the rune offer is open ----------
func _b6() -> void:
	await _new()
	await _team3()
	app.P["bench"][0] = _unit("PL-5")
	app.render()
	await create_timer(1.0).timeout
	var snap := func() -> String: return JSON.stringify([app.P["shop"], app.P["gold"], app.P["bench"], app.P["board"]])
	for from in ["s_0", "n_0", "b_1_1"]:
		for k in [KEY_R, KEY_F, KEY_SPACE]:
			var s0: String = snap.call()
			await _hold(_mid(from), _bare())
			check(_dragging(), "B6 set-up: %s is held" % from)
			await _key(k)
			check(app.screen == "prep" and not app.world.moving, "B6: %s held + %s: the fight starts" % [from, OS.get_keycode_string(k)])
			check(snap.call() == s0, "B6: %s held + %s: the shop, the gold or the team changed" % [from, OS.get_keycode_string(k)])
			if app.screen != "prep": # the old code really is in the fight now
				await _press(_bare(), false)
				await create_timer(2.5).timeout
				await _to_shop()
				await _team3()
				app.P["bench"][0] = _unit("PL-5")
				app.render()
				continue
			await _press(_bare(), false)
			await create_timer(0.4).timeout
	# Esc = the drag is called off (owner pick A1)
	for from in ["s_0", "n_0", "b_1_1"]:
		var s1: String = snap.call()
		var to: Vector2 = _bare() if from == "s_0" else _mid("s_2") # an own unit over the shop is red = "sell"
		await _hold(_mid(from), to)
		if from != "s_0":
			check(app.prep._drag_sell, "B6 set-up: %s is red over the shop" % from)
		await _key(KEY_ESCAPE)
		check(not _dragging(), "B6: %s held + Esc: the drag must end" % from)
		check(not app.sysm.visible, "B6: %s held + Esc: the pause menu must stay closed" % from)
		await _shot("b6-esc-" + from)
		await _drag(to, to + Vector2(-60, -40)) # the button is still down
		check(not _dragging(), "B6: %s: no new drag before the button is pressed again" % from)
		await _press(to + Vector2(-60, -40), false)
		await create_timer(0.5).timeout
		check(snap.call() == s1, "B6: %s held + Esc + let go: bought, sold or moved" % from)
		check(not app.prep.cells[from].held and app.prep._flying == null and app.prep.sel == null, "B6: %s: back in its place, no panel" % from)
		app.sysm.close_all()
	await _hold(_mid("n_0"), _bare()) # a new grab right after works
	check(_dragging(), "B6: a new drag after Esc must work")
	await _press(_bare(), false)
	await create_timer(0.4).timeout
	await _key(KEY_ESCAPE)
	check(app.sysm.visible, "B6: nothing held: Esc opens the pause menu")
	app.sysm.close_all()
	await _fr(4)

# ---------- B6 (d): the rune offer is open over the shop ----------
func _b6o() -> void:
	await _new()
	var snap := func() -> String: return JSON.stringify([app.P["shop"], app.P["gold"], app.P["bench"], app.P["board"]])
	RR.rn_make_offer(app.P, "win")
	app.render()
	await _fr(10)
	check(app.offer.visible, "B6 set-up: the rune offer is open")
	for k in [KEY_R, KEY_F, KEY_SPACE]:
		var s2: String = snap.call()
		await _key(k)
		check(snap.call() == s2 and app.screen == "prep", "B6: rune offer open + %s: the hidden shop changed" % OS.get_keycode_string(k))
	app.P["rn"]["offer"] = null
	app.render()
	await _fr(10)
	var g: float = app.P["gold"]
	await _key(KEY_R)
	check(float(app.P["gold"]) != g, "B6: nothing held, no offer: R must still reroll")

# ---------- B7: the tap zones follow the fight camera in every fight ----------
func _zones(tag: String) -> void:
	var v: Node = app.battle.view
	var g: Dictionary = v.battle_zones()
	var worst := 0.0
	for k in v.cells:
		var r := (v.cells[k] as Control).get_global_rect()
		worst = maxf(worst, r.position.distance_to(g[k].position) + r.end.distance_to(g[k].end))
	check(worst < 2.0, "B7: %s: the tap zones are up to %.0f units off" % [tag, worst])
	for u in v.units.values():
		if int(u["side"]) != 0:
			continue
		app.battle.unpick()
		var at: Vector2 = app.stage.on_screen(app.stage.get_script().slot_pos(0, int(u["row"]), int(u["lane"]))) + Vector2(0, -14)
		await _tap(at)
		check(app.battle._team.picked == int(u["uid"]), "B7: %s: a tap on unit %d picks %d" % [tag, int(u["uid"]), app.battle._team.picked])
	await _shot("b7-" + tag)
	app.battle.unpick()

func _b7() -> void:
	app.zoom_s = 0.6 # as in the real game: the camera flies from the shop to the arena (click.gd turns that off)
	await _new()
	await _team3()
	for i in 3:
		if not await _fight():
			return
		app.battle.view.pause()
		await _zones("fight%d" % (i + 1))
		if i == 1:
			app.battle.replay_again()
			await _fr(10)
			app.battle.view.pause()
			await _zones("replay")
		app.battle.view.play()
		await _to_shop()
	app.zoom_s = 0.0

# ---------- B9: a full health bar has no black part in the next match ----------
func _b9() -> void:
	await _new()
	var by_hp: Array = app.cm.keys().filter(func(k: Variant) -> bool: return app.cm[k].has("hp"))
	by_hp.sort_custom(func(a: Variant, b: Variant) -> bool: return float(app.cm[a]["hp"][0]) > float(app.cm[b]["hp"][0]))
	var shown := []
	for id in [by_hp[0], by_hp[-1]]:
		for r in 3:
			for l in 2:
				app.P["board"][r][l] = null
		app.P["board"][0][0] = _unit(id)
		app.P["board"][1][1] = _unit(id)
		var t: Array = SH.team_entries(app.P)
		var ps: Dictionary = app.player_side(t, [], 0.0)
		var fo: Dictionary = app.foe_units(t, null, 1.0, [], 0.0)
		shown.append([app.show_result_of(t, t, app._sim(ps, fo, {}), [], 0.0, null, 1.0, [], 0.0), id])
	for i in 2:
		app._show_battle(shown[i][0], app.view_map([]), "t", [], true)
		await create_timer(2.5 if i == 0 else 0.3).timeout
		app.battle.view.pause()
		await _fr(4)
		var tm: Node = app.battle._team
		for v in app.battle.view.units.values():
			var top: float = tm._mx0.get(int(v["uid"]), -1.0)
			check(absf(top - float(v["maxHp"])) < 0.5, "B9: match %d (%s): unit %d has max HP %s, the bar counts from %s = %d %% black" % [i + 1, shown[i][1], int(v["uid"]), v["maxHp"], top, 100.0 - 100.0 * float(v["maxHp"]) / maxf(1.0, top)])
		await _shot("b9-%d" % (i + 1))
	app.battle.view.play()
	app.battle.skip_now()
	await create_timer(1.5).timeout
	await _click(app.battle.btn_next)
	await create_timer(1.5).timeout

# ---------- B12: a picked card goes down when a drag starts ----------
func _b12() -> void:
	await _new()
	await _team3()
	app.P["bench"][0] = _unit("PL-5")
	app.P["bench"][1] = _unit("PT-1")
	app.render()
	await create_timer(1.0).timeout
	var up := func() -> Array:
		var out := []
		for k in app.prep.cells:
			var c: Control = app.prep.cells[k]
			if c.picked or bool(c.get_meta("pick3d", false)) or (c.get_node_or_null("Card3D") != null and c.get_node("Card3D").pick_on):
				out.append(k)
		return out
	for from in ["s_0", "n_0", "b_1_1", "n_1"]:
		var tap: String = "n_0" if from == "n_1" else from # last case: tap one card, drag another
		await _tap(_mid(tap))
		check(app.prep.card.visible and up.call() == [tap], "B12 set-up: a tap on %s opens the panel (up: %s)" % [tap, up.call()])
		await _hold(_mid(from), _bare())
		check(not app.prep.card.visible, "B12 set-up: %s held closes the panel" % from)
		check(up.call() == [], "B12: %s held: still raised or lit: %s" % [from, up.call()])
		await _press(_bare(), false)
		await create_timer(0.6).timeout
		check(up.call() == [], "B12: %s let go on bare ground: still raised or lit: %s" % [from, up.call()])
		await _shot("b12-" + from)
		app.prep.render()
		await _fr(6)
	# the merge lights of the open panel go too when another card is dragged
	app.P["bench"][1] = _unit("PL-5")
	app.P["shop"][1] = {"id": "PL-5", "locked": false}
	app.P["shop"][0] = {"id": "HL-7", "locked": false}
	app.render()
	await _fr(10)
	await _tap(_mid("s_1"))
	check(app.prep.cells["n_0"].mergeable, "B12 set-up: the copy on the bench lights up")
	await _hold(_mid("s_0"), _bare())
	check(not app.prep.cells["n_0"].mergeable, "B12: another card is held: the old merge light stays on")
	await _press(_bare(), false)
	await create_timer(0.4).timeout
