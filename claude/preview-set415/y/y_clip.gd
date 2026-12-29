extends "D:/GitHub/automon-arena/claude/preview-set415/x/x_clip.gd"
# set 415y: one clip for every CC of the game. args: <out> <c8|x10> (new here) or <slow|B2|B4|B5> (as in x_clip.gd)
func _initialize() -> void:
	if not A[1] in ["c8", "x10"]:
		await super._initialize()
		return
	await _boot(A[0])
	view.fx_prepare() # as the game does while loading (app.boot); without it the first food of the first fight has no picture on the body
	for i in 30: await process_frame
	var res := _fight2(["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], SIX, ["C8" if A[1] == "c8" else "X10"], [])
	var what := "stun" if A[1] == "c8" else "cdSlowPct"
	var l: Array = (res["events"] as Array).filter(func(e): return e["k"] == "buff" and e.get("what") == what and float(e["t"]) <= 0.0)
	print("INFO rule ", l.map(func(e): return [e["to"], e["amount"]]))
	await _go(res, app.cm, A[1])
	_focus(int(l[0]["to"]))
	await _rec(func(): return _opening_over(4200.0 if A[1] == "c8" else 1500.0), 660)
	print("DONE")
	quit()
