# set 415j: the food plates of the fight = the icon alone (B2). python -I b2_build.py <game root> ; reads bak-415j-scripts/battle.gd
import re, sys
root = sys.argv[1].rstrip("/")
src = open("D:/GitHub/automon-scratch/s339zzf/bak-415j-scripts/battle.gd", encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in src else "\n"
s = src.replace("\r\n", "\n")
a = s.index("# s347 r8k part 2 (r8b mock, set 346 runes shown as food)")
b = s.index("# clock + pause + fast-forward (tap = next speed")
new = '''# set 415j (owner B2): the foods of a side = the cloche alone, no plate, words or number (22 UI in a 33 x 25 tap area). Tap = the full list as before.
func _rune_btn(nm: String) -> Button:
	var b := Button.new()
	b.name = nm
	b.visible = false
	b.custom_minimum_size = Vector2(33.0, 25.0)
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var ic := TextureRect.new()
	ic.name = "Cloche"
	ic.texture = load("res://data/ui_shop/s347/rune.png")
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.size = Vector2(22.0, 22.0)
	ic.position = Vector2(5.0, 1.0)
	b.add_child(ic)
	b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	return b

'''
s = s[:a] + new + s[b:]
line = re.findall(r"\t\t_rune_btn_text\(b, .*\n", s)
assert len(line) == 1
s = s.replace(line[0], "")
assert "_rune_btn_text" not in s
open(root + "/scripts/ui/battle.gd", "w", encoding="utf-8", newline="").write(s.replace("\n", nl))
print("ok")
