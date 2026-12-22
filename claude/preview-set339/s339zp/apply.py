"""set 339zp: shop-page look of r38port (339zm-zo) into the newest sample game (shop page only).
usage: python -I apply.py <game root>   (first a test copy, later s342h/g itself)
Every old string must exist exactly once; nothing is written when one is missing. Files keep CRLF.
Left out on purpose: popups, rune offer, tribe icons (other pages, owner "one page at a time")."""
import re, shutil, subprocess, sys
from pathlib import Path

G = Path(sys.argv[1])
R = Path("D:/GitHub/automon-scratch/r38port")
TAG = ".bak-s339zp"
TEX = ["s339zm_panel", "s339zm_odds", "s339zm_strip", "s339zm_band"]
CARDS = ["card_frame_mute", "card_frame_r-unc", "card_frame_r-legend"]


def rd(p):
    return (G / p).read_bytes().decode("utf-8").replace("\r\n", "\n")


def sub(s, old, new):
    assert s.count(old) == 1, (s.count(old), old[:80])
    return s.replace(old, new)


def port_src(p):
    return (R / "godot" / p).read_bytes().decode("utf-8").replace("\r\n", "\n")


def block(s, name, parent):
    m = re.search(r'\[node name="%s" type="[A-Za-z]+" parent="%s"[^\]]*\]\n(?:.*\n)*?(?=\n?\[|\Z)' % (name, re.escape(parent)), s)
    assert m, name
    return m.group(0)


out = {}
# 1. scene: the changed shop nodes are identical in both games before 339zn -> take r38port's blocks
sc = rd("scenes/prep_layout.tscn")
ps = port_src("scenes/prep_layout.tscn")
old = subprocess.run(["git", "-C", str(R), "show", "b6ac0f5d:godot/scenes/prep_layout.tscn"], capture_output=True, check=True).stdout.decode("utf-8").replace("\r\n", "\n")
heads = re.findall(r'\[node name="([^"]+)" type="[A-Za-z]+" parent="([^"]+)"', ps)
done = []
for n, par in heads:
    if n == "Q1Band":
        continue
    a, b = block(old, n, par), block(ps, n, par)
    if a != b:
        cur = block(sc, n, par)
        assert cur == a, ("sample node differs", n, par)
        sc = sub(sc, a, b)
        done.append(n)
ext = "".join(l + "\n" for l in ps.split("\n") if l.startswith("[ext_resource") and 'id="339zm_' in l)
assert ext.count("\n") == 4
last = [l for l in sc.split("\n") if l.startswith("[ext_resource")][-1]
sc = sub(sc, last + "\n", last + "\n" + ext)
band = block(ps, "Q1Band", "Tray/RoundBox").rstrip("\n") + "\n\n"
first_child = re.search(r'\[node name="[^"]+" type="[A-Za-z]+" parent="Tray/RoundBox"', sc)
sc = sc[: first_child.start()] + band + sc[first_child.start():]
out["scenes/prep_layout.tscn"] = sc
print("scene nodes:", done, "+ Q1Band")

# 2. round box places the band; the lives NUMBER ends the box here (r38port has only the heart)
rb = rd("scripts/ui/round_box.gd")
rb = sub(rb, '@export_group("Water")\n', '@export var band_pad := 12.66      # 339zn Q1 band: 16 px over/under the dividers + 12 px soft edge (1920 px) = 28 px\n@export var band_fade := 9.5       # 339zp: lives number end -> 0 at the first bench card\'s painted edge (K2 gap 5.43 + card art inset 4.07)\n@export_group("Water")\n')
tail = "\t\tx += gap\n\nfunc _ink_w("
rb = sub(rb, tail, "\t\tx += gap\n"
    "\tvar bd := get_node_or_null(\"Q1Band\") as Control # 339zn Q1: screen left edge -> lives number (heart when there is none) + band_fade, centred on the dividers\n"
    "\tif bd:\n"
    "\t\tvar ln := get_node_or_null(\"LivesNum\") as Control\n"
    "\t\tvar last: Control = ln if ln else li\n"
    "\t\tvar x0: float = (get_global_transform().affine_inverse() * Vector2.ZERO).x\n"
    "\t\tvar bh := dh + 2.0 * band_pad\n"
    "\t\tvar r := Rect2(x0, yc - bh / 2.0, last.position.x + last.size.x + band_fade - x0, bh)\n"
    "\t\tif not bd.position.is_equal_approx(r.position) or not bd.size.is_equal_approx(r.size):\n"
    "\t\t\tbd.position = r.position; bd.size = r.size\n"
    "\nfunc _ink_w(")
out["scripts/ui/round_box.gd"] = rb

# 3. K2 (owner 339ze): the hand's left gap counts from the lives number, half the gap; Fight side stays
bh = rd("scripts/ui/bench_hand.gd")
bh = sub(bh, '\tvar info := get_node_or_null(info_path) as Control\n', '\tvar info := get_node_or_null(info_path) as Control\n'
    '\tvar num := get_node_or_null(String(info_path) + "Num") as Control # 339zp K2: LivesNum is made at run time by round_box.gd; the editor has only the heart\n')
bh = sub(bh, '\tvar lo: float = (inv * info.get_global_rect().end).x + gap\n', '\tvar lo: float = (inv * (num if num else info).get_global_rect().end).x + (gap * 0.5 if num else gap)\n')
out["scripts/ui/bench_hand.gd"] = bh

# 4. quiet "next round" and 0 % (set 402 spot 3)
out["data/ui_shop/shop_theme.tres"] = None
th = rd("data/ui_shop/shop_theme.tres")
pt = port_src("data/ui_shop/shop_theme.tres")
odds0 = "".join(l + "\n" for l in pt.split("\n") if re.match(r"Odds[A-Za-z]+0/", l))
assert odds0.count("\n") == 10
th = sub(th, 'ShopNext/base_type = &"Label"\n', odds0 + 'ShopNext/base_type = &"Label"\n')
new_next = re.search(r"ShopNext/colors/font_color = .*\n", pt).group(0)
th = sub(th, re.search(r"ShopNext/colors/font_color = .*\n", th).group(0), new_next)
out["data/ui_shop/shop_theme.tres"] = th
pr = rd("scripts/ui/prep.gd")
pr = sub(pr, '\t\tl.theme_type_variation = StringName(ODDS_VAR.get(tok, "OddsMute"))\n',
    '\t\tvar none := float(odds[r]) <= 0.0 # set 402 spot 3 A1: 0 % is quiet (darker number + gem), back to full colour above 0\n'
    '\t\tl.theme_type_variation = StringName(ODDS_VAR.get(tok, "OddsMute") + ("0" if none else ""))\n'
    '\t\t(it.get_node("Gem") as TextureRect).self_modulate = Color(0.5, 0.5, 0.5) if none else Color.WHITE\n')
out["scripts/ui/prep.gd"] = pr

for p, s in out.items():
    f = G / p
    shutil.copy2(f, str(f) + TAG)
    f.write_bytes(s.replace("\n", "\r\n").encode("utf-8"))
for t in TEX:
    for e in (".png", ".png.import"):
        shutil.copy2(R / "godot/data/ui_shop" / (t + e), G / "data/ui_shop" / (t + e))
for c in CARDS:
    f = G / "data/ui_shop" / (c + ".png")
    shutil.copy2(f, str(f) + TAG)
    shutil.copy2(R / "godot/data/ui_shop" / (c + ".png"), f)
print("written:", list(out), TEX, CARDS)
