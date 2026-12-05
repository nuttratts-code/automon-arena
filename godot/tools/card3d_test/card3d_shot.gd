# Set 339t: shots of the 3D card test scene (pointer forced, since a script cannot move the mouse). From the repo root:
#   <godot console exe> --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1600x900 \
#     -s res://tools/card3d_test/card3d_shot.gd -- <out dir>
# Writes <out>/card3d_<n>_<spot>.png for each sample card: rest · pointer top-left · pointer bottom-right.
extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://card3d"
	DirAccess.make_dir_recursive_absolute(out)
	var sc: Control = load("res://tools/card3d_test/card3d_test.tscn").instantiate()
	root.add_child(sc)
	for i in 8:
		await process_frame
	var spots := {"rest": Vector2(-5, -5), "tl": Vector2(15, 14), "br": Vector2(88, 80), "mid": Vector2(50, 46)}
	for n in sc.samples.size():
		sc.at = n
		sc._show()
		for k in spots:
			for c3 in sc.cards:
				c3.force_point = spots[k]
			for i in 40:
				await process_frame
			var img := root.get_texture().get_image()
			img.save_png("%s/card3d_%d_%s.png" % [out, n, k])
	print("CARD3D SHOTS OK ", sc.samples.size())
	quit()
