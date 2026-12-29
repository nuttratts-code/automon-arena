# set 415z STILLS: sheets for the owner. python -I z_sheet.py <s415z folder>   (base = real pictures of the game, new parts drawn on top)
import sys, math, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops, ImageEnhance
R = sys.argv[1].rstrip('/') + '/'
F = ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', 30); G = ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf', 23)
BG = (24, 27, 33)
op = lambda n: Image.open(R + n).convert('RGB')

def sheet(out, title, rows, w, h, zoom=1.0, note=''): # rows = [(label, [(caption, picture)])]
    cw, ch = int(w * zoom), int(h * zoom)
    n = max(len(r[1]) for r in rows)
    W = 20 + n * (cw + 12) + 8
    top = 62 + (34 if note else 0)
    H = top + len(rows) * (ch + 78) + 6
    s = Image.new('RGB', (W, H), BG); d = ImageDraw.Draw(s)
    d.text((20, 12), title, font=F, fill=(255, 214, 120))
    if note: d.text((20, 54), note, font=G, fill=(190, 197, 206))
    y = top
    for lab, cells in rows:
        d.text((20, y + 2), lab, font=ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', 25), fill=(255, 255, 255))
        for i, (cap, im) in enumerate(cells):
            x = 20 + i * (cw + 12)
            s.paste(im.resize((cw, ch), Image.NEAREST if zoom >= 1 else Image.LANCZOS), (x, y + 66))
            d.text((x + 2, y + 36), cap, font=G, fill=(205, 212, 220))
        y += ch + 78
    s.save(R + out, quality=93); print(out, s.size)

# ---- 1: the boss loses a bar / changes phase
DOT = 5
b0, b1 = op('barw/barw_0.png'), op('barw/barw_1.png')
box = (1250, 360, 1790, 830)
bar = (1481, 751, 1586, 760) # its HP bar
diff = ImageChops.difference(b0, b1).convert('L').point(lambda v: 255 if v > 24 else 0)
mask = Image.new('L', b0.size, 0); q = (1365, 450, 1670, 770)
mask.paste(diff.crop(q).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5)), q[:2])
ImageDraw.floodfill(mask, (1430, 640), 128); mask = mask.point(lambda v: 255 if v == 128 else 0) # the body only, no moving grass
out_ = mask.copy(); ImageDraw.floodfill(out_, (0, 0), 200); lit = out_.point(lambda v: 0 if v == 200 else 255) # + the numbers on it
ImageDraw.Draw(lit).rectangle((1474, 726, 1592, 764), fill=255) # + its tags and bar

def shards(im, t, n, far, cols, seed, size): # pieces of the old bar fly off, whole dots
    d = ImageDraw.Draw(im); r = random.Random(seed)
    for i in range(n):
        x0 = r.uniform(bar[0], bar[2]); a = r.uniform(-math.pi * 0.95, -math.pi * 0.05); v = r.uniform(0.45, 1.0) * far
        x = x0 + math.cos(a) * v * t; y = bar[1] + math.sin(a) * v * t + 210 * t * t
        s = r.choice(size) * DOT
        x, y = round(x / DOT) * DOT, round(y / DOT) * DOT
        d.rectangle([x - 1, y - 1, x + s, y + s], fill=(16, 18, 24)); d.rectangle([x, y, x + s - 1, y + s - 1], fill=r.choice(cols))

