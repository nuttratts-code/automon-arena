# s347 r8d sheet: shop shots per placement variant, zones (yellow) + panel (red) drawn from the tool's R8D_ lines.
# Run: python -I r8d-sheet.py <shots.log> <raw dir> <out dir> <font dir>
import sys, re, os
from PIL import Image, ImageDraw, ImageFont
log, raw, out, F = sys.argv[1:5]
def font(n, s): return ImageFont.truetype(os.path.join(F, n), s)
rect = lambda m: [float(v) for v in m]
R = r"\[P: \(([\d.]+), ([\d.]+)\), S: \(([\d.]+), ([\d.]+)\)\]"
zones, panel = {}, {}
for ln in open(log, encoding="utf-8"):
    m = re.match(r"R8D_PANEL (\S+) .*px=" + R, ln)
    if m: panel[m.group(1).split(":")[0]] = rect(m.groups()[1:])
    m = re.match(r"R8D_ZONE (\S+) (\d) (\d) px=" + R, ln)
    if m: zones.setdefault(m.group(1).split(":")[0], []).append(rect(m.groups()[3:]))
TIT = {"none": ("A1a อย่างเดียว", "แผงกลับที่เดิม ตัวยังอยู่ที่เดิม → ช่องแตะคอลัมน์หน้ามุดใต้แผง"),
       "B1": ("B1 ตัดช่องแตะคอลัมน์ขวา", "ตัวอยู่ที่เดิม ช่องแตะจบที่ขอบแผง · ตัวหน้าใกล้ยังถูกแผงบังบางส่วน"),
       "B2": ("B2 เลื่อนทั้ง 6 ช่องไปซ้าย", "ระยะห่างเท่าเดิม · ตัวหลังสุดชิดขอบซ้ายขึ้น · หน้าสู้เปลี่ยนด้วย"),
       "B3": ("B3 บีบระยะคอลัมน์", "คอลัมน์หลังอยู่ที่เดิม ช่องแคบลง ~13% · หน้าสู้เปลี่ยนด้วย"),
       "B4": ("B4 ผสม B2 + B3 ครึ่งๆ", "เลื่อนซ้ายครึ่ง + บีบช่อง ~6% · หน้าสู้เปลี่ยนด้วย")}
def draw(v, path):
    im = Image.open(os.path.join(raw, "s1600_r8d_%s.png" % v)).convert("RGB")
    d = ImageDraw.Draw(im)
    for x, y, w, h in zones[v]:
        d.rectangle([x, y, x + w, y + h], outline=(255, 214, 40), width=3)
    x, y, w, h = panel[v]
    d.rectangle([x, y, x + w, y + h], outline=(255, 60, 60), width=4)
    im.save(path)
    return im
os.makedirs(out, exist_ok=True)
order = ["none", "B1", "B2", "B3", "B4"]
tiles = [draw(v, os.path.join(out, "s347r8d-%d-%s.png" % (i + 1, v))) for i, v in enumerate(order)]
TW, TH, HD = 800, 450, 70
sheet = Image.new("RGB", (TW * 2 + 30, (TH + HD) * 3 + 20), (18, 24, 30))
d = ImageDraw.Draw(sheet)
before = Image.open(os.path.join(out, "..", "r8c", "s347r8c-1-panel-over-edge.png")).convert("RGB")
cells = [("ก่อน (r8c)", "แผงล้นขอบขวา 94 px", before)] + [(TIT[v][0], TIT[v][1], t) for v, t in zip(order, tiles)]
for i, (a, b, im) in enumerate(cells):
    cx, cy = 10 + (i % 2) * (TW + 10), 10 + (i // 2) * (TH + HD)
    d.text((cx, cy), a, font=font("IBMPlexSansThai-Bold.ttf", 26), fill=(255, 232, 160))
    d.text((cx, cy + 34), b, font=font("IBMPlexSansThai-Regular.ttf", 20), fill=(210, 220, 228))
    sheet.paste(im.resize((TW, int(im.height * TW / im.width)), Image.LANCZOS).crop((0, 0, TW, TH)), (cx, cy + HD - 4))
sheet.save(os.path.join(out, "s347r8d-0-sheet.png"))
print("sheet", sheet.size)
