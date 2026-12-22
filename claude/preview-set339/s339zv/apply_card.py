# set 339zv K1: shop card price + coin 1 UI unit up (= on the name's base line) + the "cannot pay" red = the Reroll price red (GF_RED).
# python -I apply_card.py <game root>   Writes *.bak-s339zv. Needs the shop_card.tscn tab closed in the owner's editor.
import re, shutil, sys
from pathlib import Path
G = Path(sys.argv[1])

def bak(p):
    b = p.with_name(p.name + ".bak-s339zv")
    if not b.exists(): shutil.copy2(p, b)

p = G / "scenes/shop_card.tscn"; s = p.read_bytes().decode("utf8")
for node, pairs in {"Coin": [("offset_top = -11.25", "offset_top = -12.25"), ("offset_bottom = -4.95", "offset_bottom = -5.95")],
                    "Price": [("offset_top = -14.55", "offset_top = -15.55"), ("offset_bottom = 0.45", "offset_bottom = -0.55")]}.items():
    i = s.index(f'[node name="{node}"'); j = s.index("[node ", i + 5); b = s[i:j]
    for a, c in pairs:
        assert b.count(a) == 1, (node, a)
        b = b.replace(a, c)
    s = s[:i] + b + s[j:]
bak(p); p.write_bytes(s.encode("utf8"))
p = G / "data/ui_shop/shop_theme.tres"; s = p.read_bytes().decode("utf8")
s, n = re.subn(r"CardPriceCant/colors/font_color = Color\([^)]*\)", "CardPriceCant/colors/font_color = Color(1, 0.502, 0.439, 1)", s)
assert n == 1
bak(p); p.write_bytes(s.encode("utf8"))
print("OK", G)
