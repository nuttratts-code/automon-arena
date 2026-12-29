# set 339zz: a bought shop slot = dark floor without a line + the paw (owner 22 Dec: 3 ข, colour of 1). Runs ON TOP of ../s339zy/apply.py.
# python -I apply.py <game root> [<game that already imported the picture>]
# 1st game: paw.py's s339zz_paw.png must be in <game root>/data/ui_shop, then --import, mipmaps/generate=true, --import again.
# 2nd argument = copy picture + .import + imported texture from there (no headless import beside the owner's open editor).
# Undo = *.bak-s339zz beside each changed file.
import glob, os, shutil, sys
from pathlib import Path
G = Path(sys.argv[1]); SRC = Path(sys.argv[2]) if len(sys.argv) > 2 else None
TAG, PIC = ".bak-s339zz", "s339zz_paw"

def rd(p): return p.read_bytes().decode("utf8")
def wr(p, s):
    b = p.with_name(p.name + TAG)
    if not b.exists(): shutil.copy2(p, b)
    p.write_bytes(s.encode("utf8"))
def one(s, a, b, what):  # keeps the file's own line ends
    nl = "\r\n" if "\r\n" in s else "\n"
    a, b = a.replace("\n", nl), b.replace("\n", nl)
    assert s.count(a) == 1, (what, s.count(a))
    return s.replace(a, b)

UI = G / "data/ui_shop"
if SRC:
    for x in [f"{PIC}.png", f"{PIC}.png.import"]: shutil.copyfile(SRC / "data/ui_shop" / x, UI / x)
    fs = glob.glob(str(SRC / ".godot/imported" / f"{PIC}.png-*")); assert len(fs) == 2, fs
    for x in fs: shutil.copyfile(x, G / ".godot/imported" / os.path.basename(x))
assert (UI / f"{PIC}.png").exists()

p = G / "scripts/ui/prep.gd"; s = rd(p)
if PIC not in s:
    s = one(s, 'const PANEL_LINE := preload(', '''const PAW := preload("res://data/ui_shop/s339zz_paw.png") # 339zz: the mark in a bought shop slot (own drawing, claude/preview-set339/s339zz/paw.py)
const PAW_H := 37.4 # UI units: 44 % of the slot height
const PANEL_LINE := preload(''', "const")
    s = one(s, "A sold slot = an empty frame (set 325 A1).", "A bought slot = a dark floor + a paw, no line (339zz).", "head")
    s = one(s, "	if id == null: # set 325 step 8 (owner A1): a bought slot = an empty dark frame, no text\n",
               "	if id == null: # 339zz (owner, was 325 A1 + 339zr B1): a bought slot = the dark floor without a line + the paw, no text\n", "why")
    s = one(s, '''TH.box(Color(0, 0, 0, 0.32), Color.html(str(TH.tone()["dark"].get("arena-line", "#34505e"))), 10, 2, 0, 0) # 339zr B1 (owner)
''', '''TH.box(Color(0, 0, 0, 0.32), Color(0, 0, 0, 0), 10, 0, 0, 0)
''', "box")
    s = one(s, "# owner: the empty frame = the painted card's own size", "# owner: the floor = the painted card's own size", "size")
    s = one(s, '''		wrap.add_child(e)
		cell.add_child(wrap)
''', '''		var paw := TextureRect.new() # on the slot's centre, both ways
		paw.name = "Paw"
		paw.texture = PAW
		paw.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		paw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		paw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		paw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paw.set_anchors_preset(Control.PRESET_CENTER)
		var pw := PAW_H * PAW.get_width() / PAW.get_height()
		paw.offset_left = -pw / 2.0
		paw.offset_right = pw / 2.0
		paw.offset_top = -PAW_H / 2.0
		paw.offset_bottom = PAW_H / 2.0
		e.add_child(paw)
		wrap.add_child(e)
		cell.add_child(wrap)
''', "paw")
    wr(p, s)

p = G / "tests/test_ui.gd"; s = rd(p)
if "bought shop slot" not in s:
    s = one(s, '''			bad = "sell hint hides after the drag"
	if bad == "":
''', '''			bad = "sell hint hides after the drag"
	if bad == "": # 339zz: a bought shop slot = no line, the paw on its centre
		var was: Dictionary = app.P["shop"][0]
		app.P["shop"][0] = {"id": null, "locked": false}
		app.render()
		var es := (p.cells["s_0"] as Control).find_child("EmptySlot", true, false) as Panel
		var paw := es.get_node_or_null("Paw") as TextureRect if es != null else null
		if paw == null or paw.texture == null:
			bad = "bought shop slot must show the paw"
		elif (es.get_theme_stylebox("panel") as StyleBoxFlat).border_width_left != 0:
			bad = "bought shop slot must have no line"
		elif absf(paw.offset_left + paw.offset_right) > 0.01 or absf(paw.offset_top + paw.offset_bottom) > 0.01:
			bad = "bought shop slot: the paw must sit on the slot's centre"
		app.P["shop"][0] = was
		app.render()
	if bad == "":
''', "test")
    wr(p, s)
print("OK", G)
