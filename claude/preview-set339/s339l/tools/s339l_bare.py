# set 339l round 3: bottom-left as now, NO frame. 3 variants: bare · dark halo · soft dark fade
import sys, os
from PIL import Image, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339l_more.py'), encoding='utf-8').read().split("more = {}")[0])

def keyed(img):
    im = img.convert('RGBA'); px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            d = abs(r - BG[0]) + abs(g - BG[1]) + abs(b - BG[2])
            px[x, y] = (r, g, b, 0 if d < 40 else min(255, int(255 * (d - 40) / 30)))
    return im

def erase_box(img):
    # mirror the grass just above the box down over it (seam-free at the top), fade into the grass on the right
    src = base.crop((0, 851 - 109, 432, 851)).transpose(Image.FLIP_TOP_BOTTOM)
    m = Image.new('L', src.size, 255); mp = m.load()
    for x in range(398, 432):
        for y in range(src.height):
            mp[x, y] = int(255 * (432 - x) / 34)
    img.paste(src, (0, 851), m)
    return img

# the whole content strip of the box, keyed off the dark fill, at the SAME spot as now (x 38..386, y 873..917)
strip = keyed(base.crop((38, 873, 386, 917)))
pos = (38, 873)

def halo(img, r=4, a=200):
    al = img.split()[3].filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(r))
    al = al.point(lambda v: min(255, int(v * a / 255 * 1.6)))
    sh = Image.new('RGBA', img.size, (0, 0, 0, 0)); sh.putalpha(al)
    return sh

bare = {}
im = erase_box(base.copy()).convert('RGBA')
im.alpha_composite(strip, pos)
bare['B1'] = label(im.convert('RGB'), 'B1 ไม่มีกรอบ ไม่มีอะไรรอง (ตำแหน่งเดิม)')

im = erase_box(base.copy()).convert('RGBA')
pad = 12
big = Image.new('RGBA', (strip.width + pad * 2, strip.height + pad * 2), (0, 0, 0, 0)); big.alpha_composite(strip, (pad, pad))
im.alpha_composite(halo(big), (pos[0] - pad, pos[1] - pad))
im.alpha_composite(strip, pos)
bare['B2'] = label(im.convert('RGB'), 'B2 ไม่มีกรอบ + เงาดำนุ่มรอบตัวหนังสือ')

im = erase_box(base.copy()).convert('RGBA')
# soft dark fade from the bottom-left corner: same area as the old box, fading out to the right and up
fw, fh = 470, 150
fade = Image.new('L', (fw, fh), 0); fp = fade.load()
for x in range(fw):
    for y in range(fh):
        ax = max(0.0, 1 - (x / fw) ** 2)
        ay = max(0.0, 1 - ((fh - y) / fh) ** 2)
        fp[x, y] = int(170 * ax * ay)
fade = fade.filter(ImageFilter.GaussianBlur(6))
dark = Image.new('RGBA', (fw, fh), (8, 14, 20, 0)); dark.putalpha(fade)
im.alpha_composite(dark, (0, H - fh))
im.alpha_composite(strip, pos)
bare['B3'] = label(im.convert('RGB'), 'B3 ไม่มีกรอบ + พื้นมืดจางๆ จากมุมจอ')

for k, v in bare.items():
    v.save(f'{OUT}/s339l-{k}.png')
cur = base.copy()
crops = [cur.crop((0, 760, 560, 960))] + [v.crop((0, 760, 560, 960)) for v in bare.values()]
sheet = Image.new('RGB', (560 * 2 + 10, 200 * 2 + 10), (20, 20, 20))
for n, c in enumerate(crops):
    sheet.paste(c, ((n % 2) * 570, (n // 2) * 210))
sheet = sheet.resize((sheet.width * 3 // 2, sheet.height * 3 // 2), Image.LANCZOS)
sheet.save(f'{OUT}/s339l-sheet3-zoom.png')
print('ok3')
