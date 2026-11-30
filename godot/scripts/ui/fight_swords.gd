@tool
extends Control
# Set 323 (plan-set323 step 4): the crossed swords on the Fight button (sample r43 fight(), set 321 eq11), drawn to fill this
# node's box — move / resize the node in the scene to place them (owner G1); nothing here sets a position.

const RIM := Color(0.0157, 0.0275, 0.0471, 0.8)
const BLADE := Color("#e9f6ff")
const GUARD := Color("#e9c46a")
const GRIP := Color("#8a5a2a")

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var c := size * 0.5
	var s := minf(size.x, size.y) * 0.5
	for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1)]:
		var a := c - d * s
		var b := c + d * s
		draw_line(a, b, RIM, 5.0, true)
		draw_line(a, b, BLADE, 3.0, true)
		draw_line(a + d * 1.0, a + d * s * 0.9, Color(1, 1, 1, 0.9), 1.0, true) # blade light edge
		var gn := Vector2(-d.y, d.x).normalized() * s * 0.30
		var gp := b - d * s * 0.32
		draw_line(gp - gn, gp + gn, GUARD, 3.0, true) # guard
		draw_line(gp, b + d * 2.0, GRIP, 3.0, true) # grip
