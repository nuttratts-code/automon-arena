import sys
p = sys.argv[1] + "/scripts/ui/card3d/card3d.gd"
s = open(p, encoding="utf-8").read()
def rep(a, b):
    global s
    assert a in s, a[:60]
    s = s.replace(a, b, 1)

rep("@export var lift := 0.0\n",
"""@export var lift := 0.0
@export var lift_px := 0.0 ## s342h sample: the card rises this many UI units on hover
@export var drop_alpha := 0.0 ## s342h: extra flat drop shadow under the lifted card (0 = off)
@export var drop_down := 0.6 ## s342h: drop shadow offset down = lift_px × this
@export var drop_grow := 1.0 ## s342h: drop shadow grows this × lift_px each side (softer, longer)
@export var shake_mode := 0 ## s342h: 0 none · 1 soft sway while hovered · 2 short settle wobble after the lift
@export var shake_deg := 0.5
@export var shake_px := 0.5
var _st := 0.0
var _kick := 0.0
var _prev_on := false
var drop: TextureRect
""")

rep("""	view = ColorRect.new()
""", """	drop = (card.get_node("Card/Shadow") as TextureRect).duplicate(0) as TextureRect
	drop.set_anchors_preset(Control.PRESET_TOP_LEFT)
	drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drop.visible = true
	add_child(drop)
	view = ColorRect.new()
""")

rep("""	view.scale = Vector2.ONE * (1.0 + lift * hover)
""", """	var e := hover * hover * (3.0 - 2.0 * hover)
	view.scale = Vector2.ONE * (1.0 + lift * e)
	_st += dt
	if on and not _prev_on:
		_kick = 1.0
	_prev_on = on
	_kick = maxf(_kick - dt / 0.45, 0.0)
	var off := Vector2(0.0, -lift_px * e)
	var rot := 0.0
	if shake_mode == 1:
		off += Vector2(_nz(_st * 1.7, 0.0), _nz(_st * 1.3, 4.1)) * shake_px * e
		rot = _nz(_st * 1.1, 9.3) * shake_deg * e
	elif shake_mode == 2:
		var a := _kick * _kick
		off += Vector2(_nz(_st * 9.0, 0.0), _nz(_st * 7.5, 4.1)) * shake_px * 2.0 * a
		rot = _nz(_st * 8.0, 9.3) * shake_deg * 2.0 * a
	view.position = (size - view.size) * 0.5 + off
	view.rotation = deg_to_rad(rot)
	if drop != null:
		var sh := card.get_node("Card/Shadow") as Control
		var cc := card.get_node("Card") as Control
		var g := lift_px * e * drop_grow
		drop.position = cc.position + sh.position * cc.scale - Vector2(g, g) + Vector2(0.0, lift_px * e * drop_down)
		drop.size = sh.size * cc.scale + Vector2(g, g) * 2.0
		drop.modulate.a = drop_alpha * e
""")

rep("func _place_layers() -> void:\n", """# s342h: smooth noise -1..1 (two sines at unrelated rates, no hard steps)
func _nz(t: float, sd: float) -> float:
	return 0.62 * sin(t + sd) + 0.38 * sin(t * 2.37 + sd * 1.7)

func _place_layers() -> void:
""")
open(p, "w", encoding="utf-8", newline="").write(s)
print("ok")
