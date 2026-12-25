# set 407o: heads of the front row (lane 1) against the bars / shield of the upper row (lane 0), both sides. Runs on a TRIAL copy only
# (there BACK_DN is a static var and app.next_foe takes the meta "foe407").
# args: <out> m <star> <from> <to>            measure: fight i = creatures i, i+1, i+2 in columns 0, 1, 2 on both sides
#       <out> s <name:star:own a,b,c:foe a,b,c> …   shots at 16 and 10 px (id "-" = empty)
extends SceneTree
const BTM := preload("res://scripts/ui/battle_team.gd")
const UP := ["HL-1", "PT-2", "SF-1"]   # the upper row (its bars do not depend on who stands there, see "bars" lines)
var out := ""
var app: Control
var _tops := {}
var shop := ""

func _wait(s: float) -> void: await create_timer(s).timeout

func _team(front: Array, star: float) -> Array:
	var o := []
	for c in 3:
		o.append({"id": UP[c], "level": 1.0, "row": float(c), "lane": 0.0})
		if str(front[c]) != "-": o.append({"id": front[c], "level": star, "row": float(c), "lane": 1.0})
	return o

func _fight(own: Array, foe: Array, star: float) -> void:
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	var n := 0
	for e in _team(own, star):
		app.P["board"][int(e["row"])][int(e["lane"])] = {"uid": 500.0 + n, "id": e["id"], "level": e["level"], "perm": {}, "paid": 3.0}
		n += 1
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.set_meta("foe407", {"tier": 1.0, "stage": 11.0, "span": 0.0, "round": 12.0, "team": _team(foe, star), "pct": 100.0, "rn": [], "s": 0.0})
	app.screen = "prep"
	app.render()
	await _wait(0.35)
	if shop != "":
		await _wait(0.5)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(shop)
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 400:
		await process_frame
		k += 1
	if not ("SF-6" in own or "SF-6" in foe): app.battle.view.advance(60.0)   # SF-6 blows itself up at the start: its picture is taken before that
	app.battle.view.playing = false
	await _wait(0.45)
	app.battle.unpick()
	var j := 0
	for v in app.battle.view.units.values():
		if int(v["lane"]) == 0:
			v["armor"] = [1250.0, 70.0, 125.0][j % 3]
			j += 1
		else: v["armor"] = 0.0
		v["burn"] = 0.0
		v["shock"] = 0.0
	app.battle._team.queue_redraw()
	await _wait(0.2)

# screen px of the creature's own pixels: for every picture column the highest pixel of all its idle pictures
func _head(tm: Control, uid: int) -> Dictionary:
	var s: Sprite3D = tm._spr(uid)
	var cam := root.get_camera_3d()
	if s == null or s.texture == null or cam == null: return {}
	var key := s.texture.get_instance_id()
	var fw: int = s.texture.get_width() / s.hframes
	var fh: int = s.texture.get_height() / s.vframes
	if not _tops.has(key):
		var im := s.texture.get_image()
		if im.is_compressed(): im.decompress()
		var t := PackedInt32Array()
		t.resize(fw)
		t.fill(fh)
		for f in s.hframes * s.vframes:
			var ox := (f % s.hframes) * fw
			var oy := (f / s.hframes) * fh
			for x in fw:
				for y in t[x]:
					if im.get_pixel(ox + x, oy + y).a > 0.5:
						t[x] = y
						break
		_tops[key] = t
	var o := Vector2(-fw * 0.5, -fh * 0.5) if s.centered else Vector2(0, -fh)
	var p := func(px: float, py: float) -> Vector2:
		return cam.unproject_position(s.global_transform * Vector3((o.x + px + s.offset.x) * s.pixel_size, (-(o.y + py) + s.offset.y) * s.pixel_size, 0.0))
	return {"t": _tops[key], "fw": fw, "fh": fh, "flip": s.flip_h, "a": p.call(0.0, 0.0), "b": p.call(float(fw), float(fh)), "tex": str(s.texture.resource_path).get_file()}

