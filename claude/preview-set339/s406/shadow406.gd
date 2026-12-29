extends SceneTree
# set 406: does the creature shadow stay off the legs and follow the creature? Changes no file of the project.
# args: <out folder> <battle|prep1|prep3|move|fight> · needs a window (rendering). Prints FAIL / ok lines, one INFO line per part, then DONE.
# battle / prep: all 96 hub pictures stand on the board (12 / 6 at a time): shot with shadows, without, without units.
const ST3D := preload("res://scripts/ui/stage3d.gd")
const SUMMON := preload("res://scripts/ui/summon_fx.gd")
var out := ""
var app: Node
var st: Node3D
var bad := 0
func _say(ok: bool, what: String) -> void:
	if not ok: bad += 1
	print(("ok   " if ok else "FAIL ") + what)
func _grab() -> Image:
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	return im.get_region(Rect2i(0, 0, mini(im.get_width(), 1920), mini(im.get_height(), 1061)))
func _sun(v: Dictionary) -> MeshInstance3D:
	return (v["shadow"] as Node3D).get_node_or_null("SunShadow") as MeshInstance3D
func _px(p: Vector3) -> Vector2:
	return root.get_final_transform() * st.on_screen(p)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s406-%s-%s.json" % [a[1], k])
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10: await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	app.start_new_run(4242)
	await create_timer(1.6).timeout
	st = app.stage
	if a[1] == "fight":
		await _fight()
		print("DONE fight · %d FAIL" % bad)
		quit()
		return
	for c in root.find_children("*", "CanvasItem", true, false): # only the 3D picture
		if c is Control and not c.name.to_lower().contains("post"): (c as Control).modulate.a = 0.0
	if a[1] == "move":
		await _move()
	else:
		await _boards(a[1])
	print("DONE %s · %d FAIL" % [a[1], bad])
	quit()

