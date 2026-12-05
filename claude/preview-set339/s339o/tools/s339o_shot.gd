extends SceneTree
# set 339o: render scenes/s339o_shop_one.tscn (and the old assembled s333_shop_all for compare) -> out/s339o/*.png
func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s339o"))
	for f in ["s339o_shop_one"]:
		var s: Control = load("res://scenes/%s.tscn" % f).instantiate()
		root.add_child(s)
		for i in 4: await process_frame
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s339o/%s_%d.png" % [f, root.size.x]))
		s.queue_free()
		await process_frame
	quit()
