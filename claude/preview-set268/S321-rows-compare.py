# set 321 note 302: tribe column rows -> S321-tribe-rows.png (column crop x1.5: phone collapsed / expanded, PC collapsed / expanded) + S321-tribe-rows-full-<x0|x1>-ph.png
import sys, os
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__))
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 24)
cells = []
for r in ('ph', 'pc'):
    for x, lab in (('0', 'ย่อ'), ('1', 'กดขยาย')):
        im = Image.open(f'{out}/s302_s321rows_x{x}_{r}/5_prepD_zoom70.png').convert('RGB'); W, H = im.size
        c = im.crop((0, int(H * 0.22), int(W * 0.34), int(H * 0.86))); c = c.resize((int(c.width * 1.2), int(c.height * 1.2)), Image.LANCZOS)
        cells.append((f'{"มือถือ" if r == "ph" else "PC"} · {lab}', c))
cw = max(c.width for _, c in cells); ch = max(c.height for _, c in cells)
sheet = Image.new('RGB', (cw * 4 + 50, ch + 54), '#222'); d = ImageDraw.Draw(sheet)
for i, (lab, c) in enumerate(cells):
    x = 10 + i * (cw + 10); d.text((x, 10), lab, font=f, fill='#fff'); sheet.paste(c, (x, 44))
sheet.save(f'{here}/S321-tribe-rows.png')
for x in ('0', '1'):
    Image.open(f'{out}/s302_s321rows_x{x}_ph/5_prepD_zoom70.png').convert('RGB').save(f'{here}/S321-tribe-rows-full-x{x}-ph.png')
print('ok', sheet.size)
