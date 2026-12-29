# set 415z-6: boss life bars, sample sheets drawn on a fresh shot of the sample (s339zzf/g, B1, 1920x1061)
# python -I z6_sheet.py <shot before the break> <shot after the break> <font folder> <out folder>
import sys
from PIL import Image, ImageDraw, ImageFont
SHOT, AFTER, FD, OUT = sys.argv[1:5]
base = Image.open(SHOT).convert('RGB')
X0, Y0, W, H = 1482, 752, 102, 6        # the HP strip in the shot; frame 2 px round HP + cooldown strip (Y0-2 .. Y0+14)
CROP = (1440, 700, 1600, 780)
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))
GREEN, AMBER, CREAM, EDGE = h('#5e9a45'), h('#bf8530'), h('#f6e7c3'), (5, 8, 10)
SETS = {  # x5 x4 x3 x2 x1
    'S1': [GREEN, h('#8a5fc0'), h('#2f9fae'), h('#c65a95'), AMBER],
    'S2': [h('#8a5fc0'), h('#3f7fc0'), h('#2f9fae'), h('#c9a832'), GREEN],
    'S3': [h('#8a5fc0'), h('#3f7fc0'), GREEN, h('#c9a832'), h('#c23b3b')],
}
th = lambda n: ImageFont.truetype(FD + '/IBMPlexSansThai-SemiBold.ttf', n)
mono = lambda px: ImageFont.truetype(FD + '/IBMPlexMono-Medium.ttf', px)

def mix(a, b, t): return tuple(round(x + (y - x) * t) for x, y in zip(a, b))

def strip(d, x, w, col, cutl):
    if w <= 0: return
    d.rectangle((x, Y0, x + w - 1, Y0 + H - 1), fill=col)
    d.rectangle((x + 2, Y0, x + w - 1, Y0 + 1), fill=mix(col, (255, 250, 217), .14))

def number(im, t, kind, col):
    d = ImageDraw.Draw(im)
    cy = Y0 + 6.5                        # middle of the frame (HP + cooldown strip)
    px = {'N1': 18, 'N2': 25, 'N3': 18, 'C1': 18, 'C2': 18}[kind]
    f = mono(px)
    l, tp, r, b = f.getbbox(t[1])
    adv = f.getlength('0')
    w = round(f.getlength('x') * .86 + adv * (len(t) - 1))
    right = X0 - 2 - 4                   # 4 px free before the frame
    x = right - w
    if kind == 'N3':
        x0, y0, x1, y1 = right - w - 7, Y0 - 3, right + 1, Y0 + 16
        pts = [(x0 + 4, y0), (x1, y0), (x1, y1 - 4), (x1 - 4, y1), (x0, y1), (x0, y0 + 4)]
        d.polygon(pts, fill=mix(col, (0, 0, 0), .12), outline=EDGE)
        x = x0 + 4
    y = round(cy - (tp + b) / 2)
    at = [(x, 'x')] + [(x + round(f.getlength('x') * .86 + i * adv), c) for i, c in enumerate(t[1:])]
    e = 2
    for ax, c in at:
        for dx, dy in [(-e, 0), (e, 0), (0, -e), (0, e), (-1, -1), (1, -1), (-1, 1), (1, 1)]: d.text((ax + dx, y + dy), c, font=f, fill=EDGE)
    for ax, c in at:
        for _ in range(2): d.text((ax, y), c, font=f, fill={'C1': col, 'C2': mix(col, (255, 255, 255), .35)}.get(kind, (255, 255, 255)))

def bar(cols, left, frac, back='next', num='N1', show=True, trail=0.0, src=None):
    im = (src or base).copy()
    d = ImageDraw.Draw(im)
    col = cols[len(cols) - left]
    under = cols[len(cols) - left + 1] if left > 1 else None
    empty = (22, 20, 17)
    if under and back == 'next': empty = under
    if under and back == 'dim': empty = mix(under, (12, 11, 9), .6)
    strip(d, X0, W, empty, True) if under and back != 'dark' else d.rectangle((X0, Y0, X0 + W - 1, Y0 + H - 1), fill=empty)
    hw = round(W * frac)
    tw = round(W * trail)
    if tw: d.rectangle((X0 + hw, Y0, X0 + hw + tw - 1, Y0 + H - 1), fill=CREAM)
    strip(d, X0, hw, col, True)
    if hw: d.point([(X0, Y0), (X0 + 1, Y0), (X0, Y0 + 1)], fill=(30, 27, 23))
    if show: number(im, 'x%d' % left, num, col)
    return im

