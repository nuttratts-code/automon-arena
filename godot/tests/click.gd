# Set 339zzh: the mouse test of every page. test_ui.gd emits the signals itself, so a page whose buttons cannot be clicked passed there.
#   <godot> --headless --path <game> -s res://tests/click.gd        (AM_LANG=th|en picks the language)
#   -- --shots <dir>  = with a window: also saves a picture of the pages
# Real mouse events (Input.parse_input_event) on the running game: ① the mouse reaches every visible button / field ② the empty area of a full
# page never lets the mouse through to the game behind ③ the clicks do what they say ④ the main button's corner lines are straight
# ⑤ no script error on the way. Not a test_*.gd file: run.gd has no frames. Last line: "CLICK TEST: PASS n/n" or "CLICK TEST: FAIL f/n".
extends SceneTree

const RR := preload("res://scripts/runrunes.gd")
const PB := preload("res://scripts/ui/plate_bake.gd")
const TH := preload("res://scripts/ui/theme.gd")
const FILES := ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]

class Errs extends Logger:
	var list: Array[String] = []
	func _log_error(_fn: String, file: String, line: int, code: String, why: String, _ed: bool, type: int, _bt: Array[ScriptBacktrace]) -> void:
		if type == ERROR_TYPE_SCRIPT:
			list.append("%s:%d %s" % [file.get_file(), line, why if why != "" else code])

var app: Node
var total := 0
var fails: Array[String] = []
var shots := ""

func check(ok: bool, what: String) -> void:
	total += 1
	if not ok:
		fails.append(what)

func _fr(n: int = 8) -> void:
	for i in n:
		await process_frame

func _rect(c: Control) -> Rect2:
	var t := c.get_global_transform_with_canvas()
	return Rect2(t * Vector2.ZERO, t.get_scale() * c.size)

func _send(e: InputEventMouse, p: Vector2) -> void:
	e.position = root.get_final_transform() * p
	e.global_position = e.position
	Input.parse_input_event(e)
	await process_frame

func _move(p: Vector2) -> void:
	await _send(InputEventMouseMotion.new(), p)
	await process_frame

func _click(c: Control) -> void:
	var p := _rect(c).get_center()
	await _move(p)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		await _send(e, p)
	await _fr(20)

func _named(page: Node, nm: String) -> Control:
	return page.find_child(nm, true, false)

func _path(c: Control) -> String:
	return str(c.get_path()).trim_prefix("/root/Main/") if c != null else "nothing"

func _reach(tag: String, page: Node, skip: Array = []) -> void:
	var vp := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var n0 := total
	for n in page.find_children("*", "Control", true, false):
		if not (n is BaseButton or n is LineEdit) or not (n as Control).is_visible_in_tree() or skip.has(String(n.name)):
			continue
		var par: Node = n.get_parent()
		while par != null and par != page and not (par is ScrollContainer):
			par = par.get_parent()
		if par is ScrollContainer and par != page:
			(par as ScrollContainer).ensure_control_visible(n)
			await _fr(2)
		var c := _rect(n).get_center()
		if not vp.has_point(c):
			check(false, "%s: %s is off the screen" % [tag, _path(n)])
			continue
		await _move(c)
		var h := root.gui_get_hovered_control()
		check(h != null and (h == n or n.is_ancestor_of(h)), "%s: %s is covered by %s" % [tag, _path(n), _path(h)])
	check(total > n0, tag + ": no button found, the page did not open")

func _solid(tag: String, page: Node) -> void:
	var v := root.get_visible_rect().size
	for p in [Vector2(0.5, 0.96), Vector2(0.1, 0.5), Vector2(0.9, 0.5), Vector2(0.5, 0.03), Vector2(0.97, 0.03), Vector2(0.3, 0.9), Vector2(0.7, 0.9)]:
		await _move(v * p)
		var h := root.gui_get_hovered_control()
		check(h != null and (h == page or page.is_ancestor_of(h)), "%s: the mouse goes through at %s to %s" % [tag, p, _path(h)])

func _shot(nm: String) -> void:
	if shots != "":
		await _fr(4)
		root.get_texture().get_image().save_png("%s/%s.png" % [shots, nm])

