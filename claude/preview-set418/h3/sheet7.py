# set 418m: gold cards 1:1, under each card the 36 px picture, the name, and the OTHER version of the two Flow drew (x3). python sheet7.py <out.jpg> <title> "ID,ID,ID" ...
import json, re, sys
from PIL import Image, ImageDraw, ImageFont
F = lambda n: ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", n)
C = json.load(open("cards.json", encoding="utf-8")); BG = (13, 20, 30); INK = (235, 228, 210); DIM = (150, 158, 168)
box = {m[1]: list(map(int, m[2].split())) for m in re.finditer(r"ROW (\S+) ([\d ]+)", open("mock.log", encoding="utf-8", errors="ignore").read())}
same = lambda a, b: a.size == b.size and a.tobytes() == b.tobytes()
rows = []
for g in (g.split(",") for g in sys.argv[3:]):
    k = "-".join(g); x0, y0, x1, y1 = box[k]; rows.append((g, Image.open("out/h-%s.png" % k).convert("RGB").crop((x0 - 6, y0 - 4, x1 + 6, y1 - 104))))
o = Image.new("RGB", (1330, 70 + sum(r.height + 138 for _, r in rows)), BG); d = ImageDraw.Draw(o); d.text((30, 14), sys.argv[2], font=F(30), fill=INK); y = 66
for g, r in rows:
    o.paste(r, (28, y)); y += r.height + 8
    for n, i in enumerate(g):
        x = 34 + n * 427; s = Image.open("px-%s.png" % i).convert("RGBA"); b = Image.new("RGBA", (36, 36)); b.paste(s, ((36 - s.width) // 2, 35 - s.height)); o.paste(b, (x + 6, y + 4), b)
        a, e = (Image.open("px-%s%s.png" % (i, v)).convert("RGBA") for v in "ab"); q = e if a.size == s.size and sum(p != t for p, t in zip(a.getdata(), s.getdata())) < 5 else a
        q = q.resize((q.width * 3, q.height * 3), 0); o.paste(q, (x + 395 - q.width, y + 4), q)
        d.text((x + 54, y - 2), "%s  %s" % (i, C[i]["name"]), font=F(22), fill=INK); d.text((x + 54, y + 28), C[i]["eff"], font=F(16 if d.textlength(C[i]["eff"], font=F(18)) > 220 else 18), fill=DIM); d.text((x + 54, y + 60), "ขวา = อีกแบบที่วาดได้", font=F(16), fill=DIM)
    y += 130
o.crop((0, 0, 1330, y)).save(sys.argv[1], quality=93); print(sys.argv[1], (1330, y))
