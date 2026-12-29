extends SceneTree
# 339zzp check 2 (helpers copied from zzp_tags.gd): merge light, sprites kept, dragged card, overflow slot, time. Tag text under every creature (field, bench card, fight) against the total of the details panel (innate + (+n)).
# args: <out> <merge|rest>  (two parts, they can run at the same time)
const RR := preload("res://scripts/runrunes.gd")
const S5 := ["atk", "multi", "burn", "shock", "armor", "heal"]
var app: Control
var pr: Control

func _u(id: String, lv: float, perm: Dictionary) -> Dictionary:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return {"uid": app.P["uid"], "id": id, "level": lv, "perm": perm, "paid": 3.0}

func _num(t: String) -> float:
	var s := t.replace("×", "").replace("x", "").replace("−", "-").replace("+", "")
	return float(s.substr(0, s.length() - 1)) * 1000.0 if s.ends_with("K") else float(s)

func _panel_total(p: Control, ctx: Dictionary) -> Dictionary:
	var out := {}
	var st: Dictionary = p._stats(ctx, int(ctx["level"]))
	for k in st:
		if st[k] == null: continue
		var q: Array = st[k]
		out[k] = snappedf(_num(q[0]) + (_num(q[1]) if q[1] != "" else 0.0), 0.01)
	if out.has("multi") and float(out["multi"]) <= 1.0: out.erase("multi")
	for k in out.keys():
		if float(out[k]) == 0.0: out.erase(k)
	return out

func _tags(box: Node) -> Dictionary:
	var out := {}
	for ch in box.find_children("Chip_*", "", true, false):
		if (ch as Node).is_queued_for_deletion(): continue
		out[String(ch.name).substr(5).rstrip("0123456789@")] = snappedf(_num(String(ch.get_node("Num").text)), 0.01)
	return out

func _diff(a: Dictionary, b: Dictionary) -> String: # a = tags, b = panel
	var d := []
	for k in b:
		if absf(float(a.get(k, 0.0)) - float(b[k])) > 0.051: d.append("%s tag %s panel %s" % [k, a.get(k, "-"), b[k]])
	for k in a:
		if not b.has(k): d.append("%s tag %s panel -" % [k, a[k]])
	return "same" if d.is_empty() else " · ".join(d)

func _ctx(u: Dictionary, ref: Dictionary) -> Dictionary:
	return {"c": app.cm[u["id"]], "level": int(u["level"]), "perm": u["perm"], "paid": 3.0, "shop": false, "rb": app.rune_bonus_at(ref), "u": u}

func _shop_check(tag: String) -> void:
	for i in 6: await process_frame
	for r in 3:
		for l in 2:
			var u: Variant = app.P["board"][r][l]
			if u == null: continue
			var box: Node = pr.unit_chips.get_node_or_null("Chips_b_%d_%d" % [r, l])
			print("INFO %s field %s ★%d: %s" % [tag, u["id"], int(u["level"]), _diff(_tags(box), _panel_total(pr.dpanel, _ctx(u, {"at": "board", "row": float(r), "lane": float(l)})))])
	for i in app.P["bench"].size():
		var u: Variant = app.P["bench"][i]
		if u == null: continue
		var cell: Control = pr.cells["n_%d" % i]
		print("INFO %s bench %s ★%d: %s" % [tag, u["id"], int(u["level"]), _diff(_tags(cell.get_node("ShopCard")), _panel_total(pr.dpanel, _ctx(u, {"at": "bench", "i": float(i)})))])

func _boot(out: String) -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://zzpmore-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	pr = app.prep
	app.P["round"] = 6.0
	app.P["rn"]["bag"] = {}
	app.P["rn"]["at"] = {}
	app.screen = "prep"

func _wear(id: String, u: Dictionary) -> void:
	app.P["rn"]["bag"][id] = 1.0
	app.P["rn"]["at"][id] = u["uid"]

func _initialize() -> void:
	var A := OS.get_cmdline_user_args()
	await _boot(A[0])
	if A[1] == "merge": await _merge(A[0])
	else: await _rest(A[0])
	print("DONE")
	quit()

# a copy goes onto a field unit that wears a rune: numbers picture by picture until the light is over
func _merge(out: String) -> void:
	var need := int(pr.merge_need("PL-7"))
	var u := _u("PL-7", 1.0, {"atk": 5.0})
	app.P["board"][0][0] = u
	app.P["board"][1][1] = _u("SF-7", 1.0, {})
	for i in need - 1: app.P["bench"][i] = _u("PL-7", 1.0, {"atk": 1.0})
	_wear("U5", u)
	app.render()
	await create_timer(1.5).timeout
	print("INFO merge needs %d copies · before: %s" % [need, _tags(pr.unit_chips.get_node("Chips_b_0_0"))])
	var t0 := Time.get_ticks_msec()
	var r: Variant = app.do_move({"at": "bench", "i": 0.0}, {"at": "board", "row": 0.0, "lane": 0.0})
	print("INFO move said: ", str(r).left(120))
	var last := ""
	while Time.get_ticks_msec() - t0 < 5000:
		var box := pr.unit_chips.get_node_or_null("Chips_b_0_0") as Control
		var st := pr.unit_chips.get_node_or_null("Stars_b_0_0") as Control
		var now := "tags %s%s · stars %s · waits for the light %s" % [_tags(box) if box != null else "none", "" if box == null or box.visible else " (hidden)", "none" if st == null else ("on" if st.visible else "hidden"), pr._old_lv.size() > 0]
		if now != last: print("INFO   %4d ms: %s" % [Time.get_ticks_msec() - t0, now])
		last = now
		await process_frame
	await _shop_check("after merge")
	root.get_texture().get_image().save_png(out + "/merge.png")

