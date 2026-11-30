# set 307 y: icon + coin fit the name strip: now (w2) / Y1 strip height / Y2 1 unit gap / Y3 2 units gap — x4 card tops, PC row, phone row. Usage: python S307y-compare.py
from PIL import Image, ImageDraw, ImageFont
F = r"D:\GitHub\automon-scratch\g286\data\fonts\IBMPlexSansThai-SemiBold.ttf"; lab = ImageFont.truetype(F, 26)
O = r"D:\GitHub\automon-scratch\out\s302_%s\8_prepH_hybrid.png"
cut = lambda tag, box: Image.open(O % tag).convert("RGB").crop(box)
def tops(tag):
    ims = [cut(tag, (x, 42, x + 216, 92)) for x in (590, 1090)]   # whole card tops (icon left, coin right)
    o = Image.new("RGB", (2 * 216 + 4, 50), (24, 28, 36)); [o.paste(im, (i * 220, 0)) for i, im in enumerate(ims)]
    return o.resize((o.width * 3, o.height * 3), Image.NEAREST)
def fit(im, ww): return im.resize((ww, int(im.height * ww / im.width)), Image.LANCZOS if im.width > ww else Image.NEAREST)
w = 1272
LV = [("s307w2_pc", "s307w2_ph", "ตอนนี้ (กลางแถบชื่อ)"), ("s307y_1", "s307y_ph_1", "Y1 สูงเท่าแถบพอดี"),
      ("s307y_2", "s307y_ph_2", "Y2 เว้นขอบ 1 หน่วย"), ("s307y_3", "s307y_ph_3", "Y3 เว้นขอบ 2 หน่วย")]
blocks = []
for pc, ph, t in LV: blocks.append((t, [fit(tops(pc), w), fit(cut(pc, (580, 40, 1340, 240)), w), fit(cut(ph, (560, 20, 1500, 180)), w)]))
H = sum(44 + sum(im.height + 8 for im in ims) + 22 for _, ims in blocks)
out = Image.new("RGB", (w + 40, H + 10), (24, 28, 36)); d = ImageDraw.Draw(out); y = 10
for t, ims in blocks:
    d.text((20, y), t + "   (ซูม x3 หัวการ์ด · PC · มือถือ)", font=lab, fill=(230, 220, 160)); y += 44
    for im in ims: out.paste(im, (20, y)); y += im.height + 8
    y += 22
out.save("S307y-fit-strip.png"); print(out.size)