func _over(h: Dictionary, r: Rect2) -> float:   # px of the head above the lower edge of r, only columns under r
	var a: Vector2 = h["a"]
	var b: Vector2 = h["b"]
	var cw: float = (b.x - a.x) / float(h["fw"])
	var ch: float = (b.y - a.y) / float(h["fh"])
	var top := 1e9
	for x in int(h["fw"]):
		var sx: int = int(h["fw"]) - 1 - x if h["flip"] else x
		if int(h["t"][sx]) >= int(h["fh"]): continue
		var x0 := a.x + x * cw
		if x0 + cw <= r.position.x or x0 >= r.end.x: continue
		top = minf(top, a.y + float(h["t"][sx]) * ch)
	return r.end.y - top

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var A := OS.get_cmdline_user_args()
	out = A[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	if A[1] == "m": await _measure(float(A[2]), int(A[3]), int(A[4]))
	else: await _shots(Array(A.slice(2)))
	print("DONE")
	quit()

func _measure(star: float, from: int, to: int) -> void:
	var ids: Array = app.cm.keys()
	ids.sort()
	var f := FileAccess.open("%s/m_%d_%d.csv" % [out, int(star), from], FileAccess.WRITE)
	f.store_line("star,side,col,id,tex,over_bar,over_shield,hits,scale")
	for i in range(from, mini(to, ids.size())):
		var three := [ids[i], ids[(i + 1) % ids.size()], ids[(i + 2) % ids.size()]]
		await _fight(three, three, star)
		var tm: Control = app.battle._team
		var xf := tm.get_global_transform_with_canvas()
		var k: float = tm._scale407()   # screen px of 1 UI; everything here is in UI until the csv
		var ups := []
		var n := 0
		for v in app.battle.view.units.values():
			if int(v["lane"]) != 0: continue
			var br: Rect2 = tm._bar287[int(v["uid"])]
			var bar := Rect2(xf * (br.position - Vector2.ONE), br.size + Vector2(2, 2))
			var sh := Rect2(xf * Vector2(br.position.x + br.size.x - 4.2, br.position.y - 5.0 / tm.D407) + Vector2(3, 3) / k, Vector2(21, 21) / k)
			ups.append([int(v["side"]), int(v["row"]), bar, sh])
			if i == from: print("INFO bars side ", v["side"], " col ", v["row"], " ", v["id"], " bar ", bar, " shield ", sh, " k ", snappedf(k, 0.001))
		for v in app.battle.view.units.values():
			if int(v["lane"]) != 1: continue
			n += 1
			var h := _head(tm, int(v["uid"]))
			if h.is_empty():
				print("INFO NOPIC ", v["id"])
				continue
			var ob := -999.0
			var os := -999.0
			var hit := ""
			for u in ups:
				if u[0] != int(v["side"]): continue
				var o1 := _over(h, u[2])
				var o2 := _over(h, u[3])
				ob = maxf(ob, o1 * k)
				os = maxf(os, o2 * k)
				if o1 > 0.0 or o2 > 0.0: hit += str(u[1])
			f.store_line("%d,%d,%d,%s,%s,%.1f,%.1f,%s,%.2f" % [int(star), int(v["side"]), int(v["row"]), v["id"], h["tex"], ob, os, hit, k * absf((h["b"].x - h["a"].x) / float(h["fw"]))])
		if n != 6: print("INFO only ", n, " in front: ", three)
	f.close()

func _shots(list: Array) -> void:   # each "name:star:a,b,c:d,e,f" = one fight, the same picture at 16 and at 10 px
	var info := {}
	for one in list:
		var q: PackedStringArray = one.split(":")
		BTM.BACK_DN = 16.0
		shop = ("%s/%s_shop.png" % [out, q[0]]) if str(q[0]).begins_with("full") else ""
		await _fight(Array(q[2].split(",")), Array(q[3].split(",")), float(q[1]))
		var tm: Control = app.battle._team
		var k: float = tm._scale407()
		for d in [16.0]:
			BTM.BACK_DN = d
			tm.queue_redraw()
			await _wait(0.3)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s_%d.png" % [out, q[0], int(d)])
			var l := []
			for v in app.battle.view.units.values():
				var b: Rect2 = tm._body407(int(v["uid"]))
				if not tm._bar287.has(int(v["uid"])):
					print("INFO NOBAR ", q[0], " ", v["id"], " side ", v["side"], " row ", v["row"], " lane ", v["lane"], " hp ", v["hp"], " down ", v.get("down"))
				var br: Rect2 = tm._bar287.get(int(v["uid"]), Rect2())
				l.append([v["id"], int(v["side"]), int(v["row"]), int(v["lane"]), b.position.x * k, b.position.y * k, b.end.x * k, b.end.y * k, br.position.x * k, br.position.y * k, br.end.x * k, br.end.y * k])
			info["%s_%d" % [q[0], int(d)]] = l
	var f := FileAccess.open("%s/info_%s.json" % [out, list[0].split(":")[0]], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
