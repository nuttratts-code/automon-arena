# position check of the fight screen: big / small creatures x lowest / highest numbers. Changes no project file.
# args: <out dir> <layout | boss>
extends SceneTree
const RB := preload("res://scripts/runboss.gd")
var out := ""
var app: Control
var view: Node
var tm: Control
var X := Transform2D()

func _wait(s: float) -> void: await create_timer(s).timeout

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var A := OS.get_cmdline_user_args()
	out = A[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	var gs := GDScript.new()
	gs.source_code = "extends \"res://scripts/ui/app.gd\"\nfunc next_foe() -> Variant:\n\treturn get_meta(\"foe407\") if has_meta(\"foe407\") else super()\n"
	gs.reload()
	app.set_script(gs)
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	await _wait(0.5)
	app.start_new_run(4244)
	app.screen = "prep"
	app.render()
	await _wait(0.3)
	if A[1] == "all": await _all(A[2], A[3])
	elif A[1] == "ext": _ext()
	elif A[1] == "z": await _z(A[2])
	elif A[1] == "play": await _play()
	elif A[1] == "pic": await _pic(A[2])
	elif A[1] == "boss": await _bosses()
	else: await _layout(A[1])
	print("DONE")
	quit()

func _rank(lv: int) -> Array:   # [id, w, h] on the field, own pixels of all idle pictures
	var o := []
	for id in app.cm.keys():
		app.stage.add_unit("prep", {"id": "zz", "side": 0, "row": 0, "lane": 1, "c": app.cm[id], "level": lv})
		var s: Sprite3D = app.stage.unit("prep", "zz")["spr"]
		var im := s.texture.get_image()
		if im.is_compressed(): im.decompress()
		var fw := im.get_width() / s.hframes
		var all := Rect2i()
		for i in s.hframes:
			var q := im.get_region(Rect2i(i * fw, 0, fw, im.get_height() / s.vframes)).get_used_rect()
			all = all.merge(q) if all.has_area() else q
		o.append([id, all.size.x * s.pixel_size * s.scale.x, all.size.y * s.pixel_size * s.scale.y])
	return o

func _pick(r: Array, k: int, big: bool, n: int, skip: Array) -> Array:   # k: 1 = by width, 2 = by height
	var l := r.filter(func(q: Array) -> bool: return not skip.has(q[0]) and q[0] != "SF-6")   # SF-6 blows itself up at the start
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[k] > b[k] if big else a[k] < b[k])
	return l.slice(0, n).map(func(q: Array) -> String: return q[0])

func _layout(k: String) -> void:
	var r1 := _rank(1)
	var r3 := _rank(3)
	var tall := _pick(r3, 2, true, 6, [])
	var wide := _pick(r3, 1, true, 6, tall)
	var s1 := _pick(r1, 2, false, 6, [])
	var s3 := _pick(r3, 2, false, 6, s1)
	print("INFO tall3 ", tall, " wide3 ", wide, " small1 ", s1, " small3 ", s3)
	var own := []
	var foe := []   # [id, level] x 6, back row first
	var mk := func(b: Array, bl: float, f: Array, fl: float) -> Array:
		var o := []
		for c in 3:
			o.append({"id": b[c], "level": bl, "row": float(c), "lane": 0.0})
			o.append({"id": f[c], "level": fl, "row": float(c), "lane": 1.0})
		return o
	match k:
		"big":
			own = mk.call(tall.slice(0, 3), 3.0, tall.slice(3), 3.0)
			foe = mk.call(wide.slice(0, 3), 3.0, wide.slice(3), 3.0)
		"small":
			own = mk.call(s1.slice(0, 3), 1.0, s1.slice(3), 1.0)
			foe = mk.call(s3.slice(0, 3), 3.0, s3.slice(3), 3.0)
		"backbig":
			own = mk.call(tall.slice(0, 3), 3.0, s1.slice(0, 3), 1.0)
			foe = mk.call(wide.slice(0, 3), 3.0, s3.slice(0, 3), 1.0)
		"frontbig":
			own = mk.call(s1.slice(0, 3), 1.0, tall.slice(0, 3), 3.0)
			foe = mk.call(s3.slice(0, 3), 1.0, wide.slice(0, 3), 3.0)
	await _start(own, 12.0, foe)
	for c in ["min", "real", "over"]:
		_values(c)
		await _wait(0.5)
		_check("%s/%s" % [k, c])
		await _shot("%s_%s" % [k, c])

