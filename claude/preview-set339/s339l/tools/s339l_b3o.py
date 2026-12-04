# set 339l round 4: B3 (soft dark fade from the corner) + thin black outline round the text
import sys, os
from PIL import Image, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 's339l_bare.py'), encoding='utf-8').read().split("bare = {}")[0]
exec(src)

def fade_layer(strength):
    fw, fh = 470, 150
    fade = Image.new('L', (fw, fh), 0); fp = fade.load()
    for x in range(fw):
        for y in range(fh):
            ax = max(0.0, 1 - (x / fw) ** 2)
            ay = max(0.0, 1 - ((fh - y) / fh) ** 2)
            fp[x, y] = int(strength * ax * ay)
    fade = fade.filter(ImageFilter.GaussianBlur(6))
    d = Image.new('RGBA', (fw, fh), (8, 14, 20, 0)); d.putalpha(fade)
    return d

def outline(img, px_):
    pad = 4
    big = Image.new('RGBA', (img.width + pad * 2, img.height + pad * 2), (0, 0, 0, 0)); big.alpha_composite(img, (pad, pad))
    a = big.split()[3].point(lambda v: 255 if v > 90 else 0).filter(ImageFilter.MaxFilter(px_ * 2 + 1))
    o = Image.new('RGBA', big.size, (6, 8, 10, 0)); o.putalpha(a)
    return o, pad

out = {}
for key, px_, st, name in [('C1', 1, 170, 'B3 + ขอบดำ 1 px'), ('C2', 2, 170, 'B3 + ขอบดำ 2 px'), ('C3', 1, 230, 'B3 พื้นเข้มขึ้น + ขอบดำ 1 px')]:
    im = erase_box(base.copy()).convert('RGBA')
    im.alpha_composite(fade_layer(st), (0, H - 150))
    o, pad = outline(strip, px_)
    im.alpha_composite(o, (pos[0] - pad, pos[1] - pad))
    im.alpha_composite(strip, pos)
    out[key] = label(im.convert('RGB'), name)
for k, v in out.items():
    v.save(f'{OUT}/s339l-{k}.png')
b3 = Image.open(f'{OUT}/s339l-B3.png')
crops = [b3.crop((0, 820, 470, 960))] + [v.crop((0, 820, 470, 960)) for v in out.values()]
sheet = Image.new('RGB', (470 * 2 + 10, 140 * 2 + 10), (20, 20, 20))
for n, c in enumerate(crops):
    sheet.paste(c, ((n % 2) * 480, (n // 2) * 150))
sheet = sheet.resize((sheet.width * 2, sheet.height * 2), Image.LANCZOS)
sheet.save(f'{OUT}/s339l-sheet4-zoom.png')
print('ok4')