def sheet(name, title, rows, z, crop=CROP, lab=300, note=''):
    cw, ch = (crop[2] - crop[0]) * z, (crop[3] - crop[1]) * z
    small = crop[3] - crop[1]
    n = max(len(r[2]) for r in rows)
    GAP = 14
    w = lab + n * (cw + GAP) + GAP
    rh = ch + small + 34
    im = Image.new('RGB', (w, 84 + len(rows) * rh), (24, 28, 33))
    d = ImageDraw.Draw(im)
    d.text((20, 14), title, font=th(34), fill=(240, 240, 235))
    y = 78
    for key, words, cells in rows:
        d.text((20, y + 4), key, font=th(40), fill=(255, 214, 120))
        d.multiline_text((20, y + 62), words, font=th(22), fill=(215, 220, 224), spacing=8)
        for i, c in enumerate(cells):
            x = lab + i * (cw + GAP)
            p = c.crop(crop)
            im.paste(p.resize((cw, ch), 0), (x, y))
            im.paste(p, (x, y + ch + 6))
            d.text((x + crop[2] - crop[0] + 12, y + ch + 6 + small // 2 - 12), 'ขนาดจริง', font=th(18), fill=(150, 156, 162))
        y += rh
    im.save(OUT + '/' + name, quality=93)
    print(name, im.size)

R = SETS['S1']
FR = [.62, .45, .7, .38, .55]
lefts = [5, 4, 3, 2, 1]
if __name__ == '__main__':
    BC = (1444, 722, 1596, 776)
    sheet('z6-1-colours.jpg', 'สีของหลอด: ซ้ายไปขวา = เหลือ 5 หลอด จนถึงหลอดสุดท้าย', [
        ('S1', 'หลอดแรกเขียวเหมือนตัวอื่น\nหลอดสุดท้ายสีส้ม\nแบบเลือดน้อยของวันนี้', [bar(SETS['S1'], l, f) for l, f in zip(lefts, FR)]),
        ('S2', 'หลอดแรกม่วง\nหลอดสุดท้ายเขียว\nเหมือนตัวอื่น', [bar(SETS['S2'], l, f) for l, f in zip(lefts, FR)]),
        ('S3', 'หลอดแรกม่วง\nหลอดสุดท้ายแดง\nใกล้สีแถบคูลดาวน์', [bar(SETS['S3'], l, f) for l, f in zip(lefts, FR)]),
    ], 3, BC)
    sheet('z6-2-behind.jpg', 'ส่วนที่หมดไปของหลอด: เห็นอะไรข้างหลัง (เหลือ 4 หลอด, เพิ่งโดนตี, หลอดสุดท้าย)', [
        (k, t, [bar(R, 4, .55, b), bar(R, 4, .35, b, trail=.2), bar(R, 1, .55, b)]) for k, t, b in [
            ('H1', 'สีเต็มของหลอดถัดไป', 'next'), ('H2', 'สีหม่นของหลอดถัดไป', 'dim'), ('H3', 'พื้นมืดเหมือนวันนี้', 'dark')]], 4, BC)
    NC = (1410, 690, 1610, 780)
    sheet('z6-3-number.jpg', 'ตัวเลขหน้าหลอด (เหลือ 5, 3, 1 หลอด)', [
        (k, t, [bar(R, l, f, num=k) for l, f in ((5, .62), (3, .7), (1, .55))]) for k, t in [
            ('N1', 'ขนาดเท่าเลขบนโล่', ), ('N2', 'ใหญ่ขึ้น 40%'), ('N3', 'อยู่บนป้ายสีของหลอด')]], 4, NC)
    sheet('z6-5-number-colour.jpg', 'N1 สีเดียวกับหลอด (เหลือ 5 ถึง 1 หลอด)', [
        (k, t, [bar(R, l, f, num=k) for l, f in zip(lefts, FR)]) for k, t in [
            ('C1', 'สีเดียวกับหลอดพอดี'), ('C2', 'สีเดียวกัน สว่างขึ้น')]], 3, BC)
    # pieces of the broken bar: the green ones of today turned into the colour of the bar that broke (here violet, 4 -> 3)
    after = Image.open(AFTER).convert('RGB')
    new = after.copy()
    px = new.load()
    for yy in range(560, 762):
        for xx in range(1380, 1700):
            if yy >= 748 and xx < 1590: continue
            r, g, b = px[xx, yy]
            if g > 170 and g - r > 35 and g - b > 60: px[xx, yy] = tuple(min(255, round(c * g / 200)) for c in h('#9a6ad6'))
    sheet('z6-4-pieces.jpg', 'หลอดแตก จากเหลือ 4 เป็นเหลือ 3 หลอด:   ซ้าย P1 = เศษสีเขียวแบบวันนี้   ขวา P2 = เศษสีของหลอดที่แตก (ม่วง)', [
        ('', '', [bar(R, 3, .9, src=after), bar(R, 3, .9, src=new)])], 4, (1390, 640, 1690, 780), 14)
    # in the fight, real size
    im = bar(R, 4, .55)
    im.crop((1100, 440, 1800, 840)).save(OUT + '/z6-0-place.png')
