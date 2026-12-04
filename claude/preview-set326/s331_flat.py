# set 331: flat "panel-style" card frames (owner A1: cards follow the shop panel — matte, thin line, rarity colour, flat band)
# python s331_flat.py <gui327 ui_shop dir> <out dir> <line px>
import sys, os
from PIL import Image, ImageDraw
import numpy as np
G, OUT, LW = sys.argv[1], sys.argv[2], int(sys.argv[3])
os.makedirs(OUT, exist_ok=True)
W, H, CT, CB, BAND = 460, 400, 30, 28, 334
S = 4  # supersample
DARK = (16, 19, 26)
def bright(p):
    a = np.array(Image.open(p).convert('RGBA')); m = a[..., 3] > 240; rgb = a[..., :3][m].astype(float)
    rgb = rgb[rgb.max(1) > 90]; s = rgb.sum(1); rgb = rgb[s >= np.percentile(s, 25)]
    return tuple(rgb.mean(0))
def poly(t, top=0, bottom=H):  # cut-corner outline inset by t (texture px)
    c1 = max(CT - t * 0.414, 0); c2 = max(CB - t * 0.414, 0)
    x0, y0, x1, y1 = t, top + t, W - t, bottom - t
    return [((x0 + c1) * S, y0 * S), (x1 * S, y0 * S), (x1 * S, (y1 - c2) * S), ((x1 - c2) * S, y1 * S), (x0 * S, y1 * S), (x0 * S, (y0 + c1) * S)]
def mix(a, b, k): return tuple(int(round(a[i] + (b[i] - a[i]) * k)) for i in range(3))
def shade(c, f): return tuple(min(255, int(round(v * f))) for v in c)
for g in ['mute', 'r-unc', 'r-rare', 'r-epic', 'r-legend']:
    col = bright(f'{G}/card_frame_{g}.png')
    im = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.polygon(poly(0), fill=DARK + (255,))
    for k in range(LW * S):  # line: darker edges, brighter centre (soft, matte)
        t = 2 + k / S; u = abs((k + 0.5) / (LW * S) - 0.5) * 2  # 0 centre → 1 edge
        d.polygon(poly(t), fill=shade(col, 1.12 - 0.42 * u) + (255,))
    d.polygon(poly(2 + LW), fill=DARK + (255,))
    inner = 2 + LW + 2
    d.polygon(poly(inner), fill=(0, 0, 0, 0))
    # band: below the band line, gradient dark left → lighter right, matte
    bt = BAND
    band = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0)); bd = ImageDraw.Draw(band)
    for x in range(W * S):
        k = x / (W * S)
        if os.environ.get('DEEP'):  # owner A2 (set 331): band deeper + more saturated, dark left → vivid right
            import colorsys
            h0, s0, v0 = colorsys.rgb_to_hsv(*[c / 255 for c in col])
            sl, vl = min(1, s0 * 1.6 + 0.25), 0.26; sr, vr = min(1, s0 * 1.4 + 0.22), 0.74  # set 331 polish: wider dark→vivid spread
            c = colorsys.hsv_to_rgb(h0, sl + (sr - sl) * k, vl + (vr - vl) * k); c = tuple(int(round(v * 255)) for v in c)
        else:
            c = mix(shade(col, 0.30), shade(col, 0.62), k)
        bd.line([(x, 0), (x, H * S)], fill=c + (255,))
    m = Image.new('L', (W * S, H * S), 0); md = ImageDraw.Draw(m)
    md.polygon(poly(inner), fill=255); md.rectangle([0, 0, W * S, (bt + 2 + LW + 2) * S], fill=0)
    im.paste(band, (0, 0), m)
    # band top line = same as the rim (dark · line · dark), between the inner edges
    xl, xr = inner * S, (W - inner) * S
    d.rectangle([xl, bt * S, xr, (bt + 2) * S - 1], fill=DARK + (255,))
    for k in range(LW * S):
        u = abs((k + 0.5) / (LW * S) - 0.5) * 2
        d.line([(xl, (bt + 2) * S + k), (xr, (bt + 2) * S + k)], fill=shade(col, 1.12 - 0.42 * u) + (255,))
    d.rectangle([xl, (bt + 2 + LW) * S, xr, (bt + 4 + LW) * S - 1], fill=DARK + (255,))
    im = im.resize((W, H), Image.LANCZOS)
    im.save(f'{OUT}/card_frame_{g}.png')
    print(g, '#%02x%02x%02x' % tuple(int(v) for v in col))
# drop shadow (owner B1): card silhouette, padded P px, blurred; placed under the card, shifted right-down
from PIL import ImageFilter
P = 28
m = Image.new('L', ((W + 2 * P) * S, (H + 2 * P) * S), 0); md = ImageDraw.Draw(m)
md.polygon([(x + P * S, y + P * S) for x, y in poly(0)], fill=255)
m = m.resize((W + 2 * P, H + 2 * P), Image.LANCZOS).filter(ImageFilter.GaussianBlur(9))
sh = Image.new('RGBA', m.size, (4, 6, 12, 0)); sh.putalpha(m.point(lambda a: int(a * 0.75)))
sh.save(f'{OUT}/card_shadow.png'); print('shadow', sh.size, 'pad', P)
