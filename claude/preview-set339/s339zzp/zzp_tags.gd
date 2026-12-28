extends SceneTree
# 339zzp check: tag text under every creature (field, bench card, fight) against the total of the details panel (innate + (+n)).
# args: <out> <seconds of fight> <shop|fight>  (two parts, they can run at the same time)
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

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://zzptag-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	pr = app.prep
	var ids := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	var perms := [{"atk": 5.0}, {"hp": 20.0, "shock": 2.0}, {"burn": 3.0}, {}, {"armorHit": 4.0, "multi": 1.0}, {"cdMs": 300.0}]
	for n in 6: app.P["board"][n / 2][n % 2] = _u(ids[n], [2.0, 1.0, 1.0, 2.0, 1.0, 1.0][n], perms[n])
	app.P["bench"][0] = _u("HL-1", 1.0, {"atk": 6.0})
	app.P["bench"][1] = _u("WN-2", 1.0, {})
	app.P["round"] = 6.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(1.2 if A[2] == "shop" else 0.3).timeout
	if A[2] == "shop":
		await _shop_check("perm")
		root.get_texture().get_image().save_png(A[0] + "/perm.png")
	# runes: every worn rune that changes a number of its creature
	var kinds := []
	for r in RR.rn_all():
		if not RR.rn_needs_slot(r) or RR.rn_needs_partner(r): continue
		app.P["rn"]["bag"] = {r["id"]: 1.0}
		app.P["rn"]["at"] = {r["id"]: app.P["board"][1][1]["uid"]}
		var rb: Variant = app.rune_bonus_at({"at": "board", "row": 1.0, "lane": 1.0})
		if rb is Dictionary and rb.values().any(func(x: Variant) -> bool: return float(x) != 0.0): kinds.append(r["id"])
	print("INFO worn runes that change a number: ", kinds.size(), " ", kinds)
	app.P["rn"]["bag"] = {}
	app.P["rn"]["at"] = {}
	for n in mini(6, kinds.size()):
		var id: String = kinds[n * kinds.size() / mini(6, kinds.size())]
		app.P["rn"]["bag"][id] = 1.0
		app.P["rn"]["at"][id] = app.P["board"][n / 2][n % 2]["uid"]
	var t0 := Time.get_ticks_usec()
	app.rune_bonus_at({"at": "board", "row": 0.0, "lane": 0.0})
	print("INFO rune sum, first time %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	if A[2] == "shop":
		app.render()
		await create_timer(0.6).timeout
		await _shop_check("rune on")
		root.get_texture().get_image().save_png(A[0] + "/rune.png")
		app.P["rn"]["at"] = {}
		app.render()
		await _shop_check("rune off")
		print("DONE")
		quit()
		return
	# the fight
	app.set_speed(4, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	var tb: Control = view.team_board
	var fp: Control = app.battle._panel()
	fp.prep = app.prep if fp.get("prep") == null else fp.prep
	var bad := {}
	var seen := 0
	var first := {}
	var pics := 0
	while view.playing and not view.is_ended and pics < int(A[1]) * 60:
		await process_frame
		pics += 1
		for uid in view.units:
			var v: Dictionary = view.units[uid]
			if not tb._chip_rows.has(int(uid)) or v.get("down") == true or tb._bar_rect(v) == null: continue
			var tags := {}
			var hv: Array = tb._haves(v)
			var made: Array = tb._chip_rows[int(uid)][1]
			if made.size() != hv.size(): continue # the tags are built again in this very picture
			for i in made.size(): tags["armor" if hv[i][0] == "armhit" else String(hv[i][0])] = snappedf(_num(String(made[i].get_node("Num").text)), 0.01)
			var want := _panel_total(fp, {"c": view.cm[v["id"]], "level": clampi(int(v["level"]), 1, 3), "perm": {}, "v": v})
			want.erase("cd")
			want.erase("hp")
			var d := _diff(tags, want)
			seen += 1
			if d != "same": bad["%s side %d: %s" % [v["id"], int(v["side"]), d]] = int(bad.get("%s side %d: %s" % [v["id"], int(v["side"]), d], 0)) + 1
			if int(v["side"]) == 0 and not first.has(uid):
				first[uid] = true
				var u: Variant = app.P["board"][int(v["row"])][int(v["lane"])]
				if u != null and u["id"] == v["id"]: # a creature called in the fight (PL-4) can stand where another one fell
					var sp := _panel_total(pr.dpanel, _ctx(u, {"at": "board", "row": float(v["row"]), "lane": float(v["lane"])}))
					sp.erase("cd")
					sp.erase("hp")
					print("INFO fight start %s against the shop's details: %s" % [v["id"], _diff(tags, sp)])
		if pics == 20: root.get_texture().get_image().save_png(A[0] + "/fight.png")
	print("INFO fight: tags against the fight's details, %d looks, %d kinds of difference" % [seen, bad.size()])
	for b in bad: print("INFO   ", b, " (", bad[b], " pictures)")
	print("DONE")
	quit()
