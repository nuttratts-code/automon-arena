# set 407l step 3: every character x 3 stars x every page of the fight panel, measured + shots. args: <out> <mode> <from> <to>
extends SceneTree
const TH := preload("res://scripts/ui/theme.gd")
const RR := preload("res://scripts/runrunes.gd")
var out := ""
var app: Control
var view: Node
var tm: Control
var fp: Control
var bad := 0

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var ar := OS.get_cmdline_user_args()
	out = ar[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	await create_timer(0.5).timeout
	app.start_new_run(4244)
	var team := [["HL-1", 3.0], ["PL-5", 1.0], ["SF-3", 1.0], ["HL-8", 3.0], ["WN-8", 3.0], ["PL-4", 2.0]]
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
	app.P["uid"] = 506.0
	app.P["round"] = 12.0
	app.screen = "prep"
	app.render()
	await create_timer(1.0).timeout
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	await create_timer(1.2).timeout
	view = app.battle.view
	view.advance(2000.0)
	view.playing = false
	await create_timer(0.3).timeout
	tm = app.battle._team
	fp = app.battle._panel()
	var hi: bool = ar[1] == "over"
	var all13 := {}
	for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: all13[bk[0]] = 999999.0 if hi else 25.0
	app.battle.set_process(false)          # the panel is driven by hand here
	var ids: Array = view.cm.keys()
	ids.sort()
	var foods: Array = []
	for g in TH.labels().get("runeDesc", {}): foods.append([str(g), RR.rn_rec(g)["name"] if RR.rn_rec(g) is Dictionary else str(g)])
	print("INFO characters ", ids.size(), " foods ", foods.size())
	var t_max := 0.0
	var sizes := {}
	for i in range(int(ar[2]), mini(int(ar[3]), ids.size())):
		var id: String = ids[i]
		for lv in [1, 2, 3]:
			for side in [0, 1]:
				var v: Dictionary = (view.units.values()[0] as Dictionary).duplicate(true)
				var c: Dictionary = view.cm[id]
				v.merge({"uid": 9000 + i * 10 + lv + side * 5, "id": id, "level": float(lv), "side": side, "down": false, "burn": 999999.0 if hi else 32.0, "shock": 999999.0 if hi else 13419.0,
					"armor": 999999.0 if hi else 1250.0, "maxHp": 999999.0 if hi else 1596.0, "hp": 555555.0 if hi else 1595.0}, true)
				v["stat"].merge(all13, true)
				v["stat"].merge({"atk": 999999.0 if hi else 1801.0, "multi": 99.0 if hi else 7.0, "burnHit": 999999.0 if hi else 32.0, "shockHit": 999999.0 if hi else 13268.0,
					"armorHit": 999999.0 if hi else 60.0, "healHit": 999999.0 if hi else 20.0, "cd": (99000.0 if side == 0 else 100.0) if hi else 3420.0}, true)
				v["stunL"] = 4000.0
				v["stunT"] = float(view.clock) - 1000.0
				var t0 := Time.get_ticks_usec()
				fp.show_unit(v, c, foods.slice(0, [1, 9, 53][lv - 1]) if side == 0 else [], {"hp": 61.0}, null, tm)
				var n := 0
				while not fp._built and n < 60:
					await process_frame
					n += 1
				t_max = maxf(t_max, (Time.get_ticks_usec() - t0) / 1000.0)
				_check("%s lv%d s%d p1" % [id, lv, side], sizes)
				if side == 0 and lv == 3: await _shot("%s_1" % id)
				if side == 0 and lv == 3 and i == int(ar[2]):
					fp._foodon = true; fp._lay()
					for k in 60:
						await _wheel(fp._list)
						_checklist("food")
						if k in [2, 12]: await _shot("food%d" % k)
					await _shot("foodend")
					fp._foodon = false; fp._scroll = 0.0
				fp._page = 2; fp._lay()
				_check("%s lv%d s%d p2" % [id, lv, side], sizes)
				if fp._mode() != "states": _bad("%s page 2 is %s" % [id, fp._mode()])
				if lv == 3 and i == int(ar[2]):
					await _shot("st%d_top" % side)
					for k in 20: await _wheel(fp._list)
					if absf(fp._scroll - float(fp._stops[-1])) > 0.1: _bad("wheel does not reach the end")
					await _shot("st%d_end" % side)
				if lv == 1 and side == 0:
					for s in [2, 3]:
						fp.open(fp._ctx, s)
						n = 0
						while (fp._busy or not fp._built) and n < 60:
							await process_frame
							n += 1
						_check("%s star tab %d" % [id, s], sizes)
						if fp._mode() != "skill": _bad("%s star tab %d shows %s" % [id, s, fp._mode()])
	print("INFO open max ms ", snappedf(t_max, 0.1), " · skill text sizes ", sizes)
	print("INFO bad ", bad)
	print("DONE")
	quit()

func _wheel(c: Control) -> void:
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = d
		e.position = c.get_global_rect().get_center()
		e.global_position = e.position
		root.push_input(e, true)
	await process_frame

func _bad(t: String) -> void:
	bad += 1
	if bad < 40: print("INFO BAD ", t)

func _labels(n: Node, o: Array) -> void:
	for ch in n.get_children():
		if ch == fp._keep: continue
		if ch is CanvasItem and not (ch as CanvasItem).visible: continue
		if ch is Label or ch is RichTextLabel: o.append(ch)
		_labels(ch, o)

func _checklist(w: String) -> void:
	if fp._scroll < 0.0 or fp._scroll > float(fp._stops[-1]) + 0.01: _bad(w + " scroll out of range")
	for r in fp._rowsd:
		for l in r.get("lines", []):
			if r["x"] + TH.font("body").get_string_size(l, 0, -1, 8).x > fp._list.size.x - fp._u(9.0) + 0.5: _bad("%s line too wide: %s" % [w, l])

func _check(w: String, sizes: Dictionary) -> void:
	var o := []
	_labels(fp._up, o)
	var pr: Rect2 = fp.get_global_rect()
	var btn := []
	for k in fp._hits:
		if fp._hits[k].visible: btn.append(fp._hits[k].get_global_rect().grow(-3.0))
	for l in o:
		var r: Rect2 = (l as Control).get_global_rect()
		if l is Label:
			r.size.x = l.get_theme_font("font").get_string_size(l.text, 0, -1, l.get_theme_font_size("font_size")).x
		else:
			r.size.y = l.get_content_height()
			var fs: int = l.get_theme_font_size("normal_font_size")
			sizes[fs] = int(sizes.get(fs, 0)) + 1
		if r.end.x > pr.end.x - 5.0 or r.position.x < pr.position.x + 5.0 or r.end.y > pr.end.y - 4.0: _bad("%s text outside: '%s' %s panel %s" % [w, str(l.text).left(40), r, pr])
		for b in btn:
			if r.intersects(b) and l.text != TH.ui_text("no_skill"): _bad("%s text under a button: '%s' %.1f > %.1f" % [w, str(l.text).left(60), r.end.y, b.position.y])
	if fp._mode() == "states":
		for q in fp._effs():
			if fp._u(32.0) + TH.font("body_b").get_string_size(q[4], 0, -1, 8).x > fp._list.size.x - fp._u(9.0): _bad("%s state too wide: %s" % [w, q[4]])

func _shot(k: String) -> void:
	await create_timer(0.12).timeout
	await RenderingServer.frame_post_draw
	var r: Rect2 = fp.get_global_rect()
	var s := float(root.size.y) / 480.0
	root.get_texture().get_image().get_region(Rect2i((r.position.x - 4.0) * s, (r.position.y - 14.0) * s, (r.size.x + 8.0) * s, (r.size.y + 18.0) * s)).save_png("%s/%s.png" % [out, k])
