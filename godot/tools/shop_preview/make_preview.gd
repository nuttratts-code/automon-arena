# Set 339g (owner A1 B1 B2 B3, 4 Dec): editor preview of the shop screen. Runs the REAL game once in the late-team prep
# state (same as tests/shots.gd "prep-late": full board + bench, seed 4242) and saves, into this folder:
#   bg.png          = the arena + board units with every 2D shop part hidden (shown behind prep_layout.tscn in the editor)
#   shop_N.tscn     = each filled shop cell (card, picture, name, price, chips) packed as it looks in the game
#   bench_N.tscn    = each filled bench cell (socket + hub picture + stars)
#   tribe_N.tscn    = each tribe column row (closed look: emblems only)
# scripts/ui/editor_preview.gd (node EditorPreview in prep_layout.tscn) puts them into the layout — editor only.
# Never exported (tools/ is excluded). From the repo root, re-run after a look change to the cards / units:
#   <godot console exe> --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1708x960 \
#     -s res://tools/shop_preview/make_preview.gd
extends SceneTree

const OUT := "res://tools/shop_preview/"

var app: Control

func _initialize() -> void:
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	app.set_meta("force_light", true)
	root.add_child(app)
	app.zoom_s = 0.0
	app.player_name = "ทดสอบ"
	app.save_file = "user://preview-save.json"
	app.log_file = "user://preview-runlog.json"
	app.replays_file = "user://preview-replays.json"
	app.history_file = "user://preview-history.json"
	app.runcodes_file = "user://preview-runcodes.json"
	app.prefs_file = "user://preview-prefs.json"
	await _frames()
	app.name_scr.visible = false
	app.start_new_run(4242)
	var ids: Array = []
	for c in app.chars:
		ids.append(c["id"])
	var uid := 100.0
	var k := 3
	for row in 3:
		for lane in 2:
			app.P["board"][row][lane] = {"uid": uid, "id": ids[k * 7 % ids.size()], "level": float(1 + (k % 3)), "perm": {}, "paid": 3.0}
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
	app.render()
	await _frames()
	var pr: Control = app.prep
	var n := 0
	n += _pack_kids(pr.shop_row, "shop")
	n += _pack_kids(pr.bench_row, "bench")
	n += _pack_kids(pr.tribe_chips, "tribe")
	# background: hide every 2D part of the prep screen, keep the 3D arena + board units
	pr._lay.visible = false
	pr.card.visible = false
	await _frames()
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT + "bg.png"))
	print("PREVIEW: bg ", img.get_size(), " + ", n, " packed cells")
	quit()

func _frames() -> void:
	for i in 8:
		await process_frame

# pack every child of a container as its own scene (inline: sub-scene links dropped so the editor needs no game code)
func _pack_kids(box: Node, pre: String) -> int:
	var d := DirAccess.open(OUT)
	for f in d.get_files():
		if f.begins_with(pre + "_") and f.ends_with(".tscn"):
			d.remove(f)
	var i := 0
	for ch in box.get_children():
		var c := ch.duplicate(7) as Node # no USE_INSTANTIATION: keep children the game code added
		c.scene_file_path = ""
		_own(c, c)
		var ps := PackedScene.new()
		if ps.pack(c) == OK:
			ResourceSaver.save(ps, OUT + "%s_%d.tscn" % [pre, i])
			i += 1
		c.free()
	return i

func _own(n: Node, top: Node) -> void:
	for ch in n.get_children():
		ch.scene_file_path = ""
		ch.owner = top
		_own(ch, top)
