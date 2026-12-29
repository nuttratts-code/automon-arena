extends "D:/GitHub/automon-arena/claude/preview-set415/z3/z3_base.gd"
# set 415z-5: pause, speed change, skip, replay (a) in the picture of a phase change, (b) while the boss is see-through, (c) in the last moment.
# args: <out> <B3|B5|last|bosslast>. Prints FAIL lines, one INFO line per way. run with z3_ctl.sh
var bad := 0
func _fail(s: String) -> void:
	bad += 1
	print("FAIL ", s)

func _body() -> float:
	var u: Variant = view.stage.unit("battle", 6)
	return -1.0 if u == null or not is_instance_valid(u["spr"]) or not (u["spr"].material_override is StandardMaterial3D) else float(u["spr"].material_override.albedo_color.a)

func _white() -> bool:
	var u: Variant = view.stage.unit("battle", 6)
	return u != null and is_instance_valid(u["spr"]) and u["spr"].material_overlay != null and u.get("down") != true

func _wait(n: int) -> void:
	for i in n: await process_frame

func _clean(s: String) -> void: # nothing of 415z is left over
	if Engine.time_scale != 1.0: _fail(s + ": slow motion left %.2f" % Engine.time_scale)
	if view.stage.last_lens != null: _fail(s + ": camera still close")
	if not view.afx.breaks.is_empty(): _fail(s + ": phase picture left")
	if not view.nums.foods.is_empty(): _fail(s + ": food picture left")
	if _body() >= 0.0 and _body() < 1.0: _fail(s + ": body see-through %.2f" % _body())

func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	await _wait(30)
	var last: bool = str(A[1]).ends_with("last")
	var res: Dictionary
	var cm: Dictionary = app.cm
	if A[1] == "last": res = _sim(_team(["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0})
	else:
		var r := _boss("B1" if last else A[1], 30.0, 40.0 if last else 3.0)
		res = r[0]
		cm = r[1]
	var t: float
	var until := 0.0
	if last: t = float((res["events"] as Array).filter(func(x): return x["k"] == "down")[-1]["t"])
	else:
		var e := _first(res, func(x): return x["k"] == "phase" and int(x["i"]) == 2)
		t = float(e["t"])
		for x in e["fx"]: if str(x["id"]) == "untargetable": until = t + float(x["v"]) * 1000.0
	for at in ([-60.0, 200.0, 700.0] if last else [250.0, 1200.0]):
		for way in ["pause", "to4", "to8", "skip", "replay"]:
			var s := "%s %s at %+d ms" % [A[1], way, at]
			await _go(res, cm, "ctl")
			await _to(t + at)
			if last and Engine.time_scale == 1.0 and at < 500.0: _fail(s + ": no slow motion before it")
			if not last and (_body() < 1.0) != (at > 700.0): _fail(s + ": body %.2f before it" % _body())
			match way:
				"pause":
					app.battle.btn_stop.set_pressed_no_signal(true)
					app.battle._on_stop()
					await _wait(2)
					var c: float = view.clock
					var b := _body()
					if Engine.time_scale != 1.0: _fail(s + ": the menu is slow too")
					await _wait(90)
					if view.clock != c: _fail(s + ": clock runs on")
					if _body() != b: _fail(s + ": body changes while it stands")
					app.battle._on_stop()
					if not view.playing: _fail(s + ": does not go on")
				"to4": app.set_speed(4, false)
				"to8": app.set_speed(8, false)
				"skip":
					app.battle.skip_now()
					await _wait(5)
					if not view.is_ended: _fail(s + ": not at the end")
					_clean(s)
				"replay":
					app.battle.replay_again()
					await _wait(5)
					if view.clock > 1000.0: _fail(s + ": not from the start")
					_clean(s)
			if way in ["pause", "to4", "to8"]:
				if not last:
					var thin := 0
					while view.clock < until - 40.0 * view.speed and not view.is_ended:
						await process_frame
						if _body() < 1.0:
							thin += 1
							if _white(): _fail(s + ": see-through while it is still white")
					if thin == 0: _fail(s + ": never see-through")
					while view.clock < until + 60.0 * view.speed and not view.is_ended: await process_frame
					if _body() < 1.0 and not view.is_ended: _fail(s + ": still see-through at %d after it" % (view.clock - until))
				else:
					var n := 0
					while not view.is_ended and n < 900:
						await process_frame
						n += 1
						if way == "to8" and n > 3 and (Engine.time_scale != 1.0 or view.stage.last_lens != null): _fail(s + ": x8 still slow or close")
					if not view.is_ended: _fail(s + ": no end")
					if Engine.time_scale != 1.0: _fail(s + ": slow after the end")
			print("INFO %s: clock %d ended %s body %.2f time scale %.2f" % [s, view.clock, view.is_ended, _body(), Engine.time_scale])
	# leaving the fight in the middle: the rest of the game must not stay slow
	if last:
		await _go(res, cm, "ctl")
		await _to(t - 60.0)
		view.get_parent().remove_child(view)
		if Engine.time_scale != 1.0: _fail("leaving: slow motion left")
	print("DONE bad %d" % bad)
	quit()
