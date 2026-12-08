# s342zm owner sheet: before (342zl) · after board 1600 + 1920 · bench card picture vs on screen (x8)
import json, os, sys
from PIL import Image, ImageDraw, ImageFont
d = sys.argv[1]
F = ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf', 26)
Z = 8

def crop_group(tag, shot, kind, key, pad=5, use_lo=False):
    js = json.load(open(os.path.join(d, f'{tag}_{shot}.json')))
    g = [g for g in js['groups'] if g['kind'] == kind and key in g['name']][0]
    rr = [r for v in g['rows'].values() for r in v]
    x0 = int(min(r[0] for r in rr)) - pad; y0 = int(min(r[1] for r in rr)) - pad
    x1 = int(max(r[0] + r[2] for r in rr)) + pad; y1 = int(max(r[1] + r[3] for r in rr)) + pad
    if use_lo:
        lo = Image.open(os.path.join(d, g['img'])).convert('RGBA')
        im = Image.new('RGBA', lo.size, (128, 128, 128, 255)); im.alpha_composite(lo); im = im.convert('RGB')
    else:
        im = Image.open(os.path.join(d, f'{tag}_{shot}.png')).convert('RGB')
        if kind == 'card_lo':  # same card on screen: texel 0 at tex0 (fractional) → nearest screen px box
            tx, ty = g['tex0']
            x0, x1 = int(x0 + tx), int(x1 + tx) + 1
            y0, y1 = int(y0 + ty), int(y1 + ty) + 1
    c = im.crop((x0, y0, x1, y1))
    return c.resize((c.width * Z, c.height * Z), Image.NEAREST)

before = Image.open(os.path.join(d, 'ref', 'before.png')).convert('RGB')
items = [
    ('ก่อน (342zl): ช่อง 3|4 เห็นพื้น — ช่อง 2|3 ดำ 1 px', before),
    ('หลัง · สนาม 1600×900 · 7 ป้าย: ทุกช่องดำ 2 px ไม่เห็นพื้น · แถวบน-ล่างห่าง 2 px', crop_group('r1600', 'b_7chips', 'board', 'Chips_b_1_0')),
    ('หลัง · สนาม 1920×1061 · 7 ป้าย: ทุกช่องดำ 2 px (ป้ายกว้างขึ้นตามจอ)', crop_group('r1920', 'b_7chips', 'board', 'Chips_b_1_0')),
    ('การ์ดม้านั่ง 1600 · ภาพการ์ดเอง (ก่อนวางลงจอ): ทุกช่อง 2 px', crop_group('r1600', 'b_7chips', 'card_lo', 'n_0', use_lo=True)),
    ('การ์ดม้านั่งเดียวกัน · บนจอจริง: ภาพการ์ดวางเหลื่อมเศษพิกเซล (y 690.17) = ทั้งการ์ดเบลอ ช่องเบลอไม่เท่ากัน', crop_group('r1600', 'b_7chips', 'card_lo', 'n_0')),
]
W = max(c.width for _, c in items) + 30
H = sum(c.height + 52 for _, c in items) + 10
sheet = Image.new('RGB', (W, H), (28, 28, 32))
dr = ImageDraw.Draw(sheet)
y = 8
for lab, c in items:
    dr.text((14, y), lab, font=F, fill=(240, 240, 240))
    sheet.paste(c, (14, y + 40))
    y += c.height + 52
sheet.save(os.path.join(d, 's342zm_gaps.png'))
print(sheet.size)
