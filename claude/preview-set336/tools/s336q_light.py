# set 336q: add light/shadow to the GPT set 2 icons (PIL): L = stronger light top-left + shade bottom-right, S = drop shadow, LS = both
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
names = ['lockopen', 'lockshut', 'reroll', 'heart', 'trophy', 'coin']
def light(im, k=0.55):
    a = np.asarray(im).astype(float); al = a[..., 3] / 255
    h = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(im.width / 22))).astype(float) / 255
    gy, gx = np.gradient(h)
    n = -(gx + gy)  # light from top-left
    n = n / (np.abs(n).max() + 1e-6)
    ys = np.linspace(1, -1, im.height)[:, None]  # top brighter, bottom darker
    f = 1 + k * (0.6 * n + 0.25 * ys)
    rgb = np.clip(a[..., :3] * f[..., None], 0, 255)
    return Image.fromarray(np.dstack([rgb, a[..., 3]]).astype(np.uint8), 'RGBA')
def shadow(im, off=0.035, blur=0.02, alpha=0.6):
    w, h = im.size; p = int(w * 0.12)
    c = Image.new('RGBA', (w + 2 * p, h + 2 * p), (0, 0, 0, 0))
    al = np.asarray(im)[..., 3].astype(float) * alpha
    sh = Image.new('RGBA', im.size, (8, 10, 16, 0)); sh.putalpha(Image.fromarray(al.astype(np.uint8)))
    sh = sh.filter(ImageFilter.GaussianBlur(w * blur))
    o = int(w * off); c.alpha_composite(sh, (p + o, p + o)); c.alpha_composite(im, (p, p)); return c
src = [Image.open(f'S336p-gpt2-{n}.png').convert('RGBA') for n in names]
var = {'now (GPT 2)': src, 'L light': [light(i) for i in src], 'S shadow': [shadow(i) for i in src], 'LS both': [shadow(light(i)) for i in src]}
for k, ics in var.items():
    tag = k.split()[0]
    if tag in ('L', 'S', 'LS'):
        for n, i in zip(names, ics): i.save(f'S336q-{tag}-{n}.png')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 22); fb = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 26)
def fit(im, box):
    s = min(box / im.width, box / im.height); return im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
sh = Image.new('RGBA', (1900, 230 * 4 + 20), (22, 26, 36, 255)); d = ImageDraw.Draw(sh)
for r, (lab, ics) in enumerate(var.items()):
    y = 10 + r * 230; d.text((10, y + 90), lab, font=f, fill=(255, 220, 90))
    for j, ic in enumerate(ics):
        b = fit(ic, 170); sh.alpha_composite(b, (170 + j * 190 + (170 - b.width) // 2, y + 15))
    x = 1450
    for j, ic in enumerate(ics):
        sz = 26 if j == 5 else 40; s_ = fit(ic, sz); sh.alpha_composite(s_, (x, y + 85 + (40 - s_.height) // 2)); x += sz + 16
    d.text((x + 4, y + 90), '5', font=fb, fill='white')
sh.convert('RGB').save('S336q-compare.png'); print('ok')
