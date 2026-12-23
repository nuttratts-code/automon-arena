# set 339zzc: owner sheet from the shots of s342h/g (tag h1920d). python sheet_built.py <shots dir> <out png>
import sys
from PIL import Image, ImageDraw, ImageFont
D, O = sys.argv[1] + "/h1920d_", sys.argv[2]
F = lambda s: ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", s)
Z = 2
def pan(n):
    i = Image.open(D + "panel_" + n + ".png").convert("RGB"); w, h = i.size
    i = i.crop((14, 0, w - 14, h - 10)); return i.resize((i.width * Z, i.height * Z), 0)
def col(items, cols, W, title):
    cw = max(i.width for _, i in items); ch = max(i.height for _, i in items); rows = -(-len(items) // cols)
    o = Image.new("RGB", (W, 64 + rows * (ch + 46)), (30, 35, 44)); d = ImageDraw.Draw(o); d.text((16, 14), title, font=F(28), fill=(255, 214, 120))
    g = (W - cols * cw) // (cols + 1)
    for k, (t, i) in enumerate(items):
        x, y = g + (k % cols) * (cw + g), 64 + (k // cols) * (ch + 46)
        d.text((x + cw / 2, y + 16), t, font=F(22), fill="white", anchor="mm"); o.paste(i, (x + (cw - i.width) // 2, y + 34))
    return o
W = 4 * 470 + 5 * 14
a = col([("1 ดาว", pan("WN-2_1")), ("2 ดาว", pan("WN-2_2")), ("3 ดาว ยังไม่เคยแปลง", pan("WN-2_3lock")), ("3 ดาว เคยแปลงแล้ว", pan("WN-2_3open"))], 4, W, "1) การ์ดในแผงรายละเอียด (ซูม ×2 จากเกม)")
L = []
for i in ("SF-6", "WY-6", "HL-8", "PL-5"):
    L += [("ยังไม่เคย", pan(i + "_3lock")), ("เคยแล้ว", pan(i + "_3open"))]
b = col(L, 4, W, "2) เผ่าอื่น 3 ดาว")
bi = Image.open(D + "bench.png").convert("RGB"); k = (W - 40) / bi.width; bi = bi.resize((int(bi.width * k), int(bi.height * k)), Image.LANCZOS)
c = col([("", bi)], 1, W, "3) การ์ดม้านั่ง 3 ดาว")
h = [Image.open(D + "hand_" + n + ".png").convert("RGB") for n in ("bench", "bench_card", "field", "field_card")]
e = col(list(zip(("จากม้านั่ง (เป็นตัว)", "จากม้านั่ง (เป็นการ์ด)", "จากสนาม (เป็นตัว)", "จากสนาม (เป็นการ์ด)"), h)), 4, W, "4) ตอนลาก 3 ดาว")
o = Image.new("RGB", (W, a.height + b.height + c.height + e.height), (30, 35, 44)); y = 0
for p in (a, b, c, e): o.paste(p, (0, y)); y += p.height
o.save(O, optimize=True); print(o.size)
