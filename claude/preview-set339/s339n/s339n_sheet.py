# s339n sheet: in-game gold float (ข4) crops ×3 — rows = action, columns = 0.08 s / ~0.6 s at 1600 and 1920 + frame-line gap.
# usage: python s339n_sheet.py <out_339n dir> <fonts dir> <out png>
import sys, json
from PIL import Image, ImageDraw, ImageFont, ImageChops
src, fonts, outp = sys.argv[1:4]
F = ImageFont.truetype(fonts + '/IBMPlexSansThai-SemiBold.ttf', 22)
FS = ImageFont.truetype(fonts + '/IBMPlexSansThai-Regular.ttf', 18)
Z = 3
acts = [('buy', 'ซื้อ'), ('reroll', 'สุ่มใหม่'), ('sell', 'ขาย'), ('round', 'ต้นรอบ')]
cols = []
for r in ['1600x900', '1920x1080']:
    J = json.load(open(f'{src}/r{r}.json'))
    cx, cy, cw, ch = J['chip']
    s = 1061 / 1080 if r == '1920x1080' else 1.0
    box = (int(cx - 50 * (cw / 40)), 0, int(cx + cw + 110 * (cw / 40)), int(cy + ch + 8))
    for t in ['t0', 't1']:
        cols.append((r, t, box, J))
cw0 = max((b[2] - b[0]) * Z for _, _, b, _ in cols)
chh = max((b[3] - b[1]) * Z for _, _, b, _ in cols)
W = 220 + len(cols) * (cw0 + 20)
H = 90 + len(acts) * (chh + 50)
sh = Image.new('RGB', (W, H), (24, 26, 32))
d = ImageDraw.Draw(sh)
d.text((20, 14), 's339n เลขเงินลอย ข4 ในเกมตัวอย่าง s342h/g (ขยาย ×3 · ภาพจริงจากเกม)', font=F, fill=(240, 236, 220))
for j, (r, t, box, J) in enumerate(cols):
    x = 220 + j * (cw0 + 20)
    d.text((x, 52), f"{r.split('x')[0]} · {'0.08 วิ (โผล่)' if t == 't0' else '0.6 วิ (บนสุด)'}", font=FS, fill=(200, 196, 180))
for i, (a, th) in enumerate(acts):
    y = 90 + i * (chh + 50)
    d.text((20, y + 10), th, font=F, fill=(240, 236, 220))
    for j, (r, t, box, J) in enumerate(cols):
        x = 220 + j * (cw0 + 20)
        im = Image.open(f'{src}/r{r}_{a}_{t}.png').convert('RGB').crop(box)
        sh.paste(im.resize((im.width * Z, im.height * Z), Image.NEAREST), (x, y))
        info = J[f'{a}_{t}']
        d.text((x, y + chh + 6), f"{J[a]['text']} · ค่าเงิน {info['value']} · จาง {info['a']:.2f}", font=FS, fill=(170, 166, 150))
sh.save(outp)
print('saved', outp, sh.size)
