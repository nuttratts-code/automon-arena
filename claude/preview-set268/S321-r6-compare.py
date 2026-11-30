# set 321 note 303: smaller tribe rows (x0.78) -> S321-tribe-rows6.png (column crops: phone 6 tribes collapsed / expanded, phone 5 tribes expanded, PC 6 tribes expanded)
import sys, os
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__))
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 24)
cells = []
for tag, lab in (('t6_x0_ph', 'มือถือ · 6 เผ่า · ย่อ'), ('t6_x1_ph', 'มือถือ · 6 เผ่า · ขยาย'), ('t5_x1_ph', 'มือถือ · ทีมเดิม 5 เผ่า · ขยาย'), ('t6_x1_pc', 'PC · 6 เผ่า · ขยาย')):
    im = Image.open(f'{out}/s302_s321r6_{tag}/5_prepD_zoom70.png').convert('RGB'); W, H = im.size
    c = im.crop((0, int(H * 0.22), int(W * 0.30), H)); k = 520 / c.height; c = c.resize((int(c.width * k), 520), Image.LANCZOS)
    cells.append((lab, c))
cw = max(c.width for _, c in cells)
sheet = Image.new('RGB', (cw * 4 + 50, 520 + 54), '#222'); d = ImageDraw.Draw(sheet)
for i, (lab, c) in enumerate(cells):
    x = 10 + i * (cw + 10); d.text((x, 10), lab, font=f, fill='#fff'); sheet.paste(c, (x, 44))
sheet.save(f'{here}/S321-tribe-rows6.png')
Image.open(f'{out}/s302_s321r6_t6_x1_ph/5_prepD_zoom70.png').convert('RGB').save(f'{here}/S321-tribe-rows6-full-ph.png')
print('ok', sheet.size)
