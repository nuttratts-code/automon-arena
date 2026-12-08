# s342zk CHECK (sample only): star colour per level from every source after the swap (owner A1 + C1).
# <godot> --headless --path . -s res://tools/card3d_test/s342zk_uv.gd
extends SceneTree
const UV := preload("res://scripts/ui/unit_view.gd")
const SC := preload("res://scripts/ui/shop_card.gd")
const DC := preload("res://scripts/ui/drag_card.gd")
const BFX := preload("res://scripts/ui/board_star_fx.gd")
func _initialize() -> void:
	for lv in [1, 2, 3]:
		var l: Label = UV.stars(lv, 9)
		print("ZK lv%d  popup=%s  shop=%s  switch=%s  board=%s" % [lv, l.get_theme_color("font_color").to_html(false), SC.star_col(lv).to_html(false), (DC.FX_COL[lv - 1] as Color).to_html(false), BFX.star_col(lv).to_html(false)])
		l.free()
	quit()
