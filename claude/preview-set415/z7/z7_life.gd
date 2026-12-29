extends "D:/GitHub/automon-arena/claude/preview-set415/z3/z3_base.gd"
# set 415z-7: a whole boss fight; at every picture the drawn bar and number are compared with the fight's own list. args: <out> <boss> <speed> <panel 0/1> [skip]
# stills: one in the middle of each bar, one just before and after each break
var bad := 0
func _fail(s: String) -> void:
	bad += 1
	if bad <= 6: print("FAIL ", s)

func _pic(tag: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [A[0], tag])

func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	for i in 30: await process_frame
	var r := _boss(A[1], 30.0, 3.0)
	var ev: Array = r[0]["events"]
	var gone := ev.filter(func(e): return e["k"] == "bar")
	var kinds := {}
	for e in ev: if e["k"] in ["bar", "phase", "maxhp", "heal", "down"] and int(e.get("who", e.get("to", -1))) == 6: kinds[e["k"]] = int(kinds.get(e["k"], 0)) + 1
	print("INFO %s events %s, bars gone at %s, end %d" % [A[1], kinds, gone.map(func(e): return [int(e["t"]), int(e["left"])]), ev[-1]["t"]])
	await _go(r[0], r[1], A[1])
	var team: Control = app.battle._team
	var v: Dictionary = view.units[6]
	var L: Dictionary = view.afx.BAR.life(v)
	print("INFO life bars %d of %.2f, max HP %.2f" % [v["bars"], v["barHp"], v["maxHp"]])
	if A[3] == "1":
		view.set_picked(6)
		team.picked = 6
	app.set_speed(int(A[2]), false)
	var seen := {}
	var was := 99
	var n := 0
	var nob := 0
	if A.size() > 4:
		while view.clock < 1500.0: await process_frame
		view.skip()
		for i in 5: await process_frame
		await _pic("skip")
	while not view.is_ended and n < 14000:
		await process_frame
		n += 1
		if v["down"]: break
		L = view.afx.BAR.life(v)
		var want := int(v["bars"])
		for e in gone: if float(e["t"]) <= view.clock: want = int(e["left"])
		want = maxi(1, want)
		# the list says a bar is gone one event after the hit that empties it: both in the same picture
		if L["left"] != want: _fail("%s x%s at %d: number %d, the fight says %d (hp %.4f)" % [A[1], A[2], view.clock, L["left"], want, v["hp"]])
		if L["left"] > was: _fail("the number went up at %d" % view.clock)
		var xs: Array = team._xn415
		if xs.size() != 1: nob += 1
		elif xs[0][2] != "x%d" % L["left"]: _fail("drawn %s" % xs[0][2])
		if L["left"] != was:
			print("INFO %d ms: x%d, share %.4f" % [view.clock, L["left"], L["share"]])
			if was != 99:
				await _pic("b%d_0" % L["left"])
				for i in 7: await process_frame
				await _pic("b%d_1" % L["left"])
			was = L["left"]
		elif L["share"] < 0.6 and not seen.has(was):
			seen[was] = true
			await _pic("m%d" % was)
	var box := _box(6)
	print("INFO box %s, pictures %d, without a number %d, wrong %d" % [box, n, nob, bad])
	print("DONE")
	quit()
