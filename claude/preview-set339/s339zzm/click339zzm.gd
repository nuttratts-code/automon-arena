# Set 339zzm: the bench gap + insert and the merge line, played with real mouse events (helpers: click.gd, click403.gd).
#   <godot> --path <game> -s res://tests/click339zzm.gd -- [--only GAP,LINE] [--shots <dir>]      needs a window
extends "res://tests/click403.gd"

const ML3 := preload("res://scripts/ui/merge_line_3d.gdshader")

func _pages() -> void:
	var a := OS.get_cmdline_user_args()
	var only: PackedStringArray = a[a.find("--only") + 1].split(",") if a.has("--only") else PackedStringArray()
	app.player_name = "ทดสอบ"
	var parts := {"GAP": _gap, "EDGE": _edge, "LINE": _line, "FOUR": _four, "OLD": _old}
	for k in parts:
		if only.is_empty() or only.has(k):
			var n0 := fails.size()
			await (parts[k] as Callable).call()
			print("INFO %s: %d failed check(s)" % [k, fails.size() - n0])

func _drag(from: Vector2, to: Vector2) -> void: # as in click.gd, but the way moved is in screen pixels like a real mouse (else the grab spot is off)
	for i in 10:
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.relative = root.get_final_transform().basis_xform((to - from) / 10.0)
		await _send(e, from.lerp(to, (i + 1) / 10.0))
	await create_timer(0.4).timeout

func _shot(nm: String) -> void: # card / creature form by the test's pointer (drag_card.gd asks the computer's real mouse)
	var pr: Node = app.prep
	if shots != "" and is_instance_valid(pr._dc):
		pr._dc.force_want = 0.0 if _rect(pr.bench_drop).has_point(pr._drag_at) else 1.0
		await create_timer(0.35).timeout
	await super(nm)

func _place(bench: Array, board: Dictionary = {}, shop := "") -> void: # bench "id" or "id*2" (level 2), "" = empty · board "row_lane" → id
	_new()
	var mk := func(s: String) -> Variant: return null if s == "" else _unit(s.split("*")[0], float(s.split("*")[1]) if "*" in s else 1.0)
	for i in 6:
		app.P["bench"][i] = mk.call(bench[i]) if i < bench.size() else null
	for r in 3:
		for l in 2:
			app.P["board"][r][l] = mk.call(board.get("%d_%d" % [r, l], ""))
	if shop != "":
		app.P["shop"][0] = {"id": shop, "locked": false}
	app.render()
	await create_timer(0.9).timeout

func _ids() -> String:
	return ",".join((app.P["bench"] as Array).map(func(u: Variant) -> String: return "-" if u == null else str(u["id"])))

func _mid(k: String) -> Vector2:
	return _rect(app.prep.cells[k]).get_center()

func _bare() -> Vector2:
	var r := _rect(app.prep.bench_drop)
	return Vector2(r.end.x, r.position.y - 90.0)

func _pitch() -> float:
	return _mid("n_1").x - _mid("n_0").x

