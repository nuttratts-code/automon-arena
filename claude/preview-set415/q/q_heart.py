# 415q: the heart of "max HP" in red = max HP lost (same dots, only the hue). usage: python -I q_heart.py <game root>
import sys, colorsys
from PIL import Image
r = sys.argv[1] + "/data/ui_icons/"
assert "s415q" in r
im = Image.open(r + "px12s_hp.png").convert("RGBA")
print(im.size, sorted(im.getcolors(), reverse=True)[:8])
for y in range(im.height):
    for x in range(im.width):
        R, G, B, A = im.getpixel((x, y))
        h, s, v = colorsys.rgb_to_hsv(R / 255, G / 255, B / 255)
        if A and s > 0.15: im.putpixel((x, y), tuple(round(c * 255) for c in colorsys.hsv_to_rgb(0.985, s, v)) + (A,))
im.save(r + "px12s_hpcut.png")
