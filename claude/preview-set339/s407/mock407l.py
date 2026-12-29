# set 407j round 15: = mock407k.py on the panel whose upper part stands UP = 18 px higher (owner: V1), skill box 18 px taller. New: s407l-0-compare.jpg (round 14 | round 15). Pictures only.
# usage: python -I mock407l.py <folder of shot407l.gd> <folder with s407h-1-full.jpg made by mock407i.py from the same shots> <out folder>
import base64, io, json, os, sys
from PIL import ImageFilter
HERE = os.path.dirname(os.path.abspath(sys.argv[0])); UP = 18; FIELD_JPG, OUT3 = sys.argv[2] + '/s407h-1-full.jpg', sys.argv[3] + '/'; sys.argv[2] = sys.argv[3]
s = open(os.path.join(HERE, 'mock407j.py'), encoding='utf-8').read(); exec(compile(s[:s.index('def page(')], 'mock407j.py', 'exec'))
SCREEN = Image.open(FIELD_JPG).convert('RGBA'); SHOP = Image.open(S + 'shop.png').convert('RGBA'); RED = (255, 112, 112); FOODS = D['foods']
RUNE = json.load(open(G + 'art.json', encoding='utf-8'))['art']['rune']; CLOCHE = Image.open(G + 'ui_shop/s347/rune.png').convert('RGBA'); CLOCHE = CLOCHE.crop(CLOCHE.getchannel('A').getbbox())
for k in ('worse', 'fall'):
    for t in ('tabs', 'bare'): LAY[k, t] = layer(k, t)
LAY['star', 'tabs'] = layer('star', 'tabs')


def red(im, boxes):   # the shop's green "(n)" turned red where the value is worse
    p = im.load()
    for x0, y0, x1, y1 in boxes:
        for y in range(y0, y1):
            for x in range(x0, x1):
                r, g, b, a = p[x, y]
                if a and g > r + 25 and g > b + 25: k = g / 220; p[x, y] = tuple(min(255, round(c * k)) for c in RED) + (a,)


for t in ('tabs', 'bare'): red(LAY['worse', t], ((1650, 350 - UP, 1722, 384 - UP), (1626, 388 - UP, 1722, 420 - UP)))


def dark(im):   # the picture in the card as dark as the fallen creature on the field; frame, stars, tribe signs, tags and name stay lit
    m = Image.new('L', (W, H)); d = ImageDraw.Draw(m); d.polygon([(x, y - UP) for x, y in ((1357, 334), (1556, 334), (1555, 485), (1349, 485), (1349, 343))], fill=255)
    for x0, x1 in ((1386, 1441), (1443, 1480), (1481, 1519)): d.polygon([(x, y - UP) for x, y in ((x0 + 2, 464), (x1, 464), (x1, 480), (x1 - 3, 483), (x0, 483), (x0, 466))], fill=0)
    px = im.load(); st = Image.new('L', (W, H)); q = st.load()
    for x0, y0, x1, y1, f in ((1470, 306 - UP, 1556, 345 - UP, lambda r, g, b: b > 150 and b > r + 20 and r > 90), (1350, 340 - UP, 1384, 416 - UP, lambda r, g, b: min(r, g, b) > 120)):
        for y in range(y0, y1):
            for x in range(x0, x1):
                if f(*px[x, y][:3]): q[x, y] = 255
    m = ImageChops.subtract(m, st.filter(ImageFilter.MaxFilter(5))); c = ImageChops.multiply(im.convert('RGB'), Image.new('RGB', (W, H), (82, 82, 92))).convert('RGBA'); c.putalpha(im.getchannel('A')); im.paste(c, (0, 0), m)


def corner(im, u, page):   # M3 on page 1, the arrow back on page 2; nothing on the unit = dim symbols, no chip, no hole
    if page == 2 or u['eff']: mark(im, u, page, 3); return
    on = {q[0] for q in u['nums']}; w = 88; x, y = sx + sw - 8 - w, sy + sh - 40; im.alpha_composite(poly(w, 32, 7, (26, 44, 60, 245), GOLD, 2), (x, y))
    for i, k in enumerate(('burn', 'shock')): im.alpha_composite(icon(k, 20, HUE[k] if k in on else (90, 100, 110)), (x + 10 + i * 24, y + 6))
    arrow(im, x + w - 21, y + 16, True)


