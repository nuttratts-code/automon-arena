extends SceneTree
# set 334f (owner A2 B1): make every node in p1_shop freely movable in the editor.
# Lays the scene out once, then swaps every Container for a plain Control (PanelContainer -> Panel, keeps its frame),
# pins each child at the place the container gave it, and removes the edit locks (ArenaBg stays locked).
# usage: godot --path . -s tests/tools/s334_free.gd   (owner must close the p1_shop tab first)
const SRC := "res://scenes/s333_parts/p1_shop.tscn"

func _init() -> void:
	var root: Control = load(SRC).instantiate()
	get_root().add_child(root)
	for i in 4: await process_frame
	var nodes: Array[Node] = []
	_walk(root, nodes)
	# 1) remember every control's laid-out local rect
	var rect := {}
	var pin := {}   # controls that a container placed (only these get pinned; others keep their anchors)
	for n in nodes:
		if n is Control:
			rect[n] = Rect2(n.position, n.size)
			if n.get_parent() is Container:
				pin[n] = true
	# 2) swap containers (deepest first so parents stay valid)
	var swapped := 0
	nodes.reverse()
	for n in nodes:
		if n is Container and n != root:
			var nn: Control = Panel.new() if n is PanelContainer else Control.new()
			_copy(n, nn)
			var r: Rect2 = rect[n]
			var nm := n.name
			n.replace_by(nn, true)
			nn.name = nm
			nn.owner = root
			rect[nn] = r
			if pin.has(n):
				pin[nn] = true
			swapped += 1
			n.free()
	# 3) pin every control at its laid-out place, unlock
	var all2: Array[Node] = []
	_walk(root, all2)
	var unlocked := 0
	for n in all2:
		if n.has_meta("_edit_lock_") and n.name != "ArenaBg":
			n.remove_meta("_edit_lock_")
			unlocked += 1
		if n is Control and pin.has(n):
			var r: Rect2 = rect[n]
			n.set_anchors_preset(Control.PRESET_TOP_LEFT)
			n.position = r.position
			n.size = r.size
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err == OK:
		err = ResourceSaver.save(ps, SRC)
	print("S334F swapped=%d unlocked=%d save=%s" % [swapped, unlocked, error_string(err)])
	quit()

func _walk(n: Node, out: Array[Node]) -> void:
	out.append(n)
	for c in n.get_children():
		_walk(c, out)

func _copy(a: Control, b: Control) -> void:
	for p in a.get_property_list():
		if not (p.usage & PROPERTY_USAGE_STORAGE):
			continue
		var k: String = p.name
		if k in ["script", "layout_mode", "anchors_preset"] or k.begins_with("theme_override_constants/"):
			continue
		if k in b:
			b.set(k, a.get(k))
	for m in a.get_meta_list():
		b.set_meta(m, a.get_meta(m))
	if a is PanelContainer:
		var sb = a.get_theme_stylebox("panel")
		if not a.has_theme_stylebox_override("panel") and sb:
			b.add_theme_stylebox_override("panel", sb)
