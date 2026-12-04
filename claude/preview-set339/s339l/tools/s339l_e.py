# set 339l round 6: D1 with a smooth (anti-aliased) 1 px outline: work at 4x, soft alpha, round dilation, scale back
import sys, os
from PIL import Image, ImageFilter, ImageChops
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339l_b3o.py'), encoding='utf-8').read().split("out = {}")[0])
K = 4
raw = base.crop((38, 873, 386, 917)).convert('RGB')
if 'RECOLOR' in os.environ:
    import numpy as np
    a = np.array(raw).astype(float)
    # columns (screen x): trophy 155..198 · "0/10" 202..290 · existing divider 144..151 · heart starts ~306
    def cols(x0, x1): return slice(x0 - 38, x1 - 38)
    num = a[:, cols(202, 290)]
    m = num.max(axis=2)
    yel = num[m > 200].mean(axis=0)            # the 0/10 yellow
    tro = a[:, cols(155, 199)]
    lum = tro.max(axis=2, keepdims=True)
    white = 235.0
    mask = (lum[..., 0] > 70)
    rec = np.clip(yel * (lum / white), 0, 255)
    tro[mask] = rec[mask]
    a[:, cols(155, 199)] = tro
    # find the real ink edges of 0/10 and the heart, put a copy of the divider in the middle of that gap
    ink = a.max(axis=2) > 110
    xs = [x + 38 for x in range(a.shape[1]) if ink[:, x].any()]
    end_num = max(x for x in xs if x < 300); start_heart = min(x for x in xs if x > end_num + 3)
    dv = a[:, cols(144, 152)].copy()
    dcol = [x for x in range(144, 152) if (a[:, x - 38].max(axis=1) > 90).any()]
    dx0, dx1 = min(dcol), max(dcol) + 1
    dv = a[:, dx0 - 38:dx1 - 38].copy()
    mid = (end_num + start_heart) // 2
    nx0 = mid - (dx1 - dx0) // 2
    a[:, nx0 - 38:nx0 - 38 + (dx1 - dx0)] = dv
    old_gap = (dx0 - 132, 158 - dx1)
    print('yellow', yel.round(), 'ink 0/10 end', end_num, 'heart start', start_heart, 'new divider x', nx0, 'old divider', dx0, dx1)
    raw = Image.fromarray(a.astype('uint8'))
big = raw.resize((raw.width * K, raw.height * K), Image.LANCZOS).convert('RGBA')
px = big.load()
for y in range(big.height):
    for x in range(big.width):
        r, g, b, _ = px[x, y]
        m = max(r, g, b)
        # glyph = bright; dark fill + old shadow = gone; smooth ramp 70..120
        a = 0 if m < 70 else (255 if m > 120 else int(255 * (m - 70) / 50))
        px[x, y] = (r, g, b, a)
alpha = big.split()[3]
if 'DIVBLACK' in os.environ:
    for sx0, sx1 in [(146, 149), (297, 300)]:
        for x in range(int((sx0 - 38 - 1) * K), int((sx1 - 38 + 1) * K)):
            for y in range(big.height):
                r, g, b, a_ = px[x, y]
                if a_ > 0:
                    px[x, y] = (6, 8, 10, a_)
# round dilation by 1 screen px (= K px here): blur then threshold softly
d = alpha.filter(ImageFilter.GaussianBlur(K * 0.75)).point(lambda v: min(255, v * 4))
if 'NODIVOL' in os.environ:
    from PIL import ImageDraw
    dd = ImageDraw.Draw(d)
    for sx0, sx1 in [(146, 149), (297, 300)]:   # divider columns (screen x): no black outline there
        dd.rectangle(((sx0 - 38 - 1.5) * K, 0, (sx1 - 38 + 1.5) * K, d.height), fill=0)
ol = Image.new('RGBA', big.size, (6, 8, 10, 0)); ol.putalpha(d)
ol.alpha_composite(big)
text = ol.resize((raw.width, raw.height), Image.LANCZOS)

im = erase_box(base.copy()).convert('RGBA')
im.alpha_composite(fade_layer(170), (0, H - 150))
im.alpha_composite(text, pos)
NAME = (('E4' if 'DIVBLACK' in os.environ else 'E3') if 'NODIVOL' in os.environ else 'E2') if 'RECOLOR' in os.environ else 'E1'
e1 = label(im.convert('RGB'), ('E4 เส้นคั่นสีดำ' if NAME == 'E4' else 'E3 เส้นคั่นไม่มีขอบดำ' if NAME == 'E3' else 'E2 ถ้วยสีเหลือง + เส้นคั่นหลัง 0/10') if NAME != 'E1' else 'D1 ขอบดำ 1 px แบบเนียน')
e1.save(f'{OUT}/s339l-{NAME}.png')
d1 = Image.open((f'{OUT}/s339l-E3.png' if NAME == 'E4' else f'{OUT}/s339l-E2.png' if NAME == 'E3' else f'{OUT}/s339l-E1.png') if NAME != 'E1' else f'{OUT}/s339l-D1.png')
crops = [d1.crop((20, 860, 400, 930)), e1.crop((20, 860, 400, 930))]
sheet = Image.new('RGB', (380, 150), (20, 20, 20))
sheet.paste(crops[0], (0, 0)); sheet.paste(crops[1], (0, 80))
sheet.resize((380 * 4, 150 * 4), Image.NEAREST).save(f'{OUT}/s339l-sheet6-zoom.png' if NAME == 'E1' else (f'{OUT}/s339l-sheet9-zoom.png' if NAME == 'E4' else f'{OUT}/s339l-sheet8-zoom.png' if NAME == 'E3' else f'{OUT}/s339l-sheet7-zoom.png'))
print('ok6')
