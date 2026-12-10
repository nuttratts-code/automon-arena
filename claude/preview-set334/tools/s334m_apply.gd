extends SceneTree
# set 334m apply (owner H1): every card like the rhino card, icons px12 (no shadow), digits no shadow + H1 three-band shading in icon tones. Saves p1_shop.tscn.
const P := "res://scenes/s333_parts/p1_shop.tscn"
func _init() -> void:
	var s: Control = load(P).instantiate()
	root.add_child(s)
	await process_frame
	var Shade = load("res://tests/s334m_shade.gd")
	Shade.apply(s, 1)
	await process_frame
	var ps := PackedScene.new()
	var err := ps.pack(s)
	if err == OK:
		err = ResourceSaver.save(ps, P)
	print("S334M save=%d" % err)
	quit()
