extends "D:/GitHub/automon-arena/claude/preview-set415/x/x_clip.gd"
# set 415y-3: the cooldown bar of all six in a real boss fight. args: <out> <B4|B5> <speed>
# B5: from the stop on every bar only goes up until its own strike, the chip goes with that strike · B4: the bar of the stunned one stands, then goes on from there
func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	var id: String = A[1]
	var b: Dictionary = RB9.run_boss_by_id(id)
	var cm: Dictionary = app.cm.duplicate()
	cm[id] = RB9.run_boss_char(b, 1.0)
	var tm := _team(["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"], [1, 1, 1, 1, 1, 1])
	for u in tm: u["maxHp"] = float(u["maxHp"]) * 60.0
	var res := _sim(tm, RB9.run_boss_team(b, 1.0), {"seed": 700.0})
	var what: String = {"B4": "stun", "B5": "freeze"}[id]
	var at := []
	for e in res["events"]: if e["k"] == "buff" and str(e.get("what")) == what and float(e["t"]) > 0.0: at.append([float(e["t"]), int(e["to"])])
	await _go(res, cm, id)
	await _to(at[0][0] - 300.0)
	app.set_speed(int(A[2]), false)
	var bt: Node = null
	for n in root.find_children("*", "", true, false): if n.has_method("_run_chips"): bt = n
	var was := {}
	var on := {}
	var bad := []
	var strikes := 0
	var ends := 0
	var still := 0
	while view.clock < at[0][0] + 26000.0 and not view.is_ended:
		await process_frame
		for uid in 6:
			var v: Dictionary = view.units[uid]
			if v["down"]: continue
			var f: float = bt._cd_frac(v)
			var h: bool = bt._time_left(v, "halt") > 0.0
			var st: bool = bt._stun_left(v) > 0.0
			var d: float = f - float(was.get(uid, f))
			var hit := d < -0.5
			if hit: strikes += 1
			if d < -0.004 and not hit: bad.append(["bar went back", uid, snappedf(view.clock, 1.0), was[uid], f])
			if st:
				still += 1
				if absf(d) > 0.02 and not hit: bad.append(["bar moved in a stun", uid, snappedf(view.clock, 1.0), d])
			if on.get(uid, false) and not h:
				ends += 1
				if f > 0.12 and f < 0.9: bad.append(["chip gone without a strike", uid, snappedf(view.clock, 1.0), f])
			was[uid] = f
			on[uid] = h
	print("INFO %s x%s: rule events %d, strikes %d, chips ended %d, stunned pictures %d, bad %d" % [id, A[2], at.size(), strikes, ends, still, bad.size()])
	for x in bad.slice(0, 8): print("FAIL ", x)
	print("DONE")
	quit()
