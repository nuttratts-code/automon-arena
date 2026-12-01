# Screenshots + layout audit of the Godot screens (set 196, plan-set196 7a). Never exported (tests/ is excluded) and not a test_*.gd file.
# Needs a display (Xvfb). From the repo root:
#   xvfb-run -a -s "-screen 0 1400x900x24" <godot> --rendering-driver opengl3 --audio-driver Dummy --path godot \
#     --resolution 844x390 -s res://tests/shots.gd -- --out <dir> [--dark | --light]
# Writes <dir>/<WxH>[-dark]-<screen>.png and prints one AUDIT line per screen (JSON):
#   small = buttons / inputs under 24 px on screen · tiny = text under 10 px · clip = a label's text wider than its box
#   (set 212: a label with meta trim_ok ends in "…" on purpose — bench names, full name on the card — and is not counted)
#   (no wrap) · off = a visible control outside the window (inside a scroll box it is fine).
extends SceneTree

const RR := preload("res://scripts/runrunes.gd")

var out := "."
var tag := ""
var app: Control

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--out")
	if i >= 0 and i + 1 < args.size():
		out = args[i + 1]
	DirAccess.make_dir_recursive_absolute(out)
	var dark := args.has("--dark")
	await process_frame
	var ws := root.get_visible_rect().size
	var light := args.has("--light") # set 212: a dark-mode PC still shoots the light theme
	tag = "%dx%d%s" % [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y, "-dark" if dark else "-light" if light else ""]
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	if dark:
		app.set_meta("force_dark", true)
	elif light:
		app.set_meta("force_light", true)
	root.add_child(app)
	app.zoom_s = 0.0 # set 205: states are shot still; the camera move gets its own frozen shots below
	await _frames()
	# name screen
	app.name_scr.open("")
	await _shot("name")
	app.name_scr.input.text = "   "
	app.name_scr._submit()
	await _shot("name-err")
	# new run → prep (7b) in its states
	app.name_scr.visible = false
	app.player_name = "ทดสอบ"
	app.save_file = "user://shots-save.json"
	app.log_file = "user://shots-runlog.json"
	app.replays_file = "user://shots-replays.json"
	app.history_file = "user://shots-history.json"
	app.runcodes_file = "user://shots-runcodes.json"
	app.prefs_file = "user://shots-prefs.json"
	if args.has("--late"): # set 325 step 8: only the late-team battle shots (fast re-shoot)
		await _late_battle()
		_cleanup()
		print("SHOTS: done ", tag, " viewport ", ws)
		quit()
		return
	app.start_new_run(4242)
	await _shot("prep")
	app.do_buy(0, null)
	app.do_buy(1, null)
	await _shot("prep-bought")
	app.say_err("เงินไม่พอ (ต้องใช้ 5)")
	await _shot("prep-msg-err")
	app.prep.hide_msg()
	# late-game: full board + bench, perm bonus, a rune worn, locked card
	var ids: Array = []
	for c in app.chars:
		ids.append(c["id"])
	var uid := 100.0
	var k := 3
	for row in 3:
		for lane in 2:
			app.P["board"][row][lane] = {"uid": uid, "id": ids[k * 7 % ids.size()], "level": float(1 + (k % 3)), "perm": {"hp": 12.0} if k % 2 == 0 else {}, "paid": 3.0}
			uid += 1.0
			k += 1
	for bi in 5:
		app.P["bench"][bi] = {"uid": uid, "id": ids[k * 5 % ids.size()], "level": 1.0, "perm": {}, "paid": 3.0}
		uid += 1.0
		k += 1
	app.P["uid"] = uid
	app.P["round"] = 12.0
	app.P["gold"] = 31.0
	app.P["wins"] = 7.0
	app.P["shop"][3]["locked"] = true
	app.P["rn"]["bag"]["T1"] = 1.0
	app.render()
	await _shot("prep-late")
	# set 327: max-label cards for the owner (WY-6 + PL-7, every state on)
	app.P["gold"] = 3.0
	app.P["shop"][1] = {"id": "WY-6", "locked": false}
	app.P["shop"][2] = {"id": "PL-7", "locked": true}
	app.render()
	await process_frame
	var cards: Array = app.prep.find_children("ShopCard", "", true, false)
	var vw := {"WY-6": {"hp": 100.0, "atk": 2.0, "multi": 2.0, "armor": 5.0}, "PL-7": {"hp": 100.0, "atk": 10.0, "multi": 2.0, "burn": 2.0}}
	for cn in cards:
		if not cn.visible: continue
		var idt := str(cn.get_node("Card/Name").text)
		for id in vw:
			if idt == str(app.cm[id]["name"]):
				cn.fill(app.cm[id], vw[id], true, id == "PL-7", id == "PL-7")
	await _shot("s327-maxcards")
	# set 328 round 5 (H4): owner = name bottom-left + price bottom-right (A1) · top bar gone, picture taller (B1) · shop only (C1)
	for cn in cards:
		if not cn.visible: continue
		var cd: Control = cn.get_node("Card")
		for nn in ["UpStar", "Owned", "Badge2", "Badge", "Pills"]:
			cd.get_node(nn).visible = false
		var fr: Control = cd.get_node("Frame")
		var img: Image = fr.texture.get_image()
		img.rotate_180() # name band to the bottom; cut corners stay top-left + bottom-right
		fr.texture = ImageTexture.create_from_image(img)
		var nm: Label = cd.get_node("Name")
		nm.anchor_top = 1.0; nm.anchor_bottom = 1.0
		nm.offset_top = -17.0; nm.offset_bottom = -1.0
		nm.offset_left = 7.0; nm.offset_right = -24.0
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		nm.add_theme_font_size_override("font_size", 10)
		var coin: Control = cd.get_node("Coin")
		coin.anchor_top = 1.0; coin.anchor_bottom = 1.0
		coin.offset_top = -14.6; coin.offset_bottom = -3.4
		var pr: Label = cd.get_node("Price")
		pr.anchor_top = 1.0; pr.anchor_bottom = 1.0
		pr.offset_top = -17.0; pr.offset_bottom = -1.0
		pr.offset_left = -40.0; pr.offset_right = -18.5
		pr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var body: Control = cd.get_node("Body")
		var bi: Image = body.texture.get_image()
		if bi.is_compressed(): bi.decompress()
		var used := bi.get_used_rect() # painted body leaves the old name-band rows empty → crop them, stretch back
		var bw := bi.get_width(); var bh := bi.get_height()
		bi = bi.get_region(Rect2i(0, used.position.y, bw, bh - used.position.y))
		bi.resize(bw, bh)
		body.texture = ImageTexture.create_from_image(bi)
		var pic: Control = cd.get_node("Pic")
		pic.anchor_left = 0.0
		pic.offset_left = 4.96
		pic.offset_top = 8.0
		pic.offset_bottom = -22.0
		pic.queue_redraw()
	for row in 3:
		for lane in 2:
			var u: Variant = app.P["board"][row][lane]
			if u != null: print("S328U board ", row, " ", lane, " ", u["id"], " ", app.cm[u["id"]]["name"], " L", u["level"], " ", JSON.stringify(app.prep.card_vals(app.cm[u["id"]], int(u["level"]))))
	for bi in 5:
		var u: Variant = app.P["bench"][bi]
		if u != null: print("S328U bench ", bi, " ", u["id"], " ", app.cm[u["id"]]["name"], " L", u["level"], " ", JSON.stringify(app.prep.card_vals(app.cm[u["id"]], int(u["level"]))))
	for ck in app.prep.cells:
		var cc: Control = app.prep.cells[ck]
		var gr := cc.get_global_rect()
		print("S328C ", ck, " ", gr.position, " ", gr.size, " ", get_root().size)
	await process_frame
	# set 329 G2: GPT frame pieces (band at the bottom already, picture area transparent) replace the rotated H4 frame
	for cn in cards:
		if not cn.visible: continue
		var rk := str(cn.get("_rk"))
		var gi := Image.load_from_file(("res://data/ui_shop/%s/card_frame_%s.png" % [OS.get_environment("G2DIR") if OS.get_environment("G2DIR") != "" else "g2", rk]))
		if gi == null: gi = Image.load_from_file(ProjectSettings.globalize_path(("res://data/ui_shop/%s/card_frame_%s.png" % [OS.get_environment("G2DIR") if OS.get_environment("G2DIR") != "" else "g2", rk])))
		gi.generate_mipmaps()
		(cn.get_node("Card/Frame") as Control).set("texture", ImageTexture.create_from_image(gi))
		print("S329F ", rk)
	await process_frame
	await _shot("s329-g2")
	quit()
	return
	app.prep.modulate = Color(1,1,1,0)
	for c in app.get_children():
		if c is Control and c != app.prep and c.visible: c.modulate = Color(1,1,1,0)
	await _shot("prep-late-noui")
	quit()
	return
	app.prep._lock_all() # set 325 step 8: whole shop locked → the button reads ปลดล็อก
	await _shot("prep-locked")
	app.prep._lock_all()
	app.P["shop"][3]["locked"] = true
	app.render()
	app.prep.tapped({"at": "shop", "i": 2.0}, app.prep.cells["s_2"])
	await _frames()
	await _shot("card-shop")
	app.prep.tapped({"at": "board", "row": 1.0, "lane": 0.0}, app.prep.cells["b_1_0"])
	await _frames()
	await _shot("card-board")
	app.P["rn"]["bag"]["X5"] = 1.0 # 7f2: (+rune at match start) numbers on a front unit
	app.prep.tapped({"at": "board", "row": 0.0, "lane": 0.0}, app.prep.cells["b_0_0"])
	await _frames()
	await _shot("card-board-rune")
	app.P["rn"]["bag"].erase("X5")
	app.prep.card.visible = false
	app.prep.sel = null
	app.prep.hi_tribe = "เหล็กกล้า"
	app.render()
	await _shot("prep-highlight")
	app.prep.hi_tribe = null
	app.render()
	# set 207: owned shop card (yellowish) + star-up ribbon (2 Lv1 copies on the bench) + free reroll · then a drag (floor labels, one hover)
	var keep: Array = [app.P["bench"][1].duplicate(), app.P["shop"][4].duplicate(), app.P["shop"][2].duplicate()]
	app.P["bench"][1]["id"] = app.P["bench"][0]["id"]
	app.P["shop"][4] = {"id": app.P["bench"][0]["id"], "locked": false}
	app.P["shop"][2] = {"id": app.P["board"][0][0]["id"], "locked": false}
	app.P["rn"]["free"] = 2.0
	app.render()
	await _shot("prep-upstar")
	var dref := {"at": "board", "row": 0.0, "lane": 1.0}
	app.prep.drag_started(dref)
	app.prep.cells["b_1_1"]._can_drop_data(Vector2.ZERO, {"ref": dref})
	app.prep.cells["b_2_0"]._can_drop_data(Vector2.ZERO, {"ref": dref})
	await _shot("prep-drag")
	app.prep.drag_ended()
	app.P["bench"][1] = keep[0]
	app.P["shop"][4] = keep[1]
	app.P["shop"][2] = keep[2]
	app.P["rn"]["free"] = 0.0
	app.render()
	# 7e: ⋯ menu · symbols · glossary
	app.prep.show_menu(true)
	await _shot("prep-menu")
	app.prep.show_menu(false)
	# 7f2: credits screen (7f1 credits.gd, opened from the ⋯ menu) · closed + with the first licence text open
	app._on_menu("credits")
	await _frames()
	await _shot("credits")
	var cr: Node = app.get_child(app.get_child_count() - 1)
	for b in cr.find_children("*", "Button", true, false):
		if b != cr.get("close_btn"):
			(b as Button).pressed.emit()
			break
	await _frames()
	await _shot("credits-licence")
	cr.call("close")
	await _frames()
	for kind in ["legend", "gloss"]:
		app.popups.open(kind)
		await _frames()
		await _shot("pop-" + kind)
	for kind in ["runes", "tribes", "shop"]:
		app.popups.open(kind)
		await _frames()
		await _shot("pop-" + kind)
	app.popups.open("tribe", "เหล็กกล้า")
	await _frames()
	await _shot("pop-tribe")
	app.popups.open("rune", "T1")
	await _frames()
	await _shot("pop-rune")
	app.popups.close()
	app.P["bench"] = [null, null, null, null, null]
	app.P["board"] = [[null, null], [null, null], [null, null]]
	app.render()
	app.popups.open("tribes")
	await _frames()
	await _shot("pop-tribes-empty")
	app.popups.close()
	app.P["rn"]["bag"] = {}
	app.render()
	app.popups.open("runes")
	await _frames()
	await _shot("pop-runes-empty")
	app.popups.close()
	for kind in ["win", "boss", "sc"]:
		app.P["rn"]["offer"] = null
		RR.rn_make_offer(app.P, kind)
		app.render()
		await _shot("offer-" + kind)
	# flag rune (T8) in the offer → tribe picker
	app.P["rn"]["offer"] = {"kind": "win", "ids": ["T8", "T11", "T1"], "rr": 0.0}
	app.render()
	await _shot("offer-flag")
	app.offer.flag_pick = 0
	app.render()
	await _shot("offer-flagpick")
	# 7c: the fight on a fresh run · mid-match · finished (outcome card) · enemy + replays popups
	app.P["rn"]["offer"] = null
	app.start_new_run(4242)
	app.do_buy(0, null)
	app.do_buy(1, null)
	app.do_move({"at": "bench", "i": 0.0}, {"at": "board", "row": 0.0, "lane": 0.0})
	app.do_move({"at": "bench", "i": 1.0}, {"at": "board", "row": 1.0, "lane": 1.0})
	app.popups.open("diff")
	await _frames()
	await _shot("pop-diff")
	app.P["rn"]["bag"]["X9"] = 1.0 # 7e: rune ทำนาย → enemy mini board
	app.popups.open("diff")
	await _frames()
	await _shot("pop-diff-mini")
	app.P["rn"]["bag"].erase("X9")
	app.popups.close()
	app.set_speed(1, false)
	app._on_fight()
	await _frames()
	app.battle.view.advance(4000.0)
	await _frames()
	await _shot("battle-mid")
	# set 205: the arena camera move frozen near its start (overlays leaving) and halfway (enemy half coming in)
	for zk in [[0.2, "zoom-start"], [0.5, "zoom-mid"]]:
		if app.world.freeze(zk[0]):
			await _frames()
			await _shot(zk[1])
			app.world.thaw()
			await _frames()
	# 7d: live details of a tapped unit (yours → pane on the right · enemy → pane on the left)
	for v in app.battle.view.units.values():
		if v["side"] == 0:
			app.battle._on_unit_tapped(v["uid"])
			break
	await _shot("battle-live-you")
	for v in app.battle.view.units.values():
		if v["side"] == 1:
			app.battle._on_unit_tapped(v["uid"])
			break
	await _shot("battle-live-foe")
	app.battle.unpick()
	app.battle.skip_now()
	await _frames()
	await _shot("battle-end")
	# 7d: match details, every tab + the battle log
	for tab in 4:
		app.popups.mx_state["tab"] = tab
		app.popups.open("mx")
		await _frames()
		await _shot("pop-mx-%d" % tab)
	app.popups.mx_state["log_open"] = true
	app.popups.refresh()
	await _frames()
	app.pop._scroll.scroll_vertical = 100000
	await _shot("pop-mx-log")
	app.popups.close()
	app._on_next()
	app.popups.open("replays")
	await _frames()
	await _shot("pop-replays")
	app.popups.close()
	# 7d: run end — a cleared run (extra matches offered) with a full late-game team · the run code box · a lost run
	if app.P["rn"].get("offer") is Dictionary:
		app._on_offer_skip()
	var u2 := 300.0
	var k2 := 5
	for row in 3:
		for lane in 2:
			if row == 2 and lane == 1:
				continue
			app.P["board"][row][lane] = {"uid": u2, "id": ids[k2 * 7 % ids.size()], "level": float(1 + (k2 % 3)), "perm": {"atk": 4.0, "hpPct": 20.0} if k2 % 2 == 0 else {}, "paid": 3.0}
			u2 += 1.0
			k2 += 1
	app.P["uid"] = u2
	app.P["wins"] = R_wins()
	app.P["round"] = 14.0
	app.P["hearts"] = 2.0
	app.P["over"] = true
	app.stats["matches"] = 14.0
	app.stats["w"] = 10.0
	app.stats["l"] = 3.0
	app.stats["d"] = 1.0
	app.stats["best"] = 5.0
	app.stats["timeMs"] = 14.0 * 21500.0
	app.stats["dmg"] = {ids[3]: 18234.0, ids[9]: 9120.0, ids[14]: 4410.0}
	var SVs = load("res://scripts/save.gd")
	var hl := []
	for hi in 3:
		hl = SVs.push_history(hl, SVs.history_entry(app.P, app.stats, 1.7626e12 + hi * 8.64e7))
	SVs.store_text(app.history_file, SVs.js_json(hl))
	app.screen = "runEnd"
	app.render()
	await _shot("runend-won")
	app.run_end.show_details(true) # set 325 step 8: the details sheet (EndMore) · top and scrolled down
	await _frames()
	await _shot("runend-won-details")
	app.run_end.get_node("Scroll").scroll_vertical = 100000
	await _shot("runend-won-bottom")
	app.run_end.get_node("Scroll").scroll_vertical = 0
	app.run_end.show_details(false)
	app.clip_ok = false
	app.copy_run_code()
	await _frames()
	await _shot("pop-runcode")
	app.popups.close()
	app.P["wins"] = 4.0
	app.P["hearts"] = 0.0
	app.P["board"] = [[null, null], [null, null], [null, null]]
	app.render()
	await _shot("runend-lost")
	# 7e: offline Log (the runs left above are archived) · resume screen from a saved mid-round run
	app.start_new_run(4243)
	app.do_buy(0, null)
	app.screen = "prep"
	app.render()
	app.clip_ok = false
	app._on_menu("log")
	await _frames()
	await _shot("pop-log")
	app.copy_all_codes()
	await _frames()
	await _shot("pop-log-box")
	app.popups.close()
	await _move_check()
	app.boot()
	await _shot("resume")
	app.P["over"] = false
	await _late_battle()
	_cleanup()
	print("SHOTS: done ", tag, " viewport ", ws)
	quit()

