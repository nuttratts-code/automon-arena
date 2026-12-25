# set 407t: sheets of the panel crops.   python -I sheet407t.py <shots dir (th, en)> <out dir>
import sys
from PIL import Image, ImageDraw, ImageFont

src, out = sys.argv[1], sys.argv[2]
OWN, FOE = (1306, 260, 1890, 834), (28, 260, 612, 834)
F = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 26)


def sheet(name, cells, cols):
    w, h = OWN[2] - OWN[0], OWN[3] - OWN[1]
    rows = -(-len(cells) // cols)
    im = Image.new("RGB", (cols * (w + 16) + 16, rows * (h + 56) + 16), (24, 28, 34))
    d = ImageDraw.Draw(im)
    for i, (f, box, t) in enumerate(cells):
        x, y = 16 + (i % cols) * (w + 16), 8 + (i // cols) * (h + 56)
        d.text((x, y), t, font=F, fill=(240, 222, 170))
        im.paste(Image.open(f"{src}/{f}.png").convert("RGB").crop(box), (x, y + 44))
    im.save(f"{out}/{name}.jpg", quality=93)


sheet("s407t-0-pages", [
    ("th/4", OWN, "หน้า 1 (เปิดมาเจอเลย)"),
    ("th/4_p", OWN, "หน้า 2 (กดลูกศร)"),
    ("th/7", FOE, "ศัตรูที่ไม่มีอะไรติดตัว · หน้า 1"),
    ("th/7_p", FOE, "ศัตรูตัวเดียวกัน · หน้า 2"),
], 2)
sheet("s407t-1-cases", [
    ("th/4_1", OWN, "หน้า 2 · กดดาวอื่น"),
    ("th/4_pf", OWN, "หน้า 1 · กดอาหาร"),
    ("th/5", OWN, "ตัวที่ล้มแล้ว · หน้า 1"),
    ("en/4", OWN, "อังกฤษ · หน้า 1"),
    ("en/4_p", OWN, "อังกฤษ · หน้า 2"),
    ("en/7", FOE, "อังกฤษ · ไม่มีสถานะ"),
], 3)
