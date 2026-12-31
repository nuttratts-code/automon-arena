# set 418h sheets: gold cards 1:1 + id, object and the 36 px picture under each card. python sheet6.py <out.jpg> <title> "ID,ID,ID" ...
import json, re, sys
from objs import O
from PIL import Image, ImageDraw, ImageFont
F = lambda n: ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", n)
C = json.load(open("cards.json", encoding="utf-8")); BG = (13, 20, 30); INK = (235, 228, 210); DIM = (150, 158, 168)
box = {m[1]: list(map(int, m[2].split())) for m in re.finditer(r"ROW (\S+) ([\d ]+)", open("mock.log", encoding="utf-8", errors="ignore").read())}
G = [g.split(",") for g in sys.argv[3:]]; rows = []
for g in G:
    k = "-".join(g); x0, y0, x1, y1 = box[k]; rows.append((g, Image.open("out/h-%s.png" % k).convert("RGB").crop((x0 - 6, y0 - 4, x1 + 6, y1 - 104))))
o = Image.new("RGB", (1330, 70 + sum(r.height + 84 for _, r in rows)), BG); d = ImageDraw.Draw(o); d.text((30, 14), sys.argv[2], font=F(30), fill=INK); y = 66
for g, r in rows:
    o.paste(r, (28, y)); y += r.height + 8
    for n, i in enumerate(g):
        x = 34 + n * 427; s = Image.open("px-%s.png" % i).convert("RGBA"); b = Image.new("RGBA", (36, 36)); b.paste(s, ((36 - s.width) // 2, 35 - s.height)); o.paste(b, (x + 6, y + 4), b)
        def fit(t, w, f):
            while d.textlength(t, font=F(f)) > w: f -= 1
            return F(f)
        q = Image.open("../h/px-%s.png" % i).convert("RGBA"); b = Image.new("RGBA", (36, 36)); b.paste(q, ((36 - q.width) // 2, 35 - q.height)); o.paste(b, (x + 364, y + 4), b)   # first set, to compare
        t = O[i][2] + ": " + O[i][3]
        d.text((x + 54, y - 2), "%s  %s" % (i, C[i]["name"]), font=F(20), fill=INK); d.text((x + 54, y + 24), t, font=fit(t, 300, 19), fill=DIM)
    y += 76
o.crop((0, 0, 1330, y)).save(sys.argv[1], quality=93); print(sys.argv[1], (1330, y))