def foodbtn(im, n, back=False):   # the same plate in the other corner: cloche + how many · open = the arrow back
    w = 34 if back else 72; x, y = sx + 8, sy + sh - 40; im.alpha_composite(poly(w, 32, 7, (26, 44, 60, 245), GOLD, 2), (x, y))
    if back: arrow(im, x + 12, y + 16, False); return
    c = CLOCHE.resize((26, round(26 * CLOCHE.height / CLOCHE.width)), Image.LANCZOS); im.alpha_composite(c, (x + 12, y + 16 - c.height // 2)); ImageDraw.Draw(im).text((x + 48, y + 16), str(n), font=T18, fill=INK, anchor='lm')


def wrap(d, t, w):   # Thai line break at spaces, as the shop's text does
    L = ['']
    for p in t.split(' '):
        if L[-1] and d.textlength(L[-1] + ' ' + p, font=T17) > w: L.append(p)
        else: L[-1] = (L[-1] + ' ' + p).strip()
    return L


def foodrows(im, n):   # one food per row: its picture 32 x 32, name, what it does · window = the skill box above the corner buttons · more than fits = scroll
    x, y0, y1 = sx + 14, sy + 10, sy + sh - 46; v = Image.new('RGBA', (sw - 20, 900)); d = ImageDraw.Draw(v); y = 0; more = n > 3; tw = sw - 28 - 44 - (14 if more else 0)
    for i, name, txt in FOODS[:n]:
        key = i[0] if i[0] in 'DF' and i[1:] in '123456' else i; pic = Image.open(io.BytesIO(base64.b64decode(RUNE[key]))).convert('RGBA'); pic = pic if pic.width == 32 else pic.resize((32, 32), Image.NEAREST)
        L = wrap(d, txt, tw); h = 22 + 22 * len(L); v.alpha_composite(pic, (0, y + 6)); d.text((44, y + 11), name, font=T18, fill=INK, anchor='lm')
        for k, l in enumerate(L): d.text((44, y + 33 + k * 22), l, font=T17, fill=MUTE, anchor='lm')
        y += h + 7
    total = y - 7; win = y1 - y0; win = win if total <= win else 171; y1 = y0 + win;   # more than fits: the cut stays under the 4th name as in round 14 (171 px), never through a text line
    print('food rows', n, 'total', total, 'window', win); im.alpha_composite(v.crop((0, 0, sw - 20, win)), (x, y0))
    if total > win: bx = sx + sw - 14; d = ImageDraw.Draw(im); d.rectangle((bx, y0, bx + 4, y1), fill=(8, 12, 16, 230)); d.rectangle((bx, y0, bx + 4, y0 + round(win * win / total)), fill=(196, 160, 88, 255))


def over(p, foe=False):   # T1: under the panel only the ground and the creatures
    if foe: p = ImageChops.offset(p, -1280, 0)
    im = SCREEN.copy(); im.paste(clean, (0, 0), p.getchannel('A').point(lambda a: 255 if a > 60 else 0)); im.alpha_composite(p); return im


def fight(k, uid, n, foods=0, food=0, star=False, **ch):
    u = dict(unit(uid), **ch); im = LAY['star' if star else k, 'bare' if n == 1 else 'tabs'].copy(); states = bool(u['nums'] or u['eff']); skill = n == 1 or star or not states
    if u['down']: dark(im)
    if n == 1:
        if u['down']:
            x, y, w = tx + 2, ty + 2, tw - 4; h2 = (w - 20) // 2; d = ImageDraw.Draw(im); d.text((x, y + 9), 'HP', font=T18, fill=(126, 224, 143), anchor='lm'); d.text((x + 33, y + 9), '0/%d' % u['maxHp'], font=T18, fill=INK, anchor='lm')
            d.text((x + h2 + 20, y + 9), 'ล้มแล้ว', font=T18, fill=INK, anchor='lm'); bar(d, x, y + 25, h2, 8, []); bar(d, x + h2 + 20, y + 25, h2, 8, [])
        else: vitals(im, u, tx + 2, ty + 2, tw - 4)
    if food: wipe(im); foodrows(im, food)
    elif not skill: wipe(im); rows(im, u)
    if foods and skill: foodbtn(im, foods, bool(food))
    corner(im, u, n); return over(im, k == 'foe')


WN, FO, FA = 4, 10, 5; down = dict(maxHp=160, nums=[], eff=[]); worse = dict(maxHp=720, cd=7.2)
own1, own2, own2s, ownf = fight('own', WN, 1, 3), fight('own', WN, 2, 3), fight('own', WN, 2, 3, star=True), fight('own', WN, 1, 3, 3)
own6 = fight('own', WN, 1, 6, 6); w1 = fight('worse', WN, 1, 3, **worse); f1, f2 = fight('fall', FA, 1, **down), fight('fall', FA, 2, **down); e1, e2 = fight('foe', FO, 1), fight('foe', FO, 2)
shop1, shop2 = SHOP.copy(), SHOP.copy(); foodbtn(shop1, 3); sf = LAY['own', 'tabs'].copy(); wipe(sf); foodrows(sf, 3); foodbtn(sf, 3, True)   # shop page: only the inside of the skill box changes
c = (sx + 3, sy + 3, sx + sw - 3, sy + sh - 3); b = Image.open(S + 'shop0.png').convert('RGBA'); b.alpha_composite(sf); shop2.paste(b.crop(c), c[:2])
for n, im in (('1-own', own1), ('2-foe', e1), ('3-fallen', f1), ('4-shop', shop1)): im.convert('RGB').save(OUT3 + 's407l-%s.jpg' % n, quality=93)


def grid(name, cells, x=1300):   # two panels per row, words above each
    o = Image.new('RGB', (1280, 8 + (len(cells) + 1) // 2 * 630), (24, 27, 33)); d = ImageDraw.Draw(o)
    for i, (t, w, im, *z) in enumerate(cells):
        cx, cy = 10 + i % 2 * 640, 6 + i // 2 * 630; d.text((cx + 4, cy), t, font=TH, fill=(255, 214, 120)); d.text((cx + 4 + d.textlength(t, font=TH) + 16, cy + 7), w, font=THS, fill=(200, 208, 218)); zx = z[0] if z else x; o.paste(im.convert('RGB').crop((zx, 260, zx + 620, 840)), (cx, cy + 44))
    o.save(OUT3 + name, quality=93); print(name, o.size)


grid('s407l-0-own.jpg', (('หน้า 1', 'สกิล · ซ้ายล่าง = อาหาร 3', own1), ('หน้า 2', 'กดเครื่องหมายขวาล่าง', own2), ('หน้า 2 กด 2 ดาว', 'ค่าและสกิลของ 2 ดาว', own2s), ('ดูอาหาร', 'กดปุ่มซ้ายล่าง', ownf)))
grid('s407l-0-cases.jpg', (('ค่าที่แย่ลง', 'สีแดง', w1), ('อาหาร 6 อย่าง', 'เลื่อนลงดูต่อ', own6), ('ล้มแล้ว หน้า 1', 'หลอดว่าง', f1), ('ล้มแล้ว หน้า 2', 'ไม่มีสถานะ = สกิล', f2)))
grid('s407l-0-foe.jpg', (('ศัตรู หน้า 1', 'ไม่มีปุ่มอาหาร', e1, 20), ('ศัตรู หน้า 2', '', e2, 20)))
grid('s407l-0-shop.jpg', (('หน้าร้าน', 'ปุ่มอาหารซ้ายล่าง', shop1), ('หน้าร้าน ดูอาหาร', 'กดปุ่มแล้ว', shop2)))


def pair(name, cells):   # round 14 left, round 15 right, the same crop
    o = Image.new('RGB', (1280, 8 + len(cells) * 630), (24, 27, 33)); d = ImageDraw.Draw(o)
    for i, (t, old, new) in enumerate(cells):
        for j, (w, im) in enumerate((('เดิม', Image.open(os.path.join(HERE, old))), ('ใหม่ ขึ้น %d' % UP, new))): cx, cy = 10 + j * 640, 6 + i * 630; d.text((cx + 4, cy), w, font=TH, fill=(255, 214, 120)); d.text((cx + 4 + d.textlength(w, font=TH) + 16, cy + 7), t, font=THS, fill=(200, 208, 218)); o.paste(im.convert('RGB').crop((1300, 260, 1920, 840)), (cx, cy + 44))
    o.save(OUT3 + name, quality=93); print(name, o.size)


pair('s407l-0-compare.jpg', (('ตอนสู้ หน้า 1', 's407k-1-own.jpg', own1), ('หน้าร้าน', 's407k-4-shop.jpg', shop1)))
