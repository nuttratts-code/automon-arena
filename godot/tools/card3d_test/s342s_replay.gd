extends SceneTree
# s342s: replay summon_fx 4× mid-play (all styles) → no errors, sprite back home + visible, no leftover flash
func _initialize() -> void:
	var root3 := Node3D.new()
	get_root().add_child(root3)
	var s := Sprite3D.new()
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8); img.fill(Color.RED)
	s.texture = ImageTexture.create_from_image(img)
	s.position = Vector3(1, 2, 3)
	root3.add_child(s)
	var FX = load("res://scripts/ui/summon_fx.gd")
	for i in 7:
		FX.style = (i % 3) + 1
		FX.play(root3, s, Vector3(1, 0, 3), Color.CYAN)
		for f in 9: await process_frame
	await create_timer(1.5).timeout
	var flashes := 0
	for n in s.get_children(): if n.has_meta("summon_flash"): flashes += 1
	print("RESULT pos=", s.position, " visible=", s.visible, " flashes=", flashes, " fx_left=", FX._live.size())
	quit()