func _boards(part: String) -> void: # prep1 / prep3 = one form each, so they can run at the same time
	var pose := part.rstrip("13")
	st.set_units(pose, [])
	st.show_group(pose)
	st.set_k(1.0 if pose == "battle" else 0.0)
	for i in 6: await process_frame
	Engine.time_scale = 0.0
	var all := []
	for form in ([1, 3] if part == pose else [int(part.right(1))]):
		var ids: Array = app.cm.keys()
		ids.sort()
		for id in ids:
			if not ST3D.stage_meta(id + ("_f3" if form == 3 else "")).is_empty(): all.append([id, form])
	var per := 12 if pose == "battle" else 6
	var info := []
	var bars := {}
	for n in ceili(all.size() / float(per)):
		var list := []
		for i in mini(per, all.size() - n * per):
			var q: Array = all[n * per + i]
			list.append({"id": float(i), "side": i / 6, "row": (i % 6) / 2, "lane": i % 2, "c": app.cm[q[0]], "form_level": q[1]})
		st.set_units(pose, list)
		for u in list:
			var v: Dictionary = st.unit(pose, u["id"])
			(v["spr"] as Sprite3D).remove_meta("idle")
			var slot := _px(ST3D.slot_pos(u["side"], u["row"], u["lane"]))
			info.append([n, u["c"]["id"], u["form_level"], slot.x, slot.y])
			var off: Vector3 = (v["shadow"] as Node3D).position - ST3D.slot_pos(u["side"], u["row"], u["lane"])
			if absf(off.x) > 0.001 or absf(off.z) > 0.001: bars["%s f%d" % [u["c"]["id"], u["form_level"]]] = off
		(await _grab()).save_png("%s/%s_%d_A.png" % [out, part, n])
		for u in list: (st.unit(pose, u["id"])["shadow"] as Node3D).visible = false
		(await _grab()).save_png("%s/%s_%d_B.png" % [out, part, n])
		for u in list: (st.unit(pose, u["id"])["spr"] as Node3D).visible = false
		(await _grab()).save_png("%s/%s_%d_C.png" % [out, part, n])
	_say(bars.is_empty(), "HP bar anchor stands on the slot for every picture %s" % str(bars))
	var f := FileAccess.open("%s/%s.json" % [out, part], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("INFO %s pictures %d" % [part, all.size()])

func _two(group: String) -> void:
	st.set_units(group, [{"id": 1.0, "side": 0, "row": 0, "lane": 0, "c": app.cm["PT-1"], "form_level": 1}, {"id": 2.0, "side": 1, "row": 0, "lane": 1, "c": app.cm["PL-4"], "form_level": 1}])
	st.show_group(group)
	for i in 4: await process_frame

func _move() -> void:
	st.set_k(1.0)
	await _two("battle")
	var v: Dictionary = st.unit("battle", 1.0)
	var c := _sun(v)
	var s: Sprite3D = v["spr"]
	var c0 := c.global_position
	var b0: Vector3 = v["shadow"].position
	st.lunge("battle", 1.0, 2.0, 0.5)
	var worst := 0.0
	var far := 0.0
	var bar := 0.0
	for i in 40: # read right before the picture is drawn
		await RenderingServer.frame_pre_draw
		var d: Vector3 = s.position - v["home"]
		far = maxf(far, d.length())
		worst = maxf(worst, Vector2(c.global_position.x - c0.x - d.x, c.global_position.z - c0.z - d.z).length())
		bar = maxf(bar, (v["shadow"].position - b0).length())
		if i == 9: (await _grab()).save_png(out + "/lunge.png")
	_say(far > 0.3 and worst < 0.02, "attack step: creature %.2f, shadow off by at most %.3f" % [far, worst])
	_say(bar < 0.001, "attack step: the HP bar's anchor stays")
	await create_timer(0.7).timeout
	_say(c.global_position.distance_to(c0) < 0.001, "after the step the shadow is back")
	var seen := {}
	var same := true
	var top := 0.0
	for i in 90:
		await process_frame
		await RenderingServer.frame_pre_draw
		seen[s.frame] = true
		var fr: Variant = (c.material_override as ShaderMaterial).get_shader_parameter("frame")
		if fr == null or int(fr) != s.frame: same = false
	_say(seen.size() > 2 and same, "idle: %d frames seen, the shadow shows the same one" % seen.size())
	st.set_k(0.0)
	for sty in [2, 3]:
		await _two("prep")
		v = st.unit("prep", 1.0)
		s = v["spr"]
		c = _sun(v)
		SUMMON.play(st, s, ST3D.slot_pos(0, 0, 0), Color.CYAN, sty)
		var full: Vector3 = (c.material_override as ShaderMaterial).get_shader_parameter("dir")
		var early := true
		var t := 0.0
		while t < 0.24:
			await process_frame
			t += root.get_process_delta_time()
			if t > 0.05 and t < (0.2 if sty == 3 else 0.24):
				var dv: Vector3 = (c.material_override as ShaderMaterial).get_shader_parameter("dir")
				if c.is_visible_in_tree() and dv.length() > full.length() * 0.75: early = false
		_say(early, "summon style %d: no full shadow before the creature is there" % sty)
		await create_timer(1.6).timeout
		var dv2: Vector3 = (c.material_override as ShaderMaterial).get_shader_parameter("dir")
		_say(c.is_visible_in_tree() and absf(dv2.length() - full.length()) < 0.001, "summon style %d: whole shadow at the end" % sty)
	# the white line of a picked unit, then off: the plain look comes back and still keeps the shadow away
	st.outline("prep", 1.0, true)
	await process_frame
	st.outline("prep", 1.0, false)
	await process_frame
	_say(s.material_override is BaseMaterial3D and (s.material_override as BaseMaterial3D).stencil_mode == BaseMaterial3D.STENCIL_MODE_CUSTOM, "picked, let go: the creature still keeps shadows off itself")

# a real fight with the whole screen on (HP bars, the picked unit's line) + the two white lines on the shop board
func _put(row: int, lane: int, id: String, lv: float) -> void:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	app.P["board"][row][lane] = {"uid": app.P["uid"], "id": id, "level": lv, "perm": {}, "paid": 3.0}
func _fight() -> void:
	_put(0, 0, "HL-1", 1.0)
	_put(0, 1, "PL-5", 1.0)
	_put(1, 0, "SF-3", 1.0)
	_put(1, 1, "HL-8", 1.0)
	_put(2, 1, "WN-8", 3.0)
	app.render()
	await create_timer(1.5).timeout
	(await _grab()).save_png(out + "/shop.png")
	st.outline("prep", "b_0_1", true)
	st.merge_line("prep", "b_1_1", 1.0, 2, app.prep._drawn_rect(st.unit("prep", "b_1_1")["spr"]))
	(await _grab()).save_png(out + "/lines.png")
	app.prep.btn_fight.pressed.emit()
	await create_timer(2.6).timeout
	_say(app.screen == "battle", "the fight runs")
	var team: Control = app.battle._team
	for uid in team.view.units:
		if int(team.view.units[uid]["side"]) == 0 and team.picked < 0: team.picked = int(uid)
	for i in 14:
		await create_timer(0.15).timeout
		if i % 2 == 0: (await _grab()).save_png("%s/fight_%d.png" % [out, i / 2])