func _gap() -> void:
	var pr: Node = app.prep
	await _place(["HL-1", "WY-8", "SF-6", "PL-5", "PT-1"], {"1_0": "WN-2"}, "HL-7")
	var p := _pitch()
	var x := func(i: int) -> float: return _mid("n_%d" % i).x
	var x0: float = x.call(0)
	# right, one card at a time
	var from := _mid("n_1")
	await _hold(from, from + Vector2(p * 0.45, -20))
	check(absf(x.call(2) - x0 - 2 * p) < 1.0, "held card less than one card away: nobody moves")
	await _drag(from + Vector2(p * 0.45, -20), from + Vector2(p * 2.2, -20))
	check(absf(x.call(2) - x0 - p) < 1.0 and absf(x.call(3) - x0 - 2 * p) < 1.0 and absf(x.call(4) - x0 - 4 * p) < 1.0 and absf(x.call(0) - x0) < 1.0, "held over the 4th place: cards 3 + 4 moved left, the rest stay")
	await _shot("gap-bench")
	await _drag(from + Vector2(p * 2.2, -20), _bare())
	check(absf(x.call(2) - x0 - 2 * p) < 1.0 and absf(x.call(3) - x0 - 3 * p) < 1.0, "held over the ground: the others go back")
	await _drag(_bare(), from + Vector2(p * 2.2, -20))
	await _press(from + Vector2(p * 2.2, -20), false)
	await _fr(1)
	check(_ids() == "HL-1,SF-6,PL-5,WY-8,PT-1,-", "bench → 4th place: %s" % _ids())
	for i in [0, 1, 2, 4]:
		check(pr.cells["n_%d" % i].get_node("Card3D").position.length() < 1.0, "let go: card %d must not move any more" % i)
	await create_timer(0.4).timeout
	check(not pr.cells["n_1"].held and pr.cells["n_3"].get_node("Card3D").modulate.a == 1.0 and pr.cells["n_3"].get_node("Card3D").position == Vector2.ZERO, "the held card is in its place")
	# to the far left, then Esc = nothing changed
	from = _mid("n_3")
	await _hold(from, _mid("n_0") + Vector2(-20, 0))
	check(pr.bench_hand.aim == {"k": 0}, "far left: %s" % pr.bench_hand.aim)
	pr.cancel_drag()
	await create_timer(0.4).timeout
	check(_ids() == "HL-1,SF-6,PL-5,WY-8,PT-1,-" and absf(x.call(0) - x0) < 1.0 and pr.cells["n_3"].get_node("Card3D").position == Vector2.ZERO, "called off: %s" % _ids())
	# shop card between card 2 and 3
	var at := (_mid("n_1") + _mid("n_2")) * 0.5
	await _hold(_mid("s_0"), at)
	check(absf(x.call(2) - x.call(1) - 2 * _pitch()) < 1.0, "shop card held between card 2 and 3: a gap there")
	await _shot("gap-shop")
	await _press(at, false)
	await create_timer(0.4).timeout
	check(_ids() == "HL-1,SF-6,HL-7,PL-5,WY-8,PT-1" and app.P["gold"] < 50.0, "bought between card 2 and 3: %s" % _ids())
	# full bench: a board unit swaps as before, a bench card still inserts
	at = _mid("n_4")
	await _hold(_mid("b_1_0"), at)
	check(pr.bench_hand.aim.is_empty(), "full bench, board unit: no gap")
	await _press(at, false)
	await create_timer(0.5).timeout
	check(_ids() == "HL-1,SF-6,HL-7,PL-5,WN-2,PT-1" and app.P["board"][1][0]["id"] == "WY-8", "full bench, board unit: swap %s" % _ids())
	at = _mid("n_5") + Vector2(20, 0)
	await _hold(_mid("n_0"), at)
	await _press(at, false)
	await create_timer(0.4).timeout
	check(_ids() == "SF-6,HL-7,PL-5,WN-2,PT-1,HL-1", "full bench, first card to the end: %s" % _ids())
	# board unit between card 1 and 2 (one place free)
	app.do_sell({"at": "bench", "i": 5.0})
	await create_timer(0.5).timeout
	at = (_mid("n_0") + _mid("n_1")) * 0.5
	await _hold(_mid("b_1_0"), at)
	await _shot("gap-board")
	await _press(at, false)
	await create_timer(0.5).timeout
	check(_ids() == "SF-6,WY-8,HL-7,PL-5,WN-2,PT-1" and app.P["board"][1][0] == null, "board unit between card 1 and 2: %s" % _ids())
	# no money: nothing is bought, the order stays
	app.do_sell({"at": "bench", "i": 0.0})
	app.P["gold"] = 0.0
	app.P["shop"][1] = {"id": "PT-1", "locked": false}
	app.render()
	await create_timer(0.5).timeout
	var was := _ids()
	at = (_mid("n_2") + _mid("n_3")) * 0.5
	await _hold(_mid("s_1"), at)
	await _press(at, false)
	await create_timer(0.4).timeout
	check(_ids() == was and app.P["shop"][1]["id"] == "PT-1", "no money: %s, before %s" % [_ids(), was])

func _edge() -> void: # over a card it can merge with: middle = merge, near its edge = insert
	var pr: Node = app.prep
	await _place(["WN-2", "SF-6", "WN-2", "PL-5", "WN-2"])
	var p := _pitch()
	var t := _mid("n_2")
	await _hold(_mid("n_4"), t + Vector2(p * 0.45, 0))
	check(pr.bench_hand.aim == {"k": 3}, "right edge of the copy: %s" % pr.bench_hand.aim)
	await _drag(t + Vector2(p * 0.45, 0), t + Vector2(p * 0.1, 0))
	check(pr.bench_hand.aim.get("merge") == pr.cells["n_2"].ref and absf(_mid("n_2").x - t.x) < 1.0, "middle of the copy = merge, it does not move: %s" % pr.bench_hand.aim)
	await _shot("edge-merge")
	await _drag(t + Vector2(p * 0.1, 0), t + Vector2(-p * 0.45, 0))
	check(pr.bench_hand.aim == {"k": 2}, "past the copy: %s" % pr.bench_hand.aim)
	await _press(t + Vector2(-p * 0.45, 0), false)
	await create_timer(0.4).timeout
	check(_ids() == "WN-2,SF-6,WN-2,WN-2,PL-5,-", "let go past the copy = insert: %s" % _ids())
	# a shop card straight down onto a copy: the row must not run away
	await _place(["WN-2", "SF-6", "WN-2"], {}, "WN-2")
	t = _mid("n_2")
	await _hold(_mid("s_0"), Vector2(t.x, t.y - 200))
	await _drag(Vector2(t.x, t.y - 200), t)
	check(pr.bench_hand.aim.get("merge") == pr.cells["n_2"].ref and absf(_mid("n_2").x - t.x) < 1.0, "shop card straight onto a copy: %s" % pr.bench_hand.aim)
	await _press(t, false)
	await create_timer(1.6).timeout
	check(app.P["board"].any(func(r: Array) -> bool: return r.any(func(u: Variant) -> bool: return u != null and float(u["level"]) == 2.0)) and _ids() == "-,SF-6,-,-,-,-", "buy + merge: %s" % _ids())

