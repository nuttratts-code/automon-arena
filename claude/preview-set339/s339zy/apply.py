# set 339zy: the shop shows through the sell zone again (owner A2 B2, 22 Dec) — steps of ../s339zx/notes.md "Build steps".
# Runs ON TOP of ../s339zw/apply.py.   python -I apply.py <game root> [<game that already imported the line picture>]
# s339zx_panel_line.png must already be in <game root>/data/ui_shop (bake_line.py) or in the 2nd argument's game.
# With the 2nd argument picture + .import + imported texture are copied from there (no headless import beside the owner's open editor).
# Undo = *.bak-s339zx beside each changed file.
import glob, os, shutil, sys
from pathlib import Path
G = Path(sys.argv[1])
SRC = Path(sys.argv[2]) if len(sys.argv) > 2 else None
TAG = ".bak-s339zx"
PIC = "s339zx_panel_line"

def rd(p): return p.read_bytes().decode("utf8")
def wr(p, s):
    b = p.with_name(p.name + TAG)
    if not b.exists(): shutil.copy2(p, b)
    p.write_bytes(s.encode("utf8"))
def one(s, a, b, what): # keeps the file's own line ends
    nl = "\r\n" if "\r\n" in s else "\n"
    a, b = a.replace("\n", nl), b.replace("\n", nl)
    assert s.count(a) == 1, (what, s.count(a))
    return s.replace(a, b)

# 1 the picture
UI = G / "data/ui_shop"
if SRC:
    for x in [f"{PIC}.png", f"{PIC}.png.import"]: shutil.copyfile(SRC / "data/ui_shop" / x, UI / x)
    fs = glob.glob(str(SRC / ".godot/imported" / f"{PIC}.png-*")); assert len(fs) == 2, fs
    for x in fs: shutil.copyfile(x, G / ".godot/imported" / os.path.basename(x))
assert (UI / f"{PIC}.png").exists()

# 2 + 3 prep.gd
p = G / "scripts/ui/prep.gd"; s = rd(p)
if PIC not in s:
    s = one(s, 'const NINE := preload("res://scripts/ui/nine_frame.gd") # s342w b\n', '''const NINE := preload("res://scripts/ui/nine_frame.gd") # s342w b
const SKIN := preload("res://scripts/ui/pop_skin.gd") # 339zy: text colour on dark painted plates (INK)
const PANEL_LINE := preload("res://data/ui_shop/s339zx_panel_line.png") # 339zy: the shop panel's gold line only, middle empty
''', "const")
    s = one(s, '''				_sell_edge.set(k, eb.get(k))
''', '''				_sell_edge.set(k, eb.get(k))
		# 339zy (owner A2): since 339zp ShopPlate's picture is body + line in one, so this copy hid the whole shop.
		# Line-only picture, same drawn size (grow_* stay copied): corners 150 px at 4.5 px per UI unit, middle stretched
		_sell_edge.texture = PANEL_LINE
		_sell_edge.mode = NineFrame.Mode.NINE
		_sell_edge.margin_px = 150.0
		_sell_edge.corner_scale = 1.0 / 4.5
		_sell_edge.open_seams = true # 339zr: no dark dots at the seams
''', "edge")
    s = one(s, '''			nf.grow_left = 9.4
			nf.grow_top = 6.65
			nf.grow_right = 6.0
''', '''			nf.grow_left = 7.7 # 339zy: was 9.4 / 6.0, the text sat right of the box middle
			nf.grow_top = 6.65
			nf.grow_right = 7.7
''', "grow")
    s = one(s, '''		_sell_lbl.add_theme_color_override("font_color", TH.c("ink"))
''', '''		_sell_lbl.add_theme_color_override("font_color", SKIN.INK) # 339zy: the box is dark in both themes (light theme had dark text on it)
''', "ink")
    wr(p, s)

# 4 guard: a border copy that is not see-through in the middle hides the shop (bug 339zp–339zx)
p = G / "tests/test_ui.gd"; s = rd(p)
if "sell zone border copy" not in s:
    s = one(s, '''			bad = "sell hint must show with the refund while an own unit is dragged"
''', '''			bad = "sell hint must show with the refund while an own unit is dragged"
		var edge: Image = p._sell_edge.texture.get_image()
		if edge.get_pixel(edge.get_width() / 2, edge.get_height() / 2).a > 0.02:
			bad = "sell zone border copy must be see-through in the middle (the shop shows behind it)"
''', "test")
    wr(p, s)
print("OK", G)
