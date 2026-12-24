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
	var wn: Control = rb.get_node("Wins"); var lv: Control = rb.get_node("Lives")
	await _put(3)
	rb.wins = 7
	if a[3] == "rule":
		# 1) the rule alone, one hour of rest + 10 min pointed at per icon: how often, ever two in touching cells?
		rb.set_process(false)
		for st in [rb._wins_s, rb._lives_s]: st.lv = 0.7 if st.node == "Wins" else 1.0
		for on in [false, true]:
			var births := {"Wins": 0, "Lives": 0}; var seen := {"Wins": 0, "Lives": 0}; var most := 0; var touch := 0; var both := 0
			var last := {"Wins": -99.0, "Lives": -99.0}
			var secs := 300 if on else 1800
			for f in secs * 60:
				for st in [rb._wins_s, rb._lives_s]:
					var n: Control = rb.get_node(st.node)
					if on:
						st.f = 1.0
						st.t = 0.45 * sin(f * 0.05)
					var pr := root.get_final_transform() * n.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, n.size)
					rb._fizz(st, n, n.material, on, pr, 1.0 / 60.0)
					if st.ago == 0.0:
						births[st.node] += 1; last[st.node] = f / 60.0
						if absf(last.Wins - last.Lives) < 2.9: both += 1
					seen[st.node] += 1 if st.gr.size() > 0 else 0
					most = maxi(most, st.gr.size())
					for i in st.gr.size():
						for j in i:
							if maxf(absf(st.gr[i].c.x - st.gr[j].c.x), absf(st.gr[i].c.y - st.gr[j].c.y)) < 2.0: touch += 1
			print("INFO rule %s: s per grain trophy %.2f heart %.2f | share of time with a grain %.2f %.2f | most at once %d | touching %d | both within 3 s %d" % ["pointed" if on else "rest", secs / float(births.Wins), secs / float(births.Lives), seen.Wins / (secs * 60.0), seen.Lives / (secs * 60.0), most, touch, both])
		for st in [rb._wins_s, rb._lives_s]:
			st.t = 0.0; st.f = 0.0; st.on = false; st.gr.clear(); st.next = 60.0
		rb.set_process(true)
	if a[3] == "pics":
		# 2) pictures
		for c in [["full", 7, 5], ["ten", 10, 5], ["eight", 8, 4]]:
			rb.wins = c[1]; rb.lives = c[2]
			await create_timer(3.5).timeout
			shot.call(c[0] + "_rest")
			for q in (["Lives"] if c[0] == "full" else ["Wins", "Lives"]):
				var p: Vector2 = hit.call(q)
				for k in 10:
					for j in 6: await _plainmove(p + Vector2(14.0 * sin((k * 6 + j) * 0.22), 0))
					shot.call("%s_%s%d" % [c[0], q, k])
				print("INFO sway %s %s tilt %.2f slosh %.4f" % [c[0], q, rb.get_node(q).material.get_shader_parameter("tilt"), rb.get_node(q).material.get_shader_parameter("slosh")])
				await _plainmove(far)
		rb.wins = 7; rb.lives = 5; rb.round_no = 12
		await create_timer(3.5).timeout
		shot.call("round12")
		rb.round_no = 1
	if a[3] == "grid":
		# 3) 400 frames in a row of the two icons, pointed at, for grid.py
		for part in 4:
			rb.wins = [7, 10, 7, 9][part]; rb.lives = [5, 5, 2, 4][part]
			await create_timer(1.5).timeout
			var r: Rect2 = root.get_final_transform() * _rect(wn).merge(_rect(lv))
			var ri := Rect2i(Vector2i(r.position.floor()) - Vector2i(2, 2), Vector2i(r.size.ceil()) + Vector2i(5, 5))
			var tall := Image.create(ri.size.x, ri.size.y * 100, false, Image.FORMAT_RGB8)
			for st in [rb._wins_s, rb._lives_s]: st.next = 0.0
			var p: Vector2 = hit.call("Lives" if part % 2 == 0 else "Wins")
			for f in 100:
				for j in 3: await _plainmove(p + Vector2(9.0 * sin((f * 3 + j) * 0.12), 0))
				var im := root.get_texture().get_image()
				im.convert(Image.FORMAT_RGB8)
				tall.blit_rect(im, ri, Vector2i(0, f * ri.size.y))
			tall.save_png("%s/grid%d_%d.png" % [out, part, ri.size.y])
	if a[3] == "uv": # where is the icon really painted? the picture's own UV as a colour
		await create_timer(0.6).timeout
		rb.set_process(false)
		for n in [wn, lv]:
			print("INFO grid said ", n.name, " ", n.material.get_shader_parameter("px_rect"), " local ", n.position, " snap ", root.gui_snap_controls_to_pixels, " t ", root.snap_2d_transforms_to_pixel, " v ", root.snap_2d_vertices_to_pixel)
			var sh := Shader.new()
			sh.code = "shader_type canvas_item;\nvoid fragment() { COLOR = vec4(UV.x, UV.y, 0.0, 1.0); }"
			var m := ShaderMaterial.new()
			m.shader = sh
			n.material = m
		await process_frame
		await process_frame
		shot.call("uv")
	if a[3] == "handle": # what the trophy looks like without the second cut (test only, the game file is not changed)
		rb.wins = 10; rb.lives = 5
		await create_timer(2.5).timeout
		shot.call("handle_now")
		for n in [wn, lv]:
			var sh := Shader.new()
			sh.code = (n.material as ShaderMaterial).shader.code.replace("void fragment() {", "varying float va;\nvoid vertex() { va = COLOR.a; }\nvoid fragment() {").replace("vec4(1.0, 1.0, 1.0, COLOR.a);", "vec4(1.0, 1.0, 1.0, va);")
			(n.material as ShaderMaterial).shader = sh
		await create_timer(0.3).timeout
		shot.call("handle_fixed")
	if a[3] == "dbg": # the liquid shader itself, painting its own cell numbers
		rb.wins = 10; rb.lives = 5
		await create_timer(2.5).timeout
		rb.set_process(false)
		for n in [wn, lv]:
			var sh := Shader.new()
			sh.code = (n.material as ShaderMaterial).shader.code.replace("COLOR = res * vec4(1.0, 1.0, 1.0, COLOR.a);", "COLOR = vec4(c.a, o, ink0(TEXTURE, uv, lod), 1.0);")
			(n.material as ShaderMaterial).shader = sh
			print("INFO grid dbg ", n.material.get_shader_parameter("px_rect"), " cell ", n.material.get_shader_parameter("cell"))
		await process_frame
		await process_frame
		shot.call("dbg")
	if a[3] == "cells": # every grid cell of both full icons, 8 far-apart cells a frame: is each grain whole or not drawn at all?
		rb.wins = 10; rb.lives = 5
		await create_timer(2.5).timeout
		rb.set_process(false)
		var r: Rect2 = root.get_final_transform() * _rect(wn).merge(_rect(lv))
		var ri := Rect2i(Vector2i(r.position.floor()) - Vector2i(2, 2), Vector2i(r.size.ceil()) + Vector2i(5, 5))
		print("INFO grid px_rect wins ", wn.material.get_shader_parameter("px_rect"), " lives ", lv.material.get_shader_parameter("px_rect"), " crop ", ri, " cell ", wn.material.get_shader_parameter("cell"))
		print("INFO grid number y ", rb.get_node("RoundNum").position.y, " trophy y ", wn.position.y, " h ", wn.size.y, " box ", rb.position, " size ", rb.size)
		var tall := Image.create(ri.size.x, ri.size.y * 192, false, Image.FORMAT_RGB8)
		for f in 192: # 48 x 32 cells
			var g := PackedVector2Array()
			for i in 8:
				var q: int = f + i * 192
				g.append(Vector2(q % 48, q / 48))
			for n in [wn, lv]: n.material.set_shader_parameter("grains", g)
			await process_frame
			await process_frame
			var im := root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			tall.blit_rect(im, ri, Vector2i(0, f * ri.size.y))
		tall.save_png("%s/grid9_%d.png" % [out, ri.size.y])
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
