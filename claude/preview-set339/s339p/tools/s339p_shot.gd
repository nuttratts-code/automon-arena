extends SceneTree
# set 339p: shots of the round box in s339o_shop_one -> out/s339p/<tag>.png
# tags: a (3/10, 2/5), b (7/10, 5/5), tipTH, tipEN (hover box forced), slosh (water tilted mid-slosh), full screen
func shot(tag: String, w: int, l: int, lang: String, tip: String, tilt: float) -> void:
	var s: Control = load("res://scenes/s339o_shop_one.tscn").instantiate()
	root.add_child(s)
	var b := s.get_node("p6_info_fight/Layout/RoundBox")
	b.wins = w; b.lives = l; b.lang = lang
	for i in 3: await process_frame
	if tilt != 0.0:
		b._wins_s.t = tilt; b._lives_s.t = tilt * 0.8; b._wins_s.v = 0.0; b._lives_s.v = 0.0
		b.damping = 0.0; b.stiffness = 0.0; b.idle_wave = 0.02
	if tip != "":
		b.set_process(false)
		b._texts()
		b._tip(tip)
	for i in 3: await process_frame
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s339p/%s.png" % tag))
	s.queue_free()
	await process_frame
func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s339p"))
	await shot("a", 3, 2, "th", "", 0.0)
	await shot("b", 7, 5, "th", "", 0.0)
	await shot("tipTH", 3, 2, "th", "Wins", 0.0)
	await shot("tipEN", 3, 2, "en", "Lives", 0.0)
	await shot("slosh", 3, 2, "th", "", 0.3)
	quit()
