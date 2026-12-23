# set 347 r2 (10 Dec, chat 2): r1 shot + the 3 HUD status icons swapped for GPT icons from <icon dir> (rune/enemy/legend.png, 2x textures with the T2 outline baked in; owner E1 F1 G1).
# Textures load from an absolute path (Image.load_from_file, no import), LINEAR + mipmaps, icon colour white (no ink tint), icon_max_width = texture width / 3.75.
# Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347r2_shot.gd -- <out dir> <icon dir> <tag>
# r1 header: fresh base shot of the shop screen for the system-menu PIL mocks (outside only).
# Rest state after a new run (seed 4242), pointer away, the floating "⋯" MenuBtn hidden (owner B1: it goes away).
# Prints the screen rects the mock places by (S347_RECT name x y w h, screen px).
# Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347_shot.gd -- <out dir>
extends SceneTree

var out := ""
var app: Node

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _rect(n: String, c: Control) -> void:
	if c == null:
		print("S347_RECT %s missing" % n)
		return
	var ft := root.get_final_transform()
	var r := c.get_global_rect()
	var p := ft * r.position
	var e := ft * r.end
	print("S347_RECT %s %.1f %.1f %.1f %.1f vis=%s" % [n, p.x, p.y, e.x - p.x, e.y - p.y, c.is_visible_in_tree()])

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s347-%s.json" % k)
	app.start_new_run(4242)
	await _wait(1.5)
	var ctl: Node = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	app.prep.btn_menu.visible = false
	for pr in [[app.prep.btn_runes, "rune"], [app.prep.btn_diff, "enemy"], [app.prep.btn_legend, "legend"]]:
		var img := Image.load_from_file("%s/%s.png" % [args[1], pr[1]])
		img.generate_mipmaps()
		var bb: Button = pr[0]
		bb.icon = ImageTexture.create_from_image(img)
		bb.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bb.add_theme_constant_override("icon_max_width", roundi(img.get_width() / 3.75))
		for k in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_disabled_color"]:
			bb.add_theme_color_override(k, Color(1, 1, 1))
	await _wait(0.8)
	print("S347_SIZE root=%s final=%s" % [root.size, root.get_final_transform()])
	for n in ["ShopPlate", "Reroll", "Lock", "Fight", "HudButtons", "RuneBtn", "DiffBtn", "LegendBtn", "MenuBtn"]:
		_rect(n, app.prep.find_child(n, true, false) as Control)
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/s347r2_base_%s.png" % [out, args[2]])
	print("S347_DONE")
	quit()
