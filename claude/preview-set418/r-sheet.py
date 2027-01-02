# set 418r: compare sheet now / backpack / chest. python r-sheet.py  (after r-key.py b + r-shot.sh) -> r-icons.png
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
H = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/") + "/"; R = "D:/GitHub/automon-scratch/s418-food/r/"; G3 = H + "../preview-set347/r3/gpt/S347r3-gpt1-"
F = lambda n, b=0: ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf" if not b else "C:/Windows/Fonts/LeelaUIb.ttf", n)
BG, CARD, INK, DIM = (18, 23, 31), (28, 35, 46), (244, 240, 230), (160, 170, 184)
W, CW, LX = 1860, 530, 210; im = Image.new("RGB", (W, 1420), BG); d = ImageDraw.Draw(im)
d.text((30, 18), "ไอคอนไอเทม: ของตอนนี้ เทียบกับเป้สะพายและหีบสมบัติ", font=F(32, 1), fill=INK)
ROWS = [("ใหญ่", 84, 250), ("ร้าน ขอบซ้าย\nขยาย 3 เท่า", 344, 450), ("ร้าน\nขนาดจริง", 804, 180), ("ในฉากสู้\nมุมซ้าย มุมขวา\nขยาย 2 เท่า", 994, 180), ("ปุ่มในกล่อง\nรายละเอียด\nขยาย 2 เท่า", 1184, 200)]
for t, y, h in ROWS: d.multiline_text((30, y + 14), t, font=F(22), fill=DIM, spacing=6)
def line(ic, px):
    p = Image.new("RGBA", (ic.width + 2 * px, ic.height + 2 * px)); p.alpha_composite(ic, (px, px)); a = p.split()[3].filter(ImageFilter.MaxFilter(2 * px + 1))
    o = Image.new("RGBA", p.size, (8, 10, 14, 255)); o.putalpha(a); o.alpha_composite(p); return o
def big(path, skull, hs=130):
    i = Image.open(path).convert("RGBA"); f = hs / Image.open(skull).height; return line(i.resize((round(i.width * f), round(i.height * f)), Image.LANCZOS), 3)
NEW = {"now": G3 + "cloche.png", "backpack": H + "r-big-backpack-b.png", "chest": H + "r-big-chest-b.png"}
for c, (v, name) in enumerate((("now", "ตอนนี้: ฝาครอบอาหาร"), ("backpack", "A1 เป้สะพาย"), ("chest", "A2 หีบสมบัติ"))):
    x = LX + c * (CW + 15)
    for _, y, h in ROWS: d.rounded_rectangle((x, y, x + CW, y + h), 8, fill=CARD)
    d.text((x + 16, 92), name, font=F(26, 1), fill=INK)
    fam = [big(NEW[v], G3 + "skull.png" if v == "now" else H + "r-big-skull-b.png"), big(G3 + "skull.png", G3 + "skull.png"), big(G3 + "gear.png", G3 + "skull.png")]
    gx = (CW - sum(i.width for i in fam) - 50) // 2; xx = x + gx
    for i in fam: im.paste(i, (xx, 310 - i.height), i); xx += i.width + 25
    s, b, f = (Image.open(R + v + "/%s.png" % n).convert("RGB") for n in ("shop", "box", "fight"))
    def put(src, box, k, px, py): t = src.crop(box); im.paste(t.resize((t.width * k, t.height * k), Image.NEAREST), (px, py))
    put(s, (14, 20, 180, 162), 3, x + 16, 356)
    put(s, (14, 14, 514, 174), 1, x + 15, 814)
    put(f, (36, 160, 156, 240), 2, x + 16, 1004); put(f, (1776, 160, 1896, 240), 2, x + CW - 256, 1004)
    put(b, (1310, 738, 1560, 828), 2, x + 15, 1194)
im.save(H + "r-icons.png"); print(im.size)