func _cleanup() -> void:
	for f in ["shots-save.json", "shots-runlog.json", "shots-replays.json", "shots-history.json", "shots-runlog_prev.json", "shots-replays_prev.json", "shots-runcodes.json", "shots-prefs.json"]:
		if FileAccess.file_exists("user://" + f):
			DirAccess.remove_absolute("user://" + f)

# set 325 step 8: a late round with a full armour (HL) + burn (PL) team, so the team boards and unit chips show numbers
# (armour on the bars, burn on the foes) · live details of a tapped unit on both sides
func _late_battle() -> void:
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var team := [["HL-3", 3.0], ["HL-2", 3.0], ["HL-6", 2.0], ["PL-6", 3.0], ["PL-4", 2.0], ["PL-8", 2.0]]
	var uid := 500.0
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": uid, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
		uid += 1.0
	app.P["uid"] = uid
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.screen = "prep"
	app.render()
	await _frames()
	app.set_speed(1, false)
	app._on_fight()
	await _frames()
	app.battle.view.advance(6000.0)
	await _frames()
	await _shot("late-battle")
	for v in app.battle.view.units.values():
		if v["side"] == 0 and float(v.get("armor", 0.0)) > 0.0:
			app.battle._on_unit_tapped(v["uid"])
			break
	await _shot("late-live-you")
	for v in app.battle.view.units.values():
		if v["side"] == 1:
			app.battle._on_unit_tapped(v["uid"])
			break
	await _shot("late-live-foe")
	app.battle.unpick()
	app.battle.skip_now()
	await _frames()

