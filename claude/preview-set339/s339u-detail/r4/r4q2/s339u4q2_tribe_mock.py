# s339u-detail r4q cont.: tribe label in the detail panel — PIL mocks on the 1920 after shot (outside sample, no game edit).
from PIL import Image, ImageDraw, ImageFont
SRC = 's339u4q2-1920x1061-after.png'
FONT = 'D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-SemiBold.ttf'
base = Image.open(SRC).convert('RGB')
# find the current label (light pixels) in the top-right of the stat area
reg = (1680, 330, 1800, 368)
px = base.load()
pts = [(x, y) for x in range(*reg[0::2]) for y in range(*reg[1::2]) if sum(px[x, y]) / 3 > 170]
lx0, ly0 = min(p[0] for p in pts) - 2, min(p[1] for p in pts) - 2
lx1, ly1 = max(p[0] for p in pts) + 3, max(p[1] for p in pts) + 3
icon_w = 0
for x in range(lx0, lx1):   # icon = first light run before a gap
    if not any(sum(px[x, y]) / 3 > 170 for y in range(ly0, ly1)) and x - lx0 > 8:
        icon_w = x - lx0; break
icon = base.crop((lx0, ly0, lx0 + icon_w, ly1))
print('label', (lx0, ly0, lx1, ly1), 'icon w', icon_w)
def erase(im, box):
    w = box[2] - box[0]
    im.paste(im.crop((box[2] + 4, box[1], box[2] + 4 + w, box[3])), (box[0], box[1]))
def clean():
    im = base.copy(); erase(im, (lx0, ly0, lx1, ly1)); return im
F = ImageFont.truetype(FONT, 16); FS = ImageFont.truetype(FONT, 13)
HX = 1587          # heart icon left edge (stat column start)
cy = (ly0 + ly1) // 2
WH = (242, 240, 235); DIM = (150, 160, 175)
def b1(line=True, count=True):
    im = clean(); d = ImageDraw.Draw(im)
    im.paste(icon, (HX, cy - icon.height // 2)); x = HX + icon.width + 6
    d.text((x, cy), 'ภูติ', font=F, fill=WH, anchor='lm'); x += d.textlength('ภูติ', font=F) + 10
    if count:
        d.text((x, cy + 1), '2/4', font=FS, fill=DIM, anchor='lm')
    if line:
        d.line((HX, ly1 + 4, 1858, ly1 + 4), fill=(96, 110, 128), width=1)
    return im
def b2():
    im = clean(); d = ImageDraw.Draw(im)
    tw = d.textlength('ภูติ', font=F); w = icon.width + tw + 22; h = 24; x0, y0 = HX - 2, cy - h // 2
    c = 5
    poly = [(x0 + c, y0), (x0 + w, y0), (x0 + w, y0 + h - c), (x0 + w - c, y0 + h), (x0, y0 + h), (x0, y0 + c)]
    d.polygon(poly, fill=(88, 52, 140), outline=(176, 130, 230))
    im.paste(icon, (x0 + 6, cy - icon.height // 2), icon.convert('L').point(lambda v: 255 if v > 120 else 0))
    d.text((x0 + 6 + icon.width + 5, cy), 'ภูติ', font=F, fill=WH, anchor='lm')
    d.text((x0 + w + 10, cy + 1), '2/4', font=FS, fill=DIM, anchor='lm')
    return im
def b3():
    im = clean(); d = ImageDraw.Draw(im)
    # card corner icon on the panel card picture: light pixels near (1352..1376, 350..378)
    q = [(x, y) for x in range(1340, 1390) for y in range(345, 385) if sum(px[x, y]) / 3 > 190]
    ix1 = max(p[0] for p in q); iy = (min(p[1] for p in q) + max(p[1] for p in q)) // 2
    d.text((ix1 + 5, iy), 'ภูติ', font=FS, fill=WH, anchor='lm', stroke_width=2, stroke_fill=(30, 20, 50))
    return im
V = [('ตอนนี้', base), ('B1 แถบหัวข้อ + จำนวน + เส้นคั่น', b1()), ('B1b หัวข้อชิดซ้าย ไม่มีเส้น ไม่มีจำนวน', b1(False, False)),
     ('B2 ป้ายสีเผ่า (มุมตัด 2 มุม) + จำนวน', b2()), ('B3 ชื่อเผ่าบนการ์ด แผงไม่มีป้าย', b3())]
box = (1236, 300, 1880, 600); Z = 2
cw, ch = (box[2] - box[0]) * Z, (box[3] - box[1]) * Z
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 22)
sheet = Image.new('RGB', (2 * cw + 30, 3 * (ch + 40) + 10), (24, 26, 30)); d = ImageDraw.Draw(sheet)
for i, (lab, im) in enumerate(V):
    x = 10 + (i % 2) * (cw + 10); y = 10 + (i // 2) * (ch + 40)
    d.text((x, y), f'{lab}  (1920 ×{Z} · 2/4 = ตัวเลขสมมุติ)', fill=(255, 220, 120), font=T)
    sheet.paste(im.crop(box).resize((cw, ch), Image.NEAREST), (x, y + 32))
sheet.save('s339u4q2-tribe-mocks-1920.png'); print(sheet.size)
