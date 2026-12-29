# set 411zx: sheet old (zw/new) above new (zw/zx), the 6 moments that matter + a look at small, wide, boss
import sys
from PIL import Image, ImageDraw, ImageFont
new = sys.argv[1] if len(sys.argv) > 1 else "zx"
f = ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", 22)
b = (100, 400, 560, 690)
z = 1.5
w, h = int((b[2] - b[0]) * z), int((b[3] - b[1]) * z)
rows = [("new", "เก่า", [40, 120, 180]), (new, "ใหม่", [40, 120, 180]), ("new", "เก่า", [260, 350, 550]), (new, "ใหม่", [260, 350, 550])]
S = Image.new("RGB", (3 * (w + 6), 4 * (h + 36)), (24, 24, 28))
d = ImageDraw.Draw(S)
for r, (l, t, ms) in enumerate(rows):
    for c, m in enumerate(ms):
        S.paste(Image.open(f"zw/{l}/f1/a_{m}.png").convert("RGB").crop(b).resize((w, h), Image.LANCZOS), (c * (w + 6), r * (h + 36) + 34))
        d.text((c * (w + 6) + 8, r * (h + 36) + 3), f"{t} · {m/1000:.2f} วิ", font=f, fill="white" if t == "เก่า" else "#ffd84a")
S.save("zw/r50-buff-fewer.jpg", quality=92)
print(S.size)
L = [("l_small", 180), ("l_wide", 180), ("l_boss", 180), ("l_boss", 350)]
T = Image.new("RGB", (2 * 1000, 2 * 562))
for i, (c, m) in enumerate(L):
    T.paste(Image.open(f"zw/{new}/{c}/a_{m}.png").convert("RGB").resize((1000, 562), Image.LANCZOS), ((i % 2) * 1000, (i // 2) * 562))
T.save("zw/chk-zx.jpg", quality=90)