func _k(k: String) -> float: # strength of the line round a unit
	var pr: Node = app.prep
	if k.begins_with("n_"):
		var c3: Control = pr.cells[k].get_node_or_null("Card3D")
		return float(c3.view.material.get_shader_parameter("ml_k")) if c3 != null and c3.view.material.get_shader_parameter("ml_k") != null else 0.0
	var m := app.stage.unit("prep", k)["spr"].material_override as ShaderMaterial
	return float(m.get_shader_parameter("k")) if m != null and m.shader == ML3 else 0.0

func _head(k: String) -> Color:
	var m: ShaderMaterial = app.stage.unit("prep", k)["spr"].material_override if k.begins_with("b_") else app.prep.cells[k].get_node("Card3D").view.material
	return m.get_shader_parameter("hi" if k.begins_with("b_") else "ml_hi")

func _line() -> void:
	var pr: Node = app.prep
	for lv in [1, 2]:
		var id: String = "WN-2" if lv == 1 else "WN-2*2"
		await _place(["SF-6", "PL-5", id, "", "PT-1"], {"0_0": id, "1_1": id, "2_0": "HL-1"})
		check(_k("b_0_0") == 0.0 and _k("n_2") == 0.0, "nothing held: no line")
		await _hold(_mid("b_1_1"), _mid("b_1_0") + Vector2(0, 40))
		check(is_equal_approx(_k("b_0_0"), pr.ML_WEAK) and is_equal_approx(_k("n_2"), pr.ML_WEAK) and _k("n_0") == 0.0 and _k("b_2_0") == 0.0, "picked up: both copies weak, nobody else (%s %s)" % [_k("b_0_0"), _k("n_2")])
		check(_head("b_0_0") == pr.app.stage.ML.METAL[lv][0] and _head("n_2") == pr.app.stage.ML.METAL[lv][0], "level %d: colour" % lv)
		await _shot("line-weak-%d" % lv)
		await _drag(_mid("b_1_0") + Vector2(0, 40), _mid("b_0_0"))
		check(_k("b_0_0") == 1.0 and _k("n_2") == 1.0, "over a copy: full (%s %s)" % [_k("b_0_0"), _k("n_2")])
		await _shot("line-full-%d" % lv)
		await _drag(_mid("b_0_0"), _mid("n_2"))
		check(pr.merge_aim() != null and _k("b_0_0") == 1.0 and _k("n_2") == 1.0, "over the copy on the bench: full")
		await _shot("line-card-%d" % lv)
		await _drag(_mid("n_2"), _bare())
		check(is_equal_approx(_k("b_0_0"), pr.ML_WEAK), "off again: weak")
		await _press(_bare(), false)
		await create_timer(0.4).timeout
		check(_k("b_0_0") == 0.0 and _k("n_2") == 0.0 and app.stage.unit("prep", "b_0_0")["spr"].material_override == null, "let go: no line left")
	# only 2 copies = no line · 3 stars = no line
	await _place(["WN-2", "HL-7*3", "HL-7*3"], {"0_0": "WN-2", "1_1": "HL-7*3"})
	await _hold(_mid("b_0_0"), _bare())
	check(_k("n_0") == 0.0, "2 copies: no line")
	await _press(_bare(), false)
	await create_timer(0.3).timeout
	await _hold(_mid("b_1_1"), _bare())
	check(_k("n_1") == 0.0, "3 stars: no line")
	await _press(_bare(), false)
	# red over the shop = sale: no line
	await _place(["SF-6", "WN-2", "WN-2"], {"0_0": "WN-2"})
	var shop: Vector2 = _rect(pr.cells["s_1"]).get_center()
	await _hold(_mid("b_0_0"), shop)
	check(pr._drag_sell and _k("n_1") == 0.0, "red over the shop: no line (%s)" % _k("n_1"))
	pr.cancel_drag()
	await create_timer(0.3).timeout

func _four() -> void: # 4 copies: over one of them only the 3 that are used
	var pr: Node = app.prep
	await _place(["WN-2", "SF-6", "WN-2", "", "WN-2"], {"0_0": "WN-2"})
	await _hold(_mid("b_0_0"), _bare())
	check([_k("n_0"), _k("n_2"), _k("n_4")].all(func(v: float) -> bool: return is_equal_approx(v, pr.ML_WEAK)), "4 copies, in the air: all weak")
	await _shot("four-weak")
	await _drag(_bare(), _mid("n_4"))
	check(_k("n_4") == 1.0 and _k("n_0") == 1.0 and _k("n_2") == 0.0, "over the last one: it + the first one, not the middle one (%s %s %s)" % [_k("n_0"), _k("n_2"), _k("n_4")])
	await _shot("four-full")
	var left: float = app.P["bench"][2]["uid"]
	await _press(_mid("n_4"), false)
	await create_timer(1.6).timeout
	var rest := (app.P["bench"] as Array).filter(func(u: Variant) -> bool: return u != null and u["id"] == "WN-2")
	check(rest.size() == 1 and rest[0]["uid"] == left, "the one without a line is the one that stays")

func _old() -> void: # the parts of click.gd this round touches
	await _rings()
	await _held()
