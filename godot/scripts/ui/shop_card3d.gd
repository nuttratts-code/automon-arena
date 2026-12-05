extends Node
# Set 339v (owner A1 + C1, 5 Dec): only the shop card under the pointer (PC) or under a held finger (phone, 339s B1) runs the
# 3D hover card (scripts/ui/card3d/card3d.gd: tilt + the tribe's live background); every other card stays the still
# scenes/shop_card.tscn. The 3D card sits in the same shop cell above the still one (the still one is hidden meanwhile) and
# ignores the mouse, so taps / drags / lock still reach the cell. A card that is left keeps easing back flat, then goes
# back to the spare pool. Claude's own code, no outside source.

const CARD3D := preload("res://scripts/ui/card3d/card3d.gd")
const GROUP := &"card3d"
const FADE := 0.27 # hover share of the cross-fade (leave ease 0.45 s → last ~0.12 s; enter 0.3 s → first ~0.08 s)

var row: Control # prep.shop_row (its children are the shop cells)
var _pool: Array = [] # spare Card3D nodes (not in the tree)
var _on := {} # cell → Card3D
var force_at := Vector2(-1, -1) # shots only (tools/card3d_test/shop3d_shot.gd): a fixed pointer spot in canvas units
var _touch := false
var _down := false

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		_touch = true
		_down = (e as InputEventScreenTouch).pressed
	elif e is InputEventScreenDrag:
		_touch = true
		_down = true
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION:
		if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_down = (e as InputEventMouseButton).pressed
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		_touch = false

static func _card(cell: Control) -> Control:
	var cn := cell.get_node_or_null("ShopCard") as Control
	return cn if cn != null and cn.visible and not (cn.get("last_fill") as Array).is_empty() else null

func _process(_dt: float) -> void:
	var want: Control = null
	if row != null and is_instance_valid(row) and row.is_visible_in_tree() and (_down or not _touch):
		var hov: Control = row.get_viewport().gui_get_hovered_control() if force_at.x < 0.0 else null # a popup over the shop wins
		for cell in row.get_children():
			var c := cell as Control
			if c != null and c.visible and _card(c) != null and Rect2(Vector2.ZERO, c.size).has_point(_local(c)) 					and (force_at.x >= 0.0 or (hov != null and (hov == c or c.is_ancestor_of(hov)))):
				want = c
				break
	if want != null and not _on.has(want):
		_attach(want)
	for cell in _on.keys():
		var c3: Control = _on[cell]
		if not is_instance_valid(cell) or not is_instance_valid(c3):
			_on.erase(cell)
			continue
		var cn := _card(cell)
		if cn == null:
			_release(cell)
			continue
		if int(c3.get_meta("n", -1)) != int(cn.get("fill_n")):
			_fill(c3, cn)
		c3.match_card(cn)
		# set 342 (owner D1): cross-fade with the still card in the first / last FADE of the hover ease, so the swap
		# (smooth 3D drawing ↔ crisp pixel still) is not a jump; the still card stays hidden while the 3D one is opaque
		var a := clampf(float(c3.get("hover")) / FADE, 0.0, 1.0)
		c3.modulate.a = a
		cn.modulate.a = 1.0 if a < 1.0 else 0.0
		if force_at.x >= 0.0:
			c3.force_point = _local(cell) if cell == want else Vector2(-5, -5)
		if cell != want and float(c3.get("hover")) <= 0.001:
			_release(cell)

func _local(c: Control) -> Vector2:
	return c.get_local_mouse_position() if force_at.x < 0.0 else c.get_global_transform_with_canvas().affine_inverse() * force_at

func _attach(cell: Control) -> void:
	var c3: Control = _pool.pop_back() if not _pool.is_empty() else CARD3D.new()
	c3.name = "Card3D"
	c3.z_index = 1 # the tilted corners draw over the neighbour cards
	c3.add_to_group(GROUP)
	cell.add_child(c3) # the cell is a container: the 3D card gets the same rect as ShopCard
	c3.set_live(true)
	c3.set("_touch", _touch)
	c3.set("_down", _down)
	var cn := _card(cell)
	_fill(c3, cn)
	c3.match_card(cn)
	cn.modulate.a = 0.0
	_on[cell] = c3

func _fill(c3: Control, cn: Control) -> void:
	var a: Array = cn.get("last_fill")
	c3.fill_card(a[0], a[1], a[2], a[3], a[4])
	c3.set_meta("n", int(cn.get("fill_n")))

func _release(cell: Control) -> void:
	var c3: Control = _on[cell]
	_on.erase(cell)
	var cn := cell.get_node_or_null("ShopCard") as Control
	if cn != null:
		cn.modulate.a = 1.0
	c3.set_live(false)
	c3.force_point = Vector2(-1, -1)
	cell.remove_child(c3)
	_pool.append(c3)

func _exit_tree() -> void:
	for c3 in _pool:
		(c3 as Node).free()
	_pool.clear()
