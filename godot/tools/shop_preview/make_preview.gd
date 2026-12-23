# Set 339g (owner A1 B1 B2 B3, 4 Dec) · set 339i (owner A1 B1): editor preview of the shop screen. Runs the REAL game once in an
# r13-like prep state (shop = Steerhino 3 · Volcanmole 5 · Owleaper 7 · Ducool 10 · Ultistaga 15, gold 3, Lv.12, full board +
# bench, tribe column = 3 tribes reached gold / silver / bronze + 3 not reached) and saves, into this folder:
#   bg.png       = the arena + board units with every 2D shop part hidden (shown behind prep_layout.tscn in the editor)
#   layout.res  = the WHOLE runtime layout (339i A1): a fresh copy of prep_layout.tscn is compared with the running one —
#                  "ops"  = every stored property the game code changed [node path, property, value] (texts, sizes, offsets,
#                           icons, styles, visible …: odds row, gold, รอบหน้า +25, tribe strip size …)
#                  "adds" = every node the game code made [parent path, child index, PackedScene] (shop cards, bench units,
#                           tribe rows + divider, odds icons, UnitChips under the board units …)
#                  "hide" = scene nodes the game removed
# scripts/ui/editor_preview.gd (node EditorPreview in prep_layout.tscn) puts them on in the editor only and takes them off
# before every save. Never exported (tools/ is excluded). From the repo root, re-run after any look change:
#   <godot console exe> --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1708x960 \
#     -s res://tools/shop_preview/make_preview.gd
extends SceneTree

const OUT := "res://tools/shop_preview/"
const LAYOUT := "res://scenes/prep_layout.tscn"
const SHOP_IDS := ["HL-1", "PL-3", "SF-5", "WY-7", "PT-8"] # r13 shop row (hub names Steerhino … Ultistaga)
const SKIP_PROPS := ["script", "unique_name_in_owner"]

var app: Control

func _initialize() -> void:
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	app.set_meta("force_dark", true) # set 339i: the theme the owner's PC shows (white HUD icons, r13)
	root.add_child(app)
	app.zoom_s = 0.0
	app.player_name = "ทดสอบ"
	app.save_file = "user://preview-save.json"
	app.log_file = "user://preview-runlog.json"
	app.replays_file = "user://preview-replays.json"
	app.history_file = "user://preview-history.json"
	app.runcodes_file = "user://preview-runcodes.json"; app.set("forms_file", "user://preview-forms.json")
	app.prefs_file = "user://preview-prefs.json"
	await _frames()
	app.name_scr.visible = false
	app.start_new_run(4242)
	var ids: Array = []
	for c in app.chars:
		ids.append(c["id"])
	var board := _pick_board(ids)
	var uid := 100.0
	var k := 0
	for row in 3:
		for lane in 2:
			app.P["board"][row][lane] = {"uid": uid, "id": board[k], "level": float(1 + (k % 3)), "perm": {}, "paid": 3.0}
			uid += 1.0
			k += 1
	var bi := 0
	var j := 3
	while bi < 5:
		var id: Variant = ids[j % ids.size()]
		j += 7
		if board.has(id):
			continue
		app.P["bench"][bi] = {"uid": uid, "id": id, "level": 1.0, "perm": {}, "paid": 3.0}
		uid += 1.0
		bi += 1
	for si in SHOP_IDS.size():
		if not app.cm.has(SHOP_IDS[si]):
			push_error("preview: shop id missing " + SHOP_IDS[si])
		app.P["shop"][si] = {"id": SHOP_IDS[si], "locked": false}
	app.P["uid"] = uid
	app.P["round"] = 12.0
	app.P["gold"] = 3.0
	app.P["wins"] = 7.0
	app.render()
	await _frames()
	var pr: Control = app.prep
	_r13_tribes(pr)
	await _frames()
	var lay: Control = pr._lay
	var fresh := (load(LAYOUT) as PackedScene).instantiate() as Control
	var ops: Array = []
	var adds: Array = []
	var hide: Array = []
	_walk(lay, lay, fresh, ops, adds)
	_missing(fresh, fresh, lay, hide)
	fresh.free()
	var res := Resource.new()
	res.set_meta("ops", ops)
	res.set_meta("adds", adds)
	res.set_meta("hide", hide)
	var d := DirAccess.open(OUT)
	for f in d.get_files(): # the 339g per-box files are replaced by layout.res
		if f.ends_with(".tscn") and (f.begins_with("shop_") or f.begins_with("bench_") or f.begins_with("tribe_")):
			d.remove(f)
	var err := ResourceSaver.save(res, OUT + "layout.res", ResourceSaver.FLAG_COMPRESS)
	# background: hide every 2D part of the prep screen, keep the 3D arena + board units
	lay.visible = false
	pr.card.visible = false
	await _frames()
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT + "bg.png"))
	var tl := PackedStringArray()
	for c in pr.tribe_chips.get_children():
		tl.append(str(c.name))
	print("PREVIEW: bg ", img.get_size(), " · ", ops.size(), " changed properties · ", adds.size(), " made nodes · ",
		hide.size(), " removed ", hide, " · save ", err, " · tribes ", tl, " · board ", board)
	quit()

