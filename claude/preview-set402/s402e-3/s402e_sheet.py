# set 402e spot 3 sheets: python s402e_sheet.py <shots root> <out dir> <IBM Plex Thai ttf>
import sys
from PIL import Image, ImageDraw, ImageFont
R, O, F = sys.argv[1:4]
f = ImageFont.truetype(F, 28)
ROWS = [('now', 'ตอนนี้'), ('a1', 'A1 · หรี่ทั้ง "รอบหน้า +25" และ 0%'), ('a2', 'A2 · หรี่เฉพาะ 0%')]
def shot(v, l='th', s='1920x1080'): return Image.open(f'{R}/{s}/{l}-{v}.png').convert('RGB')
def sheet(name, cells, k, s='1920x1080', mode=Image.LANCZOS):
    # cells = [(lang, tail, box)] stacked under each variant's label
    W = max(round((b[2] - b[0]) * k) for _, _, b in cells)
    H = sum(round((b[3] - b[1]) * k) + 10 for _, _, b in cells) + 48
    im = Image.new('RGB', (W + 40, len(ROWS) * H + 14), (20, 23, 28)); d = ImageDraw.Draw(im); y = 6
    for v, t in ROWS:
        d.text((20, y), t, font=f, fill=(240, 205, 100)); y += 48
        for l, tl, b in cells:
            c = shot(v + tl, l, s).crop(b)
            if k != 1: c = c.resize((round(c.width * k), round(c.height * k)), mode)
            im.paste(c, (20, y)); y += c.height + 10
    im.save(f'{O}/{name}.png'); print(name, im.size)
P = (110, 5, 1810, 340)
L, S = (130, 25, 700, 90), (130, 252, 700, 290)
for l in ('th', 'en'): sheet(f's402e-3-shop-{l}', [(l, '', P)], 1)
sheet('s402e-3-text-zoom', [('th', '', L), ('th', '', S), ('en', '', L), ('th', '-r1', S)], 2)
q = lambda b: tuple(round(v * 1600 / 1920) for v in b)
sheet('zoom-1600', [('th', '', q(L)), ('th', '', q(S)), ('en', '', q(L))], 3, '1600x900')
