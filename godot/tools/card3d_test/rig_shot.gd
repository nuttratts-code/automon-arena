# Set 339u: shots of any tribe card (arg 3 = tribe name, default สายฟ้า; from rig_shot.gd r14) (sample 0) — rest, rigged-vs-painted check, then hovered frames 0.1 s apart.
#   <godot console exe> --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1600x900 \
#     -s res://tools/card3d_test/rig_shot.gd -- <out dir> [freq] [rarity|-] [tribe]
extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://rig"
	DirAccess.make_dir_recursive_absolute(out)
	var sc: Control = load("res://tools/card3d_test/card3d_test.tscn").instantiate()
	root.add_child(sc)
	for i in 8:
		await process_frame
	if args.size() > 3:
		sc.tribe = args[3]
		sc._apply_tribe_vals()
		sc._samples()
	sc.at = 0
	if args.size() > 2 and args[2] != "-":
		sc.frame = args[2] # r14d: frame check
	sc._show()
	for c3 in sc.cards:
		c3.force_point = Vector2(-5, -5)
		if args.size() > 1 and args[1] != "-":
			c3.live_freq = float(args[1]) # r14b: frequency check
	await create_timer(0.5).timeout
	root.get_texture().get_image().save_png("%s/rig_rest_rig.png" % out)
	for c3 in sc.cards:
		c3.set_original(true)
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("%s/rig_rest_orig.png" % out)
	for c3 in sc.cards:
		c3.set_original(false)
		c3.force_point = Vector2(50, 46)
	for f in 40:
		await create_timer(0.1).timeout
		root.get_texture().get_image().save_png("%s/rig_move_%02d.png" % [out, f])
	# r13b: full tilt toward each corner (edge check, owner L1)
	var k := 0
	for fp in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0.5)]:
		for c3 in sc.cards:
			c3.force_point = c3.size * (fp * 0.9 + Vector2(0.05, 0.05))
		await create_timer(0.6).timeout
		root.get_texture().get_image().save_png("%s/rig_edge_%d.png" % [out, k])
		k += 1
	print("RIG SHOTS OK ", sc.info.text)
	quit()