func _start(own: Array, round: float, foe: Variant, pause := 0.5) -> void:
	for n in 6: app.P["board"][n / 2][n % 2] = null
	var n := 0
	for e in own:
		app.P["board"][int(e["row"])][int(e["lane"])] = {"uid": 500.0 + n, "id": e["id"], "level": e["level"], "perm": {}, "paid": 3.0}
		n += 1
	app.P["uid"] = 520.0
	app.P["round"] = round
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	if foe != null: app.set_meta("foe407", {"tier": 1.0, "stage": 11.0, "span": 0.0, "round": round, "team": foe, "pct": 100.0, "rn": [], "s": 0.0})
	app.screen = "prep"
	app.render()
	await _wait(minf(pause, 0.4))
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 200:
		await process_frame
		k += 1
	if k >= 200: print("NOSTART ", own[0])
	app.battle.view.advance(0.0 if own[0]["id"] == "SF-6" else 60.0)   # SF-6 blows itself up in the first moment
	app.battle.view.playing = false
	await _wait(pause)
	view = app.battle.view
	tm = app.battle._team
	app.battle.unpick()

func _values(c: String) -> void:
	for v in view.units.values():
		if not v.get("stat") is Dictionary: continue
		var lo := c == "min"
		var hi := c == "over"
		for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: v["stat"][bk[0]] = 0.0 if lo else 25.0
		for q in [["armor", 1.0, 1250.0], ["burn", 1.0, 32.0], ["shock", 1.0, 13419.0]]: v[q[0]] = q[1] if lo else (999999.0 if hi else q[2])
		for q in [["atk", 1.0, 1801.0], ["multi", 1.0, 7.0], ["burnHit", 1.0, 32.0], ["shockHit", 1.0, 13268.0], ["armorHit", 1.0, 60.0], ["healHit", 1.0, 20.0]]:
			v["stat"][q[0]] = q[1] if lo else (999999.0 if hi else q[2])
		if hi: v["stat"]["multi"] = 99.0
		v["stat"]["cd"] = 100.0 if lo else (99000.0 if hi else 3420.0)
		v["down"] = false
		v["hp"] = 1.0 if lo else maxf(1.0, 0.4 * float(v["maxHp"]))
	tm.queue_redraw()

