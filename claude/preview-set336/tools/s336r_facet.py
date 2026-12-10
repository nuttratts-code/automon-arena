# set 336r: owner ref light (bag icon): bright top, darker bottom, lower part split by a diagonal (left lighter, right darker), no drop shadow
import numpy as np
from PIL import Image, ImageDraw, ImageFont
names = ['lockopen', 'lockshut', 'reroll', 'heart', 'trophy', 'coin']
def facet(im, top=1.12, bot=0.78, diag=0.12, split=0.55):
    a = np.asarray(im).astype(float); h, w = a.shape[:2]
    bb = im.getbbox(); y0, y1 = bb[1], bb[3]; x0, x1 = bb[0], bb[2]
    yy, xx = np.mgrid[0:h, 0:w]
    t = np.clip((yy - y0) / max(1, y1 - y0), 0, 1)
    f = top + (bot - top) * t
    u = np.clip((xx - x0) / max(1, x1 - x0), 0, 1)
    low = t > split
    # diagonal: lower-left lighter, lower-right darker (line from left at split to right at bottom)
    side = (u - (t - split) / (1 - split)) > 0
    f = np.where(low & ~side, f + diag, f)
    f = np.where(low & side, f - diag * 0.5, f)
    rgb = np.clip(a[..., :3] * f[..., None], 0, 255)
    return Image.fromarray(np.dstack([rgb, a[..., 3]]).astype(np.uint8), 'RGBA')
src = [Image.open(f'S336p-gpt2-{n}.png').convert('RGBA') for n in names]
var = {'now': src, 'R1 soft': [facet(i) for i in src], 'R2 strong': [facet(i, 1.18, 0.66, 0.16) for i in src]}
for k, ics in var.items():
    if k != 'now':
        for n, i in zip(names, ics): i.save(f'S336r-{k.split()[0]}-{n}.png')
ref = Image.open('ref-light.png').convert('RGBA')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 22); fb = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 26)
def fit(im, box):
    s = min(box / im.width, box / im.height); return im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
sh = Image.new('RGBA', (2050, 230 * 3 + 20), (22, 26, 36, 255)); d = ImageDraw.Draw(sh)
sh.alpha_composite(ref.resize((ref.width * 3, ref.height * 3), Image.NEAREST), (1930, 20)); d.text((1925, 215), 'ref', font=f, fill=(255, 220, 90))
for r, (lab, ics) in enumerate(var.items()):
    y = 10 + r * 230; d.text((10, y + 90), lab, font=f, fill=(255, 220, 90))
    for j, ic in enumerate(ics):
        b = fit(ic, 170); sh.alpha_composite(b, (160 + j * 190 + (170 - b.width) // 2, y + 15))
    x = 1440
    for j, ic in enumerate(ics):
        sz = 26 if j == 5 else 40; s_ = fit(ic, sz); sh.alpha_composite(s_, (x, y + 85 + (40 - s_.height) // 2)); x += sz + 16
    d.text((x + 4, y + 90), '5', font=fb, fill='white')
sh.convert('RGB').save('S336r-compare.png'); print('ok')
