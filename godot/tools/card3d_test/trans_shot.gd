# Set 339u fiend n: shots of the rest → hover change, 0.04 s apart (arg: out dir, tribe). TEST ONLY.
extends SceneTree
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var sc: Control = load("res://tools/card3d_test/card3d_test.tscn").instantiate()
	root.add_child(sc)
	for i in 8:
		await process_frame
	sc.tribe = args[1] if args.size() > 1 else "อสูร"
	sc._apply_tribe_vals()
	sc._samples()
	sc.at = 0
	sc._show()
	for c3 in sc.cards:
		c3.force_point = Vector2(-5, -5)
	await create_timer(0.6).timeout
	root.get_texture().get_image().save_png("%s/t_00.png" % out)
	for c3 in sc.cards:
		c3.force_point = Vector2(50, 46)
	for f in range(1, 16):
		await create_timer(0.04).timeout
		root.get_texture().get_image().save_png("%s/t_%02d.png" % [out, f])
	print("TRANS OK")
	quit()
