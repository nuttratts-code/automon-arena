extends SceneTree
# set 339zk: tribe strip (B1 gold) + old popups (A1 gold frame, C2 inner buttons gold) with the 339zi plate recipe.
# Runtime changes only, no game file touched. Pass 1 (no plates/<lang>/): shots "now" + T lines (target, UI size, px rect).
# Pass 2 (plates/<lang>/ exists): shots "b" = every target swapped for its baked plate (L1 / shadow are done in PIL).
# args: <out> <th|en>
const TH := preload("res://scripts/ui/theme.gd")
const RR := preload("res://scripts/runrunes.gd")
const D := 4.5 # texture px per UI, as plate_bake.gd
const PAD := 16.0 # UI units of baked shadow around the strip plate (SPAD in s339zk_sheet.py)
var app: Node
var out := ""
var lang := "th"
var undo: Array = []
var sv := "" # strip plate variant: "" fade recipe · "L" L1

func _w(t: float) -> void:
	await create_timer(t, true, false, true).timeout
func _redraw() -> void:
	for c in root.find_children("*", "CanvasItem", true, false):
		(c as CanvasItem).queue_redraw()
	for i in 4: await process_frame
func _px(r: Rect2) -> Rect2:
	return root.get_final_transform() * r
func _tex(path: String) -> Texture2D:
	var im := Image.load_from_file(path)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)
func _nm(kind: String, sz: Vector2) -> String:
	return "%s_%d_%d" % [kind, roundi(sz.x * 100), roundi(sz.y * 100)]
func _plate(kind: String, sz: Vector2) -> Texture2D:
	var p := "%s/plates/%s/%s%s.png" % [out.get_base_dir(), lang, _nm(kind, sz), sv if kind == "strip" else ""]
	if not FileAccess.file_exists(p):
		print("MISS ", p)
		return null
	return _tex(p)
