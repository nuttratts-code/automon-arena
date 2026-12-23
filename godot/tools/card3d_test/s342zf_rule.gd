# s342zf SAMPLE test (no real drag): merge result → board only · overflow slot · Fight blocked. Logs + shots.
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zf_rule.gd -- <out>
extends SceneTree
const SH := preload("res://scripts/shop.gd")
var app: Node
var out := ""
var lg: FileAccess
func B(r, l) -> Dictionary: return {"at": "board", "row": float(r), "lane": float(l)}
func N(i) -> Dictionary: return {"at": "bench", "i": float(i)}
const X := {"at": "xslot"}
const OTH := ["HL-1", "SF-1", "WY-1", "PT-3", "WN-1", "PL-1"]
func where(st: Dictionary, id: String) -> String:
	var o := []
	for x in SH.all_units(st):
		if x["u"]["id"] == id:
			o.append("%s Lv%d" % [str(x["ref"]), int(x["u"]["level"])])
	return ", ".join(o)
func setup(board_full: bool, refs: Array, xs_other := false) -> Dictionary:
	app.start_new_run(4242)
	for i in 5:
		await process_frame
	var st: Dictionary = app.P
	st["gold"] = 99
	for i in 3:
		if st["shop"][i] is Dictionary:
			st["shop"][i]["id"] = "PT-2"
	var u := 100
	if board_full:
		var k := 0
		for row in 3:
			for lane in 2:
				SH.put(st, B(row, lane), {"uid": float(u), "id": OTH[k], "level": 1.0, "perm": {}, "paid": 3.0})
				u += 1
				k += 1
	if xs_other:
		SH.put(st, X, {"uid": float(u), "id": "HL-1", "level": 2.0, "perm": {}, "paid": 6.0})
		u += 1
	for ref in refs:
		SH.put(st, ref, {"uid": float(u), "id": "PT-2", "level": 1.0, "perm": {}, "paid": 3.0})
		u += 1
	st["uid"] = float(u)
	app.prep.render()
	await create_timer(0.8).timeout
	return st
func shot(n: String) -> void:
	await create_timer(2.5).timeout
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func log_case(n: String, r: Variant, st: Dictionary) -> void:
	var ok: bool = r is Dictionary and bool(r.get("ok", false))
	var msg: String = str(r.get("msgs", r.get("msg", ""))) if r is Dictionary else str(r)
	lg.store_line("%s | ok=%s | PT-2 at: %s | xs=%s | fight_disabled=%s warn=%s | %s" % [n, ok, where(st, "PT-2"), str(st.get("xs", {}).get("id") if st.get("xs") is Dictionary else null), app.prep.btn_fight.disabled, app.prep.fight_warn.visible, msg])
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zf-%s.json" % k)
	lg = FileAccess.open("%s/log.txt" % out, FileAccess.WRITE)
	var st: Dictionary
	# 1 bench→bench, board empty except the 3rd copy: result → first empty board slot (front row, top lane)
	st = await setup(false, [N(0), N(4), B(1, 1)])
	log_case("1 bench0→bench4 (3rd on B11)", app.do_move(N(0), N(4)), st)
	await shot("1_bench_to_bench")
	# 4 target on the board: result stays on its slot
	st = await setup(false, [B(0, 1), N(3), N(4)])
	log_case("4 bench3→board B01", app.do_move(N(3), B(0, 1)), st)
	await shot("4_to_board")
	# 2 board full, bench→bench: result → overflow slot · Fight blocked
	st = await setup(true, [N(0), N(1), N(2)])
	await shot("2_before")
	log_case("2 full board bench0→bench1", app.do_move(N(0), N(1)), st)
	await shot("2_full_xslot")
	app._on_fight()
	log_case("2b press Fight", {"ok": app.screen == "prep", "msgs": ["screen=" + str(app.screen)]}, st)
	await shot("2b_fight_pressed")
	# 6 move the overflow unit to an empty bench slot → Fight back
	log_case("6 xslot→bench4", app.do_move(X, N(4)), st)
	await shot("6_xs_cleared")
	# 3 board full + overflow taken: another merge is refused, nothing changes
	st = await setup(true, [N(0), N(1), N(2)], true)
	log_case("3 full+xs taken bench0→bench1", app.do_move(N(0), N(1)), st)
	# 5 buy-merge with full bench + full board (A1) → overflow slot
	st = await setup(true, [N(0), N(1)])
	for i in [2, 3, 4]:
		SH.put(st, N(i), {"uid": st["uid"], "id": "SF-2", "level": 1.0, "perm": {}, "paid": 3.0})
		st["uid"] = float(st["uid"]) + 1.0
	app.prep.render()
	await create_timer(0.5).timeout
	log_case("5 buy shop0 onto bench0 (bench+board full)", app.do_buy_merge(0, N(0)), st)
	await shot("5_buymerge_xslot")
	# 7 drop a bench unit on the EMPTY overflow slot: refused
	st = await setup(false, [N(0)])
	log_case("7 bench0→empty xslot", app.do_move(N(0), X), st)
	lg.close()
	print("S342ZF done")
	quit()
