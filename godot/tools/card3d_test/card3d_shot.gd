# Set 339t: shots of the 3D card test scene (pointer forced, since a script cannot move the mouse). From the repo root:
#   <godot console exe> --rendering-driver opengl3 --audio-driver Dummy --path godot --resolution 1600x900 \
#     -s res://tools/card3d_test/card3d_shot.gd -- <out dir>
# Writes <out>/card3d_<n>_<spot>.png for each sample card: rest · pointer top-left · pointer bottom-right · centre,
# then card3d_move_0..3.png (sample 0 hovered, frames apart) to see the live background move.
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
	# rest check (round 4): rigged fire card at rest vs the painted original — should look the same
	sc.at = 0
	sc._show()
	for c3 in sc.cards:
		c3.force_point = Vector2(-5, -5)
	await create_timer(2.0).timeout # hover fade + the last bits' life (frame counts run faster than real time here)
	root.get_texture().get_image().save_png("%s/card3d_rest_rig.png" % out)
	for c3 in sc.cards:
		c3.set_original(true) # the plain painted card: body back on the card, no window, no rig
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("%s/card3d_rest_orig.png" % out)
	for c3 in sc.cards:
		c3.set_original(false)
	# motion check: sample 0 hovered at the centre, 4 frames ~0.4 s apart
	sc.at = 0
	sc._show()
	for c3 in sc.cards:
		c3.force_point = Vector2(50, 46)
	for f in 6:
		for i in 12:
			await process_frame
		root.get_texture().get_image().save_png("%s/card3d_move_%d.png" % [out, f])
	print("CARD3D SHOTS OK ", sc.samples.size())
	quit()
