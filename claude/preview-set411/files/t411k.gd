# set 411: strike shots at chosen moments. args: <out> <1|2|3 form> <far|near> [ms,ms,…] [bolt|fire]
extends SceneTree
const AFX := preload("res://scripts/ui/attack_fx.gd")
var app: Control
func _kind() -> String:
	var a := OS.get_cmdline_user_args()
	return a[4] if a.size() > 4 else "bolt"
func _own() -> Array: return ["PL-7", "PL-5", "PL-1"] if _kind() == "fire" else ["SF-7", "SF-8", "SF-1"]
func _wait(s: float) -> void: await create_timer(s).timeout
func _t(ids: Array) -> Array:
	var o := []
	for i in 6:
		if ids[i] != "": o.append({"id": ids[i], "level": 1.0, "row": float(i / 2), "lane": float(i % 2)})
	return o
func _snap(path: String) -> void:
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	var n := 0
	for e in _t(["HL-1", "PT-2", "WY-1"] + _own()):
		app.P["board"][int(e["row"])][int(e["lane"])] = {"uid": 500.0 + n, "id": e["id"], "level": {"SF-7": 3.0, "SF-8": 2.0, "PL-7": 3.0, "PL-5": 2.0}.get(e["id"], 1.0), "perm": {}, "paid": 3.0}
		n += 1
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.set_meta("foe407", {"tier": 1.0, "stage": 11.0, "span": 0.0, "round": 12.0, "team": _t(["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"]), "pct": 100.0, "rn": [], "s": 0.0})
	app.screen = "prep"
	app.render()
	await _wait(0.35)
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 400:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	view.advance(60.0)
	view.playing = false
	await _wait(0.45)
	app.battle.unpick()
	var procs := {}
	for i in view.events.size():
		var e: Dictionary = view.events[i]
		if e["k"] == "set": procs["set"] = int(procs.get("set", 0)) + 1
		if i < 60 and e["k"] in ["set", "proc", "dmg"]: print("EV ", snappedf(float(e["t"]), 0.1), " ", e["k"], " who ", e.get("who"), " to ", e.get("to", e.get("target")), " si ", e.get("si"))
	print("INFO sets ", procs, " fight ms ", view.result["timeMs"])
	var from: Variant = null
	var to: Variant = null
	for u in view.units.values():
		if int(u["side"]) == 0 and u["id"] == _own()[3 - int(A[1])]: from = u["uid"]
		if int(u["side"]) == 1 and int(u["row"]) == 0 and int(u["lane"]) == (0 if A[2] == "far" else 1): to = u["uid"]
	print("INFO from ", from, " to ", to)
	for nm in ["big", "s0", "s1", "s2", "s3", "s4", "s5"]:
		var p := "D:/GitHub/automon-scratch/s411fx/gem411h/%s.png" % nm
		if FileAccess.file_exists(p):
			var im := Image.load_from_file(p)
			im.generate_mipmaps()
			AFX.FIRE.LOOK.tex[nm] = ImageTexture.create_from_image(im)
	var wp := "D:/GitHub/automon-scratch/s411fx/tex411j/wisp.png" # 411j
	if FileAccess.file_exists(wp):
		var wi := Image.load_from_file(wp)
		wi.convert(Image.FORMAT_L8)
		wi.generate_mipmaps()
		AFX.FIRE.LOOK.V5.tex = ImageTexture.create_from_image(wi)
	var fx: Node3D = AFX.new()
	fx.stage = app.stage
	fx.hold = true
	app.stage.add_child(fx)
	Engine.time_scale = 0.0
	view.afx = fx
	await _snap("%s/%s_%s_before.png" % [A[0], A[1], A[2]])
	fx.hit("battle", from, to, 3, true, "fire")
	view._num(to, 38.0, "hit")
	view.nums.hold = true
	AFX.FIRE.LOOK.look = 7 if A.size() < 6 else int(A[5]) # 411k: one look, several moments (A[3] = ms, ascending)
	var was := -float(AFX.LEAD)
	var seen := 0.0
	for ms in A[3].split(","):
		var h := float(ms) / 1000.0
		fx.seek(h - was)
		was = h
		if h > seen:
			view.nums.seek(h - seen)
			seen = h
		for i in 20: await process_frame
		await _snap("%s/%d_%s.png" % [A[0], AFX.FIRE.LOOK.look, ms])
		print("INFO geo ", ms, " ", str(fx._q.get("xu%d" % AFX.FIRE.LOOK.look, [])).md5_text().left(8), " cards ", fx._q.get("xu%d" % AFX.FIRE.LOOK.look, []).size() + fx._q.get("xf%d" % AFX.FIRE.LOOK.look, []).size())
	fx.seek(3.0)
	await _snap("%s/%s_%s_after.png" % [A[0], A[1], A[2]])
	print("DONE")
	quit()
