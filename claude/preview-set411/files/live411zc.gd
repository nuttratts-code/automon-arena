extends SceneTree
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	var arg: String = A[2] if A.size() > 2 else "" # all3 = worst case, six fire creatures at form 3 · mix = fire and lightning at form 3 · swap = key 6 first
	if arg == "all3": d.team = ["PL-2", "PL-3", "PL-4", "PL-5", "PL-7", "PL-8"]
	if arg == "mix": d.team = ["SF-1", "SF-7", "SF-8", "PL-5", "PL-7", "PL-8"]
	if arg in ["all3", "mix"]:
		for id in d.team: d.forms[id] = 3.0
	if arg.contains(","): d.team = Array(arg.split(","))
	if arg == "plain":
		d.team = ["HL-1", "PT-2", "WY-1", "WN-2", "PT-4", "WY-5"]
	root.add_child(d)
	var g := 0
	while d.fx == null and g < 3000:
		await process_frame
		g += 1
	if arg == "swap":
		await create_timer(0.5).timeout
		await d.swap()
		print("INFO swapped to ", d.kind, " strikers ", d.uid.size())
	var view: Node = d.app.battle.view
	var most := 0
	var tk := {}
	var nk := {}
	var want := 0
	for e in view.events:
		if e["k"] == "set" and e.get("target") != null and view.units.has(int(e["who"])) and view.AFX_KIND.has(str(view.cm[view.units[int(e["who"])]["id"]].get("tribe"))): want += 1
	var ex := 0
	var exp_plain := 0
	var hs := {}
	var runs := {}
	var climbs := {}
	var exp_climb := 0
	var crowd := 0
	var no := 0
	for e in view.events:
		if e["k"] != "set" or e.get("target") == null: continue
		var on := {}
		var hitby := {}
		for x in view.events:
			if absf(float(x["t"]) - float(e["t"])) > 1.0 or x.get("from") == null or not x.has("to") or int(x["from"]) != int(e["who"]): continue
			if x["k"] == "burn" or x["k"] == "shock": on[int(x["to"])] = true
			if x["k"] == "dmg" and str(x.get("why")) == "hit": hitby[int(x["to"])] = int(hitby.get(int(x["to"]), 0)) + 1
		for q in hitby:
			if not on.has(q): exp_plain += 1
			if hitby[q] > 1: exp_climb += 1
		hitby[int(e["target"])] = 1
		var c := 0
		for q in hitby: if on.has(q): c += 1
		ex += c
		if c == 0: no += 1
	print("INFO expected strikes ", ex, " attacks that put nothing on ", no)
	d.app.set_speed(int(A[1]), false)
	print("INFO numbers at the start, before playing: ", view.nums.live.map(func(f: Dictionary) -> String: return f["n"].text + f["why"]) if view.nums != null else [], " speed ", view.speed, " idx ", view.idx)
	view.playing = true
	var W: Dictionary = view.AFX.BUF.WHAT
	var g_exp := {}
	var g_num := {}
	var g_pic := {}
	var g_none := {}
	var g_most := 0
	var g_all := 0
	var g_over := 0
	var g_down := 0
	var g_off := 0.0
	var g_real := {}
	var g_ms := []
	var worst_f := []
	var had := {"live": false, "hits": false, "ticks": false, "bufs": false}
	var idle := []
	var seen := {}
	var far := 0.0
	var stuck := 0
	var busy := []
	var shot := 0
	var dark_ms := 0.0
	var run_ms := 0.0
	var longest := 0.0
	var now := 0.0
	var falls := []
	var t0 := Time.get_ticks_msec()
	while view.playing and not view.is_ended and Time.get_ticks_msec() - t0 < 40000:
		var a := Time.get_ticks_usec()
		var i0: int = view.idx
		await process_frame
		var ms := (Time.get_ticks_usec() - a) / 1000.0
		var firsts := []
		if view.afx != null:
			for q in had:
				if not had[q] and not (view.afx.get(q) as Array).is_empty():
					had[q] = true
					firsts.append(q)
		var ks := {}
		for i in range(i0, view.idx): ks[view.events[i]["k"]] = int(ks.get(view.events[i]["k"], 0)) + 1
		worst_f.append([snappedf(ms, 0.1), int(view.clock), "first " + str(firsts), ks])
		var bf: Array = view.afx.bufs if view.afx != null else []
		var full := {}
		for q in bf:
			g_pic[q["seed"]] = q["kind"]
			g_real[q["seed"]] = float(g_real.get(q["seed"], 0.0)) + ms
			if not q.has("cut"): full[q["to"]] = int(full.get(q["to"], 0)) + 1
			var gu: Variant = d.app.stage.unit("battle", q["to"])
			if gu == null or gu.get("down") == true: g_down += 1
		for q in full: g_most = maxi(g_most, full[q])
		for q in full: g_over += 1 if full[q] > 2 else 0
		g_all = maxi(g_all, bf.size())
		if bf.size() > 0: g_ms.append(ms)
		for i in range(i0, view.idx):
			var e: Dictionary = view.events[i]
			var wh: String = str(e.get("what", "")) if e["k"] == "buff" else str(e["k"])
			if not W.has(wh) or not e.has("to") or float(e.get("amount", 0.0)) <= 0.0:
				if e["k"] in ["buff", "cdPct", "cdCut", "cleanse", "steal"]: g_none[wh] = int(g_none.get(wh, 0)) + 1
				continue
			if view.units[int(e["to"])]["down"]: continue
			g_exp[wh] = int(g_exp.get(wh, 0)) + 1
			var pic: bool = bf.any(func(q: Dictionary) -> bool: return q["to"] == int(e["to"]) and q["kind"] == W[wh])
			var num: bool = view.nums != null and view.nums.live.any(func(q: Dictionary) -> bool: return q["id"] == int(e["to"]) and q["why"] == "+" + wh)
			var key := "pic+num" if pic and num else ("num only" if num else ("pic only" if pic else "NOTHING"))
			g_num[key] = int(g_num.get(key, 0)) + 1
		var lost := {}
		for i in range(i0, view.idx):
			var e: Dictionary = view.events[i]
			if e["k"] == "dmg" and float(e["amount"]) > 0.0: lost[int(e["to"])] = lost.get(int(e["to"]), 0.0) + float(e["amount"]) - float(e.get("absorbed", 0.0))
		for id in lost:
			var on_j: bool = view.afx != null and view.afx.jerks.any(func(j: Dictionary) -> bool: return j["to"] == id)
			var st: bool = view.afx != null and view.afx.live.any(func(f: Dictionary) -> bool: return f["to"] == id and absf(float(f["t"]) - 0.45) < 0.5)
			var k: String = "shield all" if lost[id] <= 0.0 else ("down" if view.units[id]["down"] else ("jerk" if on_j else ("strike" if st else "NOTHING")))
			if k == "shield all" and on_j and view.afx.jerks.any(func(j: Dictionary) -> bool: return j["to"] == id and float(j["t"]) < 0.02): k = "shield all BUT JERKS"
			seen[k] = seen.get(k, 0) + 1
		for id in (view.units if view.afx != null else {}):
			if d.app.stage.unit("battle", id) == null: continue
			var sp: Sprite3D = d.app.stage.unit("battle", id)["spr"]
			far = maxf(far, absf(sp.offset.x))
			var mine: bool = view.afx.jerks.any(func(j: Dictionary) -> bool: return j["to"] == id) or view.afx.live.any(func(f: Dictionary) -> bool: return f["to"] == id)
			if not mine and sp.offset != Vector2.ZERO: stuck += 1
		for q in (view.afx.hits if view.afx != null else []):
			hs[q["seed"]] = true
			if q["run"] != null: runs[q["seed"]] = true
		if view.afx != null: crowd = maxi(crowd, view.afx.hits.size())
		for q in (view.nums.live if view.nums != null else []):
			if q.has("steps"): climbs[q["n"].get_instance_id()] = q["steps"]
		if view.nums != null: most = maxi(most, view.nums.live.size())
		for q in (view.afx.ticks if view.afx != null else []): tk[q["seed"]] = q["kind"]
		var nt: bool = view.afx != null and view.afx._night.visible
		run_ms += ms
		if nt and now == 0.0: falls.append(run_ms)
		dark_ms += ms if nt else 0.0
		now = now + ms if nt else 0.0
		longest = maxf(longest, now)
		var on: bool = view.afx != null and not view.afx.live.is_empty()
		(busy if on else idle).append(ms)
		if on and shot < 3 and float(view.afx.live[0]["t"]) > 0.385:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/livezc_x%s%s_%d.png" % [A[0], A[1], "_" + arg.replace(",", "") if arg != "" else "", shot])
			shot += 1
	idle.sort()
	busy.sort()
	print("INFO x", A[1], " fire + lightning attacks ", want, " shown as form 1/2/3 ", view.afx.count if view.afx != null else null)
	if idle.size() > 10 and busy.size() > 10:
		print("INFO frame ms idle median ", idle[idle.size() / 2], " p95 ", idle[int(idle.size() * 0.95)], " | busy median ", busy[busy.size() / 2], " p95 ", busy[int(busy.size() * 0.95)], " n ", idle.size(), "/", busy.size())
	for i in 90: await process_frame
	var stray := 0
	var offs := 0
	for v in d.app.stage.groups["battle"].values():
		if (v["spr"] as Sprite3D).offset != Vector2.ZERO: offs += 1
	print("INFO hurt creatures per beat ", seen, " | farthest px ", far, " | moved without a reason ", stuck, " | offset left at the end ", offs)
	for v in d.app.stage.groups["battle"].values():
		if v.get("down") != true and not (v["spr"] as Sprite3D).position.is_equal_approx(v["home"]): stray += 1
	print("INFO away from home after the fight ", stray, " | still coloured ", view.afx.tinted.size() if view.afx != null else -1, " | ended ", view.is_ended, " | night on ", view.afx._night.visible if view.afx != null else null, " | warm ", d.app.post.material.get_shader_parameter("warm"))
	print("INFO plain hits expected ", exp_plain, " shown ", hs.size(), " runs ", runs.size(), " most at once ", crowd, " | climbing numbers expected ", exp_climb, " shown ", climbs.size(), " ", climbs.values().slice(0, 4), " | left ", view.afx.hits.size())
	print("INFO real ms ", int(run_ms), " dark ", int(dark_ms), " longest dark ", int(longest), " | fight ms ", int(view.result["timeMs"]), " clock ", int(view.clock))
	var g_len := []
	for q in g_real: g_len.append(g_real[q])
	g_len.sort()
	g_ms.sort()
	worst_f.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for q in worst_f.slice(0, 5): print("INFO slow frame ", q)
	print("INFO good events ", g_exp, " shown ", g_num, " pictures ", g_pic.size(), " | not built yet ", g_none)
	print("INFO good most on one creature ", g_most, " over 2: ", g_over, " | at once ", g_all, " | on a fallen one ", g_down, " | left ", view.afx.bufs.size(), " | real ms on screen median ", int(g_len[g_len.size() / 2]) if g_len.size() > 0 else -1, " | frame ms while shown median ", g_ms[g_ms.size() / 2] if g_ms.size() > 0 else -1, " p95 ", g_ms[int(g_ms.size() * 0.95)] if g_ms.size() > 0 else -1, " max ", g_ms[-1] if g_ms.size() > 0 else -1)
	print("INFO most numbers at once ", most, " ticks bolt ", tk.values().count("bolt"), " fire ", tk.values().count("fire"))
	var worst := 0
	for a in falls: worst = maxi(worst, falls.filter(func(b: float) -> bool: return b >= a and b < a + 1000.0).size())
	print("INFO nights ", falls.size(), " most in one second ", worst)
	print("DONE")
	quit()
