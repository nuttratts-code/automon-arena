"""set 339zr: shop bar, 4 owner-picked spots, into the newest sample game.
usage: python -I apply.py <game root>   (first the test copy s339zp/g, later s342h/g itself)
1 odds strip = 339y O2 + plate A · 2 shield A on the steel cards · 3 empty shop slot = dark-theme line in both themes · 4 button seam dots
Every old string must exist exactly once; nothing is written when one is missing. Line endings of each file are kept."""
import shutil, sys
from pathlib import Path

G = Path(sys.argv[1])
HERE = Path(__file__).resolve().parent
TAG = ".bak-s339zr"
PREP, NINE, SCENE = "scripts/ui/prep.gd", "scripts/ui/nine_frame.gd", "scenes/prep_layout.tscn"
STEEL = "data/ui_shop/glyphol_steel.png"
crlf = {}


def rd(p):
    b = (G / p).read_bytes()
    crlf[p] = b"\r\n" in b
    return b.decode("utf-8").replace("\r\n", "\n")


def sub(s, old, new, n=1):
    assert s.count(old) == n, (s.count(old), old[:90])
    return s.replace(old, new)


prep, nine, scene = rd(PREP), rd(NINE), rd(SCENE)

# 1. odds strip: equal gaps by the real text width, plate as wide as its content
prep = sub(prep, '\t\tl.custom_minimum_size.x = _txt_w(l, "100%") # set 325 step 8 (owner B1): every slot as wide as "100%"\n', "")
prep = sub(prep, '\todds_lv.custom_minimum_size.x = _txt_w(odds_lv, "Lv.88")\n', "")
a = prep.index("# set 325 step 8 (owner B1): the tag keeps one width at every shop level")
b = prep.index("func _build_menu()")
prep = prep[:a] + '''# 339zr (owner pick 339y O2 + plate A, replaces set 325 B1): every gap is the same, measured from the real text; the divider sits
# in the middle of the first gap; the plate ends as far after the last % as it starts before "Lv" (its width follows the level)
const ODDS_X0 := 4.84 # "Lv" from the tag's left edge = under the first letter of the button names
const ODDS_GAP := 9.0

func _fit_odds_tag() -> void:
	if not odds_row.sort_children.is_connected(_place_odds):
		odds_row.sort_children.connect(_place_odds) # the row sets the heights, _place_odds the x positions after it
	_place_odds()

func _place_odds() -> void:
	if not is_inside_tree(): # filled before the screen is shown: the row's first sort calls this again
		return
	var vp := get_viewport()
	if not vp.size_changed.is_connected(_place_odds): # another window size = other whole pixels
		vp.size_changed.connect(_place_odds, CONNECT_DEFERRED)
	var x := ODDS_X0 - odds_row.position.x
	var k := maxf(get_viewport().get_final_transform().get_scale().x, 0.01) # screen pixels per UI unit
	var gx := odds_row.global_position.x
	var div: Control = null
	for ch: Control in odds_row.get_children():
		if ch.name == "OddsDiv":
			div = ch
			continue
		var w := ch.get_combined_minimum_size().x
		ch.position.x = roundf((gx + x) * k) / k - gx # whole screen pixels: the five gems draw alike
		ch.size.x = w
		x += w + ODDS_GAP
	if div != null: # whole screen pixels, else it draws 2 or 3 px wide by chance
		var dw := maxf(roundf(k), 1.0) / k
		var mid := odds_lv.position.x + odds_lv.size.x + ODDS_GAP / 2.0
		div.size.x = dw
		div.position.x = roundf((gx + mid - dw / 2.0) * k) / k - gx
	var pad_r := ODDS_X0 + float(odds_tag.get("grow_left")) - float(odds_tag.get("grow_right"))
	var tw := x - ODDS_GAP + odds_row.position.x + pad_r
	for n: Control in [odds_btn, odds_tag, odds_fill]:
		if n != null and not is_equal_approx(n.offset_right, n.offset_left + tw):
			n.offset_right = n.offset_left + tw

''' + prep[b:]

# 3. empty shop slot: the dark theme's line in both themes (the plate behind it is dark in both)
prep = sub(prep, 'var est := TH.box(Color(0, 0, 0, 0.32), TH.c("arena-line"), 10, 2, 0, 0)',
           'var est := TH.box(Color(0, 0, 0, 0.32), Color.html(str(TH.tone()["dark"].get("arena-line", "#34505e"))), 10, 2, 0, 0) # 339zr B1 (owner)')

# 4. seam dots: let the pieces of a frame sample across their seams (opt-in, only the two shop buttons)
nine = sub(nine, '@export_group("Grow (UI units, fractions OK)")\n', '''@export var open_seams := false: ## NINE: no UV clamp per piece. The clamp drops the mipmap for the pixels at a seam = dark dots on the outer edge (339zr)
	set(v):
		open_seams = v
		queue_redraw()
@export_group("Grow (UI units, fractions OK)")
''')
nine = sub(nine, "paint_nine(self, texture, r, margin_px, corner_scale, mod)", "paint_nine(self, texture, r, margin_px, corner_scale, mod, not open_seams)")
nine = sub(nine, "m: float, sc: float, mod: Color) -> void:", "m: float, sc: float, mod: Color, clip := true) -> void:")
nine = sub(nine, "Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j]), mod)", "Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j]), mod, false, clip)")
for btn in ("Reroll", "Lock"):
    for nm in ("FrameFill", "Frame"):
        h = '[node name="%s" type="Control" parent="Top/%s"]\n' % (nm, btn)
        assert scene.count(h) == 1, h
        i = scene.index(h)
        j = scene.index("\n[node", i + 5)
        scene = scene[:i] + sub(scene[i:j], "corner_scale = 0.222222\n", "corner_scale = 0.222222\nopen_seams = true\n") + scene[j:]

for p, s in ((PREP, prep), (NINE, nine), (SCENE, scene)):
    shutil.copy2(G / p, str(G / p) + TAG)
    (G / p).write_bytes((s.replace("\n", "\r\n") if crlf[p] else s).encode("utf-8"))
    print("written", p)
# 2. shield A (same size, same dark outline)
shutil.copy2(G / STEEL, str(G / STEEL) + TAG)
shutil.copyfile(HERE.parent / "s339y/shield/glyphol_A.png", G / STEEL)
print("written", STEEL)
