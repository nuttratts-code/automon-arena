# Set 323 (plan-set323 step 6, owner H1): dev tool, never exported (tools/* is in exclude_filter). Shoots the shop screen on a flat
# black background (no 3D arena) and writes the global pixel rects of every measured spot, so measure_ink.py can check that the
# text / icon ink sits centred between the visible frame lines (within 0.5 UI units).
# From the repo root:
#   <godot> --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1920x1061 -s res://tools/measure/flat_shot.gd -- --out <dir>
#   python -I godot/tools/measure/measure_ink.py <dir>
extends SceneTree

var out := "."
var app: Control
var _nodes: Array = []

# spot = [name, item node path (under Prep/Layout), frame node path or "" (= the item's parent frame rect)]
const SPOTS := [
	["gold", "Top/ChipGold/Value", "Top/ShopPlate"],
	["next", "Top/ChipGold/NextGold", "Top/ShopPlate"],
	["reroll-text", "Top/Reroll/Row/Name", "Top/Reroll/Frame"],
	["reroll-cost", "Top/Reroll/Row/RerollCost", "Top/Reroll/Frame"],
	["reroll-coin", "Top/Reroll/Row/Coin", "Top/Reroll/Frame"],
	["reroll-icon", "Top/Reroll/RerollIcon", "Top/Reroll/Frame"],
	["lock-text", "Top/Lock/LockText", "Top/Lock/Frame"],
	["lock-icon", "Top/Lock/LockIcon", "Top/Lock/Frame"],
	["odds-lv", "Top/ShopOdds/OddsRow/OddsLv", "Top/OddsTag"],
	["odds-pct", "Top/ShopOdds/OddsRow/Odds_mute/Pct", "Top/OddsTag"],
	["odds-gem", "Top/ShopOdds/OddsRow/Odds_mute/Gem", "Top/OddsTag"],
	["round", "Tray/Info/Row/HudTitle", "Tray/Info/Frame"],
	["wins", "Tray/Info/Row/ChipWins/Value", "Tray/Info/Frame"],
	["wins-icon", "Tray/Info/Row/ChipWins/Icon", "Tray/Info/Frame"],
	["hearts", "Tray/Info/Row/ChipHearts/Value", "Tray/Info/Frame"],
	["fight-title", "Tray/Fight/FightTitle", "Tray/Fight/Frame"],
	["fight-swords", "Tray/Fight/Swords", "Tray/Fight/Frame"],
]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--out")
	if i >= 0 and i + 1 < args.size():
		out = args[i + 1]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for k in 4:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "ทดสอบ"
	for f in ["save", "log", "replays", "history", "runcodes", "prefs"]:
		app.set(f + "_file", "user://measure-%s.json" % f)
	app.start_new_run(4242)
	var ids: Array = [] # a board with 3 tribes reached + some not (tribe rows on both sides of the divider), 3 cards left in the shop
	for c in app.chars:
		ids.append(c["id"])
	var uid := 100.0
	var kk := 3
	for row in 3:
		for lane in 2:
			app.P["board"][row][lane] = {"uid": uid, "id": ids[kk * 7 % ids.size()], "level": 1.0, "perm": {}, "paid": 3.0}
			uid += 1.0
			kk += 1
	app.P["uid"] = uid
	app.render()
	app.stage.visible = false
	app.world.visible = false
	app.bg.visible = true
	app.bg.color = Color.BLACK
	RenderingServer.set_default_clear_color(Color.BLACK)
	for k in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out.path_join("flat.png"))
	var lay: Control = app.prep.get_node("Layout")
	var scale: float = root.get_final_transform().get_scale().y
	var d := {"scale": scale, "spots": []}
	for sp in SPOTS:
		_spot(d, lay, sp[0], sp[1], sp[2])
	# tribe rows + the first shop card (code-made, so walk them)
	for row in app.prep.tribe_chips.get_children():
		if row.name.begins_with("R_"):
			_spot(d, row, "tribe-count " + str(row.name), "Row/Count", "Frame")
			_spot(d, row, "tribe-coin " + str(row.name), "Row/Coin", "Frame")
	var cell: Control = app.prep.cells["s_2"]
	var card := cell.get_node_or_null("ShopCard/Card")
	if card != null:
		_spot(d, card, "card-name", "Name", "Frame", true)
		_spot(d, card, "card-price", "Price", "Coin")
		var pills := card.get_node("Pills")
		for k in pills.get_child_count():
			_spot(d, pills.get_child(k), "pill-%d" % k, "Num", "Frame")
	# each spot again with its item hidden: with − without = exactly the item's ink (frame lines never count as ink)
	for k in d["spots"].size():
		var it: Control = _nodes[k]
		it.modulate.a = 0.0 # not visible = false: a hidden container child re-lays out its row
		for q in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out.path_join("spot_%02d.png" % k))
		it.modulate.a = 1.0
	var f := FileAccess.open(out.path_join("spots.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(d, " "))
	f.close()
	print("FLAT SHOT: ", out)
	for x in ["save", "log", "replays", "history", "runcodes", "prefs"]:
		if FileAccess.file_exists("user://measure-%s.json" % x):
			DirAccess.remove_absolute("user://measure-%s.json" % x)
	quit()

func _px(c: Control, scale: float, frame: bool) -> Array:
	var r := c.get_global_rect()
	if frame and c is NineFrame:
		var fr: Rect2 = (c as NineFrame).frame_rect()
		r = Rect2(c.get_global_transform() * fr.position, fr.size)
	return [r.position.x * scale, r.position.y * scale, r.size.x * scale, r.size.y * scale]

func _spot(d: Dictionary, base: Node, nm: String, item: String, frame: String, strip := false) -> void:
	var it := base.get_node_or_null(item) as Control
	var fr := base.get_node_or_null(frame) as Control
	if it == null or fr == null or not it.is_visible_in_tree():
		print("FLAT SHOT: skip ", nm)
		return
	var s: float = d["scale"]
	_nodes.append(it)
	d["spots"].append({"name": nm, "item": _px(it, s, false), "frame": _px(fr, s, true), "label": it is Label, "strip": strip,
		"text": (it as Label).text if it is Label else ""})