# set 205: the real timed camera move both ways (prep → battle → prep) · prints MOVE CHECK: PASS / FAIL <why>
func _move_check() -> void:
	app.zoom_s = 0.6
	var bad := ""
	app._on_fight()
	if app.screen == "prep":
		app._on_fight() # an empty board asks once
	await create_timer(0.2).timeout
	if not (app.world.moving and app.world.blocker.visible and app.prep.visible and not app.battle.view.playing):
		bad = "mid-move (out): world must move, block taps, keep prep on screen and hold the fight"
	await create_timer(0.8).timeout
	if bad == "" and (app.world.moving or app.prep.visible or not app.battle.visible or app.battle.field.modulate.a != 1.0 or not app.battle.view.playing and not app.battle.view.is_ended):
		bad = "after the move out: battle on screen and playing, prep gone"
	app.battle.skip_now()
	await _frames()
	app._on_next()
	await create_timer(0.2).timeout
	if bad == "" and not (app.world.moving and app.battle.visible and app.prep.visible):
		bad = "mid-move (back): both screens on, world moving"
	await create_timer(0.8).timeout
	if bad == "" and (app.world.moving or app.world.visible or app.battle.visible or not app.prep.visible or app.prep.field.modulate.a != 1.0 or app.screen != "prep"):
		bad = "after the move back: prep on screen, battle gone, world idle"
	print("MOVE CHECK: ", "PASS" if bad == "" else "FAIL " + bad)
	app.zoom_s = 0.0

