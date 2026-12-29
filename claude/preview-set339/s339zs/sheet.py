# set 339zs before / after sheets from the 1920 shots. python sheet.py <shots root> <game root> <out dir>
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
R, G, O = sys.argv[1:4]
F = lambda s: ImageFont.truetype(G + '/data/fonts/IBMPlexSansThai-SemiBold.ttf', s, layout_engine=ImageFont.Layout.RAQM)
BG, GOLD, INK = (20, 23, 28), (240, 200, 96), (245, 244, 237)
im = lambda v, l, n: Image.open(f'{R}/{v}-{l}/{n}.png').convert('RGB')
FI, TI = (1470, 760, 1914, 1061), (0, 760, 444, 1061)

def grid(rows, box_of, name, k=1.0):
    """rows = (label, lang, shot, box); before left, after right, TH then EN"""
    w, h = round(444 * k), round(301 * k); g = 16; lab = 230
    W = lab + 4 * (w + g) + g; H = 60 + len(rows) * (h + g)
    s = Image.new('RGB', (W, H), BG); q = ImageDraw.Draw(s)
    for i, t in enumerate(('ก่อน · ไทย', 'หลัง · ไทย', 'ก่อน · English', 'หลัง · English')):
        q.text((lab + i * (w + g), 12), t, font=F(28), fill=GOLD)
    for r, (label, shot, box) in enumerate(rows):
        y = 60 + r * (h + g)
        for j, t in enumerate(label.split('\n')): q.text((14, y + 10 + j * 34), t, font=F(24), fill=INK)
        for i, (v, l) in enumerate((('before', 'th'), ('after', 'th'), ('before', 'en'), ('after', 'en'))):
            s.paste(im(v, l, shot).crop(box).resize((w, h), Image.LANCZOS), (lab + i * (w + g), y))
    s.save(f'{O}/{name}.png'); print(name, s.size)

grid([('4+6 บอร์ดว่าง\nยังไม่กด', '1-empty', FI), ('6+7 บอร์ดว่าง\nกดครั้งแรก', '2-empty-pressed', FI), ('4+5 ปกติ', '4-fight', FI),
      ('5 รอบบอส', '8-boss', FI), ('ช่องพักมีตัว\nยังไม่กด', '5-xs', FI), ('7 ช่องพักมีตัว\nกดแล้ว', '6-xs-pressed', FI)], None, 's339zs-1-fight')
grid([('8 ชี้หัวใจ', '3-tip-lives', TI), ('8 ชี้ถ้วย', '3-tip-wins', TI)], None, 's339zs-2-hover')
# spot 3: the 4 tiers of the steel emblem, x2
t = Image.new('RGB', (110 + 4 * 476, 60 + 2 * 216), BG); q = ImageDraw.Draw(t)
for i, n in enumerate((1, 2, 4, 6)):
    q.text((110 + i * 476, 12), f'{n} ตัว', font=F(28), fill=GOLD)
    for j, v in enumerate(('before', 'after')):
        t.paste(im(v, 'th', f'7-steel{n}').crop((0, 305, 230, 405)).resize((460, 200), Image.LANCZOS), (110 + i * 476, 60 + j * 216))
for j, l in enumerate(('ก่อน', 'หลัง')): q.text((14, 60 + j * 216 + 80), l, font=F(28), fill=INK)
t.save(f'{O}/s339zs-3-tribe.png')
# black button: is it the same black? (left strip of the button, no swords / text there)
for l in ('th', 'en'):
    a, b = (np.asarray(im(v, l, '5-xs').crop((1555, 890, 1575, 1030)), int) for v in ('before', 'after'))
    print(l, 'black button left strip max diff', abs(a - b).max(), 'mean colour', a.mean((0, 1)).round(1), b.mean((0, 1)).round(1))
