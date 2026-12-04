# set 336o: recolour the $ coin to the set's tone (luminance -> 2-colour ramp taken from the set's own pieces)
import numpy as np
from PIL import Image, ImageDraw, ImageFont
def ramp_from(im):
    a = np.asarray(im.convert('RGBA')).astype(float); m = a[..., 3] > 200
    px = a[m][:, :3]; L = px @ [0.299, 0.587, 0.114]
    return px[L <= np.percentile(L, 8)].mean(0), px[L >= np.percentile(L, 92)].mean(0)
def recolour(coin, lo, hi):
    a = np.asarray(coin.convert('RGBA')).astype(float); L = a[..., :3] @ [0.299, 0.587, 0.114]
    m = a[..., 3] > 20; l0, l1 = np.percentile(L[m], 5), np.percentile(L[m], 95)
    t = np.clip((L - l0) / (l1 - l0), 0, 1)[..., None]
    rgb = lo + (hi - lo) * t
    return Image.fromarray(np.dstack([rgb, a[..., 3]]).astype(np.uint8), 'RGBA')
coin = Image.open('S336n-coin1.png')
grey = recolour(coin, *ramp_from(Image.open('S336m-gpt2-trophy.png'))); grey.save('S336o-coin-grey.png')
gold = recolour(coin, *ramp_from(Image.open('S336m-gpt2-coin.png'))); gold.save('S336o-coin-mutedgold.png')
base = [Image.open(f'S336m-gpt2-{n}.png').convert('RGBA') for n in ['lockopen', 'lockshut', 'reroll', 'heart', 'trophy']]
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 22); fb = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 26)
def fit(im, box):
    s = min(box / im.width, box / im.height); return im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
rows = [('A grey', grey), ('B muted gold', gold), ('now (bright)', coin)]
sh = Image.new('RGBA', (1900, 230 * 3 + 20), (22, 26, 36, 255)); d = ImageDraw.Draw(sh)
for r, (lab, c) in enumerate(rows):
    y = 10 + r * 230; d.text((10, y + 90), lab, font=f, fill=(255, 220, 90))
    for j, ic in enumerate(base + [c]):
        b = fit(ic, 160); sh.alpha_composite(b, (170 + j * 190 + (160 - b.width) // 2, y + 20))
    x = 1500
    for j, ic in enumerate(base + [c]):
        sz = 22 if j == 5 else 34; s_ = fit(ic, sz); sh.alpha_composite(s_, (x, y + 90 + (34 - s_.height) // 2)); x += sz + 18
    d.text((x + 6, y + 88), '5', font=fb, fill='white')
sh.convert('RGB').save('S336o-compare.png'); print('ok')