func _rects(v: Dictionary) -> Dictionary:   # what belongs to one unit, in screen px
	var uid := int(v["uid"])
	var o := {}
	var br: Variant = tm._bar_rect(v)
	var bx: Variant = tm._body407(uid)
	if bx != null: o["body"] = X * (bx as Rect2)
	if br == null: return o
	o["bar"] = X * (br as Rect2)
	var F := root.get_final_transform()
	var t: Variant = null
	for c in tm._chip_rows.get(uid, ["", []])[1]:
		var r: Rect2 = F * ((c as Control).get_global_transform_with_canvas() * Rect2(Vector2.ZERO, (c as Control).size))
		t = r if t == null else (t as Rect2).merge(r)
	if t != null: o["tags"] = t
	var best := 1.0e9
	for e in tm._arm299:
		var d: float = (e[0] as Rect2).get_center().distance_to((br as Rect2).end)
		if d < best and d < 14.0:
			best = d
			var f: Font = tm.TH.font("mono")
			var w: float = maxf((e[0] as Rect2).size.x, f.get_string_size(str(e[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x)
			o["shield"] = X * Rect2((e[0] as Rect2).position, Vector2(w, (e[0] as Rect2).size.y))
	var num: Array = tm._row1(v).filter(func(q: Array) -> bool: return tm.MK_COL.has(q[0]))
	var ef: Array = tm._effects(v)
	if (num.is_empty() and ef.is_empty()) or bx == null: return o
	# same sums as battle_team.gd _marks_of
	var own := int(v["side"]) == 0
	var P := func(n: float) -> float: return tm._px407(n)
	var top := 0 if ef.is_empty() else 1
	var b: Rect2 = bx
	var h: float = P.call(24.0) * (num.size() + top) - P.call(2.0)
	var y0: float = b.position.y - maxf(0.0, b.position.y + h + P.call(1.0) - float(tm._tagtop.get(uid, 1.0e9)))
	if int(v["lane"]) == 1: y0 = maxf(red, y0)
	var x: float = b.position.x if own else b.end.x
	var inw := 0.0
	for q in num: inw = maxf(inw, tm.TH.font("mono").get_string_size(str(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x)
	var chips: float = (P.call(21.0)) * mini(ef.size(), tm.MK_CHIPS) + (P.call(28.0) if ef.size() > tm.MK_CHIPS else 0.0) - P.call(18.0)
	inw = maxf(inw, chips)
	o["marks"] = X * Rect2(x - P.call(22.0) if own else x - inw, y0, inw + P.call(22.0), h)
	return o

var red := 0.0

func _check(k: String) -> void:
	X = root.get_final_transform() * tm.get_global_transform_with_canvas()
	var st: Script = view.stage.get_script() if "stage" in view else tm.stage.get_script()
	var inv := tm.get_global_transform_with_canvas().affine_inverse()
	red = tm._sn407((inv * (tm.stage.on_screen(st.slot_pos(0, 0, 0) + Vector3(0, st._shadow_lift, 0.40)) as Vector2)).y + (19.0 + tm.BACK_DN) / tm.D407)
	var win := Rect2(Vector2.ZERO, Vector2(root.size))
	var all := []
	for v in view.units.values():
		var r := _rects(v)
		all.append([v, r])
		for p in r:
			var q: Rect2 = r[p]
			if not win.encloses(q): print("OFF ", k, " ", _nm(v), " ", p, " ", q)
			for hud in [Rect2(0, 300, 52, 340), Rect2(1868, 300, 52, 280)]:
				if p != "body" and q.intersects(hud): print("HUD ", k, " ", _nm(v), " ", p, " ", _ov(q, hud))
		if r.has("marks") and r.has("tags"):
			var s := _ov(r["marks"], r["tags"])
			if s.x > 2 and s.y > 2: print("OWN ", k, " ", _nm(v), " marks on its tags ", s)
	for i in all.size():
		for j in all.size():
			if i == j: continue
			for p in ["tags", "shield", "marks"]:
				for w in ["tags", "bar", "shield", "marks", "body"]:
					if (p == w and j < i) or not all[i][1].has(p) or not all[j][1].has(w): continue
					if w == "body" and p != "marks": continue   # tags on the body of the row in front = known, round 23
					if p == "marks" and w == "shield" or p == "shield" and w == "marks" and j < i: pass
					var s := _ov(all[i][1][p], all[j][1][w])
					if s.x > 2 and s.y > 2 and not (w == "body" and s.x * s.y < 900): print("HIT ", k, " ", _nm(all[i][0]), " ", p, " x ", _nm(all[j][0]), " ", w, " ", s)

func _ov(a: Rect2, b: Rect2) -> Vector2: return a.intersection(b).size.round()
func _nm(v: Dictionary) -> String: return "%s%s-%s%d" % ["own " if int(v["side"]) == 0 else "foe ", v["id"], "back" if int(v["lane"]) == 0 else "front", int(v["row"])]

func _bosses() -> void:
	var r3 := _rank(3)
	var tall := _pick(r3, 2, true, 6, [])
	var own := []
	for c in 3:
		own.append({"id": tall[c], "level": 3.0, "row": float(c), "lane": 0.0})
		own.append({"id": tall[c + 3], "level": 3.0, "row": float(c), "lane": 1.0})
	for rd in [5.0, 10.0, 15.0, 20.0]:
		app.start_new_run(4244)
		app.P["round"] = rd
		var rb: Variant = RB.run_boss_at(app.P)
		print("INFO round ", rd, " boss ", rb["boss"].get("id") if rb != null else "none")
		if rb == null: continue
		await _start(own, rd, null)
		for c in ["min", "over"]:
			_values(c)
			await _wait(0.5)
			_check("boss%d/%s" % [rd, c])
			await _shot("boss%d_%s" % [rd, c])
		app.screen = "prep"

func _shot(k: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, k])

func _three(id: String, lv: float) -> Array:
	var o := []
	for c in 3: o.append({"id": id, "level": lv, "row": float(c), "lane": 1.0})
	return o

func _all(from: String, to: String) -> void:   # every creature alone in the three front cells of both sides, form 1 + 3
	var ids: Array = app.cm.keys()
	ids.sort()
	print("INFO creatures ", ids.size())
	for n in range(int(from), mini(int(to), ids.size())):
		var id: String = ids[n]
		for lv in [1.0, 3.0]:
			app.start_new_run(4244)
			await _start(_three(id, lv), 12.0, _three(id, lv), 0.12)
			for c in ["min", "real"]:
				_values(c)
				for on in [false, true]:
					tm.a1_407y = on
					tm.rec407y = {}
					for q in 3: await process_frame
					_measure(id, int(lv), c, on)
			app.screen = "prep"
			print("T ", Time.get_ticks_msec())

func _measure(id: String, lv: int, c: String, on: bool) -> void:
	X = root.get_final_transform() * tm.get_global_transform_with_canvas()
	var W := float(root.size.x)
	for side in 2:
		var best: Variant = null
		var seen := 0
		for v in view.units.values():
			if int(v["side"]) != side or int(v["lane"]) != 1: continue
			var b: Variant = tm._body407(int(v["uid"]))
			var r: Variant = tm.rec407y.get(int(v["uid"]))
			if b == null or r == null: continue
			seen += 1
			var bb: Rect2 = X * (b as Rect2)
			var edge: float = bb.position.x if side == 0 else W - bb.end.x   # room between the body and the window edge
			if best == null or edge < best[0]: best = [edge, v, r]
		if best == null:
			print("MISS ", id, " ", lv, " ", c, " side ", side)
			continue
		var x: float = (X * Vector2(float(best[2][0]), 0)).x
		var room: float = (x if side == 0 else W - x) - (23.0 if int(best[2][3]) > 0 else 19.0)
		print("ROW,%s,%d,%s,%s,%s,%d,%d,%.1f,%.1f,%d,%d" % [id, lv, c, "a1" if on else "old", "own" if side == 0 else "foe", seen, int(best[1]["row"]), best[0], room, best[2][3], best[2][4]])

func _pic(spec: String) -> void:   # "HL-3:3,XX-1:3": the creature on the outer front cell of both sides among normal ones
	var fill := ["PL-1", "WN-1", "SF-1", "WY-1", "PT-1"]
	for q in spec.split(","):
		var id: String = q.split(":")[0]
		var lv := float(q.split(":")[1])
		var mk := func() -> Array:
			var o := [{"id": id, "level": lv, "row": OUTER, "lane": 1.0}]
			var k := 0
			for ln in 2:
				for c in 3:
					if ln == 1 and float(c) == OUTER: continue
					o.append({"id": fill[k], "level": 1.0, "row": float(c), "lane": float(ln)})
					k += 1
			return o
		app.start_new_run(4244)
		await _start(mk.call(), 12.0, mk.call())
		for c in ["min", "real"]:
			_values(c)
			for on in [false, true]:
				tm.a1_407y = on
				await _wait(0.4)
				_check("%s/%s/%s" % [id, c, "a1" if on else "old"])
				await _shot("%s_%d_%s_%s" % [id, int(lv), c, "a1" if on else "old"])
		app.screen = "prep"

const OUTER := 2.0

func _ext() -> void:   # how far the own pixels reach behind the sprite's origin, world units (SF-6 cannot be measured in a fight)
	for lv in [1, 3]:
		for id in app.cm.keys():
			app.stage.add_unit("prep", {"id": "zz", "side": 0, "row": 0, "lane": 1, "c": app.cm[id], "level": float(lv)})
			var s: Sprite3D = app.stage.unit("prep", "zz")["spr"]
			var im := s.texture.get_image()
			if im.is_compressed(): im.decompress()
			var fw := im.get_width() / s.hframes
			var fh := im.get_height() / s.vframes
			var m := 1.0e9
			for i in s.hframes * s.vframes:
				var q := im.get_region(Rect2i((i % s.hframes) * fw, (i / s.hframes) * fh, fw, fh)).get_used_rect()
				if not q.has_area(): continue
				m = minf(m, float(fw - q.end.x if s.flip_h else q.position.x))
			var ox := -fw * 0.5 if s.centered else 0.0
			print("EXT,%s,%d,%.5f" % [id, lv, -(ox + m + s.offset.x) * s.pixel_size * s.scale.x - s.position.x])

func _switch(new: bool) -> void:
	tm.cd_407z = not new
	tm.tight_407z = new

func _tags(k: String) -> void:   # exact: every tag against every tag of every other creature + how each creature stands
	var F := root.get_final_transform()
	var R := {}
	var n := []
	var cd := 0
	for u in tm._chip_rows:
		R[u] = []
		var ys := {}
		for c in tm._chip_rows[u][1]:
			R[u].append(F * ((c as Control).get_global_transform_with_canvas() * Rect2(Vector2.ZERO, (c as Control).size)))
			ys[(c as Control).position.y] = int(ys.get((c as Control).position.y, 0)) + 1
			if String(c.name).begins_with("Chip_cd"): cd += 1
		n.append("%s=%s" % [_nm(view.units[u]), "+".join(ys.values().map(func(q: int) -> String: return str(q)))])
	print("ROWS ", k, " cd=", cd, " ", n)
	var ids := R.keys()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var m := Vector2.ZERO
			for a in R[ids[i]]:
				for b in R[ids[j]]:
					if (a as Rect2).intersects(b):
						var o: Vector2 = (a as Rect2).intersection(b).size
						if o.x * o.y > m.x * m.y: m = o
			if m.x > 0.0: print("LAP ", k, " ", _nm(view.units[ids[i]]), " x ", _nm(view.units[ids[j]]), " ", m)

func _z(k: String) -> void:
	var small := ["PL-1", "WN-1", "SF-1"]
	var front := ["WY-1", "PT-1", "HL-1"]
	var r3 := _rank(3)
	var tall := _pick(r3, 2, true, 6, [])
	var wide := _pick(r3, 1, true, 6, tall)
	var mk := func(b: Array, bl: float, f: Array, fl: float, gap: bool) -> Array:
		var o := []
		for c in 3:
			if gap and c == 1: continue
			o.append({"id": b[c], "level": bl, "row": float(c), "lane": 0.0})
			o.append({"id": f[c], "level": fl, "row": float(c), "lane": 1.0})
		return o
	app.start_new_run(4244)
	var gap := k.ends_with("gap")
	if k.begins_with("small"): await _start(mk.call(small, 1.0, front, 1.0, gap), 12.0, mk.call(small, 1.0, front, 1.0, gap))
	else: await _start(mk.call(tall, 3.0, tall.slice(3), 3.0, gap), 12.0, mk.call(wide, 3.0, wide.slice(3), 3.0, gap))
	for c in ["min", "real", "over", "mix"]:
		_values("min" if c == "mix" else c)
		if c == "mix":   # one creature of the middle column with the highest numbers, its neighbours with low ones
			for v in view.units.values():
				if int(v["row"]) != 1 and not (gap and int(v["row"]) == 0): continue
				for q in [["atk", 1801.0], ["multi", 7.0], ["burnHit", 32.0], ["shockHit", 13268.0], ["armorHit", 60.0], ["healHit", 20.0]]: v["stat"][q[0]] = q[1]
		for on in [false, true]:
			_switch(on)
			await _wait(0.4)
			_tags("%s/%s/%s" % [k, c, "new" if on else "old"])
			await _shot("z_%s_%s_%s" % [k, c, "new" if on else "old"])
	_switch(true)

func _play() -> void:   # a real fight at normal speed: do the rows jump, is a cooldown tag ever there; then the panel, the shop and the bosses
	var ids := ["PL-1", "WN-1", "SF-1"]
	var o := []
	for c in 3:
		o.append({"id": ids[c], "level": 3.0, "row": float(c), "lane": 0.0})
		o.append({"id": ["WY-1", "PT-1", "HL-1"][c], "level": 3.0, "row": float(c), "lane": 1.0})
	app.start_new_run(4244)
	await _start(o, 12.0, o)
	_switch(true)
	app.battle.view.playing = true
	var was := {}
	var pos := {}
	var fr := 0
	var t0 := Time.get_ticks_msec()
	while app.battle.visible and app.battle.view.playing and Time.get_ticks_msec() - t0 < 25000:
		await process_frame
		fr += 1
		for u in tm._chip_rows:
			if not view.units.has(u): continue
			var ys := {}
			for c in tm._chip_rows[u][1]:
				ys[(c as Control).position.y] = int(ys.get((c as Control).position.y, 0)) + 1
				if String(c.name).begins_with("Chip_cd"): print("CDTAG ", u)
			var k := "+".join(ys.values().map(func(q: int) -> String: return str(q)))
			if was.get(u, k) != k: print("CHANGE f", fr, " ", _nm(view.units[u]), " ", was[u], " -> ", k, "  ", tm._chip_rows[u][0])
			was[u] = k
			var br: Variant = tm._bar_rect(view.units[u])
			if br != null:
				if pos.get(u, br) != br: print("BARMOVE f", fr, " ", _nm(view.units[u]))
				pos[u] = br
	print("PLAYED frames ", fr, " ms ", Time.get_ticks_msec() - t0, " rows ", was)
	app.start_new_run(4244)
	await _start(o, 12.0, o)
	_values("real")
	_switch(true)
	tm.picked = int(view.units.values()[0]["uid"])
	await _wait(0.6)
	await _shot("panel")
	app.screen = "prep"
	app.start_new_run(4244)
	for e in o: app.P["board"][int(e["row"])][int(e["lane"])] = {"uid": 700.0 + int(e["row"]) * 2 + int(e["lane"]), "id": e["id"], "level": e["level"], "perm": {}, "paid": 3.0}
	app.screen = "prep"
	app.render()
	await _wait(1.0)
	await _shot("shop")
	print("SHOPCD ", app.find_children("Chip_cd*", "", true, false).filter(func(n: Node) -> bool: return (n as Control).is_visible_in_tree()).size())
	for rd in [5.0, 10.0]:
		app.start_new_run(4244)
		app.P["round"] = rd
		await _start(o, rd, null)
		_values("real")
		await _wait(0.5)
		_tags("boss%d" % rd)
		print("BOSSNAME ", app.battle.find_children("BossTag*", "", true, false).size())
		await _shot("boss%d_new" % rd)
		app.screen = "prep"
