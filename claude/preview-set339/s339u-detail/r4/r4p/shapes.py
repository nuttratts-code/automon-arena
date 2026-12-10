# r4p: badge shape sketches (schematic, true proportions from r4o: plate 20.3 UI, line 2.13, cut 6.39, gem 11)
import sys
from PIL import Image, ImageDraw, ImageFont
OUT = sys.argv[1]
F = ImageFont.truetype(r"C:/Windows/Fonts/tahoma.ttf", 20)
K = 6; SS = 4; s = 20.30; t = 2.13; cp = 6.39; g = 11.0; cg = g * 32 / 96
X0, X1, Y0, Y1 = -60, 60, -24, 30
BG, FILL, LINE, GEM, GEMH = (88, 104, 84), (36, 50, 66), (112, 160, 220), (70, 130, 220), (170, 210, 250)
def P(x, y): return ((x - X0) * K * SS, (y - Y0) * K * SS)
def house(cx, cy, w, c):   # square w, TL + BR corners cut by c
    h = w / 2
    return [P(cx - h + c, cy - h), P(cx + h, cy - h), P(cx + h, cy + h - c), P(cx + h - c, cy + h), P(cx - h, cy + h), P(cx - h, cy - h + c)]
def ins(c, d): return c - d * (2 ** 0.5 - 1)   # inset of a 45° cut corner
def sketch(kind):
    W, H = (X1 - X0) * K * SS, (Y1 - Y0) * K * SS
    im = Image.new("RGB", (W, H), BG); d = ImageDraw.Draw(im)
    if kind == "B3": cy = -t / 2 + s / 2
    else: cy = 0.0
    panel_o = [P(X0 - 5, -t / 2), P(X1 + 5, -t / 2), P(X1 + 5, Y1 + 5), P(X0 - 5, Y1 + 5)]
    panel_i = [P(X0 - 5, t / 2), P(X1 + 5, t / 2), P(X1 + 5, Y1 + 5), P(X0 - 5, Y1 + 5)]
    plate_o = house(0, cy, s, cp); plate_i = house(0, cy, s - 2 * t, ins(cp, t))
    if kind == "B2":
        d.polygon(panel_o, LINE); d.polygon(plate_o, LINE); d.polygon(panel_i, FILL); d.polygon(plate_i, FILL)
    else:
        d.polygon(panel_o, LINE); d.polygon(panel_i, FILL); d.polygon(plate_o, LINE); d.polygon(plate_i, FILL)
    d.polygon(house(0, cy, g, cg), GEM); d.polygon(house(-1.2, cy - 1.2, g * 0.45, cg * 0.45), GEMH)
    return im.resize((W // SS, H // SS), Image.LANCZOS)
rows = [("B1 · ป้ายเป็นชิ้นของตัวเอง (กรอบป้ายครบรอบ) | เส้นกรอบแผงวิ่งมาชนข้างป้ายแล้วหยุด · กลางป้ายอยู่บนเส้น", "B1"),
        ("B2 · กรอบเดียวกัน: เส้นกรอบแผงนูนขึ้นห่อครึ่งบนของป้ายพอดี | ไม่มีเส้นคั่นใต้เพชร · กลางป้ายอยู่บนเส้น", "B2"),
        ("B3 · ป้ายห้อยใต้เส้น: เส้นกรอบแผงตรงยาว | ขอบบนป้าย = เส้นกรอบ · ไม่มีอะไรโผล่เหนือแผง", "B3")]
ims = [(t_, sketch(k)) for t_, k in rows]
Wd = max(i.width for _, i in ims) + 20; Hd = sum(i.height + 72 for _, i in ims) + 80
sh = Image.new("RGB", (Wd, Hd), (22, 22, 26)); d = ImageDraw.Draw(sh); y = 8
d.text((10, y), "ภาพร่างทรงป้ายเพชร (สัดส่วนจริงจาก r4o ×6 · สีสมมุติ ยังไม่ใช่ภาพ mock)", fill=(235, 235, 235), font=F); y += 28
d.text((10, y), "เขียว = ฉากด้านหลัง · น้ำเงินเข้ม = พื้นแผง", fill=(235, 235, 235), font=F); y += 40
for t_, i in ims:
    
    for ln in t_.split(" | "):
        d.text((10, y), ln, fill=(235, 235, 235), font=F); y += 28
    y += 4; sh.paste(i, (10, y)); y += i.height + 8
sh.save(f"{OUT}/s339u4p-badge-shapes.png"); print(sh.size)