func _sbt(old: StyleBox, t: Texture2D, mod := Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = t
	s.modulate_color = mod
	for side in 4:
		s.set_content_margin(side, old.get_content_margin(side) if old != null else 4.0)
	return s
# every target of the current screen: [kind, node, drawn UI rect]
func _targets() -> Array:
	var t: Array = []
	var tb: Control = app.prep.tribe_btn
	var nf := tb.get_node_or_null("Strip") as Control
	if nf != null and nf.is_visible_in_tree():
		var r := nf.get_global_rect()
		r = Rect2(r.position - Vector2(nf.grow_left, nf.grow_top), r.size + Vector2(nf.grow_left + nf.grow_right, nf.grow_top + nf.grow_bottom))
		t.append(["strip", nf, r])
	var pop = app.popups.pop
	if pop.visible:
		var pn: Control = pop._panel
		t.append(["frame", pn, pn.get_global_rect()])
		for b in pn.find_children("*", "Button", true, false):
			var bb := b as Button
			if bb.is_visible_in_tree() and not bb.flat and bb.size.x > 4.0:
				t.append(["button", bb, bb.get_global_rect()])
	return t
func _dump(state: String) -> void:
	print("VIS %s %s win %s" % [state, root.get_visible_rect(), root.size])
	for x in _targets():
		var r: Rect2 = x[2]
		var p := _px(r)
		print("T %s %s %s %.2f %.2f %.1f %.1f %.1f %.1f %s" % [state, x[0], _nm(x[0], r.size), r.size.x, r.size.y, p.position.x, p.position.y, p.size.x, p.size.y, String((x[1] as Node).name)])
func _apply() -> void:
	for x in _targets():
		var kind: String = x[0]
		var r: Rect2 = x[2]
		var t := _plate(kind, r.size)
		if t == null: continue
		if kind == "strip":
			var nf = x[1]
			var fill := (nf as Node).get_parent().get_node_or_null("StripFill") as CanvasItem
			var o_tex = nf.texture
			var o_mode = nf.mode
			var o_vis := fill.visible if fill != null else false
			var o_g: Array = [nf.grow_left, nf.grow_top, nf.grow_right, nf.grow_bottom]
			undo.append(func() -> void:
				nf.texture = o_tex
				nf.mode = o_mode
				nf.grow_left = o_g[0]
				nf.grow_top = o_g[1]
				nf.grow_right = o_g[2]
				nf.grow_bottom = o_g[3]
				if fill != null: fill.visible = o_vis)
			nf.texture = t
			nf.mode = 2 # WHOLE
			nf.grow_left += PAD
			nf.grow_top += PAD
			nf.grow_right += PAD
			nf.grow_bottom += PAD
			if fill != null: fill.visible = false
		elif kind == "frame":
			var pn := x[1] as PanelContainer
			var old := pn.get_theme_stylebox("panel")
			undo.append(func() -> void: pn.add_theme_stylebox_override("panel", old))
			pn.add_theme_stylebox_override("panel", _sbt(old, t))
		else:
			var bb := x[1] as Button
			var olds := {}
			for s in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
				olds[s] = bb.get_theme_stylebox(s)
			undo.append(func() -> void:
				for s in olds: bb.add_theme_stylebox_override(s, olds[s]))
			bb.add_theme_stylebox_override("normal", _sbt(olds["normal"], t))
			bb.add_theme_stylebox_override("hover", _sbt(olds["hover"], t, Color(1.12, 1.12, 1.12)))
			bb.add_theme_stylebox_override("hover_pressed", _sbt(olds["hover_pressed"], t, Color(0.9, 0.9, 0.9)))
			bb.add_theme_stylebox_override("pressed", _sbt(olds["pressed"], t, Color(0.9, 0.9, 0.9)))
			bb.add_theme_stylebox_override("disabled", _sbt(olds["disabled"], t, Color(0.6, 0.6, 0.6)))
			bb.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
func _shot(state: String) -> void:
	await _redraw()
	root.get_texture().get_image().save_png("%s/%s-%s-now.png" % [out, lang, state])
	_dump(state)
	if DirAccess.dir_exists_absolute("%s/plates/%s" % [out.get_base_dir(), lang]):
		for v in (["", "L"] if state.begins_with("strip") else [""]):
			sv = v
			_apply()
			await _redraw()
			root.get_texture().get_image().save_png("%s/%s-%s-b%s.png" % [out, lang, state, v])
			for f in undo: f.call()
			undo.clear()
			await _redraw()
	print("SHOT ", state)

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	lang = a[1]
	TH.lang = lang
	TH._ui = {}
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10: await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339zk%s-%s.json" % [lang, k])
	app.start_new_run(4244)
	TH.lang = lang
	TH._ui = {}
	var team := [["HL-3", 3.0], ["HL-2", 3.0], ["HL-6", 2.0], ["PL-6", 3.0], ["PL-4", 2.0], ["PL-8", 2.0]]
	var uid := 500.0
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": uid, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
		uid += 1.0
	app.P["uid"] = uid
	app.P["round"] = 6.0
	app.P["wins"] = 3.0
	var got := 0
	var stg: Variant = RR._stage(null)
	if stg is Dictionary and stg.get("runes") is Dictionary:
		for id in stg["runes"].keys():
			if got < 3 and RR.rn_rec(id) != null:
				app.P["rn"]["bag"][id] = 1.0
				got += 1
	print("RUNES ", got)
	app.screen = "prep"
	app.render()
	await _w(1.5)
	await _shot("strip")
	app.prep.tribes_open = true
	app.render()
	await _w(0.5)
	await _shot("strip-open")
	app.prep.tribes_open = false
	app.render()
	await _w(0.3)
	for k in ["diff", "runes", "log", "legend"]:
		app.popups.open(k)
		await _w(0.5)
		await _shot("pop-" + k)
		app.popups.close()
		await _w(0.2)
	print("DONE")
	quit()
