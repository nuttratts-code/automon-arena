# s339u-detail r4r cont.: zoom ×4 of the 1-unit (≈2 px) differences mock vs real (stat number vs heart · tribe icon vs skill text left)
from PIL import Image, ImageDraw, ImageFont
SRC = 'D:/GitHub/automon-scratch/s342h/out_s339u4r_t'
OUT = 'D:/GitHub/automon-scratch/main/claude/preview-set339/s339u-detail/r4/r4r/s339u4r-tribe-px-diff-zoom.png'
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
Z = 4
def crop(f, r): return Image.open(f'{SRC}/{f}.png').convert('RGB').crop(r).resize(((r[2]-r[0])*Z, (r[3]-r[1])*Z), Image.NEAREST)
rows = [
  ('1920 · ค่าพลัง: ตัวเลข 100 เทียบหัวใจ (ขอบบนตัวเลข − ขอบบนหัวใจ)', (1584, 350, 1656, 395), [('c1920x1061_1_board1_0now', 'ก่อนย้าย: 3 px', 17), ('c1920x1061_1_board1_A1_TH', 'ตัวอย่าง: 2 px', 0), ('c1920x1061_1_board1_real_TH', 'ของจริง: 0 px', 0)]),
  ('1600 · ค่าพลัง: ตัวเลข 100 เทียบหัวใจ', (1325, 296, 1390, 330), [('c1600x900_1_board1_0now', 'ก่อนย้าย: 3 px', 15), ('c1600x900_1_board1_A1_TH', 'ตัวอย่าง: 3 px', 0), ('c1600x900_1_board1_real_TH', 'ของจริง: 3 px', 0)]),
  ('1920 · แถวเผ่า วายุ: ไอคอนเทียบชื่อ', (1340, 586, 1412, 620), [('c1920x1061_1_board1_A1_TH', 'ตัวอย่าง', 0), ('c1920x1061_1_board1_real_TH', 'ของจริง: ไอคอนต่ำลง 2 px', 0)]),
  ('1600 · แถวเผ่า วายุ: ขอบซ้ายไอคอนเทียบขอบซ้ายข้อความสกิล (เส้นฟ้า)', (1118, 497, 1180, 550), [('c1600x900_1_board1_A1_TH', 'ตัวอย่าง: ขวา 1 px', 0), ('c1600x900_1_board1_real_TH', 'ของจริง: ซ้าย 1 px', 0)]),
]
W = 3 * (72 * Z + 20) + 20
H = sum(36 + 22 + (r[1][3] - r[1][1]) * Z + 14 for r in rows) + 10
sheet = Image.new('RGB', (W, H), (24, 26, 30)); dr = ImageDraw.Draw(sheet)
y = 10
for title, r, cols in rows:
    dr.text((10, y), title, fill=(255, 220, 120), font=T); y += 26
    x = 10
    for f, lab, dy in cols:
        rr = (r[0], r[1] + dy, r[2], r[3] + dy)
        im = crop(f, rr)
        if '1600 · แถวเผ่า' in title:
            d2 = ImageDraw.Draw(im); gx = (1126 - r[0]) * Z; d2.line([(gx, 0), (gx, im.height)], fill=(80, 200, 255), width=1)
        dr.text((x, y), lab, fill=(220, 230, 240), font=T)
        sheet.paste(im, (x, y + 22)); x += im.width + 20
    y += 22 + (r[3] - r[1]) * Z + 14
sheet.save(OUT); print(sheet.size)
