extends SceneTree
const TH := preload("res://scripts/ui/theme.gd")
# set 339zze: where does a REAL drag of a board unit onto the bench end? scan over x, bench with 3 / 4 / 5 cards.
var out := ""
var app: Node
var pr: Control
var _last := Vector2.ZERO
const B := ["HL-1", "WY-8", "SF-6", "PL-5", "PT-1"]
func _u(id: String, lv: float) -> Dictionary:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return {"uid": app.P["uid"], "id": id, "level": lv, "perm": {}, "paid": 3.0}
func _mouse(p: Vector2, press := -1) -> void: # p = canvas px
	var w := root.get_final_transform() * p
	var e: InputEventMouse
	if press >= 0:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = press == 1
	else:
		e = InputEventMouseMotion.new()
		e.relative = w - _last
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if press != 0 else 0
	e.position = w
	e.global_position = w
	_last = w
	Input.parse_input_event(e)
	await process_frame
func _rect(c: Control) -> Rect2:
	var t := c.get_global_transform_with_canvas()
	return Rect2(t * Vector2.ZERO, t.get_scale() * c.size)
func _put(n: int) -> void:
	for i in app.P["bench"].size(): app.P["bench"][i] = _u(B[i], 1.0) if i < n else null
	for r in 3:
		for l in 2: app.P["board"][r][l] = null
	app.P["board"][1][0] = _u("WN-2", 1.0)
	app.render()
	for i in 5: await process_frame
func _count() -> int:
	var k := 0
	for x in app.P["bench"]:
		if x != null: k += 1
	return k
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	app.set_meta("force_" + a[2], true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339zzn-%s.json" % k)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10: await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	app.start_new_run(4242)
	pr = app.prep
	await create_timer(1.6).timeout
	var s := root.get_final_transform().get_scale().x
	print("INFO keys ", pr.cells.keys())
	var src: Control = null
	for k in pr.cells:
		var rf: Dictionary = pr.cells[k].ref
		if rf["at"] == "board" and int(rf["row"]) == 1 and int(rf["lane"]) == 0: src = pr.cells[k]
	var d := _rect(pr.bench_drop)
	var mid := func(k: String) -> Vector2: return _rect(pr.cells[k]).get_center()
	var full := a[1]
	var shot := func(nm: String) -> void: root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, full, nm])
	var rb: Control = pr.find_child("RoundBox", true, false)
	var gs := GDScript.new()
	gs.source_code = FileAccess.get_file_as_string("res://scripts/ui/round_box.gd").replace("get_global_mouse_position()", "(get_meta(\"tm\", Vector2(-999, -999)) as Vector2)")
	print("INFO box mouse swap ", gs.reload())
	rb.set_script(gs)
	app.render()
	rb.call("_texts")
	var hit := func(q: String) -> Vector2: return _rect(rb.get_node(q)).get_center()
	var far := Vector2(500, 200)
	await _mouse(far)
	if a[3] == "grid": # 339zzn-2: 400 frames in a row of the two icons, one under the other in one picture (no PNG per frame)
		await _put(3)
		rb.wins = 7
		await create_timer(1.5).timeout
		var r: Rect2 = _rect(rb.get_node("Wins")).merge(_rect(rb.get_node("Lives")))
		r = root.get_final_transform() * r
		var ri := Rect2i(Vector2i(r.position.floor()) - Vector2i(2, 2), Vector2i(r.size.ceil()) + Vector2i(5, 5))
		print("INFO grid rect ", ri, " win ", root.size, " scale ", s)
		for part in 4:
			var tall := Image.create(ri.size.x, ri.size.y * 100, false, Image.FORMAT_RGB8)
			var c: Vector2 = hit.call("Lives" if part == 1 else "Wins")
			for f in 100:
				await _plainmove(far if part % 3 == 0 else c + Vector2(9.0 * sin(f * 0.35), 0))
				var im := root.get_texture().get_image()
				im.convert(Image.FORMAT_RGB8)
				tall.blit_rect(im, ri, Vector2i(0, f * ri.size.y))
			tall.save_png("%s/grid%d_%d.png" % [out, part, ri.size.y])
		print("DONE")
		quit()
		return
	if a[3] == "fizz":
		await _put(3)
		rb.wins = 7
		await create_timer(2.0).timeout
		for k in 8:
			shot.call("rest%d" % k)
			await create_timer(0.35).timeout
		for q in ["Lives", "Wins"]:
			var c: Vector2 = hit.call(q)
			await _plainmove(c)
			for k in 8:
				for j in 9: await _plainmove(c + Vector2(9.0 * sin((k * 9 + j) * 0.35), 0))
				shot.call("hover%s%d" % [q, k])
				print("INFO hover %s tilt %.2f fizz %.2f" % [q, rb.get_node(q).material.get_shader_parameter("tilt"), rb.get_node(q).material.get_shader_parameter("fizz")])
		await _plainmove(far)
		rb.lives = 2
		await create_timer(2.5).timeout
		shot.call("low_rest")
		await _plainmove(hit.call("Lives"))
		await create_timer(0.8).timeout
		shot.call("low_hover")
		await _plainmove(far)
		rb.lives = 5
	if a[3] == "fizz":
		print("DONE")
		quit()
		return
	for n in [5, 6]:
		await _put(n if n < 6 else 5)
		if n == 6:
			app.P["bench"][5] = _u("WN-2", 1.0)
			app.render()
		rb.wins = 0
		await create_timer(2.2).timeout
		shot.call("bench%d" % n)
		for ch in pr.bench_hand.get_children():
			if ch is Control and ch.visible and (ch.name.begins_with("b_") or ch.name.begins_with("n_")):
				print("INFO first card ", _rect(ch)); break
	print("INFO box ", _rect(rb.get_node("BoxShade")), " heart ", _rect(rb.get_node("Lives")), " div1 ", _rect(rb.get_node("Div1")), " trophy ", _rect(rb.get_node("Wins")), " div2 ", _rect(rb.get_node("Div2")), " drop ", _rect(pr.bench_hand.get_node("BenchDrop")), " fight ", _rect(pr.bench_hand.get_node(pr.bench_hand.fight_path)))
	await _put(3)
	var grab := Vector2.ZERO
	for k in pr.cells:
		var rf: Dictionary = pr.cells[k].ref
		if rf["at"] == "board" and int(rf["row"]) == 1 and int(rf["lane"]) == 0: grab = _rect(pr.cells[k]).get_center()
	await _mouse(grab)
	await _mouse(grab, 1)
	for q in 10: await _mouse(grab.lerp(Vector2(400, 250), (q + 1) / 10.0))
	await create_timer(0.5).timeout
	shot.call("held")
	await _mouse(Vector2(400, 250), 0)
	print("DONE")
	quit()
func _plainmove(w: Vector2) -> void:
	pr.find_child("RoundBox", true, false).set_meta("tm", w)
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * w
	e.global_position = e.position
	e.relative = e.position - _last
	_last = e.position
	Input.parse_input_event(e)
	await process_frame
