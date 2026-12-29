extends SceneTree
# set 415j: B2 in the game + pictures of C1 (food button in the foe's details). The panel gets its foods from here, app.gd / battle.gd are not changed for C1.
const RN := preload("res://scripts/runes.gd")
const RR := preload("res://scripts/runrunes.gd")
const OWN := ["PL-7", "SF-7", "PT-2", "HL-3", "PL-1", "WY-1"]
const FOE := ["WN-2", "HL-3", "PT-2", "HL-4", "PL-5", "WY-5"]
const OWN_F := [{"id": "T6"}, {"id": "S5"}, {"id": "S8", "s": [0.0, 1.0]}]
const FOE_F := [{"id": "S6"}, {"id": "S5"}, {"id": "S7"}, {"id": "X10"}, {"id": "U5", "s": [1.0, 0.0]}]
var out := ""
var app: Control
func _shot(n: String) -> void:
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/" + n + ".png")

func _t(ids: Array) -> Array:
	var o := []
	for i in 6: o.append({"id": ids[i], "level": 1.0, "row": float(i / 2), "lane": float(i % 2)})
	return o

func _foods(v: Dictionary, list: Array) -> Array: # worn by it, or for its whole row / team
	var o := []
	var at := {"row": float(v["row"]), "lane": float(v["lane"])}
	for e in RR.rn_from_compact(list):
		if RN.RUNE_RUN_ONLY().has(e["r"].get("eff")): continue
		if RN._in_scope(at, e["r"], {"slot": e["slot"]}) or RN._same_slot(at, e["partner"]): o.append([str(e["r"]["id"]), str(e["r"]["name"])])
	return o

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var own := _t(OWN)
	var foe := _t(FOE)
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": OWN[n], "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.set_speed(1, false)
	var ps: Dictionary = app.player_side(own, OWN_F, 0.0)
	var fo: Dictionary = app.foe_units(foe, 100.0, 12.0, FOE_F, 0.0)
	if ps.has("error") or fo.has("error"): print("INFO ERROR team ", ps.get("error"), " ", fo.get("error"))
	var res: Dictionary = app._sim(ps, fo, {})
	app._show_battle(app.show_result_of(own, foe, res, OWN_F, 0.0, 100.0, 12.0, FOE_F, 0.0), app.view_map(foe), "415j", [app._rn_battle(OWN_F), app._rn_battle(FOE_F)], false, {"team": own, "boss": null})
	var b: Node = app.battle
	var k := 0
	while (not b.visible or not b.view.playing) and k < 600:
		await process_frame
		k += 1
	while b.view.clock < 2600.0: await process_frame
	b.view.playing = false
	await _shot("0-b2")
	for r in [b.rn_l, b.rn_r]: print("INFO ", r.name, " ", r.visible, " ", r.get_global_rect())
	b.rn_r.pressed.emit()
	await _shot("1-b2-list")
	b.rn_r.pressed.emit()
	for q in [[1, 1, 0, "foe"], [0, 0, 1, "own"]]:
		var v: Dictionary = {}
		for u in b.view.units.values():
			if int(u["side"]) == q[0] and int(u["row"]) == q[1] and int(u["lane"]) == q[2]: v = u
		b.view.unit_tapped.emit(v["uid"])
		await create_timer(0.3).timeout
		var f := _foods(v, FOE_F if q[0] == 1 else OWN_F)
		print("INFO ", q[3], " ", v["id"], " ", f)
		await _shot("2-%s-now" % q[3])
		b._panel().show_unit(v, b.view.cm[v["id"]], f, {}, null, b._team)
		await create_timer(0.3).timeout
		await _shot("3-%s-button" % q[3])
		b._panel()._foodon = true
		b._panel()._lay()
		await _shot("4-%s-list" % q[3])
		b._panel()._foodon = false
	print("DONE")
	quit()
