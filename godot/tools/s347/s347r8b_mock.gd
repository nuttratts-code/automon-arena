# set 347 r8b (11 Dec, chat 10, owner B1 A1): r8 pieces + team board / tap console on a flat plate-colour backdrop
# (mk1 = as drawn, mk0 = same with head pictures off) so PIL takes the content without the old frames; end state gets
# its own clean / chips / cards. Copy of s347r8_mock.gd (r8 kept).
# C1 preview: far-line battle units moved so the far line sits 1/4 near gap further out on THIS camera (tool only).
# Shots: over (as the game draws it) · clean (no team overlay / top bar / result) · chips (game make_chip on magenta) · tap · end-over · end-clean
# JSON <out>/r8m.json: bars, chips, cards, far shift. Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347r8b_mock.gd -- <out>
extends SceneTree

const SC := preload("res://scripts/ui/shop_card.gd")
var out := ""
var app: Node
var J := {}

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/r8m-%s.png" % [out, n])

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s347r8b-%s.json" % k)
	app.start_new_run(4244)
	var team := [["HL-3", 3.0], ["HL-2", 3.0], ["HL-6", 2.0], ["PL-6", 3.0], ["PL-4", 2.0], ["PL-8", 2.0]]
	var uid := 500.0
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": uid, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
		uid += 1.0
	app.P["uid"] = uid
	app.P["round"] = 6.0
	app.P["wins"] = 3.0
	app.screen = "prep"
	app.render()
	await _wait(1.0)
	app.set_speed(1, false)
	app._on_fight()
	await _wait(0.6)
	app.battle.view.advance(5000.0)
	app.battle.view.pause()
	await _wait(0.3)
	var st: Node = app.battle.view.stage
	var ft := root.get_final_transform()
	# C1: far x so that screen x = near x -/+ 1/4 near gap (same on every column)
	var shift := {}
	for side in 2:
		var gap := absf((ft * st.on_screen(st.slot_pos(side, 1, 1))).x - (ft * st.on_screen(st.slot_pos(side, 0, 1))).x)
		for row in 3:
			var nx: float = (ft * st.on_screen(st.slot_pos(side, row, 1))).x
			var fp: Vector3 = st.slot_pos(side, row, 0)
			var fx: float = (ft * st.on_screen(fp)).x
			var ppu: float = (ft * st.on_screen(fp + Vector3(1, 0, 0))).x - fx
			var tgt := nx - gap * 0.25 if side == 0 else nx + gap * 0.25
			var dx := (tgt - fx) / ppu
			shift["%d:%d" % [side, row]] = dx
			print("R8M far side=%d row=%d near=%.1f far=%.1f target=%.1f dx_world=%.3f world_x=%.3f" % [side, row, nx, fx, tgt, dx, fp.x + dx])
	J["shift"] = shift
	var gb: Dictionary = st.groups.get("battle", {})
	var moved := {}
	for side in 2:
		for row in 3:
			var o: Vector3 = st.slot_pos(side, row, 0)
			for ch in st.get_children():
				if ch is Node3D and not (ch is Camera3D) and not (ch is Light3D):
					var gp: Vector3 = (ch as Node3D).global_position
					if Vector2(gp.x - o.x, gp.z - o.z).length() < 0.9 and absf(gp.y) < 3.0:
						(ch as Node3D).global_position.x += float(shift["%d:%d" % [side, row]])
						moved[ch] = true
	for v in app.battle.view.units.values():
		if int(v["lane"]) != 0:
			continue
		var dx: float = shift["%d:%d" % [int(v["side"]), int(v["row"])]]
		var g: Variant = gb.get(v["uid"], gb.get(float(v["uid"])))
		if g is Dictionary:
			for k in g:
				if g[k] is Node3D and not moved.has(g[k]):
					(g[k] as Node3D).global_position.x += dx
				elif g[k] is Vector3:
					g[k] = g[k] + Vector3(dx, 0, 0)
	await _wait(0.2)
	var bt: Control = app.battle._team
	bt.queue_redraw()
	await _shot("over")
	await _pieces("")
	for v in app.battle.view.units.values():
		if v["side"] == 0:
			app.battle._on_unit_tapped(v["uid"])
			break
	await _wait(0.4)
	await _shot("tap")
	var bd := _backdrop(bt)
	bt.queue_redraw()
	await _wait(0.15)
	await _shot("tapk")
	bd.queue_free()
	app.battle.unpick()
	app.battle.skip_now()
	await _wait(1.0)
	await _shot("end-over")
	app.battle.result_box.visible = false
	await _wait(0.2)
	await _pieces("end-")
	var f := FileAccess.open(out + "/r8m.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(J, " "))
	f.close()
	print("R8BM: done")
	quit()

func _backdrop(bt: Control) -> ColorRect:
	# flat backdrop behind the team board's own drawing (and its icon / panel layers): no grass through the see-through fills.
	# Colour = the new m338 plate fill, so see-through edges / bar tracks already sit on the right tone.
	var bd := ColorRect.new()
	bd.color = Color8(20, 30, 36)
	bd.position = Vector2(-3000, -3000)
	bd.size = Vector2(8000, 8000)
	bd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bd.show_behind_parent = true
	bt.add_child(bd)
	bt.move_child(bd, 0)
	return bd

func _pieces(pre: String) -> void:
	var bt: Control = app.battle._team
	bt.queue_redraw()
	await _wait(0.1)
	var ft := root.get_final_transform()
	var bxf: Transform2D = ft * bt.get_global_transform_with_canvas()
	var bars := {}
	for k in bt._bar287:
		var r: Rect2 = bt._bar287[k]
		bars[str(k)] = [(bxf * r.position).x, (bxf * r.position).y, (bxf * r.end).x, (bxf * r.end).y]
	J[pre + "bars"] = bars
	var cards := {}
	for k in bt._rects:
		var r: Rect2 = bt._rects[k]
		cards[str(k)] = [(bxf * r.position).x, (bxf * r.position).y, (bxf * r.end).x, (bxf * r.end).y]
	J[pre + "cards"] = cards
	# chips on magenta (game chips, game size), centred above each bar
	var cl := CanvasLayer.new()
	cl.layer = 120
	root.add_child(cl)
	var bg := ColorRect.new()
	bg.color = Color(1, 0, 1)
	bg.size = Vector2(4000, 4000)
	cl.add_child(bg)
	var lay := Control.new()
	lay.position = bt.get_global_transform().origin
	lay.scale = bt.get_global_transform().get_scale()
	cl.add_child(lay)
	var chips := {}
	for v in app.battle.view.units.values():
		var k: Variant = v["uid"]
		if not bt._bar287.has(k):
			continue
		var list: Array = bt._haves(v)
		var row := []
		var w := 0.0
		for it in list:
			var kd := String(it[0])
			if kd == "armhit":
				kd = "armor"
			if not ["atk", "armor", "multi", "burn", "shock", "heal", "hp"].has(kd):
				continue
			var c: Control = SC.make_chip(kd, String(it[1]).replace("×", "x"))
			row.append(c)
			w += c.size.x + 1.0
		var r: Rect2 = bt._bar287[k]
		var x := r.get_center().x - (w - 1.0) * 0.5
		for c in row:
			c.position = Vector2(x, r.position.y - SC.CHIP_H - 1.5)
			lay.add_child(c)
			x += c.size.x + 1.0
		chips[str(k)] = list
	J[pre + "chips"] = chips
	await _wait(0.2)
	await _shot(pre + "chips")
	cl.queue_free()
	await process_frame
	await _shot(pre + "bt")   # board as drawn on the scene (bars are lifted from here)
	# team board on the flat backdrop: mk1 as drawn, mk0 with the head pictures off (mk1 - mk0 = heads only)
	var bd := _backdrop(bt)
	bt.queue_redraw()
	await _wait(0.15)
	await _shot(pre + "mk1")
	var keep: Dictionary = bt._icons.duplicate()
	for k in keep:
		bt._icons[k] = null
	bt.queue_redraw()
	await _wait(0.15)
	await _shot(pre + "mk0")
	for k in keep:
		bt._icons[k] = keep[k]
	bd.queue_free()
	bt.visible = false
	app.battle.top_hold.visible = false
	for n in ["rn_l", "rn_r", "replay_tag"]:
		var c: Variant = app.battle.get(n)
		if c is Control:
			(c as Control).visible = false
	await _wait(0.2)
	await _shot(pre + "clean")
	bt.visible = true
	app.battle.top_hold.visible = true
	bt.queue_redraw()
	await _wait(0.1)
