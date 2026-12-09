# s339u-detail r4q cont.: sheet of the tribe-in-skill-box sample (owner A1 · B1 · C1) — panel crops now | A1 TH | A1 EN, 3 units, per size.
from PIL import Image, ImageDraw, ImageFont
SRC = 'D:/GitHub/automon-scratch/s342h/out_s339u4r_t'
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 20)
BOX = {'1920x1061': (1310, 268, 1890, 830), '1600x900': (1090, 228, 1580, 700)}
ROWS = [('1_board1', '1 เผ่า (วายุ)'), ('2_hl5', '2 เผ่า (HL-5)'), ('3_shop', 'การ์ดร้านค้า (ภูติ)')]
COLS = [('0now', 'ตอนนี้'), ('A1_TH', 'A1 ไทย'), ('A1_EN', 'A1 อังกฤษ (ชื่อเผ่า = ชื่อสมมติ)')]
for R, b in BOX.items():
    w, h = b[2] - b[0], b[3] - b[1]
    sheet = Image.new('RGB', (10 + 3 * (w + 10), 10 + 3 * (h + 40)), (24, 26, 30)); dr = ImageDraw.Draw(sheet)
    for ri, (s, rl) in enumerate(ROWS):
        for ci, (c, cl) in enumerate(COLS):
            x, y = 10 + ci * (w + 10), 10 + ri * (h + 40)
            dr.text((x, y), f'{R} · {rl} · {cl} · ×1', fill=(255, 220, 120), font=T)
            sheet.paste(Image.open(f'{SRC}/c{R}_{s}_{c}.png').convert('RGB').crop(b), (x, y + 28))
    sheet.save(f's339u4r-{R}-tribe-skillbox.png'); print(R, sheet.size)
