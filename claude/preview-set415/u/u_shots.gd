extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415u: stills and frame times of the opening strikes and the burn / shock hurts. args: <out> <fire|bolt|both|puff|hurt|hurt4>
var A := OS.get_cmdline_user_args()
func _process(_d: float) -> bool: return false

func _shot(name_: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [A[0], name_])

func _initialize() -> void:
	await _boot(A[0])
	var L := {"fire": ["PL-1", "PL-2", "PL-3", "PL-4", "PL-5", "PL-6"], "bolt": ["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-7"], "six": ["PT-1", "WY-1", "SF-1", "PL-1", "WN-1", "HL-1"], "puff": ["PT-1", "SF-6", "HL-1", "PL-1", "WN-1", "HL-2"]}
	var m: String = A[1]
	var ours: Array = L[{"fire": "fire", "bolt": "bolt", "both": "fire", "puff": "puff"}.get(m, "fire")]
	var foes: Array = L["bolt" if m in ["both", "hurt", "hurt4"] else "six"]
	var res := _sim(_team(ours, [2, 2, 2, 2, 2, 2]), _team(foes, [2, 2, 2, 2, 2, 2]), {"seed": 77.0})
	app.set_speed(4 if m == "hurt4" else 1, false)
	app._show_battle(res, app.cm, "x", [], true)
	var k := 0
	while not view.playing and k < 600:
		await process_frame
		k += 1
	var t := 0.0
	var worst := 0.0
	var i := 0
	var hurt := m.begins_with("hurt")
	if hurt:
		while view.clock < 5000.0: await process_frame
	var was := Time.get_ticks_usec()
	var seen := {}
	while i < (240 if hurt else 170):
		await process_frame
		var now := Time.get_ticks_usec()
		var ms := (now - was) / 1000.0
		if i > 2: worst = maxf(worst, ms)
		if view.afx != null:
			for f in view.afx.live: seen["%s lv%d k%s all" % [f["kind"], f["lv"], f.get("k", 1)]] = maxi(int(seen.get("%s lv%d k%s all" % [f["kind"], f["lv"], f.get("k", 1)], 0)), view.afx.live.size())
		if i % (4 if hurt else 6) == 0: await _shot("%s_%03d" % [m, i])
		was = Time.get_ticks_usec()
		i += 1
	print("INFO %s kinds %s worst frame %.1f ms clock %d" % [m, seen, worst, view.clock])
	print("DONE")
	quit()
