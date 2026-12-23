extends "res://scripts/ui/tip_plate.gd"
# set 339zzg (audit 339zzf #14): the one hover box. Only for things the screen does not already say (rule + sources:
# claude/preview-set339/s339zzf/notes.md). attach(control, content, beside) — content() returns [icon or null, title, lines].
# It opens over the thing (beside = right of it, for the icons at the left edge), never during a drag or a press.
const WAIT := 0.15 # s
const GAP := 4.52 # 10 px at 1920

static func attach(c: Control, content: Callable, beside: bool = false) -> void:
	c.tooltip_text = ""
	c.set_meta("hover_tip", content)
	if c.has_meta("hover_on"):
		return
	c.set_meta("hover_on", true)
	c.mouse_entered.connect(func() -> void: _enter(c, beside))
	c.mouse_exited.connect(func() -> void: _leave(c))

static func _box(c: Control) -> Control:
	if not c.is_inside_tree():
		return null
	var root := c.get_tree().root
	var t := root.get_node_or_null("HoverTip") as Control
	if t == null:
		t = (load("res://scripts/ui/hover_tip.gd") as GDScript).new()
		t.name = "HoverTip"
		t.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
		t.visible = false
		root.add_child(t)
	return t

static func _enter(c: Control, beside: bool) -> void:
	var t := _box(c)
	if t != null:
		t.call("_ask", c, beside)

static func _leave(c: Control) -> void:
	var t := _box(c)
	if t != null and t.get("_who") == c:
		t.set("_who", null)
		t.visible = false

var _who: Control = null
var _beside := false
var _in := 0.0

func _ask(c: Control, beside: bool) -> void:
	_who = c
	_beside = beside
	_in = WAIT
	visible = false
	set_process(true)

func _process(dt: float) -> void:
	if _who == null or not is_instance_valid(_who) or not _who.is_visible_in_tree() or get_viewport().gui_is_dragging() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_who = null
		visible = false
		set_process(false)
		return
	_in -= dt
	if _in > 0.0:
		return
	var x: Array = (_who.get_meta("hover_tip") as Callable).call()
	fill(x[0], x[1], x[2] if x.size() > 2 else [])
	var r := _who.get_global_rect()
	var scr := get_viewport_rect().size
	var at := Vector2(r.end.x + GAP, r.get_center().y - size.y / 2.0) if _beside else Vector2(r.get_center().x - size.x / 2.0, r.position.y - GAP - size.y)
	if not _beside and at.y < GAP: # no room over it (the gold line at the top edge)
		at.y = r.end.y + GAP
	place(Vector2(clampf(at.x, GAP, maxf(GAP, scr.x - size.x - GAP)), clampf(at.y, GAP, maxf(GAP, scr.y - size.y - GAP))))
	visible = true
