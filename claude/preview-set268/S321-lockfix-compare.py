# set 321 note 300: lock button open vs locked after the render() fix -> S321-lockfix-ingame.png (crop x2, PC + phone) + full phone shots
import sys, os
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__))
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
rows = []
for r in ('pc', 'ph'):
    for t, lab in (('open', 'ปกติ (ไม่ล็อก)'), ('closed', 'ล็อกอยู่')):
        im = Image.open(f'{out}/s302_s321lockfix_{t}_{r}/5_prepD_zoom70.png').convert('RGB')
        W, H = im.size; c = im.crop((0, 0, int(W * 0.34), int(H * 0.27))); c = c.resize((c.width * 2, c.height * 2), Image.LANCZOS)
        rows.append((f'{"PC" if r == "pc" else "มือถือ"} · {lab}', c))
cw = max(c.width for _, c in rows); sheet = Image.new('RGB', (cw * 2 + 30, sum(c.height + 44 for _, c in rows[::2]) + 10), '#222')
d = ImageDraw.Draw(sheet); y = 10
for i in range(0, 4, 2):
    for j in range(2):
        lab, c = rows[i + j]; x = 10 + j * (cw + 10)
        d.text((x, y), lab, font=f, fill='#fff'); sheet.paste(c, (x, y + 36))
    y += max(rows[i][1].height, rows[i + 1][1].height) + 44
sheet.save(f'{here}/S321-lockfix-ingame.png')
for t in ('open', 'closed'):
    Image.open(f'{out}/s302_s321lockfix_{t}_ph/5_prepD_zoom70.png').convert('RGB').save(f'{here}/S321-lockfix-{t}-full-ph.png')
print('ok', sheet.size)
