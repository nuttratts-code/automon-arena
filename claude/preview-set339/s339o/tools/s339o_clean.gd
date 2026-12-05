extends SceneTree
# set 339o r4: s339o_shop_one with the round/wins/hearts row hidden -> out/s339o/clean_<w>.png (background for PIL samples)
func _init() -> void:
	var s: Control = load("res://scenes/s339o_shop_one.tscn").instantiate()
	s.get_node("p6_info_fight/Layout/Tray/Info/Row").visible = false
	root.add_child(s)
	for i in 4: await process_frame
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s339o/clean_%d.png" % root.size.x))
	quit()
