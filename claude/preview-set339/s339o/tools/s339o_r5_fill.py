# set 339o r5 (owner): no numbers on wins / lives — ONE icon each, colour fills in layers (trophy 10 layers from the
# bottom = wins, heart 5 layers = lives; lost/not yet = grey), number only on mouse-over (tooltip). "รอบ" + number kept.
# Outline 1 px black (E4). States: A 7/10 + 5/5 · B 3/10 + 2/5 · C hover tooltip TH / EN.
# Usage: python -I s339o_r5_fill.py <clean_1920.png> <gui327 root> <out dir>
import sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
bg = Image.open(sys.argv[1]).convert('RGBA'); G = sys.argv[2]; OUT = sys.argv[3]
FONT = os.path.join(G, 'data/fonts/IBMPlexSansThai-SemiBold.ttf')
fs, fb, ft = ImageFont.truetype(FONT, 22), ImageFont.truetype(FONT, 50), ImageFont.truetype(FONT, 22)
def load(n, h):
    im = Image.open(os.path.join(G, 'data/ui_shop/' + n)).convert('RGBA')
    return im.resize((round(im.width * h / im.height), h), Image.LANCZOS)
TRO, HEA = load('icon_trophy_s336t.png', 66), load('icon_heart_s336t.png', 60)
def tint(im, c):
    ch = im.split(); return Image.merge('RGBA', [ch[i].point(lambda v, k=c[i]: v * k // 255) for i in range(3)] + [ch[3]])
def grey(im):
    a = np.array(im).astype(float); l = a[..., :3].mean(axis=2, keepdims=True) * 0.42
    a[..., :3] = l; return Image.fromarray(a.clip(0, 255).astype('uint8'))
def fill_icon(icon, k, n):
    """bottom k of n layers coloured, rest grey, faint dark line between layers, 1 px black outline"""
    w, h = icon.size; a = np.array(icon.split()[3])
    rows = np.nonzero(a.max(axis=1) > 40)[0]; top, bot = rows.min(), rows.max() + 1
    out = grey(icon).copy(); cut = round(bot - (bot - top) * k / n)
    out.paste(icon.crop((0, cut, w, h)), (0, cut))
    d = np.array(out); m = a > 40
    for i in range(1, n):
        y = round(bot - (bot - top) * i / n)
        d[y, m[y], :3] = (d[y, m[y], :3] * 0.55).astype('uint8')
    out = Image.fromarray(d)
    ol = Image.new('RGBA', (w + 2, h + 2), (6, 8, 10, 0))
    ol.putalpha(Image.fromarray(np.pad(a, 1)).filter(ImageFilter.MaxFilter(3)))
    ol.alpha_composite(out, (1, 1)); return ol
WHITE, LBL = (240, 242, 244), (205, 210, 216)
def txt(d, xy, s, f, c, anc):
    d.text(xy, s, font=f, fill=c, anchor=anc, stroke_width=1, stroke_fill=(6, 8, 10))
def panel(w, l, tip=None):
    im = bg.copy(); d = ImageDraw.Draw(im); y = 1061 - 140
    txt(d, (90, y + 30), tip and tip[2] or 'รอบ', fs, LBL, 'mm'); txt(d, (90, y + 82), '12', fb, WHITE, 'mm')
    d.rectangle((140, y + 22, 141, y + 102), fill=(6, 8, 10))
    t = fill_icon(tint(TRO, (249, 207, 120)), w, 10); im.alpha_composite(t, (160, y + 62 - t.height // 2 + 4))
    d.rectangle((248, y + 22, 249, y + 102), fill=(6, 8, 10))
    hh = fill_icon(HEA, l, 5); im.alpha_composite(hh, (266, y + 62 - hh.height // 2 + 4))
    if tip:
        s = tip[0]; tw = d.textlength(s, font=ft) + 24; x0 = 160 + t.width // 2 - tw / 2; y0 = y - 34
        d.rounded_rectangle((x0, y0, x0 + tw, y0 + 34), 5, fill=(14, 18, 24, 235), outline=(201, 164, 92), width=1)
        txt(d, (x0 + tw / 2, y0 + 17), s, ft, (249, 207, 120), 'mm')
        cur = [(0, 0), (0, 22), (6, 17), (10, 26), (14, 24), (10, 16), (17, 16)]
        cx, cy = 160 + t.width // 2 + 6, y + 70
        d.polygon([(cx + a, cy + b) for a, b in cur], fill=(250, 250, 250), outline=(6, 8, 10))
    return im.crop((0, 820, 640, 1061))
V = [('A · ชนะ 7/10 · ชีวิต 5/5', panel(7, 5)), ('B · ชนะ 3/10 · ชีวิต 2/5', panel(3, 2)),
     ('C · เมาส์ชี้ถ้วย → ตัวเลข (ไทย)', panel(7, 5, ('ชนะ 7/10', 0, None))), ('C · mouse over (English)', panel(7, 5, ('Wins 7/10', 0, 'ROUND')))]
fl = ImageFont.truetype(FONT, 24)
sheet = Image.new('RGB', (640 * 2 + 20, (241 + 40) * 2 + 10), (24, 26, 30)); dd = ImageDraw.Draw(sheet)
for i, (n, p) in enumerate(V):
    X, Y = (i % 2) * 660, (i // 2) * 291
    dd.text((X + 8, Y + 6), n, font=fl, fill=(240, 240, 240)); sheet.paste(p.convert('RGB'), (X, Y + 40))
sheet.save(os.path.join(OUT, 's339o-r5-fill-sheet.png')); print('ok')
