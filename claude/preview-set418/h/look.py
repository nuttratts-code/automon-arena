# contact sheet for Claude's own check: x6 on the card colour + 36 px. python look.py out.png <id> ...
import sys
from PIL import Image, ImageDraw
ids = sys.argv[2:]; n = 6; rows = -(-len(ids) // n)
o = Image.new("RGB", (n * 270, rows * 280), (15, 24, 34)); d = ImageDraw.Draw(o)
for k, i in enumerate(ids):
    x, y = k % n * 270, k // n * 280; im = Image.open("px-%s.png" % i); b = im.resize((im.width * 6, im.height * 6), 0)
    o.paste(b, (x + 4, y + 250 - b.height), b); o.paste(im, (x + 226, y + 212), im); d.text((x + 6, y + 260), i, fill=(255, 255, 255))
o.save(sys.argv[1])
