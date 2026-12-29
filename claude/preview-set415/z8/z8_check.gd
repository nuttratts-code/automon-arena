extends "D:/GitHub/automon-arena/claude/preview-set415/t/t_clip.gd"
# set 415z-8: does anything but the creature + its shadow move in a lean, does a fallen one keep its shadow?
# args: <out> <on|off> <own|B1..B6|rev|fire|...> <speed> [pictures every n frames, 0 = none] [show]
# The same fight twice: "on" = the game as it is, "off" = nobody leans (script changed in memory only). Creatures + shadows are taken out of the
# pictures, so the pictures of both runs must be the same (z8_same.py). "show" = everything is seen.
const Z := "D:/GitHub/automon-arena/claude/preview-set415/z8/"

func _swap(path: String, a: String, b: String) -> void:
	var g := GDScript.new()
	var s := FileAccess.get_file_as_string(path).replace("\r\n", "\n")
	if s.count(a) != 1: print("FAIL swap ", path)
	g.source_code = s.replace(a, b)
	g.take_over_path(path)
	print("INFO swapped ", path, " ", g.reload())

func _initialize() -> void:
	if A[1] == "off":
		_swap("res://scripts/ui/attack_fx.gd", "func _place(group: String, id: Variant, o: Vector3) -> void:\n", "func _place(group: String, id: Variant, o: Vector3) -> void:\n\to = Vector3.ZERO\n")
		_swap("res://scripts/ui/stage3d.gd", "func lunge(group: String, id: Variant, to_id: Variant, sec: float) -> void:\n", "func lunge(group: String, id: Variant, to_id: Variant, sec: float) -> void:\n\tif sec > -1.0: return\n")
	await _boot(A[0])
	view.fx_prepare()
	for i in 30: await process_frame
	var sp := int(A[3])
	var every := int(A[4]) if A.size() > 4 else 0
	var show := A.size() > 5
	if A[2] == "own":
		app.replays = load("res://scripts/save.gd").js_parse(FileAccess.get_file_as_string("D:/GitHub/automon-scratch/s415z8/replays.json"))["v"]["list"]
		app.set_speed(sp, false)
		app.watch_replay(app.replays.size() - 1)
	else:
		var res := {}
		var cm: Dictionary = app.cm
		if A[2].begins_with("B"):
			var b: Dictionary = RB9.run_boss_by_id(A[2])
			cm = app.cm.duplicate()
			cm[A[2]] = RB9.run_boss_char(b, 1.0)
			var tm := _team(["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"], [2, 2, 2, 2, 2, 2])
			for u in tm:
				u["maxHp"] = float(u["maxHp"]) * 4.0
				u["atk"] = float(u["atk"]) * 3.0
			res = _sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0})
		else:
			var g: Dictionary = load("res://tests/golden_util.gd").decode(JSON.parse_string(FileAccess.get_file_as_string(Z + A[2] + "fight.json")))
			res = _sim(g["a"], g["b"], g["o"].merged({"log": true}, true))
		app.set_speed(sp, false)
		app._show_battle(res, cm, "x", [], true)
	var log := FileAccess.open(A[0] + "/log.txt", FileAccess.WRITE)
	var n := 0
	var over := 0
	var leans := 0
	var far := 0.0
	var marks := 0.0 # px the marks went with a lean
	var downs := {}
	var revs := 0
	var bad := {}
	var str0 := {}
	while n < 12000 and over < 200:
		if not show: # dust in the air is random: not the same in two runs
			for d in root.find_children("*", "GPUParticles3D", true, false) + root.find_children("*", "CPUParticles3D", true, false): d.visible = false
		var g: Dictionary = view.stage.groups.get("battle", {})
		if view.stage.shown == "battle":
			for v in view.units.values():
				var u: Variant = view.stage.unit("battle", v["uid"])
				if u == null: continue
				var s: Sprite3D = u["spr"]
				var c: Variant = u.get("cast")
				if not show:
					s.layers = 0
					if c != null: c.layers = 0
				var id := str(v["uid"], " ", v["id"])
				var off: Vector3 = s.position - u["home"]
				if off.length() > 0.02:
					leans += 1
					if A[1] == "off": log.store_line("%d clock %d MOVED %s %s runs %s" % [n, view.clock, id, off, view.afx.running(v["uid"])])
					far = maxf(far, off.length())
					var bx: Rect2 = app.battle._team._body407(int(v["uid"]))
					var was := s.position
					s.position = u["home"]
					marks = maxf(marks, (app.battle._team._body407(int(v["uid"])) as Rect2).position.distance_to(bx.position))
					s.position = was
				if c == null: continue
				var st := float(c.material_override.get_shader_parameter("strength"))
				if not str0.has(id): str0[id] = st
				if v["down"] == true:
					if not downs.has(id):
						downs[id] = n
						log.store_line("%d clock %d down %s" % [n, view.clock, id])
					var falling: bool = view.afx != null and is_instance_valid(view.afx) and view.afx.falls.any(func(f): return f["to"] == v["uid"])
					if not (c as Node3D).is_visible_in_tree() or not is_equal_approx(st, str0[id]): bad[id + " shadow gone or paler"] = n
					if not falling and n > int(downs[id]) + 60 and (c.position - (c.get_meta("rest")[0] as Vector3)).length() > 0.001: bad[id + " shadow not at its place"] = n
				elif downs.has(id):
					downs.erase(id)
					revs += 1
					log.store_line("%d clock %d up again %s" % [n, view.clock, id])
				if v["down"] != true and s.visible and not (c as Node3D).is_visible_in_tree(): bad[id + " alive without a shadow"] = n
		if every > 0 and n % every == 0:
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			if not show: im.resize(960, 540, Image.INTERPOLATE_NEAREST)
			im.save_jpg("%s/f_%05d.jpg" % [A[0], n], 0.9)
			log.store_line("%d clock %.1f lean %s" % [n, view.clock, view.units.values().filter(func(v): return view.stage.unit("battle", v["uid"]) != null and (view.stage.unit("battle", v["uid"])["spr"].position - view.stage.unit("battle", v["uid"])["home"]).length() > 0.02).map(func(v): return v["uid"])])
		if view.is_ended: over += 1
		n += 1
		await process_frame
	log.close()
	print("INFO %s %s x%d: %d frames, clock %d, leaning creature-frames %d (most %.2f), marks went with it at most %.2f px, down at the end %d, up again %d" % [A[1], A[2], sp, n, view.clock, leans, far, marks, downs.size(), revs])
	print("INFO shadow of the fallen: ", "OK" if bad.is_empty() else "BAD " + str(bad))
	print("DONE")
	quit()
