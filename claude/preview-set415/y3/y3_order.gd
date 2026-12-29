extends "D:/GitHub/automon-arena/claude/preview-set415/y/y_time.gd"
# set 415y-3: rules that the fights do not show for sure, asked by hand. args: <out> order <skip>
# chips: newest in front, put on again = to the front · panel: burn + shock first · sign only after the picture, none for the cooldown stop. The bar over time: y3_bar.gd
var bad := 0
func _ok(b: bool, n: String, more: Variant = "") -> void:
	if not b: bad += 1
	print("%s %s %s" % ["INFO ok  " if b else "FAIL", n, more])
func _ev(k: String, more: Dictionary) -> void:
	var e := {"k": k, "t": view.clock, "to": 0}
	e.merge(more)
	view._good(e)
	view.apply(e)
func _wait(n: int) -> void:
	for i in n: await process_frame
func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	await _wait(10)
	app.set_speed(1, false)
	var l := [3, 3, 3, 3, 3, 3]
	app._show_battle(_sim(_team(["WY-1", "HL-1", "HL-2", "HL-3", "HL-4", "HL-5"], l), _team(["HL-1", "HL-2", "HL-3", "HL-4", "HL-5", "HL-6"], l), {"seed": 7.0}), app.cm, "x", [], true)
	while not view.playing: await process_frame
	while view.clock < 1200.0: await process_frame
	var bt: Node = null
	for n in root.find_children("*", "", true, false): if n.has_method("_run_chips"): bt = n
	var v: Dictionary = view.units[0]
	var keys := func() -> Array: return bt._effects(v).map(func(x): return x[0]).filter(func(x): return x in ["nosk", "stun", "cdSlow"])
	view.playing = false
	var f0: float = bt._cd_frac(v)
	_ev("buff", {"what": "freeze", "amount": 1000.0, "r": "cdPulse"})
	_ok(absf(bt._cd_frac(v) - f0) < 0.002, "bar stays at a cooldown stop", [f0, bt._cd_frac(v)])
	_ok(bt._signs(v).is_empty() and bt._held(v).is_empty(), "no sign, not dull for a cooldown stop")
	print("INFO text ", bt._effects(v).filter(func(x): return x[0] == "halt"))
	view.playing = true
	await _wait(80)
	view.playing = false
	_ev("buff", {"what": "cdSlowPct", "amount": 5.0})
	await _wait(2)
	_ev("buff", {"what": "silence", "amount": 4000.0})
	await _wait(2)
	_ok(keys.call() == ["nosk", "cdSlow"], "newest in front", keys.call())
	_ev("buff", {"what": "cdSlowPct", "amount": 5.0})
	_ok(keys.call() == ["cdSlow", "nosk"], "put on again: to the front", keys.call())
	view.playing = true
	await _wait(6)
	view.playing = false
	_ev("buff", {"what": "silence", "amount": 4000.0})
	_ok(keys.call() == ["nosk", "cdSlow"], "same length again: to the front", keys.call())
	_ok(bt._signs(v).is_empty() and bt._held(v) == ["nosk"], "no sign while the picture runs, dull at once")
	_ev("burn", {"from": 6, "amount": 5.0, "total": 5.0})
	_ev("shock", {"from": 6, "amount": 5.0, "total": 5.0})
	view.playing = true
	var n := 0
	while bt._signs(v).is_empty() and n < 200:
		n += 1
		await process_frame
	_ok(bt._signs(v) == ["nosk"] and n > 40 and n < 75, "sign after the picture", "%d pictures later" % n)
	view.playing = false
	for q in root.find_children("*", "", true, false):
		if q.has_method("_open_unit"): print("INFO opener ", q.name)
	print("DONE %d fails" % bad)
	quit()
