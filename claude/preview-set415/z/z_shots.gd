extends "D:/GitHub/automon-arena/claude/preview-set415/t/t_clip.gd"
# set 415z STILLS, on the copy s415z/g: base pictures of each missing thing + what can be shown with the game's own effects.
# args: <out> <bar|phase|vanish|avoid|carry|perm|last|plus|dash0|dash1|dash2>
const SIX := ["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"]
const FOES := ["WY-7", "PT-4", "WY-1", "PL-3", "HL-3", "WN-1"]
const TWO := [2, 2, 2, 2, 2, 2]
const AF := preload("res://scripts/ui/attack_fx.gd")
const DN := preload("res://scripts/ui/dmg_num.gd")

func _box(uid: int) -> Array: # foot and top of its body, pixels of the picture
	var s: Sprite3D = view.stage.unit("battle", uid)["spr"]
	var b: Rect2 = AF.body(s)
	var vt := s.get_viewport().get_final_transform()
	var o: Vector3 = view.stage.unit("battle", uid)["home"]
	var a: Vector2 = vt * (view.stage.on_screen(o + Vector3.RIGHT * b.position.x + AF._up() * b.position.y) as Vector2)
	var z: Vector2 = vt * (view.stage.on_screen(o + Vector3.RIGHT * b.end.x + AF._up() * b.end.y) as Vector2)
	return [int(minf(a.x, z.x)), int(minf(a.y, z.y)), int(maxf(a.x, z.x)), int(maxf(a.y, z.y))]

func _snap(tag: String, t0: float, offs: Array, ids: Array, at: Callable = Callable(), lead := 12.0) -> void:
	await _to(t0 + minf(0.0, float(offs[0])) * 1000.0 - 20.0)
	for u in ids: print("INFO BOX %s uid %d %s %s" % [tag, u, view.units[u]["id"], _box(u)])
	var done := false
	for o in offs:
		while view.clock < t0 + float(o) * 1000.0 and not view.is_ended:
			await process_frame
			if not done and at.is_valid() and view.clock >= t0 - lead:
				done = true
				at.call()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [A[0], tag, ("m%03d" if float(o) < 0.0 else "p%03d") % int(absf(float(o)) * 1000.0)])
	print("INFO %s clock %d ended %s" % [tag, view.clock, view.is_ended])

func _boss(id: String, hp: float, atk: float) -> Array:
	var b: Dictionary = RB9.run_boss_by_id(id)
	var cm: Dictionary = app.cm.duplicate()
	cm[id] = RB9.run_boss_char(b, 1.0)
	var tm := _team(SIX, TWO)
	for u in tm:
		u["maxHp"] = float(u["maxHp"]) * hp
		u["atk"] = float(u["atk"]) * atk
	return [_sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0}), cm]

func _first(res: Dictionary, ok: Callable) -> Dictionary:
	for e in res["events"]: if ok.call(e): return e
	return {}

