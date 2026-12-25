extends "res://scripts/ui/px_num.gd"
# Set 411b SAMPLE: the game's pixel digits with a dark edge 2 dots wide, so white reads on pale creatures and on the flash.
func _draw() -> void:
	if _rows.is_empty() or _rows[0].is_empty():
		return
	var o := Vector2(dot, (size.y - 11 * dot) * 0.5 + dot)
	for y in range(-2, 10):
		for x in range(-2, _rows[0].length() + 2):
			var near := false
			for q in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
				if _on(x + q.x, y + q.y): near = true
			if near:
				draw_rect(Rect2(o + Vector2(x, y) * dot, Vector2(dot, dot)), LINE)
	super()
