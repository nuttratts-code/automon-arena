# set 336n: key the front-facing $ coin attempts + sheet with set-2 icons at big + game size
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, 'tools')
def key(im):
    a = np.asarray(im.convert('RGB')).astype(float); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    m = np.minimum(r, b) - g; al = 1 - np.clip((m - 60) / 120, 0, 1); sp = np.clip(m, 0, None) * (1 - al)
    o = np.dstack([np.clip(r - sp, 0, 255), g, np.clip(b - sp, 0, 255), al * 255]).astype(np.uint8)
    k = Image.fromarray(o, 'RGBA'); return k.crop(k.getbbox())
coins = []
for i in (1, 2):
    c = key(Image.open(f'S336n-coin{i}-raw.png')); c.save(f'S336n-coin{i}.png'); coins.append(c); print(i, c.size)
base = [Image.open(f'S336m-gpt2-{n}.png').convert('RGBA') for n in ['lockopen', 'lockshut', 'reroll', 'heart', 'trophy']]
old = Image.open('D:/GitHub/automon-scratch/gui327/data/ui_shop/coin.png').convert('RGBA')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 22)
def fit(im, box):
    s = min(box / im.width, box / im.height); return im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
rows = [('old coin', old), ('coin 1', coins[0]), ('coin 2', coins[1])]
sh = Image.new('RGBA', (1900, 230 * 3 + 20), (22, 26, 36, 255)); d = ImageDraw.Draw(sh)
for r, (lab, c) in enumerate(rows):
    y = 10 + r * 230; d.text((10, y + 90), lab, font=f, fill=(255, 220, 90))
    for j, ic in enumerate(base + [c]):
        b = fit(ic, 160); sh.alpha_composite(b, (140 + j * 190 + (160 - b.width) // 2, y + 20))
    x = 1500
    for j, ic in enumerate(base + [c]):
        sz = 22 if j == 5 else 34; s_ = fit(ic, sz); sh.alpha_composite(s_, (x, y + 90 + (34 - s_.height) // 2)); x += sz + 18
    # price-tag mock: coin 22 px + digit
    d.text((x + 10, y + 88), '5', font=ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 26), fill='white')
sh.convert('RGB').save('S336n-compare.png'); print('ok')
