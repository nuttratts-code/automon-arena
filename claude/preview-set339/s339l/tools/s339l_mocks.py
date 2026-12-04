# set 339l: round/trophy/lives box ideas A1-A4 as PIL mocks on the r38port prep shot.
# Uses only crops of the real painted pieces (no code-drawn lines).
import sys
from PIL import Image, ImageDraw, ImageFont
SRC = sys.argv[1]; OUT = sys.argv[2]
base = Image.open(SRC).convert('RGB')
W, H = base.size

# measured (px, 1708x960): box outer 21..397 x 851..940 · bench tray 528..1233 x 768..940
# fight 1368..1683 x 800..939 · shop plate 112..1598 bottom 230 · Lv row 127..594 x 231..256
BOX = (21, 851, 398, 941)
box = base.crop(BOX)
# clean interior (remove text): stretch a clean column (x 28..31 = box-local 7..10) over the inside
_col = box.crop((7, 5, 10, box.height - 5))
box.paste(_col.resize((box.width - 12 - 7, _col.height), Image.NEAREST), (7, 5))
M = 16  # 9-slice margin (rim + cut corner)

def frame(w, h):
    bw, bh = box.size
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    def part(x0, y0, x1, y1, dx, dy, dw, dh):
        p = box.crop((x0, y0, x1, y1))
        if dw > 0 and dh > 0:
            out.paste(p.resize((dw, dh), Image.NEAREST), (dx, dy))
    xs = [(0, M, 0, M), (M, bw - M, M, w - 2 * M), (bw - M, bw, w - M, M)]
    ys = [(0, M, 0, M), (M, bh - M, M, h - 2 * M), (bh - M, bh, h - M, M)]
    for sx0, sx1, dx, dw in xs:
        for sy0, sy1, dy, dh in ys:
            part(sx0, sy0, sx1, sy1, dx, dy, dw, dh)
    # cut corners: copy alpha from source corners (areas outside the frame = background in source)
    return out

def corner_mask(fr):
    # make the outside of the 2 cut corners transparent: pixels that look like background (not dark/gold)
    px = fr.load(); w, h = fr.size
    for (cx, cy, sx, sy) in [(0, 0, 1, 1), (w - 1, h - 1, -1, -1)]:
        for i in range(M):
            for j in range(M):
                x, y = cx + sx * i, cy + sy * j
                if i + j < 9:
                    px[x, y] = (0, 0, 0, 0)
    return fr

def piece(b):
    return base.crop(b)
P = {
    'round': piece((38, 873, 137, 917)),
    'div': piece((144, 871, 151, 920)),
    'tro': piece((155, 873, 292, 917)),
    'heart': piece((306, 873, 383, 917)),
}

def sc(img, s):
    return img.resize((max(1, round(img.width * s)), max(1, round(img.height * s))), Image.LANCZOS)

