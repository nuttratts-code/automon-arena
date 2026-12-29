import sys
from PIL import Image, ImageDraw, ImageFont
# sheet.py <out> <cols> <cell w> <img[:label]>...
out, cols, w = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
f = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 20)
ims = []
for a in sys.argv[4:]:
    p, _, l = a.partition("|")
    im = Image.open(p).convert("RGB")
    ims.append((im.resize((w, round(im.height * w / im.width)), Image.LANCZOS), l or p.replace("\\", "/").split("/")[-1]))
h = max(i.height for i, _ in ims) + 28
rows = -(-len(ims) // cols)
s = Image.new("RGB", (cols * w + (cols - 1) * 6, rows * h), "#15161a")
d = ImageDraw.Draw(s)
for k, (i, l) in enumerate(ims):
    x, y = (k % cols) * (w + 6), (k // cols) * h
    d.text((x + 6, y + 1), l, font=f, fill="#fff")
    s.paste(i, (x, y + 28))
s.save(out)
