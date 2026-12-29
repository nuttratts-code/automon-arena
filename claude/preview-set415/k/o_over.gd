# 415o: how much of the jumping burn / shock total the damage numbers cover. now = 415n place, out = 415o place (kept inside the window). worst = picture of the moment that was worst at the 415n place, left = worst at the new place.
# args like n_film.gd: <out> <speed> 0 0 <from ms> <to ms>
extends SceneTree
# 415n: films burn / shock put on, HP losses and falls in a real fight (the normal game path) + checks the whole fight.
# args: <out> <speed> <puts to film> <falls to film> [from ms] [to ms]: x16 up to "from", stops at "to" (parts of one fight run side by side); run with --fixed-fps 60. Pictures = whole window; the INFO lines say where.
const IDS := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
const PUT_AT := [1, 12, 22, 40, 46, 56]
const FALL_AT := [1, 6, 11, 16, 22, 40]
var fails := 0
var total := 0
func check(ok: bool, what: String) -> void:
	total += 1
	if not ok:
		fails += 1
		if fails < 12: print("FAIL ", what)

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://oover-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": IDS[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	var from := float(A[4]) if A.size() > 4 else 0.0
	var to := float(A[5]) if A.size() > 5 else 1.0e9
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.set_speed(16 if from > 0.0 else int(A[1]), false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	var tm: Node = view.team_board
	var st: Node = view.stage
	var ff := from > 0.0
	var tail := 0
	var S := {}
	for sd in 2: S[sd] = {"jump": 0, "with": 0, "now": 0, "deep": 0, "out": 0, "outdeep": 0, "norm": 0, "normn": 0, "worst": 0.0, "png": null, "w": "", "left": 0.0, "lpng": null, "lw": ""}
	while tail < 5 and view.clock < to:
		await process_frame
		if ff and view.clock >= from:
			ff = false
			app.set_speed(int(A[1]), false)
		if view.is_ended: tail += 1
		await RenderingServer.frame_post_draw
		if ff: continue
		var NN: Variant = view.nums
		var X: Transform2D = tm.get_global_transform_with_canvas()
		var f: Font = load("res://scripts/ui/theme.gd").font("mono") if ResourceLoader.exists("res://scripts/ui/theme.gd") else tm.TH.font("mono")
		for v in view.units.values():
			if tm._bar_rect(v) == null: continue
			var num: Array = tm._shown(v)
			var bx: Variant = tm._body407(int(v["uid"]))
			if num.is_empty() or bx == null: continue
			var sd := int(v["side"])
			var own := sd == 0
			var top := 0 if tm._effects(v).is_empty() else 1
			var line: float = tm._px407(24.0)
			var end: float = bx.position.y + line * (num.size() + top) - tm._px407(2.0)
			var y0: float = bx.position.y - maxf(0.0, end + tm._px407(1.0) - float(tm._tagtop.get(int(v["uid"]), 1.0e9)))
			if int(v["lane"]) == 1:
				var inv: Transform2D = X.affine_inverse()
				var G: Script = st.get_script()
				y0 = maxf(tm._sn407((inv * (st.on_screen(G.slot_pos(0, 0, 0) + Vector3(0, G._shadow_lift, 0.40)) as Vector2)).y + (19.0 + tm.BACK_DN) / tm.D407), y0)
			y0 = tm._sn407(y0)
			var win: Rect2 = X.affine_inverse() * root.get_visible_rect()
			var x: float = tm._sn407(bx.position.x if own else bx.end.x)
			x = maxf(x, win.position.x + tm._px407(23.0)) if own else minf(x, win.end.x - tm._px407(23.0))
			for i in num.size():
				var kd := String(num[i][0])
				var t := String(num[i][1])
				var q: Variant = v.get("mk_" + kd)
				var big: bool = q != null and float(q["hold"]) >= 0.0
				var cy: float = y0 + tm._px407(11.0) + line * (i + top)
				var fs := 9
				var xb := x
				var w9: float = f.get_string_size(t, 0, -1, 9).x
				if big:
					var n := clampi(int(floorf((float(q["hold"]) - tm.JUMP_HOLD + 0.001) / tm.JUMP_STEP)) + 1, 0, 2)
					var up := -1.0 if i == 0 and top == 0 else 1.0 if i == num.size() - 1 else 0.0
					if num.size() + top > 1: cy += tm._px407((float(tm.JUMP_PX[n]) - 20.0) * 0.5) * up
					fs = tm.JUMP_FS[n]
					var room: float = tm._px407(float(tm.JUMP_PX[n]) + 3.0)
					xb = maxf(x, win.position.x + room) if own else minf(x, win.end.x - room)
				var w: float = f.get_string_size(t, 0, -1, fs).x
				var r := Rect2(xb if own else xb - w, cy - fs * 0.37, w, fs * 0.74)
				var xo := xb
				if big:
					var n2 := clampi(int(floorf((float(q["hold"]) - tm.JUMP_HOLD + 0.001) / tm.JUMP_STEP)) + 1, 0, 2)
					var room2: float = tm._px407(float(tm.JUMP_PX[n2]) + 3.0)
					xo = maxf(x - (w - w9), win.position.x + room2) if own else minf(x + (w - w9), win.end.x - room2)
				var ro := Rect2(xo if own else xo - w, r.position.y, r.size.x, r.size.y)
				var hit := 0.0
				var hito := 0.0
				var any := false
				if NN != null and is_instance_valid(NN):
					for l in NN.live:
						var c: Control = l["n"]
						if c.modulate.a < 0.25: continue
						if l["id"] == v["uid"]: any = true
						var cr: Rect2 = X.affine_inverse() * (c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size))
						hit = maxf(hit, r.intersection(cr).get_area() / r.get_area())
						hito = maxf(hito, ro.intersection(cr).get_area() / r.get_area())
				var s: Dictionary = S[sd]
				if not big:
					s["normn"] += 1
					if hit > 0.05: s["norm"] += 1
					continue
				s["jump"] += 1
				if any: s["with"] += 1
				if hit > 0.05: s["now"] += 1
				if hit > 0.3: s["deep"] += 1
				if hito > 0.05: s["out"] += 1
				if hito > 0.3: s["outdeep"] += 1
				if hit > float(s["worst"]) + 0.02:
					s["worst"] = hit
					s["png"] = root.get_texture().get_image()
					s["w"] = "%s %s t %d at %s" % [kd, t, int(view.clock), (X * r).get_center()]
				if hito > float(s["left"]) + 0.02:
					s["left"] = hito
					s["lpng"] = root.get_texture().get_image()
					s["lw"] = "%s %s t %d at %s" % [kd, t, int(view.clock), (X * ro).get_center()]
	for sd in 2:
		var s: Dictionary = S[sd]
		if s["lpng"] != null: s["lpng"].save_png("%s/left_s%d.png" % [A[0], sd])
		s.erase("lpng")
		if s["png"] != null: s["png"].save_png("%s/worst_s%d.png" % [A[0], sd])
		s.erase("png")
		print("INFO side ", sd, " ", s)
	print("DONE")
	quit()
