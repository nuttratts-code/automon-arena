# set 339zza: shop card shadow stops at the gold line again + detail panel back in its place (owner 23 Dec: A1, B1).
# Runs ON TOP of ../s339zz/apply.py. python -I apply.py <game root> test|fix
# test = the guard in tests/test_ui.gd + two small functions it calls, same maths as before (must FAIL here) · fix = the maths.
# Cause: 339zp put s339zm_panel.png (plate + baked soft shadow, WHOLE) on Top/ShopPlate; both scripts still measured from
# the picture's bottom edge as if it were the plate's edge. Undo = *.bak-s339zza beside each changed file.
import shutil, sys
from pathlib import Path
G, STEP = Path(sys.argv[1]), sys.argv[2]
TAG = ".bak-s339zza"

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

if STEP == "test":
    p = G / "tests/test_ui.gd"; s = rd(p)
    assert "_shop_plate_edge_bad" not in s, "already in"
    s = one(s, """	if bad == "":
		for path in ["Reroll/Frame", "Lock/Frame", "Fight/Frame"]:
""", """	if bad == "":
		bad = _shop_plate_edge_bad(app)
	if bad == "":
		for path in ["Reroll/Frame", "Lock/Frame", "Fight/Frame"]:
""", "call")
    s = one(s, "func test_prep_set213_parts() -> String:\n", """# 339zza: the plate's gold line + edge are read from the picture itself, so a new shop panel picture cannot move them unnoticed
# (339zp did: the card shadow ran past the gold line again, the detail panel slid 40 px down)
func _shop_plate_edge_bad(app: Node) -> String:
	var p: Control = app.prep
	var sp := p.find_child("ShopPlate", true, false) as Control
	var img := Image.load_from_file(ProjectSettings.globalize_path((sp.get("texture") as Texture2D).resource_path))
	var h := img.get_height()
	var x := img.get_width() / 2
	var edge := h # first row under the plate (from here down only the soft shadow)
	while edge > 0 and img.get_pixel(x, edge - 1).a < 0.97:
		edge -= 1
	var line := edge # top row of the gold line: yellow rows right above the dark rim
	var seen := false
	for y in range(edge - 1, edge - 40, -1):
		var c := img.get_pixel(x, y)
		if c.r > c.b + 0.01 and c.r > 0.1:
			seen = true
			line = y
		elif seen and c.r < c.b:
			break
	if not seen:
		return "shop panel picture: no gold line found above its bottom edge"
	# both in picture rows (this test has no window, so no screen pixels)
	var fr: Rect2 = sp.call("frame_rect")
	var per := fr.size.y / float(h)
	var cut: float = (float(p.get_node("ShopCard3D").call("line_ui")) - fr.position.y) / per
	if cut > line + 0.5 or cut < line - 4.0:
		return "a lifted shop card's shadow must stop at the gold line: cut at picture row %.1f, line at %d" % [cut, line]
	var end: float = (float(p.dpanel._shop_end(sp)) - sp.get_global_rect().position.y - fr.position.y) / per
	if absf(end - edge) > 4.0:
		return "the detail panel must hang from the shop plate's own edge: picture row %.1f, edge at %d" % [end, edge]
	return ""

func test_prep_set213_parts() -> String:
""", "func")
    wr(p, s)
    # two small functions the test can call; same maths as before, so the test fails for the real cause
    p = G / "scripts/ui/shop_card3d.gd"; s = rd(p)
    s = one(s, "# s339u4r4: first window-pixel row of the shop frame's gold line", """func line_ui() -> float: ## plate-local y (UI units) of the gold line's top
	var fr: Rect2 = plate.call("frame_rect")
	return fr.end.y - PLATE_LINE_ROWS * float(plate.get("corner_scale"))

# s339u4r4: first window-pixel row of the shop frame's gold line""", "line_ui")
    s = one(s, """	var fr: Rect2 = plate.call("frame_rect")
	var y := (""", "	var y := (", "fr")
    s = one(s, "Vector2(0.0, fr.end.y - PLATE_LINE_ROWS * float(plate.get(\"corner_scale\"))))", "Vector2(0.0, line_ui()))", "use")
    wr(p, s)
    p = G / "scripts/ui/detail_panel.gd"; s = rd(p)
    s = one(s, "func _panel_rect() -> Rect2:", """func _shop_end(sp: Control) -> float: # y of the shop plate's bottom edge, where the panel hangs from
	var d := _drawn(sp)
	return d[3]

func _panel_rect() -> Rect2:""", "func")
    s = one(s, "	var d := _drawn(sp)\n	var field_r", "	var shop_end := _shop_end(sp)\n	var field_r", "var")
    s = one(s, "Vector2(field_r + GAP, d[3] + GAP + rise), Vector2(need, bench_t - GAP - d[3] - GAP - rise)", "Vector2(field_r + GAP, shop_end + GAP + rise), Vector2(need, bench_t - GAP - shop_end - GAP - rise)", "ret")
    wr(p, s)
else:
    p = G / "scripts/ui/shop_card3d.gd"; s = rd(p)
    s = one(s, "const PLATE_LINE_ROWS := 13.0 # plate_d1_shop_border.png: texture rows from the frame's bottom edge up to the gold line top (13 dark rim · 12–5 gold)\n",
        "const PLATE_LINE := 90.0 / 636.0 # 339zza: s339zm_panel.png (drawn WHOLE) = share of its height from the bottom up to the gold line's top (rows 546–550 gold, 551–554 dark rim, 555–635 baked shadow). New picture → test_ui.gd _shop_plate_edge_bad\n", "const")
    s = one(s, "fr.end.y - PLATE_LINE_ROWS * float(plate.get(\"corner_scale\"))", "fr.end.y - PLATE_LINE * fr.size.y", "line")
    wr(p, s)
    p = G / "scripts/ui/detail_panel.gd"; s = rd(p)
    s = one(s, "const GAP := 4.0", "const SHOP_SHADOW := 17.56 / 141.32 # 339zza (owner B1): share of the shop panel picture's height that is only its baked shadow, under the plate's edge (prep_layout.tscn grow_bottom 22.56 = 5 plate + 17.56 shadow)\nconst GAP := 4.0", "const")
    s = one(s, "	return d[3]\n", "	return d[3] - SHOP_SHADOW * (d[3] - d[1]) # not the end of its shadow\n", "edge")
    wr(p, s)
print(STEP, "ok", G)