def halves(im, t): # the bar itself breaks in two, white hot
    d = ImageDraw.Draw(im); up = int(46 * t / 0.12); m = (bar[0] + bar[2]) // 2
    c = (255, 250, 225)
    d.polygon([(bar[0] - up // 2, bar[1] - up), (m - 4 - up // 3, bar[1] - up + 4), (m - 10 - up // 3, bar[3] - up + 4), (bar[0] - up // 2, bar[3] - up)], fill=c, outline=(16, 18, 24))
    d.polygon([(m + 6 + up // 3, bar[1] - up + 4), (bar[2] + up // 2, bar[1] - up), (bar[2] + up // 2, bar[3] - up), (m + up // 3, bar[3] - up + 4)], fill=c, outline=(16, 18, 24))

def ring(im, rx, width, col, al): # light on the ground, blocky like the game's own rings
    lay = Image.new('L', (im.width // DOT, im.height // DOT), 0); d = ImageDraw.Draw(lay)
    cx, cy = 1520 / DOT, 752 / DOT; r = rx / DOT; q = r * 0.27
    d.ellipse([cx - r, cy - q, cx + r, cy + q], fill=255); k = 1 - width
    d.ellipse([cx - r * k, cy - q * k, cx + r * k, cy + q * k], fill=0)
    lay = lay.resize(im.size, Image.NEAREST); glow = lay.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * 0.8))
    a = ImageChops.lighter(lay, glow).point(lambda v: int(v * al))
    a = ImageChops.subtract(a, mask) # behind the body
    im.paste(Image.new('RGB', im.size, col), (0, 0), a)

def boss(t, big):
    w = max(0.0, 1 - t / 0.16) if not big else max(0.0, 1 - max(0.0, t - 0.10) / 0.22)
    base = b0.copy()
    if big: # night for a moment, the boss stays lit
        k = 0.62 * (1 - max(0.0, (t - 0.30) / 0.35))
        dark = Image.blend(b0, Image.new('RGB', b0.size, (14, 16, 38)), max(0.0, k)); base = Image.composite(b0, dark, lit)
    white = Image.composite(b1, base, mask)
    if big: ring(base, 90 + 620 * t, 0.16, (255, 196, 90), max(0.0, 1 - t / 0.6))
    im = Image.blend(base, Image.composite(white, base, mask), min(1.0, w))
    if t <= 0.12: halves(im, t)
    cols = [(255, 250, 225), (120, 200, 90), (255, 214, 120)] if not big else [(255, 250, 225), (255, 196, 90), (240, 120, 50), (120, 200, 90)]
    shards(im, t + 0.04, 24 if not big else 46, 560 if not big else 760, cols, 5, [1, 2, 2] if not big else [1, 2, 2, 3])
    return im.crop(box)

T = [0.0, 0.10, 0.22, 0.38]
cap = lambda t: ('%.2f วินาที' % t)
sheet('z-1-boss.jpg', '1. บอสเสียแถบเลือด และบอสเปลี่ยนเฟส', [
    ('เสียแถบ: แถบเก่าแตกกระเด็น ตัวบอสวาบขาวสั้น ๆ', [('ตอนนี้', b0.crop(box))] + [(cap(t), boss(t, False)) for t in T[:3]]),
    ('เปลี่ยนเฟส: ฉากมืดลง ตัววาบนานกว่า วงแสงแผ่ออกที่พื้น เศษแตกมากกว่า', [(cap(t), boss(t, True)) for t in T])],
    540, 470, 0.86, 'เฟสเปลี่ยนพร้อมกับเสียแถบที่ 2 และ 4 เสมอ จึงเห็นแบบใหญ่ 2 ครั้ง แบบกลาง 2 ครั้งต่อบอสหนึ่งตัว')

# ---- 2: a hit that does nothing · a deadly hit survived
def icon(n): return Image.open(R + 'g/data/ui_icons/px12s_%s.png' % n).convert('RGBA')
def tint(im, f):
    o = im.copy(); p = o.load()
    for y in range(o.height):
        for x in range(o.width):
            r, g, b, a = p[x, y]
            if a > 200 and max(r, g, b) > 60: p[x, y] = (*f((r * 3 + g * 5 + b * 2) // 10), a)
    return o
def cross(im): # a red X with a dark edge in the corner, one dot wide strokes doubled
    o = Image.new('RGBA', (17, 17), (0, 0, 0, 0)); o.paste(im, (0, 0), im); p = o.load()
    pts = {(8 + i, 8 + i) for i in range(6)} | {(13 - i, 8 + i) for i in range(6)}; pts |= {(x + 1, y) for x, y in pts}
    for x, y in pts:
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                if 0 <= x + dx < 17 and 0 <= y + dy < 17: p[x + dx, y + dy] = (16, 18, 24, 255)
    for x, y in pts:
        if x < 17: p[x, y] = (240, 84, 70, 255)
    return o
grey = lambda v: tuple(min(255, int(60 + v * 0.75)) for _ in range(3))
gold = lambda v: (min(255, 90 + v), min(255, int(50 + v * 0.85)), int(v * 0.35))
S1, S2 = tint(icon('armor'), grey), cross(tint(icon('atk'), grey))
L1, L2 = tint(icon('hp'), gold), tint(icon('armor'), gold)
def put(im, ic, x, y, dot=4):
    q = ic.resize((ic.width * dot, ic.height * dot), Image.NEAREST); o = im.copy(); o.paste(q, (int(x - q.width / 2), int(y - q.height / 2)), q); return o
v = op('vanish/vanish_p1000.png'); a = op('avoid/avoid_p020.png'); vb = (1200, 400, 1620, 780); ab = (600, 470, 980, 730)
a0 = op('avoid/avoid_m050.png')
sheet('z-2-block.jpg', '2. ตีไม่เข้า และรอดจากการโจมตีที่ควรล้ม (ภาพจำลอง วางสัญลักษณ์บนภาพจากเกม)', [
    ('ตีไม่เข้า: คนตีโน้มตัวตามปกติ ไม่มีรอยฟัน', [('ตอนนี้', v.crop(vb)), ('S1 โล่สีเทา', put(v, S1, 1427, 590).crop(vb)), ('S2 ดาบเทากับกากบาท', put(v, S2, 1427, 590).crop(vb))]),
    ('รอดจากการโจมตีที่ควรล้ม (อาหาร X4)', [('ตอนนี้', a0.crop((580, 380, 1000, 760))), ('L1 หัวใจสีทอง', put(a0, L1, 778, 628).crop((580, 380, 1000, 760))), ('L2 โล่สีทอง', put(a0, L2, 778, 628).crop((580, 380, 1000, 760)))])],
    420, 380, 1.0)

# ---- 3: the last fall
sheet('z-3-last.jpg', '3. ตัวสุดท้ายล้ม: รอ 1 วินาที และซูมเข้าหาตัวที่ล้ม แล้วการ์ดผลจึงขึ้น', [
    ('ป้าย แถบเลือด และตัวเลขขยับตามกล้องถูกที่', [('Z0 ไม่ซูม', op('last/last_100.png')), ('Z1 ซูม 12%', op('last/last_112.png')), ('Z2 ซูม 25%', op('last/last_125.png'))])], 1920, 1080, 0.42)

# ---- 4, 5: follow-up hit, WN-2
cb = (480, 470, 1260, 740)
sheet('z-4-carry.jpg', '4. เพื่อนตีตาม (PT-6 สั่งให้ PT-1 ตี WY-7)', [
    ('ตอนนี้: PT-1 ไม่ขยับ ที่เป้าหมายมีแค่ตัวเลข 12 (รอยฟันเล็กเป็นของ PT-6)', [('ก่อนโดน', op('carry/carry_old_m050.png').crop(cb)), ('ตอนโดน', op('carry/carry_old_p100.png').crop(cb))]),
    ('ใหม่: PT-1 โน้มตัว และมีรอยฟันที่เป้าหมาย เหมือนการตีปกติ (คนละจังหวะของไฟต์เดียวกัน)', [('ก่อนโดน', op('carry/carry_new_m050.png').crop(cb)), ('ตอนโดน', op('carry/carry_new_p100.png').crop(cb))])], 780, 270, 1.0)
wb = (600, 470, 980, 730)
sheet('z-5-wn2.jpg', '5. WN-2 ล้ม: ได้พลังโจมตีถาวร +10', [
    ('ตัวเลขขึ้นหลังล้มเสร็จ ไม่ทับจังหวะโดนตี', [('0.9 วินาทีหลังโดนตี', op('perm/perm_p900.png').crop(wb)), ('1.2 วินาทีหลังโดนตี', op('perm/perm_p1200.png').crop(wb))])], 380, 260, 1.6)

# ---- 7: plus
pb = (40, 480, 880, 900)
sheet('z-6-plus.jpg', '6. เครื่องหมาย + หน้าทุกอย่างที่ได้เพิ่ม รวมฮีลกับโล่', [('', [('ตอนนี้', op('plus/plus_old.png').crop(pb)), ('ใหม่', op('plus/plus_new.png').crop(pb))])], 840, 420, 1.0)

# ---- dash, samples only
def wave(im, x, y, h): # a white cut that flies, the same white as the slash of a plain hit
    k = 4; w = int(h * 0.55); m = Image.new('L', (w * k * 2, h * k), 0); d = ImageDraw.Draw(m)
    d.ellipse([0, 0, w * k * 1.5, h * k], fill=255); d.ellipse([-w * k * 0.55, -h * k * 0.06, w * k * 1.12, h * k * 1.06], fill=0)
    m = m.resize((w * 2, h), Image.LANCZOS); o = im.copy()
    for i, al in ((3, 0.18), (2, 0.32)): o.paste(Image.new('RGB', m.size, (235, 242, 255)), (int(x - w - i * 34), int(y - h / 2)), m.point(lambda q: int(q * al)))
    sh = m.filter(ImageFilter.GaussianBlur(5)).point(lambda q: int(q * 0.6)); o.paste(Image.new('RGB', m.size, (20, 26, 60)), (int(x - w + 4), int(y - h / 2 + 5)), sh)
    o.paste(Image.new('RGB', m.size, (255, 255, 255)), (int(x - w), int(y - h / 2)), m); return o
db = (230, 660, 1450, 900)
d0 = {t: op('dash0/dash0_%s.png' % t) for t in ('m180', 'm120', 'm060', 'p000', 'p120')}
def row(n, ts): return [(('ก่อนโดน %.2f วินาที' % (int(t[1:]) / 1000)) if t[0] == 'm' else ('ตอนโดน' if t == 'p000' else 'หลังโดน %.2f วินาที' % (int(t[1:]) / 1000)), op('%s/%s_%s.png' % (n, n, t)).crop(db)) for t in ts]
sheet('z-7-dash.jpg', '7. ใครตีใคร ตอนตีธรรมดา (ตัวอย่างให้เลือก ยังไม่ใส่ในเกม)', [
    ('P0 ตอนนี้: โน้มตัวนิดเดียว', row('dash0', ['m120', 'm060', 'p000'])),
    ('P1 พุ่งสั้น: ออกไปราวหนึ่งช่วงตัวแล้วกลับ', row('dash1', ['m120', 'm060', 'p000'])),
    ('P2 พุ่งถึงตัวเป้าหมาย มีฝุ่นตามทาง', row('dash2', ['m240', 'm120', 'p000'])),
    ('P3 รอยฟันบินไปหาเป้าหมาย ตัวตีอยู่กับที่ (ภาพจำลอง)', [('ก่อนโดน 0.12 วินาที', wave(d0['m120'], 620, 780, 120).crop(db)), ('ก่อนโดน 0.06 วินาที', wave(d0['m060'], 960, 784, 120).crop(db)), ('ตอนโดน', d0['p000'].crop(db))])],
    1220, 240, 0.62)
