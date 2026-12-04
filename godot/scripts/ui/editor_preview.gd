@tool
extends Node
# Set 339g (owner A1 B1 B2 B3, 4 Dec) · set 339i (owner C1 E1 → A1 B1): EDITOR ONLY. Opening scenes/prep_layout.tscn in the Godot
# editor shows the shop screen as the game draws it: the arena + board units behind (tools/shop_preview/bg.png) and the WHOLE
# runtime layout from tools/shop_preview/layout.res (made by make_preview.gd from the running game, r13-like state): every
# property the game code changes (odds row, gold, รอบหน้า +25, tribe strip size …) and every node it makes (shop cards, bench
# units, tribe rows + divider, odds icons, stat chips under the board units). Nothing here is saved into the scene: made nodes
# have no owner, changed properties are set back before every save (a property the owner changed by hand keeps the owner's
# value) and put on again after it. In the game this node removes itself at once.
# Switch it off: select EditorPreview in the Scene panel → untick "Show Preview" in the Inspector.

const DIR := "res://tools/shop_preview/"

# set 339h (owner A1): the ui_ruler "ตัวอย่าง" sample cards / tribe rows stay off while this preview shows (they doubled the
# shop row and tribe column); the ruler listens to this signal and brings its samples back when the preview is switched off.
signal preview_toggled

@export var show_preview := true:
	set(v):
		show_preview = v
		if is_inside_tree():
			_rebuild.call_deferred()
		preview_toggled.emit()

var _made: Array[Node] = []
var _saved: Array = [] # [node, property, scene value, preview value]
var _off: Array = [] # entries set back for a save, put on again after it

func _ready() -> void:
	if not Engine.is_editor_hint():
		queue_free()
		return
	_rebuild.call_deferred()

func _exit_tree() -> void:
	_restore()
	# set 339h: closing the scene / quitting the editor removes the whole tree — the parent is busy then, so remove_child()
	# printed red errors; queue_free() is safe there
	for n in _made:
		if is_instance_valid(n):
			n.queue_free()
	_made.clear()

func _clear() -> void:
	_restore()
	_off.clear()
	for n in _made:
		if is_instance_valid(n):
			n.get_parent().remove_child(n)
			n.free()
	_made.clear()

func _rebuild() -> void:
	_clear()
	var lay := get_parent() as Control
	if not show_preview or lay == null or not ResourceLoader.exists(DIR + "bg.png") or not ResourceLoader.exists(DIR + "layout.res"):
		return
	var data := load(DIR + "layout.res") as Resource
	if data == null:
		return
	var bg := TextureRect.new()
	bg.name = "_PreviewBg"
	bg.texture = load(DIR + "bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lay.add_child(bg)
	lay.move_child(bg, 0)
	_made.append(bg)
	# nodes the game makes, in tree order (a parent's own made children keep their index among the scene's children)
	for a in data.get_meta("adds", []):
		var par := lay.get_node_or_null(NodePath(a[0]))
		if par == null or not (a[2] is PackedScene):
			continue
		var n := (a[2] as PackedScene).instantiate()
		n.name = "_Preview_" + str(n.name).replace("@", "_")
		par.add_child(n)
		par.move_child(n, mini(int(a[1]), par.get_child_count() - 1))
		_made.append(n)
	for e in data.get_meta("ops", []):
		var n := lay.get_node_or_null(NodePath(e[0]))
		if n != null:
			_put(n, e[1], e[2])
	for path in data.get_meta("hide", []):
		var n := lay.get_node_or_null(NodePath(path)) as CanvasItem
		if n != null:
			_put(n, "visible", false)

func _put(n: Node, prop: String, v: Variant) -> void:
	_saved.append([n, prop, n.get(prop), v])
	n.set(prop, v)

# set back every preview value; a property the owner changed by hand in the editor keeps the owner's value (it is not the
# preview value any more) and is dropped from the list
func _restore() -> void:
	_off.clear()
	for i in range(_saved.size() - 1, -1, -1):
		var e: Array = _saved[i]
		if not is_instance_valid(e[0]):
			continue
		var n := e[0] as Node
		if _same(n.get(e[1]), e[3]):
			n.set(e[1], e[2])
			_off.append(e)
	_saved.clear()

func _reapply() -> void:
	for i in range(_off.size() - 1, -1, -1):
		var e: Array = _off[i]
		if is_instance_valid(e[0]):
			_put(e[0], e[1], e[3])
	_off.clear()

static func _same(a: Variant, b: Variant) -> bool:
	if typeof(a) != typeof(b):
		return false
	if typeof(a) == TYPE_FLOAT:
		return is_equal_approx(a, b)
	return a == b

func _notification(what: int) -> void:
	if not Engine.is_editor_hint():
		return
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		_restore()
	elif what == NOTIFICATION_EDITOR_POST_SAVE and show_preview and is_inside_tree():
		_reapply()
