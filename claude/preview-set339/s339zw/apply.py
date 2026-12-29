# set 339zw: the owner's 339zv picks for the food offer page: R2 gold rune cards + W1 "อาหาร" (Thai) + the painted plates' import settings.
# Runs ON TOP of ../s339zv/apply.py + ../s339zv/apply_card.py.   python -I apply.py <game root> [<game that already imported the 4 plates>]
# With the 2nd argument the .import files + imported textures are copied from there (no headless import beside the owner's open editor).
# Undo = *.bak-s339zw beside each changed file.
import glob, os, re, shutil, sys
from pathlib import Path
G = Path(sys.argv[1])
SRC = Path(sys.argv[2]) if len(sys.argv) > 2 else None
TAG = ".bak-s339zw"
PLATES = ["s339zm_pop_560", "s339zm_pop_780", "s339zm_btn", "s339zm_btn_s"]

def rd(p): return p.read_bytes().decode("utf8")
def wr(p, s):
    b = p.with_name(p.name + TAG)
    if not b.exists(): shutil.copy2(p, b)
    p.write_bytes(s.encode("utf8"))
def one(s, a, b, what):
    assert s.count(a) == 1, (what, s.count(a))
    return s.replace(a, b)

# 1 pop_skin.gd: the gold card plate
p = G / "scripts/ui/pop_skin.gd"; s = rd(p)
if "static func card(" not in s:
    s = one(s, "# every normal button under root (call again after new content is added)\n", '''# 339zw (owner R2): a card with something to press inside = the same gold plate as the buttons (frame rule 339ze). pad = content margin
static func card(panel: PanelContainer, pad: float) -> Control:
	var e := StyleBoxEmpty.new()
	for s in 4:
		e.set_content_margin(s, pad)
	panel.add_theme_stylebox_override("panel", e)
	var f: Control = NF.new()
	f.name = "CardFrame"
	f.texture = BTN
	f.margin_px = 60.0
	f.corner_scale = 1.0 / PX
	f.grow_left = pad
	f.grow_right = pad
	f.grow_top = pad
	f.grow_bottom = pad
	f.open_seams = true # 339zr: no dark dots at the seams
	f.show_behind_parent = true
	panel.add_child(f)
	return f

# every normal button under root (call again after new content is added)
''', "card")
    wr(p, s)
# 2 rune_offer.gd: the cards use it
p = G / "scripts/ui/rune_offer.gd"; s = rd(p)
a = '	card.add_theme_stylebox_override("panel", TH.box(TH.c("soft"), TH.c("line"), 8, 1, 7, 7))\n'
if "SKIN.card(card" not in s:
    s = one(s, a, "	SKIN.card(card, 9.0) # 339zw R2: gold plate, was the blue-grey code box\n", "card box")
    a = '	b.add_theme_font_size_override("font_size", 13)\n	b.pressed.connect(func() -> void:\n		if r.get("eff") == "flag":\n'
    s = one(s, a, a.replace("	b.pressed", '	b.add_theme_stylebox_override("normal", TH.box(TH.c("panel"), TH.c("line"), 8, 1, 8)) # 339zw: 8 beside the text (theme 12, SKIN.buttons reads it): the English "Pick, then choose a tribe" made its card wider than the others\n	b.pressed'), "pick margin")
    wr(p, s)
# 3 words (W1, this page only)
TH = {
    "offer_win": "ชนะ! เลือกอาหารฟรี 1 อย่าง", "offer_boss": "ชนะบอส! เลือกอาหารฟรี 1 อย่าง",
    "offer_sc": "โอกาสสุดท้าย! เลือกอาหารตำนานฟรี 1 อย่าง", "offer_pick": "เลือกอันนี้",
    "offer_pick_flag": "เลือกอันนี้ แล้วเลือกเผ่า", "offer_back": "← กลับไปเลือกอาหาร", "offer_skip": "ไม่รับอาหาร",
    "m_offer_first": 'เลือกอาหารรางวัลก่อน (หรือกด \\"ไม่รับอาหาร\\")'}
p = G / "data/ui_th.json"; s = rd(p); s0 = s
for k, v in TH.items():
    s, n = re.subn(r'(?m)^("%s": )"(?:[^"\\]|\\.)*"' % k, lambda m: m.group(1) + '"' + v + '"', s)
    assert n == 1, (k, n)
if s != s0: wr(p, s)
p = G / "data/ui_en.json"; s = rd(p)
if '"m_offer_first"' not in s:
    wr(p, one(s, '"offer_skip": "Take none",\n', '"offer_skip": "Take none",\n"m_offer_first": "Pick your free food first (or press \\"Take none\\")",\n', "en"))
# 4 the plates were baked for mipmaps (339zm, r38port .import); 339zv copied only the .png → Godot's default = no mipmaps
UI = G / "data/ui_shop"
for n in PLATES:
    f = UI / f"{n}.png.import"
    if SRC:
        shutil.copyfile(SRC / "data/ui_shop" / f.name, f)
        fs = glob.glob(str(SRC / ".godot/imported" / f"{n}.png-*")); assert fs, n
        for x in fs: shutil.copyfile(x, G / ".godot/imported" / os.path.basename(x))
    else:
        s = rd(f); s2 = s.replace("mipmaps/generate=false", "mipmaps/generate=true"); assert "mipmaps/generate=true" in s2
        if s2 != s: wr(f, s2)
print("OK", G)
