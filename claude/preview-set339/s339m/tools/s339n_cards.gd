extends SceneTree
# set 339n: latest p1_shop cards (339k tuned) on a transparent background, scale so ShopCard = 219 px wide (bench mock native) -> out/s339n/card_<i>.png
func _init() -> void:
	root.transparent_bg = true
	var s: Control = load("res://scenes/s333_parts/p1_shop.tscn").instantiate()
	root.add_child(s)
	await process_frame
	var hold := Control.new()
	root.add_child(hold)
	for i in 5:
		var c: Control = s.get_node("Layout/Top/Dock/Shop/s_%d/ShopCard" % i)
		var gp := c.get_global_rect()
		c.get_parent().remove_child(c)
		hold.add_child(c)
		c.position = Vector2(10 + i * 120, 10)
		print("C ", i, " ", gp.size)
	s.queue_free()
	for i in 6: await process_frame
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://out/s339n/cards_row.png"))
	print("IMG ", img.get_size(), " fmt ", img.get_format())
	quit()
