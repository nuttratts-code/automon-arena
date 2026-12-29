# set 339zzd sheet: bench 5 cards vs 6 cards (sample game s342h/g, 1920x1061) + the English 1600x900 one. python -I sheet.py <shots dir> <out.png>
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
S, O = Path(sys.argv[1]), Path(sys.argv[2])
F = "C:/Windows/Fonts/leelawad.ttf"
if not Path(F).exists():
    F = "C:/Windows/Fonts/tahoma.ttf"
f = ImageFont.truetype(F, 26)
rows = [
    ("มี 5 ใบ: ไม่ซ้อน (เกมตัวอย่าง s342h ที่ 1920)", "h1920_five.png", (0, 800, 1920, 1061)),
    ("มี 6 ใบ: ใบถัดไปบังขอบขวาราว 16 จุด · ม้านั่ง 6/6", "h1920_six.png", (0, 800, 1920, 1061)),
    ("มี 6 ใบ พร้อมดาว 1–3", "h1920_stars_full.png", (0, 800, 1920, 1061)),
    ("ซูม ×2: ส่วนที่ใบถัดไปบัง", "h1920_stars_full.png", (580, 815, 1540, 1055)),
]
pics = []
for t, n, box in rows:
    im = Image.open(S / n).convert("RGB").crop(box)
    if im.width < 1920:
        im = im.resize((im.width * 2, im.height * 2), Image.NEAREST)
    pics.append((t, im))
H = sum(p.height + 52 for _, p in pics) + 10
sh = Image.new("RGB", (1940, H), (30, 34, 42))
d = ImageDraw.Draw(sh)
y = 8
for t, p in pics:
    d.text((12, y), t, font=f, fill=(255, 215, 110))
    y += 42
    sh.paste(p, (10, y))
    y += p.height + 10
sh.save(O)
print(sh.size)
