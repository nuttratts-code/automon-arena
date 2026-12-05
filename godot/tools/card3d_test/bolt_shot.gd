# Set 339t r14: shots of the bolt card (sample 0) — rest, rigged-vs-painted check, then hovered frames 0.1 s apart.
#   <godot console exe> --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1600x900 \
#     -s res://tools/card3d_test/bolt_shot.gd -- <out dir>
extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://bolt"
	DirAccess.make_dir_recursive_absolute(out)
	var sc: Control = load("res://tools/card3d_test/card3d_test.tscn").instantiate()
	root.add_child(sc)
	for i in 8:
		await process_frame
	sc.at = 0
	if args.size() > 2:
		sc.frame = args[2] # r14d: frame check
	sc._show()
	for c3 in sc.cards:
		c3.force_point = Vector2(-5, -5)
		if args.size() > 1:
			c3.live_freq = float(args[1]) # r14b: frequency check
	await create_timer(0.5).timeout
	root.get_texture().get_image().save_png("%s/bolt_rest_rig.png" % out)
	for c3 in sc.cards:
		c3.set_original(true)
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("%s/bolt_rest_orig.png" % out)
	for c3 in sc.cards:
		c3.set_original(false)
		c3.force_point = Vector2(50, 46)
	for f in 40:
		await create_timer(0.1).timeout
		root.get_texture().get_image().save_png("%s/bolt_move_%02d.png" % [out, f])
	# r13b: full tilt toward each corner (edge check, owner L1)
	var k := 0
	for fp in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0.5)]:
		for c3 in sc.cards:
			c3.force_point = c3.size * (fp * 0.9 + Vector2(0.05, 0.05))
		await create_timer(0.6).timeout
		root.get_texture().get_image().save_png("%s/bolt_edge_%d.png" % [out, k])
		k += 1
	print("BOLT SHOTS OK ", sc.info.text)
	quit()
