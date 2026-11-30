# set 321 note 301: lock label A1 + tribe column C2 -> S321-tribe-left.png (PC / phone x open / locked, full screens at half size)
import sys, os
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__))
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 24)
cells = []
for r in ('pc', 'ph'):
    for t, lab in (('open', 'ปกติ'), ('closed', 'ล็อกอยู่')):
        im = Image.open(f'{out}/s302_s321tribe_{t}_{r}/5_prepD_zoom70.png').convert('RGB'); im = im.resize((im.width // 2, im.height // 2), Image.LANCZOS)
        cells.append((f'{"PC" if r == "pc" else "มือถือ"} · {lab}', im))
cw = max(c.width for _, c in cells); rh = [max(cells[i][1].height, cells[i + 1][1].height) + 40 for i in (0, 2)]
sheet = Image.new('RGB', (cw * 2 + 30, sum(rh) + 10), '#222'); d = ImageDraw.Draw(sheet); y = 10
for k, i in enumerate((0, 2)):
    for j in range(2):
        lab, c = cells[i + j]; x = 10 + j * (cw + 10); d.text((x, y), lab, font=f, fill='#fff'); sheet.paste(c, (x, y + 34))
    y += rh[k]
sheet.save(f'{here}/S321-tribe-left.png'); print('ok', sheet.size)