func _initialize() -> void:
	await _boot(A[0])
	var p: String = A[1]
	match p:
		"bar", "phase":
			var r := _boss("B1", 30.0, 3.0)
			await _go(r[0], r[1], p)
			await _snap(p, 11000.0 if p == "bar" else 18000.0, [-0.10, 0.05, 0.15, 0.30, 0.50], [6])
		"barw", "phasew":
			for id in ["B1", "B2", "B3", "B4", "B5", "B6"]:
				var rr: Array = _boss(id, 30.0, 3.0)[0]["events"]
				print("INFO rules ", id, " ", rr.filter(func(q): return q["k"] == "phase").map(func(q): return q["rules"]))
			var r := _boss("B1", 30.0, 3.0)
			await _go(r[0], r[1], p)
			var t0 := 11000.0 if p == "barw" else 18000.0
			await _to(t0 - 400.0)
			while view.clock < t0 + 420.0: await process_frame
			view.playing = false
			var sp: Sprite3D = view.stage.unit("battle", 6)["spr"]
			for w in [0.0, 1.0]:
				sp.material_overlay = AF.FALL.white(sp) if w > 0.0 else null
				view.afx.set_process(false)
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s_%d.png" % [A[0], p, int(w)])
			print("INFO BOX %s %s" % [p, _box(6)])
		"vanish": # no blocked hit was found in 11 B5 fights: a quiet moment while it cannot be hit, the sign is laid on top later
			var r := _boss("B5", 400.0, 1.4)
			await _go(r[0], r[1], p)
			await _snap(p, 37000.0, [0.3, 0.7, 1.0, 1.4], [6, 0, 1])
		"avoid":
			var q: Dictionary = RN.equip_runes(_team(SIX, TWO), _food(["X4"]), {"winStreak": 2.0})
			var res := _sim(q["units"], _team(FOES, TWO), {"seed": 77.0})
			var e := _first(res, func(x): return x["k"] == "avoid")
			await _go(res, app.cm, p)
			await _snap(p, float(e["t"]), [-0.05, 0.02, 0.10, 0.30], [int(e["to"]), int(e["from"])])
		"carry":
			await _go(_sim(_team(["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0}), app.cm, p)
			await _snap("carry_old", 4800.0, [-0.05, 0.03, 0.10, 0.20], [0, 2, 6])
			await _snap("carry_new", 9600.0, [-0.12, -0.05, 0.03, 0.10, 0.20], [0, 2, 6], func(): view.afx.plain("battle", 2, 6, {6: 1}, true), 330.0)
		"perm":
			await _go(_sim(_team(["WN-2", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0}), app.cm, p)
			await _snap(p, 33000.0, [0.90, 1.05, 1.20], [0], func():
				view.afx.buf("battle", 0, "atk")
				view._num(0, 10.0, "+atkUp"), -800.0)
		"last":
			var res := _sim(_team(["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0})
			var d: Dictionary = (res["events"] as Array).filter(func(x): return x["k"] == "down")[-1]
			for e in res["events"]: if e["k"] == "end": e["t"] = float(e["t"]) + 1000.0
			res["timeMs"] = float(res["timeMs"]) + 1000.0
			await _go(res, app.cm, p)
			await _to(float(d["t"]) - 300.0)
			while view.clock < float(d["t"]) + 150.0: await process_frame
			view.playing = false
			for s in [1.0, 1.12, 1.25]:
				view.stage.z415 = null
				view.stage._apply_lens()
				if s > 1.0:
					var u: Dictionary = view.stage.unit("battle", int(d["who"]))
					var at: Vector2 = view.stage.on_screen(u["home"] + Vector3(0, 0.8, 0))
					var half: Vector2 = view.stage.vp / 2.0
					var c: Vector2 = half + (at - half) * minf(1.0, (1.0 - 1.0 / s) * 2.0) # the faller goes towards the middle, the edge of the picture stays outside
					var room: Vector2 = half * (1.0 - 1.0 / s)
					c = c.clamp(half - room, half + room)
					view.stage.z415 = [s, c]
					view.stage._apply_lens()
				view.stage.moved.emit()
				for k in 4: await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/last_%d.png" % [A[0], int(s * 100)])
				print("INFO BOX last_%d uid %d %s" % [int(s * 100), int(d["who"]), _box(int(d["who"]))])
		"plus":
			for on in [false, true]:
				DN.plus415 = on
				await _go(_sim(_team(SIX, TWO), _team(FOES, TWO), {"seed": 77.0}), app.cm, p)
				await _to(2500.0)
				view.playing = false
				var ks := [["heal", 24.0], ["armor", 15.0], ["atkUp", 5.0], ["hpUp", 40.0], ["burnHitUp", 3.0], ["multiUp", 1.0]]
				for i in 6: view._num(i, ks[i][1], "+" + ks[i][0])
				for k in 20: await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/plus_%s.png" % [A[0], "new" if on else "old"])
				for i in 6: print("INFO BOX plus uid %d %s" % [i, _box(i)])
		"dash0", "dash1", "dash2": # 0 = as today, 1 = a short dash, 2 = all the way (the old run, still in the code)
			if p == "dash1": AF.LEAN = 1.5
			if p == "dash2": AF.runs = true
			var res := _sim(_team(SIX, TWO), _team(FOES, TWO), {"seed": 77.0})
			var ev: Array = res["events"]
			var e := _first(res, func(q): return q["k"] == "set" and float(q["t"]) > 2500.0 and int(q["who"]) in [0, 1, 3] and q.get("target") != null and ev.any(func(x): return x["k"] == "dmg" and x["t"] == q["t"] and x.get("why") == "hit" and x.get("from") == q["who"]))
			print("INFO dash ", e)
			await _go(res, app.cm, p)
			await _snap(p, float(e["t"]), [-0.30, -0.24, -0.18, -0.12, -0.06, 0.0, 0.06, 0.12, 0.20, 0.30], [int(e["who"]), int(e["target"])])
	print("DONE")
	quit()
