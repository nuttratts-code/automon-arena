# set 339zv K, owner: "แก้แต่สี ไม่ต้องขยับ" = colour only: the "cannot pay" red = the Reroll price red (GF_RED). Price + coin stay where they are.
# python -I apply_card.py <game root>   Writes *.bak-s339zv.
import re, shutil, sys
from pathlib import Path
G = Path(sys.argv[1])

def bak(p):
    b = p.with_name(p.name + ".bak-s339zv")
    if not b.exists(): shutil.copy2(p, b)

p = G / "data/ui_shop/shop_theme.tres"; s = p.read_bytes().decode("utf8")
s, n = re.subn(r"CardPriceCant/colors/font_color = Color\([^)]*\)", "CardPriceCant/colors/font_color = Color(1, 0.502, 0.439, 1)", s)
assert n == 1
bak(p); p.write_bytes(s.encode("utf8"))
print("OK", G)
