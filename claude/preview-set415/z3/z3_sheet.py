# z3_sheet.py <s415z3 folder> <out.jpg>: one row per case
import sys, pathlib
from PIL import Image, ImageDraw
R = pathlib.Path(sys.argv[1]); W = 380; rows = []
FULL = ('last4', 'bosslast')
BOX = {'avoid': (520, 380, 1000, 740), 'carry': (380, 330, 1460, 1000), 'perm': (400, 380, 880, 740), 'phase': (1000, 250, 1720, 790), 'vanish': (1000, 250, 1720, 790), 'block': (1000, 250, 1720, 790)}
for c in ('avoid', 'phase', 'vanish', 'block', 'carry', 'perm', 'last4', 'bosslast'):
    fs = sorted((R / c).glob('*.png'))[:5]
    if not fs: continue
    ims = [Image.open(f).convert('RGB') for f in fs]
    if c not in FULL: ims = [i.crop(BOX[c]) for i in ims]
    rows.append((c, [i.resize((W, i.height * W // i.width), 0 if c not in FULL else 1) for i in ims], [f.stem for f in fs]))
S = Image.new('RGB', (5 * W, sum(r[1][0].height + 16 for r in rows)), (20, 22, 28)); d = ImageDraw.Draw(S); y = 0
for c, ims, n in rows:
    for i, m in enumerate(ims):
        d.text((i * W + 4, y + 2), c + ' ' + n[i], fill=(255, 220, 120)); S.paste(m, (i * W, y + 16))
    y += ims[0].height + 16
S.save(sys.argv[2], quality=86); print(S.size)