func _frames() -> void:
	for i in 8:
		await process_frame

# board = the late-team pick of tests/shots.gd "prep-late" (varied units for the stat chips). A real 6-unit board cannot reach
# 6 / 4 / 2 in three tribes (one tribe per unit), so the tribe column gets the r13 counts directly (_r13_tribes).
func _pick_board(ids: Array) -> Array:
	var out: Array = []
	for k in range(3, 9):
		out.append(ids[k * 7 % ids.size()])
	return out

# r13 tribe column: steel 6 (gold) · fiend 4 (silver) · spirit 2 (bronze) · divider · fire / bolt / wind 1 (not reached)
func _r13_tribes(pr: Control) -> void:
	var counts := {"เหล็กกล้า": 6.0, "อสูร": 4.0, "ภูติ": 2.0, "เพลิงเผา": 1.0, "สายฟ้า": 1.0, "วายุ": 1.0}
	var steps := {"เหล็กกล้า": 6.0, "อสูร": 4.0, "ภูติ": 2.0, "เพลิงเผา": 0.0, "สายฟ้า": 0.0, "วายุ": 0.0}
	pr._fill_tribe_row(counts, steps, counts.keys())

static func _rel(top: Node, n: Node) -> String:
	return str(top.get_path_to(n))

# runtime tree vs a fresh copy of the scene: changed stored properties → ops, nodes the code made → adds (packed whole)
func _walk(n: Node, top: Node, fresh: Node, ops: Array, adds: Array) -> void:
	var path := _rel(top, n)
	var f := fresh.get_node_or_null(path)
	if f == null or f.get_class() != n.get_class():
		var c := n.duplicate(7) as Node # no USE_INSTANTIATION: keep children the game code added
		c.scene_file_path = ""
		_own(c, c)
		var ps := PackedScene.new()
		if ps.pack(c) == OK:
			adds.append([_rel(top, n.get_parent()), n.get_index(), ps])
		c.free()
		return
	if n != top: # the root's offsets are the phone safe area — not a layout part
		for p in n.get_property_list():
			var nm: String = p["name"]
			if not (int(p["usage"]) & PROPERTY_USAGE_STORAGE) or nm in SKIP_PROPS or nm.begins_with("metadata/"):
				continue
			var a: Variant = n.get(nm)
			if not _same(a, f.get(nm)):
				ops.append([path, nm, a])
	for ch in n.get_children():
		_walk(ch, top, fresh, ops, adds)

func _missing(f: Node, ftop: Node, lay: Node, hide: Array) -> void:
	for ch in f.get_children():
		var path := _rel(ftop, ch)
		if ch.name == "EditorPreview": # frees itself in the game — not a removed part
			continue
		if lay.get_node_or_null(path) == null:
			hide.append(path)
		else:
			_missing(ch, ftop, lay, hide)

static func _same(a: Variant, b: Variant) -> bool:
	if typeof(a) != typeof(b):
		return false
	if typeof(a) == TYPE_FLOAT:
		return is_equal_approx(a, b)
	if typeof(a) in [TYPE_VECTOR2, TYPE_COLOR, TYPE_RECT2]:
		return a.is_equal_approx(b)
	return a == b

func _own(n: Node, top: Node) -> void:
	for ch in n.get_children():
		ch.scene_file_path = ""
		ch.owner = top
		_own(ch, top)
