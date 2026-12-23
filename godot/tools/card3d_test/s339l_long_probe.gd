# s339l r2 (owner C1): long numbers on V3 chips — PL-7 shows hp 999 / 1.2K / 12K (arg 3 = 0/1/2) · atk 999 · x10 · burn 99
# (display only, prep.gd long_test) on a shop card, a bench card and the board; same rect json as s342zm_probe + card rects.
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s339l_long_probe.gd -- <out dir> <tag> <hp idx>
extends SceneTree
const SC := preload("res://scripts/ui/shop_card.gd")
const PREP := preload("res://scripts/ui/prep.gd")
var out := ""
var tag := ""
var app: Node

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	tag = a[1]
	PREP.long_test = int(a[2])
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339l-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var b0 := {"at": "board", "row": 1.0, "lane": 0.0}
	var sh: Array = app.P["shop"]
	for i in 3:
		if sh[i] is Dictionary:
			sh[i]["id"] = "PL-7"
	app.P["gold"] = 99
	app.do_buy(0, b0)
	app.do_buy(1, {"at": "bench", "i": 0.0})
	app.prep.render()
	app.prep.shop3d.force_at = Vector2(4, 4) # pointer off every card → the still cards show once the deal 3D cards ease back
	await create_timer(4.0).timeout
	await _shot("a_4chips")
	print("S339L long done")
	quit()

func _rect(chip: Control) -> Array:
	var m: Transform2D = SC.px_xform(chip)
	return [m.origin.x, m.origin.y, chip.size.x * m.x.x, chip.size.y * m.y.y]

func _rows(box: Node) -> Dictionary:
	var rows := {}
	for h in box.get_children():
		if h is Node2D and h.has_meta("ri") and (h as Node2D).get_child_count() > 0:
			var ri := str(int(h.get_meta("ri")))
			if not rows.has(ri):
				rows[ri] = []
			rows[ri].append(_rect(h.get_child(0) as Control))
	return rows

func _shot(name: String) -> void:
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png("%s/%s_%s.png" % [out, tag, name])
	var groups := []
	for row in app.prep.unit_chips.get_children():
		var r := row as Control
		if not r.is_visible_in_tree():
			continue
		if r.has_meta("stars"):
			var m: Transform2D = SC.px_xform(r)
			groups.append({"kind": "stars", "name": String(r.name), "rect": [m.origin.x, m.origin.y, r.size.x * m.x.x, r.size.y * m.y.y]})
		else:
			groups.append({"kind": "board", "name": String(r.name), "rows": _rows(r)})
	for n in root.find_children("*", "Control", true, false):
		var s: Script = n.get_script()
		if s == null or not s.resource_path.ends_with("scripts/ui/shop_card.gd"):
			continue
		var box := n.get_node_or_null("Card/Chips") as Control
		if box == null or not box.is_visible_in_tree() or box.get_child_count() == 0:
			continue
		if n.get_viewport() == root:
			groups.append({"kind": "card", "name": str(n.get_path()), "rows": _rows(box), "shown": (n as Control).modulate.a, "card": _rect(n.get_node("Card") as Control)})
	var k3 := 0
	for c3 in root.get_tree().get_nodes_in_group(&"card3d"): # 3D cards in the tree: their flat (vp_lo) picture + chip rects in its texels
		if not (c3 is Control) or not (c3 as Control).is_visible_in_tree() or c3.get("card_lo") == null:
			continue
		var lo := c3.get("card_lo") as Control
		var box3 := lo.get_node_or_null("Card/Chips") as Control
		if box3 == null or box3.get_child_count() == 0:
			continue
		var fn := "%s_%s_c3_%d.png" % [tag, name, k3]
		(c3.get("vp_lo") as SubViewport).get_texture().get_image().save_png("%s/%s" % [out, fn])
		# where the flat picture lands on screen: texel 0 in screen px + screen px per texel (1.0 + whole px = sharp)
		var c3c := c3 as Control
		var cm: Dictionary = (c3.get_script() as Script).get_script_constant_map()
		var plane: Vector2 = c3c.size + Vector2(cm["PAD"], cm["PAD"]) * 2.0
		var shown: Vector2 = plane * (1.0 + float(cm["MARGIN"]) * 2.0)
		var vx: Transform2D = SC.px_xform(c3.get("view") as Control)
		var pl: Vector2i = (c3.get("vp_lo") as SubViewport).size
		var t0: Vector2 = vx * ((shown - plane) * 0.5)
		var per := Vector2(vx.x.x * plane.x / float(pl.x), vx.y.y * plane.y / float(pl.y))
		groups.append({"kind": "card_lo", "name": str(c3.get_path()), "rows": _rows(box3), "card": _rect(lo.get_node("Card") as Control), "img": fn, "tex0": [t0.x, t0.y], "px_per_texel": [per.x, per.y], "tilt_mix": c3.get("vp_mult")})
		k3 += 1
	var f := FileAccess.open("%s/%s_%s.json" % [out, tag, name], FileAccess.WRITE)
	f.store_string(JSON.stringify({"size": [img.get_width(), img.get_height()], "groups": groups}))
	f.close()
	print("S339L shot %s %dx%d groups=%d" % [name, img.get_width(), img.get_height(), groups.size()])
