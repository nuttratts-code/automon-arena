extends SceneTree
# set 334m sample: all cards like the rhino card (s_0), no drop shadow on icons + digits, digit inner shading. env S334M_MODE = before | H1 | H2
const TONES := {
	"hp": [Color8(150, 232, 140), Color8(38, 120, 56)],
	"atk": [Color8(255, 170, 160), Color8(140, 30, 44)],
	"armor": [Color8(190, 225, 255), Color8(48, 90, 150)],
	"heal": [Color8(150, 240, 205), Color8(30, 110, 90)],
}
func _init() -> void:
	var mode := OS.get_environment("S334M_MODE")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out/s334m"))
	var s: Control = load("res://scenes/s333_parts/p1_shop.tscn").instantiate()
	root.add_child(s)
	await process_frame
	if mode != "before":
		apply(s, 1 if mode == "H1" else 2)
	for i in 4: await process_frame
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://out/s334m/%s.png" % mode))
	quit()

static func apply(s: Node, shade: int) -> void:
	var tpl := s.get_node("Layout/Top/Dock/Shop/s_0/ShopCard/Card/Chips/Row0/Chip_hp/In")
	var ti: Control = tpl.get_node("IconBox/Icon")
	var tn: Control = tpl.get_node("Num")
	for i in 5:
		var row := s.get_node("Layout/Top/Dock/Shop/s_%d/ShopCard/Card/Chips/Row0" % i)
		for c in row.get_children():
			var inn := c.get_node_or_null("In")
			if inn == null or inn.get_node_or_null("Num") == null:
				continue
			var kind := String(c.name).trim_prefix("Chip_")
			var icon: TextureRect = inn.get_node("IconBox/Icon")
			var num: Control = inn.get_node("Num")
			icon.position = ti.position
			icon.texture = load("res://data/ui_icons/px12_%s.png" % kind)
			icon.size = Vector2(12, 12) * 0.735
			num.position = tn.position
			num.set("shadow", false)
			num.set("shade", shade)
			if TONES.has(kind):
				num.set("light", TONES[kind][0])
				num.set("dark", TONES[kind][1])