def make_box(w, h, items, s=1.0, vertical=False, gap=10):
    fr = corner_mask(frame(w, h))
    its = [sc(P[k], s) for k in items]
    if not vertical:
        tw = sum(i.width for i in its) + gap * (len(its) - 1)
        x = (w - tw) // 2
        for i in its:
            fr.paste(i, (x, (h - i.height) // 2)); x += i.width + gap
    else:
        th = sum(i.height for i in its) + gap * (len(its) - 1)
        y = (h - th) // 2
        for i in its:
            fr.paste(i, ((w - i.width) // 2, y)); y += i.height + gap
    return fr

def erase_box(img):
    # background patch: same columns, 100 px higher (grass) -> covers the old box
    patch = base.crop((0, 746, 420, 846))
    mask = Image.new('L', patch.size, 255)
    md = mask.load()
    for x in range(patch.width):
        for y in range(patch.height):
            a = min(1.0, (patch.width - x) / 24.0, (y + 1) / 6.0)
            md[x, y] = int(255 * a)
    img.paste(patch, (0, 846), mask)
    img.paste(base.crop((0, 840, 405, 860)).crop((0,0,1,1)), (-5,-5))
    return img

def erase_icons(img):
    patch = base.crop((1080 - 360, 296, 1410 - 360, 366))
    img.paste(patch, (1080, 296))
    return img

font = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
def label(img, text):
    d = ImageDraw.Draw(img)
    d.rectangle((0, H - 0, 0, H), fill=None)
    tw = d.textlength(text, font=font)
    d.rectangle((W // 2 - tw // 2 - 12, 392, W // 2 + tw // 2 + 12, 430), fill=(0, 0, 0))
    d.text((W // 2 - tw // 2, 396), text, font=font, fill=(255, 230, 120))
    return img

shots = {}
ALL = ['round', 'div', 'tro', 'heart']

# A1: top centre, under the shop plate, in place of the book/skull row.
# rule: centre x = screen centre 854 = shop plate centre (112..1598 -> 855); top = Lv row top 231 (same line as the Lv row)
im = erase_icons(erase_box(base.copy()))
b = make_box(300, 64, ALL, s=0.78, gap=8)
im.paste(b, (854 - 150, 231), b)
shots['A1'] = label(im, 'A1 ย้ายขึ้นบนกลางจอ (ใต้แผงร้าน, แทนแถวหนังสือ/หัวกะโหลก)')

# A2: grouped with the fight button: same width + left/right edges as the button (1368..1683),
# bottom = button top 800 - 14 (14 = gap between shop cards)
im = erase_box(base.copy())
b = make_box(316, 64, ALL, s=0.78, gap=8)
im.paste(b, (1368, 800 - 14 - 64), b)
shots['A2'] = label(im, 'A2 รวมกับปุ่มเริ่มสู้ (กว้างเท่าปุ่ม วางบนปุ่ม)')

# A3a: bottom-left, bench height (top 768, bottom 940 = bench tray), 3 rows stacked, left 21 (old margin)
im = erase_box(base.copy())
b = make_box(190, 940 - 768 + 1, ['round', 'tro', 'heart'], s=1.0, vertical=True, gap=8)
im.paste(b, (21, 768), b)
shots['A3a'] = label(im, 'A3a ซ้ายล่างเดิม สูงเท่าแถบม้านั่ง เรียงตั้ง')

# A3b: bottom-left, flush with the screen corner (left + bottom rim off-screen), same size as now
im = erase_box(base.copy())
b = make_box(377 + 8, 90 + 8, ALL, s=1.0)
im.paste(b, (-8, H - 90), b)
shots['A3b'] = label(im, 'A3b ซ้ายล่างเดิม ติดขอบจอ')

# A4: in the Lv/odds row: row stretched to the right, same height (231..256), items scaled to row text height
im = erase_box(base.copy())
row = base.crop((127, 229, 596, 258))
fill = base.crop((338, 229, 360, 258))
cap = row.crop((row.width - 18, 0, row.width, row.height))
body = row.crop((0, 0, row.width - 18, row.height))
its = [sc(P[k], 0.46) for k in ALL]
extra = sum(i.width for i in its) + 6 * 3 + 30
neww = body.width + extra + cap.width
nr = Image.new('RGB', (neww, row.height))
nr.paste(body, (0, 0))
nr.paste(fill.resize((extra, row.height), Image.NEAREST), (body.width, 0))
nr.paste(cap, (body.width + extra, 0))
x = body.width + 18
divp = sc(base.crop((195, 233, 200, 254)), 1.0)
nr.paste(divp, (x - 12, 2))
for i in its:
    nr.paste(i, (x, (row.height - i.height) // 2)); x += i.width + 6
im.paste(nr, (127, 229))
shots['A4'] = label(im, 'A4 รวมในแถบ Lv/โอกาส (ต่อท้ายขวา)')

for k, v in shots.items():
    v.save(f'{OUT}/s339l-{k}.png')

# contact sheet 2 cols (half size) incl. current
cur = label(base.copy(), 'ตอนนี้ (ซ้ายล่าง)')
order = [('now', cur)] + list(shots.items())
tw, th = W // 2, H // 2
sheet = Image.new('RGB', (tw * 2 + 10, (th + 10) * 3), (20, 20, 20))
for n, (k, v) in enumerate(order):
    sheet.paste(v.resize((tw, th), Image.LANCZOS), ((n % 2) * (tw + 10), (n // 2) * (th + 10)))
sheet.save(f'{OUT}/s339l-sheet.png')
print('ok')
