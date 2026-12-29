extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415w: frame time, run ALONE and WITHOUT --fixed-fps. args: <out> <new|old> ; old = the three scripts as they were before 415w
# full = all twelve creatures get fire 3, lightning 3, a buff, a shield, a debuff, no skills, cooldown stop and a loss from burn + shock in the same moment
var A := OS.get_cmdline_user_args()
func _process(_d: float) -> bool: return false

func _measure(n: String, go: Callable, secs: float) -> void:
	for i in 30: await process_frame
	go.call()
	var t0 := Time.get_ticks_usec()
	var was := t0
	var l := []
	while was - t0 < secs * 1.0e6 and not view.is_ended:
		await process_frame
		var now := Time.get_ticks_usec()
		l.append((now - was) / 1000.0)
		was = now
	l.sort()
	print("INFO %s %s: %d pictures, middle %.1f ms, 95 of 100 under %.1f, 99 under %.1f, worst %.1f, over 16.7 ms: %d" % [A[1], n, l.size(), l[l.size() / 2], l[int(l.size() * 0.95)], l[int(l.size() * 0.99)], l[-1], l.filter(func(x): return x > 16.7).size()])

func _full() -> void:
	var all: Array = view.units.values()
	for v in all:
		var to := int(v["uid"])
		var from := int((all.filter(func(q): return q["side"] != v["side"])[to % 6])["uid"])
		for e in [{"k": "burn", "from": from, "amount": 5.0, "total": float(v["burn"]) + 5.0}, {"k": "shock", "from": from, "amount": 5.0, "total": float(v["shock"]) + 5.0}, {"k": "atkUp", "amount": 5.0}, {"k": "armor", "amount": 5.0},
				{"k": "buff", "what": "cdSlowPct", "amount": 20.0}, {"k": "buff", "what": "silence", "amount": 2000.0}, {"k": "buff", "what": "freeze", "amount": 1000.0},
				{"k": "dmg", "why": "burn", "amount": 3.0, "absorbed": 0.0}, {"k": "dmg", "why": "shock", "amount": 3.0, "absorbed": 0.0}]:
			e["t"] = view.clock
			e["to"] = to
			view.apply(e)

func _initialize() -> void:
	if A[1] == "old":
		for f in ["attack_fx.gd", "battle_view.gd", "battle_team.gd"]:
			var g := GDScript.new()
			g.source_code = FileAccess.get_file_as_string("D:/GitHub/automon-scratch/s339zzf/bak-415w-scripts/" + f)
			g.take_over_path("res://scripts/ui/" + f)
			if g.reload() != OK: print("FAIL ", f)
	await _boot(A[0])
	var res := _sim(_team(["PL-1", "PL-2", "PL-3", "PL-4", "PL-5", "PL-6"], [3, 3, 3, 3, 3, 3]), _team(["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"], [3, 3, 3, 3, 3, 3]), {"seed": 77.0})
	app.set_speed(1, false)
	app._show_battle(res, app.cm, "x", [], true)
	while not view.playing: await process_frame
	view._fx_make()
	view.playing = false
	view.afx.rate = 1.0
	for i in 60: await process_frame
	await _measure("nothing going on", func(): pass, 3.0)
	await _measure("full, 1st time", _full, 2.5)
	await _measure("full, 2nd time", _full, 2.5)
	await _measure("full, 3rd time", _full, 2.5)
	for sp in [1, 4, 8]:
		app.set_speed(sp, false)
		app._show_battle(res, app.cm, "x", [], true)
		while not view.playing: await process_frame
		await _measure("real fight x%d" % sp, func(): pass, 9.0)
	print("DONE")
	quit()
