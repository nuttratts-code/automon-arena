extends "D:/GitHub/automon-arena/claude/preview-set415/z3/z3_base.gd"
# set 415z-7: frames for the video of the boss life bars, 60 per second, played by the game itself. args: <out> <break|phase|panel|last|all>
func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	for i in 30: await process_frame
	var p: String = A[1]
	var r := _boss({"break": "B1", "phase": "B5", "panel": "B2", "last": "B4", "all": "B3"}[p], 30.0, 3.0)
	var ev: Array = r[0]["events"]
	var bars := ev.filter(func(e): return e["k"] == "bar")
	var from: float = {"break": float(bars[0]["t"]) - 1000.0, "phase": float(bars[1]["t"]) - 800.0, "panel": float(bars[1]["t"]) - 900.0, "last": float(bars[3]["t"]) - 800.0, "all": 100.0}[p]
	var to: float = {"break": from + 2600.0, "phase": from + 3200.0, "panel": from + 2800.0, "last": from + 3000.0, "all": 1.0e9}[p]
	await _go(r[0], r[1], p)
	if p == "panel":
		view.set_picked(6)
		app.battle._team.picked = 6
	await _to(from)
	var b := _box(6)
	print("INFO FOCUS %s uid 6 %s at %d %d" % [p, view.units[6]["id"], (b[0] + b[2]) / 2, (b[1] + b[3]) / 2 + 60])
	if p == "all": app.set_speed(2, false)
	await _rec(func(): return view.clock >= to or view.is_ended, 700)
	print("DONE")
	quit()
