# set 339l round 2: more placements (A5 gold row, SAP chips, top-right column, tab under cards)
import sys, os
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339l_mocks.py'), encoding='utf-8').read())

# split pieces (icon / text) for stacking
P['rt'] = piece((38, 873, 137, 917))
P['troi'] = piece((155, 873, 198, 917))
P['trot'] = piece((202, 873, 292, 917))
P['hi'] = piece((306, 873, 352, 917))
P['ht'] = piece((354, 873, 383, 917))

BG = (21, 36, 44)
def keyed(img):
    # transparent where the piece is just the box's dark fill (so it can sit on the see-through shop plate)
    im = img.convert('RGBA'); px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            d = abs(r - BG[0]) + abs(g - BG[1]) + abs(b - BG[2])
            px[x, y] = (r, g, b, 255 if d > 30 else int(255 * d / 30))
    return im

def row(items, s, gap):
    its = [keyed(sc(P[k], s)) for k in items]
    w = sum(i.width for i in its) + gap * (len(its) - 1); h = max(i.height for i in its)
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0)); x = 0
    for i in its:
        out.alpha_composite(i, (x, (h - i.height) // 2)); x += i.width + gap
    return out

def wipe(img, box_, src_dx):
    x0, y0, x1, y1 = box_
    img.paste(base.crop((x0 + src_dx, y0, x1 + src_dx, y1)), (x0, y0))

def lv_extend(im, items, s=0.46, front=False):
    rowi = base.crop((127, 229, 596, 258))
    fill = base.crop((338, 229, 360, 258))
    cap = rowi.crop((rowi.width - 18, 0, rowi.width, rowi.height))
    body = rowi.crop((0, 0, rowi.width - 18, rowi.height))
    its = [sc(P[k], s) for k in items]
    extra = sum(i.width for i in its) + 6 * (len(its) - 1) + 30
    nr = Image.new('RGB', (body.width + extra + cap.width, rowi.height))
    divp = base.crop((195, 233, 200, 254))
    if front:
        lead = rowi.crop((0, 0, 14, rowi.height))
        nr.paste(lead, (0, 0)); nr.paste(fill.resize((extra, rowi.height), Image.NEAREST), (14, 0))
        nr.paste(body.crop((14, 0, body.width, body.height)), (14 + extra, 0))
        x = 18
        for i in its:
            nr.paste(i, (x, (rowi.height - i.height) // 2)); x += i.width + 6
        nr.paste(divp, (14 + extra - 10, 2))
    else:
        nr.paste(body, (0, 0)); nr.paste(fill.resize((extra, rowi.height), Image.NEAREST), (body.width, 0))
        x = body.width + 18; nr.paste(divp, (x - 12, 2))
        for i in its:
            nr.paste(i, (x, (rowi.height - i.height) // 2)); x += i.width + 6
    nr.paste(cap, (nr.width - cap.width, 0))
    im.paste(nr, (127, 229))

more = {}
# gold row measured: coin+31 = 142..215, "รอบหน้า +13" = 378..508, text centre y 52; free gap 215..378

# A5a: gap in the gold row = trophy + hearts (centred in the gap); "รอบ 1" moves to the front of the Lv row
im = erase_box(base.copy())
r = row(['tro', 'heart'], 0.56, 8)
im.paste(r, ((215 + 378) // 2 - r.width // 2, 52 - r.height // 2), r)
lv_extend(im, ['round'], front=True)
more['A5a'] = label(im, 'A5a แถวเงิน: ถ้วย+หัวใจ ในช่องว่าง · รอบ 1 ไปหน้า Lv')

# A5b: gold row = 31 · รอบ 1 · trophy · hearts (all of it); "รอบหน้า +13" moves to the end of the Lv row
im = erase_box(base.copy())
wipe(im, (370, 38, 515, 68), -150)
r = row(['round', 'div', 'tro', 'heart'], 0.6, 8)
im.paste(r, (508 - r.width, 52 - r.height // 2), r)
nxt = base.crop((376, 38, 512, 68))
nxt = sc(nxt, 0.62)
P['next'] = nxt
lv_extend(im, ['next'], s=1.0)
more['A5b'] = label(im, 'A5b แถวเงิน: 31 · รอบ · ถ้วย · หัวใจ  (รอบหน้า +13 ไปท้ายแถบ Lv)')

# A5c: Super Auto Pets style: 3 separate small chips under the Lv row; left = Lv row left 127, gap 6 under it
im = erase_box(base.copy())
x = 127
for k in ['round', 'tro', 'heart']:
    w_ = int(P[k].width * 0.62) + 26
    b = make_box(w_, 40, [k], s=0.62)
    im.paste(b, (x, 262), b); x += w_ + 6
more['A5c'] = label(im, 'A5c ชิปแยก 3 อันใต้แถบ Lv (แบบ Super Auto Pets)')

# A6: top-right column: same height as the shop plate (22..229), right edge = 1684 (fight button right edge)
im = erase_box(base.copy())
b = make_box(1684 - 1606, 229 - 22, ['round', 'troi', 'trot', 'hi', 'ht'], s=0.56, vertical=True, gap=4)
im.paste(b, (1606, 22), b)
more['A6'] = label(im, 'A6 ขวาบน เรียงตั้ง สูงเท่าแผงร้าน (ขอบขวาตรงปุ่มเริ่มสู้)')

# A1b: tab hanging from the shop plate, centred on the cards (558..1578 -> 1068), top = plate bottom 229
im = erase_box(base.copy())
b = make_box(300, 56, ALL, s=0.7, gap=8)
im.paste(b, (1068 - 150, 229), b)
more['A1b'] = label(im, 'A1b แท็บห้อยใต้แผงร้าน ตรงกลางแถวการ์ด')

# A1c: tab hanging under the shop plate, at the plate's right end (right edge = plate right 1599)
im = erase_box(base.copy())
b = make_box(300, 56, ALL, s=0.7, gap=8)
im.paste(b, (1599 - 300, 229), b)
more['A1c'] = label(im, 'A1c แท็บห้อยใต้แผงร้าน ชิดขวา (ขอบขวาตรงแผงร้าน)')

for k, v in more.items():
    v.save(f'{OUT}/s339l-{k}.png')
tw, th = W // 2, H // 2
items = list(more.items())
rows_ = (len(items) + 1) // 2
sheet = Image.new('RGB', (tw * 2 + 10, (th + 10) * rows_), (20, 20, 20))
for n, (k, v) in enumerate(items):
    sheet.paste(v.resize((tw, th), Image.LANCZOS), ((n % 2) * (tw + 10), (n // 2) * (th + 10)))
sheet.save(f'{OUT}/s339l-sheet2.png')
print('ok2')
