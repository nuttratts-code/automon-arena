# set 336k: key magenta GPT sheets -> 4 icons each, + compare sheet (now vs attempts, big + game size)
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFont
outdir, cur, *srcs = sys.argv[1:]
def key(im):
    a = np.asarray(im.convert('RGB')).astype(float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    m = np.minimum(r, b) - g
    al = 1 - np.clip((m - 60) / 120, 0, 1)
    sp = np.clip(m, 0, None) * (1 - al)  # despill
    r2 = np.clip(r - sp, 0, 255); b2 = np.clip(b - sp, 0, 255)
    o = np.dstack([r2, g, b2, al * 255]).astype(np.uint8)
    return Image.fromarray(o, 'RGBA')
def split(k):
    a = np.asarray(k)[..., 3] > 40
    cols = a.any(0); parts = []; x = 0; W = len(cols)
    while x < W:
        if cols[x]:
            s = x
            while x < W and cols[x]: x += 1
            if x - s > 20: parts.append((s, x))
        x += 1
    out = []
    for s, e in parts:
        sub = k.crop((s, 0, e, k.height)); bb = sub.getbbox(); out.append(sub.crop(bb))
    return out
names = ['reroll', 'heart', 'trophy', 'coin']
rows = [('NOW', [Image.open(cur + '/' + f).convert('RGBA') for f in ['icon_reroll.png', 'icon_heart.png', 'icon_trophy.png', 'coin.png']])]
for i, s in enumerate(srcs):
    ic = split(key(Image.open(s)))
    print(s, 'parts', len(ic), [p.size for p in ic])
    for j, p in enumerate(ic[:4]):
        p.save(f'{outdir}/S336k-gpt{i+1}-{names[j]}.png')
    rows.append((f'GPT {i+1}', ic[:4]))
lock = Image.open(cur + '/icon_lock_open.png').convert('RGBA')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 22)
W, RH = 1400, 230
sh = Image.new('RGBA', (W, RH * len(rows) + 20), (22, 26, 36, 255)); d = ImageDraw.Draw(sh)
def fit(im, box):
    s = min(box / im.width, box / im.height); return im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
for r, (lab, ics) in enumerate(rows):
    y = 10 + r * RH; d.text((10, y + 90), lab, font=f, fill=(255, 220, 90))
    l = fit(lock, 160); sh.alpha_composite(l, (110 + (160 - l.width) // 2, y + 20))
    for j, ic in enumerate(ics):
        b = fit(ic, 160); sh.alpha_composite(b, (300 + j * 190 + (160 - b.width) // 2, y + 20))
    # game size strip: lock 34 px + icons 34 px (coin 22)
    x = 1080
    for j, ic in enumerate([lock] + list(ics)):
        sz = 22 if j == 4 else 34
        s_ = fit(ic, sz); sh.alpha_composite(s_, (x, y + 90 + (34 - s_.height) // 2)); x += sz + 18
sh.convert('RGB').save(f'{outdir}/S336k-compare.png'); print('sheet ok')