func _rest(out: String) -> void:
	var ids := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	for n in 6: app.P["board"][n / 2][n % 2] = _u(ids[n], [2.0, 1.0, 1.0, 2.0, 1.0, 1.0][n], {})
	app.P["bench"][0] = _u("HL-1", 1.0, {})
	app.P["xs"] = _u("WN-2", 2.0, {"atk": 4.0, "hp": 11.0})
	app.render()
	await create_timer(1.5).timeout
	# 1 a rune / a permanent bonus changes numbers: same sprites, same place, right numbers
	var spr := {}
	for k in ["b_0_0", "b_1_1", "b_2_0", "x"]: spr[k] = app.stage.unit("prep", k)["spr"].get_instance_id()
	_wear("U5", app.P["board"][1][1])
	app.P["board"][0][0]["perm"] = {"atk": 7.0, "armorHit": 3.0, "burn": 2.0, "shock": 1.0, "healHit": 2.0}
	app.P["board"][2][0]["perm"] = {"atk": 1.0, "burn": 2.0, "shock": 1.0}
	app.P["bench"][0]["perm"] = {"hp": 5.0}
	app.render()
	await create_timer(0.4).timeout
	await _shop_check("rune + perm")
	var kept := true
	for k in spr: kept = kept and app.stage.unit("prep", k)["spr"].get_instance_id() == spr[k]
	print("INFO sprites kept: ", kept)
	print("INFO overflow slot WN-2 ★2: ", _diff(_tags(pr.unit_chips.get_node("Chips_x")), _panel_total(pr.dpanel, _ctx(app.P["xs"], {"at": "xslot"}))))
	root.get_texture().get_image().save_png(out + "/rest.png")
	# 2 the dragged card
	for ref in [{"at": "board", "row": 0.0, "lane": 0.0}, {"at": "board", "row": 1.0, "lane": 1.0}, {"at": "bench", "i": 0.0}, {"at": "xslot"}]:
		var u: Dictionary = pr.unit_at(ref)
		var dc: Control = pr.drag_preview(ref, pr.cells["n_0"] if ref["at"] == "bench" else null, Vector2(20, 20))
		root.add_child(dc)
		for i in 4: await process_frame
		var cards := dc.find_children("ShopCard", "", true, false)
		var sub: Node = cards[0] if cards.size() > 0 else dc
		var ctx := _ctx(u, {"at": "bench"})
		print("INFO dragged from %s %s: %s" % [ref["at"], u["id"], _diff(_tags(sub), _panel_total(pr.dpanel, ctx))])
		dc.queue_free()
		await process_frame
	# 3 time of one redraw
	var ms := func(f: Callable) -> float:
		var t := Time.get_ticks_usec()
		f.call()
		return (Time.get_ticks_usec() - t) / 1000.0
	var same := []
	var team := []
	var sum := []
	for i in 8:
		same.append(ms.call(app.render))
		await process_frame
		app.P["board"][0][0]["perm"]["atk"] = 7.0 + float(i + 1)
		sum.append(ms.call(app.rune_bonus_at.bind({"at": "board", "row": 0.0, "lane": 0.0})))
		app.P["board"][0][0]["perm"]["atk"] = 20.0 + float(i + 1)
		team.append(ms.call(app.render))
		await process_frame
	for a in [same, team, sum]: a.sort()
	print("INFO redraw, nothing new: %.1f ms · a unit's bonus changed: %.1f ms · of that the rune sum: %.1f ms (middle of 8)" % [same[4], team[4], sum[4]])
	app.P["rn"]["bag"] = {}
	app.P["rn"]["at"] = {}
	app.render()
	app.P["board"][0][0]["perm"]["atk"] = 50.0
	print("INFO the same without any rune: %.1f ms" % ms.call(app.render))
	var its := []
	for n in 6: its.append({"id": "b_%d_%d" % [n / 2, n % 2], "row": n / 2, "lane": n % 2, "c": app.cm[ids[n]], "level": int(app.P["board"][n / 2][n % 2]["level"]), "uid": app.P["board"][n / 2][n % 2]["uid"]})
	print("INFO numbers of 6 tags, nothing new: %.2f ms" % ms.call(func() -> void: for it in its: pr._tag_vals(it)))