# the light inner line of the Fight plate at the top left cut: every point on one straight line (it was bent when the corner cell was too small)
func _straight(key: String) -> void:
	var im: Image = (PB._cache[key] as Texture2D).get_image()
	var pts: Array[Vector2] = []
	for y in im.get_height() / 2:
		for x in mini(im.get_width() / 2, 260):
			var c := im.get_pixel(x, y)
			if absf(c.r - 0.243) < 0.1 and absf(c.g - 0.49) < 0.1 and absf(c.b - 0.588) < 0.1 and c.a > 0.8:
				pts.append(Vector2(x, y))
				break
	var side := 9999.0
	for p in pts:
		side = minf(side, p.x)
	pts = pts.filter(func(p: Vector2) -> bool: return p.x > side + 2.0)
	if pts.size() < 10:
		check(false, "corner line not found in " + key)
		return
	var a := pts[0]
	var b := pts[-1]
	var worst := 0.0
	for p in pts:
		worst = maxf(worst, absf(p.x - lerpf(a.x, b.x, (p.y - a.y) / (b.y - a.y))))
	check(worst <= 3.0, "main button %s: corner line bent by %.1f px" % [key, worst])

func _initialize() -> void:
	if OS.get_name() == "Windows": # set 404: really off the screen; Godot pulls --position back until 1/3 of the window shows
		DisplayServer.window_set_position(Vector2i(6000, 200))
	var errs := Errs.new()
	OS.add_logger(errs)
	var a := OS.get_cmdline_user_args()
	if a.has("--shots"):
		shots = a[a.find("--shots") + 1]
		DirAccess.make_dir_recursive_absolute(shots)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	app.set_meta("no_hub_names", true)
	for k in FILES: # never the player's own files
		app.set(k, "user://click-%s.json" % k)
	_clean()
	root.add_child(app)
	app.clip_ok = false # never the clipboard of the computer the test runs on
	app.zoom_s = 0.0
	await _fr(10)
	await _pages()
	for k in PB._cache:
		if String(k).begins_with("fight_btn|"):
			_straight(k)
	for e in errs.list:
		check(false, "script error " + e)
	OS.remove_logger(errs)
	_clean()
	for f in fails:
		printerr("FAIL " + f)
	print("CLICK TEST: PASS %d/%d" % [total, total] if fails.is_empty() else "CLICK TEST: FAIL %d/%d" % [fails.size(), total])
	quit(0 if fails.is_empty() else 1)

# 339zzi: the bench while a shop card is held (button down, moves, button up)
func _hold(from: Vector2, to: Vector2) -> void:
	await _move(from)
	await _press(from, true)
	await _drag(from, to)

func _back(from: Vector2, to: Vector2) -> void:
	await _drag(from, to)
	await _press(to, false)

func _drag(from: Vector2, to: Vector2) -> void:
	for i in 10:
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.relative = root.get_final_transform().basis_xform((to - from) / 10.0) # set 405: screen pixels like a real mouse, else the grab spot is off
		await _send(e, from.lerp(to, (i + 1) / 10.0))
	await create_timer(0.4).timeout