func R_wins() -> float:
	return float(load("res://scripts/rules.gd").RULES()["shop"]["winsToFinish"])

func _frames() -> void:
	for k in 4:
		await process_frame
	await RenderingServer.frame_post_draw

func _shot(nm: String) -> void:
	await _frames()
	var img := root.get_texture().get_image()
	img.save_png(out.path_join("%s-%s.png" % [tag, nm]))
	print("AUDIT ", tag, " ", nm, " ", JSON.stringify(_audit()))

func _audit() -> Dictionary:
	var o := {"small": [], "tiny": [], "clip": [], "off": []}
	var win := root.get_visible_rect()
	var scale: float = root.get_final_transform().get_scale().y
	# portrait: the rotate notice covers everything, so only it counts
	_walk(app.rotate_box if app.rotate_box.visible else app, o, win, scale, false)
	return o

func _walk(n: Node, o: Dictionary, win: Rect2, scale: float, in_scroll: bool) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is Control:
		var c := n as Control
		var r := c.get_global_rect()
		var nm := "%s:%s" % [c.get_class(), c.name]
		if (c is BaseButton or c is LineEdit) and (r.size.x * scale < 24.0 or r.size.y * scale < 24.0):
			o["small"].append("%s %dx%d" % [nm, r.size.x * scale, r.size.y * scale])
		if c is Label and (c as Label).text.strip_edges() != "":
			var l := c as Label
			var fs: int = l.get_theme_font_size("font_size")
			if fs * scale < 10.0:
				o["tiny"].append("%s %.1fpx" % [l.text.left(12), fs * scale])
			if l.autowrap_mode == TextServer.AUTOWRAP_OFF and not l.has_meta("trim_ok") and l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x + 1.0:
				o["clip"].append(l.text.left(12))
		if not in_scroll and r.size.x >= 1.0 and (r.end.x > win.end.x + 1.0 or r.end.y > win.end.y + 1.0 or r.position.x < -1.0 or r.position.y < -1.0):
			o["off"].append(nm)
		if c is ScrollContainer:
			in_scroll = true
	for ch in n.get_children():
		_walk(ch, o, win, scale, in_scroll)


# set 328: mean colour of the middle of a texture (flat stand-in for painted pieces)
func _avg(t: Texture2D) -> Color:
	if t == null: return Color(0.2, 0.2, 0.25)
	var im := t.get_image()
	if im.is_compressed(): im.decompress()
	var w := im.get_width(); var h := im.get_height()
	var r := 0.0; var g := 0.0; var b := 0.0; var n := 0.0
	for y in range(int(h * 0.3), int(h * 0.7)):
		for x in range(int(w * 0.3), int(w * 0.7)):
			var c := im.get_pixel(x, y)
			if c.a < 0.5: continue
			r += c.r; g += c.g; b += c.b; n += 1.0
	return Color(r / n, g / n, b / n) if n > 0.0 else Color(0.2, 0.2, 0.25)
