@tool
extends Node
# Set 339g (owner A1 B1 B2 B3, 4 Dec): EDITOR ONLY. Opening scenes/prep_layout.tscn in the Godot editor shows the arena with the
# board units behind the shop parts, and real shop cards / bench units / tribe emblems inside their boxes, so the owner sees the
# whole screen while moving parts. The pieces come from godot/tools/shop_preview/ (made by make_preview.gd from the running
# game). Nothing here is saved into the scene (no owner) and in the game this node removes itself at once.
# Switch it off: select EditorPreview in the Scene panel → untick "Show Preview" in the Inspector.

const DIR := "res://tools/shop_preview/"
const SLOTS := [["Shop", "shop"], ["Bench", "bench"], ["TribeChips", "tribe"]]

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
	for n in _made:
		if is_instance_valid(n):
			n.get_parent().remove_child(n)
			n.free()
	_made.clear()

func _rebuild() -> void:
	_clear()
	var lay := get_parent() as Control
	if not show_preview or lay == null or not ResourceLoader.exists(DIR + "bg.png"):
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
	for s in SLOTS:
		var box := lay.find_child(s[0], true, false)
		if box == null:
			continue
		var i := 0
		while ResourceLoader.exists(DIR + "%s_%d.tscn" % [s[1], i]):
			var ps: Variant = load(DIR + "%s_%d.tscn" % [s[1], i])
			if ps is PackedScene:
				var n := (ps as PackedScene).instantiate()
				n.name = "_Preview%d" % i
				box.add_child(n)
				_made.append(n)
			i += 1
	_dress_hud(lay)

# set 339h (owner B1): in the game prep.gd makes the empty message bar see-through and gives the HUD buttons their pixel
# icons (the "?" text goes); the scene file keeps the plain defaults, so the editor showed a dark band + "?". Here the
# same look is put on in the editor only: every changed property is remembered and set back before a save
# (NOTIFICATION_EDITOR_PRE_SAVE) and when the preview is switched off, so nothing reaches the scene file.
var _saved: Array = [] # [node, property, old value]

func _dress_hud(lay: Control) -> void:
	var msg := lay.find_child("MsgBar", true, false)
	if msg != null:
		_put(msg, "theme_override_styles/panel", StyleBoxEmpty.new())
	for pr in [["RuneBtn", "rune"], ["DiffBtn", "enemy"], ["LegendBtn", "legend"]]:
		var b := lay.find_child(pr[0], true, false) as Button
		var path := "res://data/ui_icons/%s.png" % pr[1]
		if b == null or not ResourceLoader.exists(path):
			continue
		_put(b, "icon", load(path))
		_put(b, "texture_filter", CanvasItem.TEXTURE_FILTER_NEAREST)
		if b.text == "?":
			_put(b, "text", "")

func _put(n: Node, prop: String, v: Variant) -> void:
	_saved.append([n, prop, n.get(prop)])
	n.set(prop, v)

func _restore() -> void:
	for i in range(_saved.size() - 1, -1, -1):
		var e: Array = _saved[i]
		if is_instance_valid(e[0]):
			(e[0] as Node).set(e[1], e[2])
	_saved.clear()

func _notification(what: int) -> void:
	if not Engine.is_editor_hint():
		return
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		_restore()
	elif what == NOTIFICATION_EDITOR_POST_SAVE and show_preview and is_inside_tree():
		_dress_hud(get_parent() as Control)
