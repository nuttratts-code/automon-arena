# s339u-detail r4r E2 CHECK (owner C1, 9 Dec): after each real action, which parts were rebuilt (node ids changed) and does
# what is on screen equal a forced full redraw (prep.redraw_all() = the old always-redraw)?
# Steps: buy → place on the board → sell a board unit → reroll → tap a board unit (white line) → next round (shop Lv up =
# odds) → battle group shown and back. Works on the old prep.gd too (no redraw_all → render() only; every part rebuilt).
# Args: <out dir> <tag> e2check
extends "res://tools/card3d_test/s339u4k_check.gd"

const SHP := preload("res://scripts/shop.gd")

func _ids(nodes: Array) -> Array:
	var a := []
	for n in nodes:
		a.append(n.get_instance_id() if is_instance_valid(n) else 0)
	return a

func _tribe() -> Dictionary:
	var p: Control = app.prep
	var kids: Array = p.tribe_chips.get_children().filter(func(n): return not n.is_queued_for_deletion())
	var txt := []
	for n in kids:
		var row := [str(n.name)]
		for q in ["Box/Count", "Name", "Steps"]:
			var l: Node = n.get_node_or_null(q)
			if l != null:
				row.append(str(l.get("text")))
		txt.append(row)
	return {"ids": _ids(kids), "txt": txt}

func _odds() -> Dictionary:
	var p: Control = app.prep
	var kids: Array = p.odds_row.get_children().filter(func(n): return str(n.name).begins_with("Odds_") and not n.is_queued_for_deletion())
	var txt := [str(p.odds_lv.text)]
	for n in kids:
		txt.append(str(n.name) + "=" + str((n.get_node("Pct") as Label).text))
	return {"ids": _ids(kids), "txt": txt}

func _stage() -> Dictionary:
	var g: Dictionary = app.stage.groups.get("prep", {})
	var ks: Array = g.keys()
	ks.sort()
	var sprs := []
	var txt := []
	for k in ks:
		var v: Dictionary = g[k]
		sprs.append(v["spr"])
		var s: Sprite3D = v["spr"]
		txt.append("%s:%s vis=%s line=%s dim=%s" % [k, v["cid"], s.visible, s.material_override != null, s.modulate != app.stage.LIT])
	var p: Control = app.prep
	var chips: Array = p.unit_chips.get_children().filter(func(n): return not n.is_queued_for_deletion()) if p.unit_chips != null else []
	for c in chips:
		txt.append("%s n=%d vis=%s" % [c.name, c.get_child_count(), c.visible])
	return {"ids": _ids(sprs) + _ids(chips), "txt": txt}

func _snap() -> Dictionary:
	return {"tribe": _tribe(), "odds": _odds(), "stage": _stage()}

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _step(name: String, act: Callable) -> void:
	var a := _snap()
	act.call()
	await _frames(3)
	var b := _snap()
	await _shot(name)
	var has_ra: bool = app.prep.has_method("redraw_all")
	if has_ra:
		app.prep.redraw_all()
	else:
		app.prep.render()
	await _frames(3)
	var c := _snap()
	var s := ""
	for part in ["tribe", "odds", "stage"]:
		var rebuilt: bool = a[part]["ids"] != b[part]["ids"]
		var changed: bool = a[part]["txt"] != b[part]["txt"]
		var ok: bool = b[part]["txt"] == c[part]["txt"]
		s += " %s:%s%s%s" % [part, "REBUILT" if rebuilt else "kept", "+changed" if changed else "", "" if ok else " ✗STALE"]
		if not ok:
			print("S339U4R_E2 STALE %s %s\n   shown: %s\n   full : %s" % [name, part, b[part]["txt"], c[part]["txt"]])
	print("S339U4R_E2 %s%s" % [name, s])

func _first_free_board() -> Variant:
	for r in 3:
		for l in 2:
			if app.P["board"][r][l] == null:
				return {"at": "board", "row": float(r), "lane": float(l)}
	return null

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	app.prep.card.visible = false
	app.prep.sel = null
	# room for the test: one board spot + one bench slot free
	app.do_sell({"at": "board", "row": 2.0, "lane": 1.0})
	app.do_sell({"at": "bench", "i": 4.0})
	app.prep.render()
	await create_timer(1.0).timeout
	await _shot("0_start")
	print("S339U4R_E2 start round=%s lv=%s board_free=%s lang='%s'" % [app.P["round"], SHP.shop_lv_of(app.P), _first_free_board(), TH.lang])
	var bought := [-1]
	await _step("1_buy_to_bench", func():
		app.P["gold"] = 99
		for i in 5:
			if app.P["shop"][i].get("id") != null:
				var n0: int = app.P["bench"].count(null)
				app.do_buy(i, null)
				if app.P["bench"].count(null) < n0:
					for k in app.P["bench"].size():
						if app.P["bench"][k] != null:
							bought[0] = k
					break)
	await create_timer(0.8).timeout
	await _step("2_place_on_board", func():
		var to: Variant = _first_free_board()
		var from := -1
		for k in app.P["bench"].size():
			if app.P["bench"][k] != null:
				from = k
		print("S339U4R_E2 move bench %d → %s" % [from, to])
		app.do_move({"at": "bench", "i": float(from)}, to))
	await create_timer(1.2).timeout
	await _step("3_sell_board", func(): app.do_sell({"at": "board", "row": 0.0, "lane": 0.0}))
	await create_timer(0.8).timeout
	await _step("4_reroll", func():
		app.P["gold"] = 99
		app.do_reroll())
	await create_timer(0.8).timeout
	await _step("5_tap_board", func(): app.prep.tapped({"at": "board", "row": 1.0, "lane": 0.0}, _cell({"at": "board", "row": 1, "lane": 0})))
	await create_timer(0.8).timeout
	await _step("5b_tap_away", func():
		app.prep.sel = null
		app.prep.card.visible = false
		app.prep.render())
	await create_timer(0.5).timeout
	await _step("6_next_round", func():
		var lv0: float = SHP.shop_lv_of(app.P)
		var r: float = float(app.P["round"])
		while SHP.shop_lv_of(app.P) == lv0 and r < 40.0:
			r += 1.0
			app.P["round"] = r
		print("S339U4R_E2 round → %s lv %s → %s" % [r, lv0, SHP.shop_lv_of(app.P)])
		app.prep.render())
	await create_timer(0.8).timeout
	await _step("7_battle_group_and_back", func():
		app.stage.show_group("battle")
		app.stage.show_group("prep")
		app.prep.render())
	await create_timer(0.5).timeout
	await _shot("8_end")
	print("S339U4R_E2 DONE")