func _press(p: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	await _send(e, p)

func _bench() -> void:
	app.start_new_run(4242)
	app.P["gold"] = 50.0
	app.render()
	await _fr(20)
	var pr: Node = app.prep
	var sh: Control = pr.bench_hand.get_node("BenchShadow")
	var lb: Label = sh.get_node("BenchHint")
	var area := _rect(pr.bench_drop)
	var on := area.position + Vector2(area.size.x * 0.8, area.size.y * 0.5)
	var off := Vector2(area.end.x, area.position.y - 90.0) # bare ground right of the board tiles
	var dark := func() -> float: return float((sh.material as ShaderMaterial).get_shader_parameter("dark"))
	check(not sh.visible, "bench: no shadow while nothing is held")
	for i in 2:
		var from := _rect(pr.cells["s_%d" % i]).get_center()
		await _hold(from, off)
		var far: float = dark.call()
		check(sh.visible and far > 0.0, "bench %d: a held card must darken the bench" % i)
		check(lb.is_visible_in_tree() == (i == 0), "bench %d: the words belong to an empty bench only" % i)
		check(lb.text == TH.ui_text("g_bench_put") and lb.get_minimum_size().x < lb.size.x, "bench: words '%s'" % lb.text)
		if i == 0:
			check(absf(_rect(lb).get_center().x - _rect(pr.bench_hand.get_node("BenchCount")).get_center().x) < 1.0, "bench: words not above the count")
			check(_rect(sh).encloses(area.grow(-6.0)), "bench: the shadow must cover the drop area %s %s" % [_rect(sh), area])
		await _shot("bench-%d" % i)
		await _press(off, false)
		await create_timer(0.4).timeout
		check(not sh.visible and pr.bench_hand.cards().size() == i, "bench %d: let go outside the bench = no shadow, no card" % i)
		await _hold(from, on)
		check(dark.call() > far + 0.05, "bench %d: darker with the pointer over the bench" % i)
		check(lb.is_visible_in_tree() == (i == 0), "bench %d: the words stay while the held card is beside them" % i)
		if i == 0:
			await _drag(on, area.get_center())
			check(not lb.is_visible_in_tree(), "bench: no words under the held card")
		if DisplayServer.get_name() == "headless": # the drop copies the screen (prep._drag_fly_rect): no picture there
			await _back(on, off)
			app.do_buy(i, null)
		else:
			await _press(on if i > 0 else area.get_center(), false)
		await create_timer(0.4).timeout
		check(not sh.visible and pr.bench_hand.cards().size() == i + 1, "bench %d: let go on the bench = one card more" % i)

# 339zzk: a card shows no ring in any state (owner A2 B2) — no ring part in its picture, no box drawn by its cell
func _no_ring(k: String) -> bool:
	var cell: Control = app.prep.cells[k]
	var c3: Node = cell.get_node_or_null("Card3D")
	var sb: StyleBoxFlat = cell.get_theme_stylebox("panel") as StyleBoxFlat
	for card: Node in ([c3.card, c3.card_lo] if c3 != null else []):
		var r := card.get_node_or_null("Card/Ring") as Control
		if r != null and r.visible:
			return false
	return sb == null or (sb.border_width_top == 0 and sb.bg_color.a == 0.0)

# the light of a board tile: its colour, null = off
func _tile(k: String) -> Variant:
	var sk: Array = app.prep.cells[k].stage_slot
	var rk: String = app.stage.key(int(sk[0]), int(sk[1]), int(sk[2]))
	return app.stage.tiles[rk].albedo_color if app.stage.lit.has(rk) else null

func _tap(at: Vector2) -> void:
	await _move(at)
	await _press(at, true)
	await _press(at, false)
	await _fr(6)

func _rings() -> void:
	app.start_new_run(4242)
	app.P["gold"] = 50.0
	var put := func(ids: Array) -> void:
		for i in 6:
			app.P["uid"] = float(app.P["uid"]) + 1.0
			app.P["bench"][i] = {"uid": app.P["uid"], "id": ids[i], "level": 1.0, "perm": {}, "paid": 3.0} if i < ids.size() else null
		app.render()
		await _fr(10)
	app.P["uid"] = float(app.P["uid"]) + 1.0
	app.P["board"][1][0] = {"uid": app.P["uid"], "id": "WN-2", "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["shop"][1] = {"id": "HL-1", "locked": false}
	var pr: Node = app.prep
	await put.call(["HL-1", "HL-1", "SF-6", "PL-5"])
	var off := Vector2(_rect(pr.bench_drop).end.x, _rect(pr.bench_drop).position.y - 90.0)
	await _tap(_rect(pr.cells["n_1"]).get_center())
	check(pr.cells["n_1"].picked and _no_ring("n_1"), "tapped bench card: no ring")
	await _shot("ring-tapped")
	await _tap(_rect(pr.cells["s_1"]).get_center())
	check(pr.cells["n_0"].mergeable and pr.cells["n_1"].mergeable, "tapped shop card: two bench cards can merge with it")
	check(_no_ring("n_0") and _no_ring("n_1") and _no_ring("s_1"), "can merge: no ring (bench + shop)")
	await _shot("ring-merge")
	app.set_highlight(app.cm["HL-1"]["tribe"])
	await _fr(10)
	check(_no_ring("n_0") and _no_ring("n_2"), "tribe look-up: no ring on cards")
	check(pr.cells["n_0"].modulate.a == 1.0 and pr.cells["n_2"].modulate.a < 0.5, "tribe look-up: the other tribes fade")
	await _shot("ring-tribe")
	app.set_highlight(null)
	await _fr(10)
	check(pr.cells["n_2"].modulate.a == 1.0, "tribe look-up closed: no card faded")
	await put.call(["HL-1", "WY-8", "SF-6", "PL-5", "PT-1", "HL-1"])
	var unit := _rect(pr.cells["b_1_0"]).get_center()
	await _hold(unit, off)
	var words: Array = pr.board_grid.get_children().filter(func(c: Node) -> bool: return c is Label and c.visible and c != pr.xs_label)
	check(words.is_empty(), "floor words back / mid / front must stay off while a unit is held")
	await _drag(off, _rect(pr.cells["n_1"]).get_center())
	await _fr(6)
	check(_no_ring("n_1") and _no_ring("n_0"), "full bench, unit over a card (swap): no ring")
	await _shot("ring-swap")
	await _back(_rect(pr.cells["n_1"]).get_center(), off)
	await create_timer(0.4).timeout
	check(_no_ring("n_1"), "let go elsewhere: no ring")
	# 339zzk: a shop card over a taken place — the light says yes only when the drop is taken, and goes out after it
	app.P["shop"][0] = {"id": "HL-7", "locked": false}
	app.render()
	await _fr(10)
	var shop := _rect(pr.cells["s_0"]).get_center()
	var ids := func() -> Array: return (app.P["bench"] as Array).map(func(u: Variant) -> Variant: return u["id"])
	var was: Array = ids.call()
	var card1 := _rect(pr.cells["n_1"]).get_center()
	await _hold(shop, card1)
	check(_no_ring("n_1"), "full bench, shop card over another card: no ring")
	await _shot("ring-shop")
	if DisplayServer.get_name() == "headless": # letting go of a CARD copies it from the last drawn frame (prep._drag_fly_rect); no frame here
		await _back(card1, off)
		await create_timer(0.4).timeout
	else:
		await _press(card1, false)
		await create_timer(0.4).timeout
		check(ids.call() == was and app.P["gold"] == 50.0 and _no_ring("n_1"), "full bench, shop card let go on another card: not bought, no ring left")
	await _hold(shop, unit)
	check(_tile("b_1_0") == null, "shop card over another board unit: its tile does not light")
	await _shot("tile-shop")
	await _press(unit, false)
	await create_timer(0.4).timeout
	check(app.P["board"][1][0]["id"] == "WN-2" and app.P["gold"] == 50.0 and _tile("b_1_0") == null, "shop card let go on another board unit: not bought, no light left")
	var free := _rect(pr.cells["b_0_1"]).get_center()
	await _hold(shop, free)
	check(_tile("b_0_1") == pr.cells["b_0_1"].DROP and _tile("b_1_0") == null, "shop card over an empty tile: that tile lights")
	await _back(free, off)
	await create_timer(0.4).timeout
	check(_tile("b_0_1") == null, "let go elsewhere: tile light off")
	await _hold(card1, unit)
	check(_tile("b_1_0") == pr.cells["b_1_0"].DROP, "bench card over a board unit (swap): the tile lights")
	await _back(unit, off)
	await create_timer(0.4).timeout
	app.P["gold"] = 0.0
	app.render()
	await _fr(10)
	await _hold(shop, free)
	await _press(free, false)
	await create_timer(0.4).timeout
	check(app.P["board"][0][1] == null and _tile("b_0_1") == null, "a buy refused for gold: no light left on the tile")
	app.P["gold"] = 50.0
	app.P["bench"][5]["id"] = "WN-2"
	app.P["shop"][0] = {"id": "WN-2", "locked": false}
	app.render()
	await _fr(10)
	await _hold(shop, unit)
	check(_tile("b_1_0") == pr.cells["b_1_0"].METAL, "shop card = the 3rd copy over a board unit: the tile lights grey (2 stars)")
	await _shot("tile-merge")
	await _back(unit, off)
	await create_timer(0.4).timeout
	check(_tile("b_1_0") == null, "3rd copy let go elsewhere: gold light off")

# 339zzl: what is held leaves an empty place, a refused drop comes back, moved cards slide, a merge closes the bench up last
func _held() -> void:
	app.start_new_run(4242)
	app.P["gold"] = 50.0
	var pr: Node = app.prep
	var put := func(ids: Array) -> void:
		for i in 6:
			app.P["uid"] = float(app.P["uid"]) + 1.0
			app.P["bench"][i] = {"uid": app.P["uid"], "id": ids[i], "level": 1.0, "perm": {}, "paid": 3.0} if i < ids.size() else null
		app.render()
		await _fr(12)
	app.P["uid"] = float(app.P["uid"]) + 1.0
	app.P["board"][1][0] = {"uid": app.P["uid"], "id": "WN-2", "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["shop"][0] = {"id": "HL-7", "locked": false}
	await put.call(["HL-1", "WY-8", "SF-6", "PL-5", "PT-1", "HL-7"])
	await create_timer(1.2).timeout
	var c3 := func(k: String) -> Control: return pr.cells[k].get_node_or_null("Card3D")
	var alpha := func(k: String) -> float: return float(c3.call(k).modulate.a) if c3.call(k) != null else -1.0
	var off := func(k: String) -> float: return c3.call(k).position.length() if c3.call(k) != null else -1.0
	var ids := func() -> Array: return (app.P["bench"] as Array).map(func(u: Variant) -> Variant: return u["id"] if u != null else "")
	var bare := Vector2(_rect(pr.bench_drop).end.x, _rect(pr.bench_drop).position.y - 90.0)
	var mid := func(k: String) -> Vector2: return _rect(pr.cells[k]).get_center()
	var was: Array = ids.call()
	var x4: float = pr.cells["n_4"].position.x
	# bench card
	await _hold(mid.call("n_3"), mid.call("n_3") + Vector2(-21, -28))
	check(alpha.call("n_3") == 0.0, "held bench card, pointer still over it: its place must be empty (alpha %s)" % alpha.call("n_3"))
	await _shot("held-bench")
	await _drag(mid.call("n_3"), bare)
	check(alpha.call("n_3") == 0.0 and alpha.call("n_2") == 1.0, "held bench card over the ground: only its own place is empty")
	check(pr.cells["n_4"].position.x == x4, "the other cards keep their places while one is held")
	await _press(bare, false)
	check(alpha.call("n_3") < 1.0 and pr._flying != null, "let go on bare ground: it flies back, it does not pop up")
	await create_timer(0.4).timeout
	check(alpha.call("n_3") == 1.0 and pr._flying == null and not pr.cells["n_3"].held and ids.call() == was, "let go on bare ground: the card is back in its place")
	# swap on the bench
	if DisplayServer.get_name() != "headless": # letting go of a CARD copies the last drawn frame (prep._drag_fly_rect)
		var spot: Vector2 = mid.call("n_1") - Vector2(12, 0) # 339zzm: insert (was: swap)
		await _hold(mid.call("n_3"), spot)
		await _press(spot, false)
		await create_timer(0.4).timeout
		check(off.call("n_1") == 0.0 and off.call("n_3") == 0.0 and alpha.call("n_1") == 1.0 and alpha.call("n_3") == 1.0, "swap: both cards end in their places")
		check(ids.call() == ["HL-1", "PL-5", "WY-8", "SF-6", "PT-1", "HL-7"], "insert: %s" % str(ids.call()))
	# board unit onto a full bench: the card it swaps with goes up, the unit comes down
	await _hold(mid.call("n_2"), mid.call("b_1_0"))
	await _press(mid.call("b_1_0"), false)
	check(alpha.call("n_2") < 1.0, "bench card swapped with a board unit: the unit's card fades in while it flies down")
	await create_timer(0.5).timeout
	check(ids.call()[2] == "WN-2" and alpha.call("n_2") == 1.0 and app.stage.unit("prep", "b_1_0")["spr"].layers != 0, "bench card swapped with a board unit: both show in their new places")
	# shop card
	await _hold(mid.call("s_0"), bare)
	check(alpha.call("s_0") == 0.0 and pr.cells["s_0"].find_child("EmptySlot", true, false) != null, "held shop card: its slot looks like a bought one")
	await _shot("held-shop")
	await _press(bare, false)
	await create_timer(0.4).timeout
	check(pr._flying == null and not pr.cells["s_0"].held, "shop card let go on bare ground: nothing left in the air")
	check(alpha.call("s_0") == 1.0 and pr.cells["s_0"].find_child("EmptySlot", true, false) == null and app.P["gold"] == 50.0, "shop card let go on bare ground: back in the shop")
	# board unit
	var v: Dictionary = app.stage.unit("prep", "b_1_0")
	var chips: Control = pr.unit_chips.get_node("Chips_b_1_0")
	await _hold(mid.call("b_1_0"), bare)
	check(v["spr"].layers == 0 and v["shadow"].layers == 0 and not chips.visible, "held board unit: its tile is empty")
	await _shot("held-board")
	await _press(bare, false)
	await create_timer(0.4).timeout
	check(v["spr"].layers != 0 and v["shadow"].layers != 0 and chips.visible, "board unit let go on bare ground: back on its tile")
	# bought onto the bench: it slides in from the hand, the others make room
	if DisplayServer.get_name() != "headless":
		await put.call(["HL-1", "WY-8", "SF-6"])
		var left: Vector2 = mid.call("n_0") - Vector2(20, 0)
		await _hold(mid.call("s_0"), left)
		await _press(left, false)
		await _fr(1)
		check(app.P["bench"][3] != null and app.P["bench"][0]["id"] == "HL-7" and off.call("n_0") > 5.0 and off.call("n_1") < 1.0, "bought onto the bench: new card %.1f slides, the others %.1f stand already" % [off.call("n_0"), off.call("n_1")])
		await create_timer(0.5).timeout
		check(off.call("n_3") == 0.0 and off.call("n_1") == 0.0 and alpha.call("n_3") == 1.0, "bought onto the bench: all at rest")
	# merge: the cards that stay do not move before the copies left
	await put.call(["HL-1", "WY-8", "SF-6", "WY-8", "WY-8", "HL-7"])
	if DisplayServer.get_name() == "headless":
		return
	var old: Vector2 = pr.shop3d.drawn_at(pr.cells["n_5"])
	await _hold(mid.call("n_3"), mid.call("n_1") + Vector2(0, 6))
	await _press(mid.call("n_1") + Vector2(0, 6), false)
	await _fr(3)
	check(ids.call().count("WY-8") < 3 and pr.shop3d.drawn_at(pr.cells["n_5"]).distance_to(old) < 1.0, "merge: the bench waits for the copies")
	await _shot("merge-wait")
	await create_timer(0.7).timeout
	check(off.call("n_5") == 0.0 and pr.shop3d.drawn_at(pr.cells["n_5"]).distance_to(old) > 20.0, "merge: then it closes up")

func _clean() -> void:
	for k in FILES:
		for s in ["", "_prev"]:
			var p := "user://click-%s%s.json" % [k, s]
			if FileAccess.file_exists(p):
				DirAccess.remove_absolute(p)

func _pages() -> void:
	# first start: the name page
	app.player_name = ""
	app.boot()
	await _fr()
	await _shot("name")
	await _reach("name", app.name_scr)
	await _solid("name", app.name_scr)
	app.name_scr.input.release_focus()
	await _click(app.name_scr.input)
	check(app.name_scr.input.has_focus(), "name: a click must put the cursor in the field")
	app.name_scr.input.text = "ทดสอบ"
	await _click(app.name_scr.go)
	check(not app.name_scr.visible and app.screen == "prep" and app.player_name == "ทดสอบ", "name: a click on the button must start the game")
	app.name_scr.visible = false
	app.player_name = "ทดสอบ"
	# next start: the continue page, one fresh boot per button
	app.start_new_run(4242)
	await _fr(10)
	await _reach("prep", app.prep)
	for step in ["ResumeRename", "ResumeCode", "ResumeGo", "ResumeNew"]:
		app.save_run()
		app.boot()
		await _fr()
		if step == "ResumeRename":
			await _shot("resume")
			await _reach("resume", app.resume_scr)
			await _solid("resume", app.resume_scr)
		var seed0: Variant = app.P["seed"]
		await _click(_named(app.resume_scr, step))
		match step:
			"ResumeRename":
				check(app.name_scr.visible, "resume: rename must open the name page")
			"ResumeCode":
				check(app.popups.is_open(), "resume: copy without a clipboard must open the code window")
				await _reach("resume-code", app.pop)
				app.popups.close()
				app._say_code(TH.ui_text("code_done"), false) # with a clipboard: the page itself answers
				await _fr()
				check(app.resume_scr.msg.is_visible_in_tree() and app.resume_scr.msg.text == TH.ui_text("code_done"), "resume: copy must answer on the page")
				await _shot("resume-copied")
				await _reach("resume-copied", app.resume_scr)
			"ResumeGo":
				check(app.screen == "prep" and not app.resume_scr.visible and app.P["seed"] == seed0, "resume: a click on continue must open the saved run")
			"ResumeNew":
				check(app.screen == "prep" and not app.resume_scr.visible and app.P["seed"] != seed0, "resume: a click on new run must start another run")
		app.name_scr.visible = false
		app.resume_scr.visible = false
		app.screen = "prep"
		app.render()
	# windows and pages over the shop
	app.start_new_run(4242)
	app._on_menu("credits")
	await _fr(10)
	var cr: Node = app.get_child(app.get_child_count() - 1)
	await _reach("credits", cr)
	cr.call("close")
	await _fr()
	for kind in ["legend", "gloss", "runes", "tribes", "shop", "diff", "replays", "log"]:
		app.popups.open(kind)
		await _fr()
		await _reach("window " + kind, app.pop)
		app.popups.close()
	app.sysm.open_pause()
	await _fr()
	await _reach("pause", app.sysm)
	app.sysm.close_all()
	app.ask_name(func() -> void: app.render())
	await _fr()
	await _reach("rename", app.name_scr)
	await _solid("rename", app.name_scr)
	app.name_scr.visible = false
	for kind in ["win", "boss", "sc"]:
		app.P["rn"]["offer"] = null
		RR.rn_make_offer(app.P, kind)
		app.render()
		await _fr()
		await _reach("offer " + kind, app.offer)
	await _bench()
	await _held()
	await _rings()
	# one fight
	app.start_new_run(4242)
	app.do_buy(0, null)
	app.do_buy(1, null)
	app.do_move({"at": "bench", "i": 0.0}, {"at": "board", "row": 0.0, "lane": 0.0})
	app.do_move({"at": "bench", "i": 1.0}, {"at": "board", "row": 1.0, "lane": 1.0})
	await _fr(20)
	await _click(app.prep.btn_fight)
	await create_timer(2.5).timeout
	check(app.screen == "battle", "a click on Fight must start the fight")
	if app.screen == "battle":
		await _reach("battle", app.battle)
		app.battle.skip_now()
		await create_timer(1.5).timeout
		await _shot("battle-end")
		await _reach("battle-end", app.battle, ["Stop", "SpeedCycle"]) # the match is over: the result card's dim covers them on purpose
		for tab in 4:
			app.popups.mx_state["tab"] = tab
			app.popups.open("mx")
			await _fr()
			await _reach("details %d" % tab, app.pop)
		app.popups.close()
		await _fr()
		await _click(app.battle.btn_next)
		await create_timer(1.0).timeout
		check(app.screen == "prep", "a click on next round must open the shop")
	# run end: given up, then a cleared run (rendered again on the same page)
	app.P["rn"]["offer"] = null
	app.screen = "prep"
	app.render()
	app.give_up()
	await _fr(20)
	await _shot("runend")
	await _reach("run end", app.run_end)
	app.run_end.show_details(true)
	await _fr()
	await _reach("run end details", app.run_end)
	app.run_end.show_details(false)
	app.P["wins"] = 10.0
	app.P["hearts"] = 2.0
	app.render()
	await _fr(10)
	await _shot("runend-won")
	await _reach("run end won", app.run_end)
	app.copy_run_code()
	await _fr()
	await _reach("code window", app.pop)
	app.popups.close()
	await _fr()
	await _click(_named(app.run_end, "EndNew"))
	check(app.screen == "prep", "a click on new run at the run end must start a run")
