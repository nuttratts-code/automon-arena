# set 339o r4 (owner): round / wins / hearts box stacked like the owner's ref: small word or icon on top, big number under.
# 3 columns side by side (owner), E4 look kept (no frame, corner fade from the scene, black outline, black dividers).
# V1 word+icons on top · V2 words on top (icon beside number) · each in Thai + English (owner: game will be TH + EN).
# Usage: python -I s339o_r4_stack.py <clean_1920.png> <gui327 root> <out dir>
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
bg = Image.open(sys.argv[1]).convert('RGBA'); G = sys.argv[2]; OUT = sys.argv[3]
FONT = os.path.join(G, 'data/fonts/IBMPlexSansThai-SemiBold.ttf')
fs, fb = ImageFont.truetype(FONT, 22), ImageFont.truetype(FONT, 50)
tro = Image.open(os.path.join(G, 'data/ui_shop/icon_trophy_s336t.png')).convert('RGBA')
hea = Image.open(os.path.join(G, 'data/ui_shop/icon_heart_s336t.png')).convert('RGBA')
def icon(im, h, tint=None):
    im = im.resize((round(im.width * h / im.height), h), Image.LANCZOS)
    if tint:
        ch = im.split()   # = Godot self_modulate: multiply each channel
        im = Image.merge('RGBA', [ch[i].point(lambda v, c=tint[i]: v * c // 255) for i in range(3)] + [ch[3]])
    return im
WHITE, YEL, PINK, LBL = (240, 242, 244), (249, 207, 120), (240, 128, 150), (205, 210, 216)
def outline_text(lay, xy, txt, font, fill, anchor):
    d = ImageDraw.Draw(lay)
    d.text(xy, txt, font=font, fill=fill, anchor=anchor, stroke_width=3, stroke_fill=(6, 8, 10))
def column(top, num, ncol, icon_side=None):
    """returns an RGBA tile: top (str or image) centred over the big number"""
    t = Image.new('RGBA', (240, 110), (0, 0, 0, 0))
    nw = ImageDraw.Draw(t).textlength(num, font=fb)
    iw = icon_side.width + 6 if icon_side else 0
    w = int(max(nw + iw, (ImageDraw.Draw(t).textlength(top, font=fs) if isinstance(top, str) else top.width))) + 8
    cx = w / 2
    if isinstance(top, str):
        outline_text(t, (cx, 16), top, fs, LBL, 'mm')
    else:
        t.alpha_composite(top, (round(cx - top.width / 2), 16 - top.height // 2))
    x0 = cx - (nw + iw) / 2
    if icon_side:
        t.alpha_composite(icon_side, (round(x0), 66 - icon_side.height // 2)); x0 += iw
    outline_text(t, (x0, 66), num, fb, ncol, 'lm')
    return t.crop((0, 0, w, 110))
def panel(cols):
    x = 46; im = bg.copy(); y = 1061 - 30 - 110
    for i, c in enumerate(cols):
        if i:
            ImageDraw.Draw(im).rectangle((x + 10, y + 12, x + 11, y + 92), fill=(6, 8, 10)); x += 22
        im.alpha_composite(c, (x, y)); x += c.width
    return im.crop((0, 760, 760, 1061)), x
ic_t, ic_h = icon(tro, 30, YEL), icon(hea, 28)
sm_t, sm_h = icon(tro, 34, YEL), icon(hea, 32)
V = [('V1 ไทย · คำ/ไอคอนบน', [column('รอบ', '12', WHITE), column(sm_t, '7/10', YEL), column(sm_h, '5', PINK)]),
     ('V1 English', [column('ROUND', '12', WHITE), column(sm_t, '7/10', YEL), column(sm_h, '5', PINK)]),
     ('V2 ไทย · คำบนทุกช่อง', [column('รอบ', '12', WHITE), column('ชนะ', '7/10', YEL, ic_t), column('ชีวิต', '5', PINK, ic_h)]),
     ('V2 English', [column('ROUND', '12', WHITE), column('WINS', '7/10', YEL, ic_t), column('LIVES', '5', PINK, ic_h)])]
fl = ImageFont.truetype(FONT, 26)
tiles = []
for name, cols in V:
    p, right = panel(cols); tiles.append((name, p, right))
sheet = Image.new('RGB', (760 * 2 + 30, (301 + 44) * 2 + 10), (24, 26, 30)); d = ImageDraw.Draw(sheet)
for i, (name, p, right) in enumerate(tiles):
    X = (i % 2) * 790; Y = (i // 2) * 355
    d.text((X + 10, Y + 6), f'{name} · ขวาสุด x {right}', font=fl, fill=(240, 240, 240)); sheet.paste(p.convert('RGB'), (X, Y + 44))
    print(name, 'right edge', right)
sheet.save(os.path.join(OUT, 's339o-r4-stack-sheet.png'))
