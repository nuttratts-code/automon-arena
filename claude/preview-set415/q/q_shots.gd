extends "D:/GitHub/automon-arena/claude/preview-set415/k/p_live.gd"
# set 415q: stills of the debuff pictures in the try-out copy, real fights, x1. args: <out> <alt 0|1>
# hpcut = the real event of WN-7 · slow = the real event of WY-7 · the buff it comes from (heal, cool) is put on by hand for the comparison row
const BUFX := preload("res://scripts/ui/afx_buf.gd")
const AT := [0.12, 0.25, 0.38, 0.50, 0.62, 0.78] # s of the picture

func _initialize() -> void:
	var A := OS.get_cmdline_user_args()
	await _boot(A[0])
	BUFX.ALT = int(A[1])
	await _case(A[0], "WN-7", "maxhp", "hpcut", int(A[1]))
	await _case(A[0], "WY-7", "buff", "slow", int(A[1]))
	if int(A[1]) == 0:
		await _case(A[0], "WN-7", "maxhp", "heal", 0)
		await _case(A[0], "WY-7", "buff", "cool", 0)
	print("DONE")
	quit()

var A2 := OS.get_cmdline_user_args() # a 3rd word: without the opening shields
func _case(out: String, id: String, k_: String, kind: String, alt: int) -> void:
	var res := _sim(_team([id, "HL-1", "PT-1", "WY-1", "HL-7", "PT-4"], [2, 2, 2, 2, 2, 2]), _team(["HL-1", "WY-5", "PT-1", "WY-6", "HL-4", "PT-4"], [2, 2, 2, 2, 2, 2]), {"seed": 77.0})
	var ev: Variant = null
	for e in res["events"]:
		if e["k"] == k_ and (k_ == "maxhp" and float(e["amount"]) > 0.0 or str(e.get("what")) == "cdSlowPct"):
			ev = e
			break
	if ev == null:
		print("FAIL no event ", id)
		return
	var real := kind in ["hpcut", "slow"]
	print("INFO ", kind, " event ", ev)
	var t := float(ev["t"])
	app.set_speed(1, false)
	app._show_battle(res, app.cm, "x", [], true)
	var n := 0
	while not view.playing and n < 600:
		await process_frame
		n += 1
	var i := 0
	var put := false
	var f: Variant = null
	while i < AT.size() and not view.is_ended:
		await process_frame
		var fx: Node = view.afx
		if fx == null or not is_instance_valid(fx): continue
		if not real:
			if not put and view.clock >= t + 20.0:
				put = true
				fx.bufs = fx.bufs.filter(func(x): return x["to"] != int(ev["to"]))
				fx.buf("battle", int(ev["to"]), kind)
			if put: fx.bufs = fx.bufs.filter(func(x): return x["kind"] == kind or x["to"] != int(ev["to"]))
		if A2.size() > 2: fx.bufs = fx.bufs.filter(func(x): return x["kind"] != "shield")
		if f == null:
			for x in fx.bufs:
				if x["kind"] == kind and x["to"] == int(ev["to"]): f = x
		if f != null and float(f["t"]) >= AT[i]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s_%d_%d.png" % [out, kind, alt, i])
			i += 1
	if i < AT.size(): print("FAIL only ", i, " shots of ", kind)
	var p: Vector2 = view.stage.on_screen(view.stage.unit("battle", int(ev["to"]))["spr"].global_position)
	print("INFO at ", kind, " ", p.round(), " window ", root.size)
	view.skip()
	await process_frame
