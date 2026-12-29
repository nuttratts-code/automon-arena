# set 407d: no team cards; burn / shock as words at the unit, chips under the cooldown bar, shop panel with live info. Pictures only.
# usage: python -I mock407d.py <folder of shot407d.gd> <folder of shot407.gd> <out folder> <ask|mock>
import json, sys
from PIL import Image, ImageChops, ImageDraw, ImageFont
S, B, OUT, MODE = sys.argv[1] + '/', sys.argv[2] + '/', sys.argv[3] + '/', sys.argv[4]
G = 'D:/GitHub/automon-scratch/s339zzf/g/data/'
D = json.load(open(S + 'units.json', encoding='utf-8'))
full, clean = Image.open(S + 'full.png').convert('RGBA'), Image.open(S + 'clean.png').convert('RGBA')
W, H = full.size
base = full.copy(); base.paste(clean.crop((0, 905, W, H)), (0, 905))   # the units keep their bars and tags, the cards are gone
F = lambda n, s: ImageFont.truetype(G + 'fonts/IBMPlexSansThai-%s.ttf' % n, s)
TH, THS, WORD, T17, T18 = F('SemiBold', 28), F('Regular', 21), F('SemiBold', 20), F('Regular', 17), F('SemiBold', 18)
HUE = {'burn': (255, 128, 96), 'shock': (255, 216, 74)}
WORDS = {'burn': 'เผา', 'shock': 'ช็อต'}
DARK, INK, MUTE, ARM, GOLD = (5, 8, 10, 255), (236, 240, 243), (188, 198, 208), (150, 200, 250), (255, 214, 120)
U = D['units']; P = D['dp']
for u in U:
    u['nums'] = [q for q in u['row1'] if q[0] != 'armor']
    u['spr'] = Image.open(S + 'spr_%d.png' % u['uid']).convert('RGBA').getchannel('A')
FRONT_Y = 722   # front row: words start under the back row's bars + chips


def cut(w, h, k): return [(k, 0), (w - 1, 0), (w - 1, h - 1 - k), (w - 1 - k, h - 1), (0, h - 1), (0, k)]


def poly(w, h, k, fill):
    im = Image.new('RGBA', (w * 4, h * 4)); ImageDraw.Draw(im).polygon([(x * 4, y * 4) for x, y in cut(w, h, k)], fill=fill)
    return im.resize((w, h), Image.LANCZOS)


def icon(name, size, col):
    im = Image.open(G + 'ui_icons/r35d/%s.png' % name).convert('RGBA').resize((size, size), Image.LANCZOS)
    a = im.getchannel('A'); o = Image.new('RGBA', (size + 4, size + 4)); ring = Image.new('RGBA', (size, size), DARK); ring.putalpha(a)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1): o.alpha_composite(ring, (2 + dx, 2 + dy))
    f = Image.new('RGBA', (size, size), col + (255,)); f.putalpha(a); o.alpha_composite(f, (2, 2)); return o


def chip(e, s=20):
    im = poly(s, s, 3, (47, 109, 181, 245) if e[2] else (184, 52, 58, 245)); ic = icon('n_' + e[1], s, (255, 255, 255)); im.alpha_composite(ic.crop((2, 2, s + 2, s + 2)))
    if e[5] == '+': im.alpha_composite(Image.open(G + 'ui_icons/r35d/n_plus.png').convert('RGBA').resize((s, s), Image.LANCZOS))
    return im


def edge(u, y0, y1, right):   # x of the picture's outline inside a height band (first / last solid pixel)
    x, y, w, h = u['box']; a = u['spr']; k = w / a.width; px = a.load(); best = None
    for j in range(a.height):
        yy = y + j * k
        if yy + k < y0 or yy > y1: continue
        L = [i for i in range(a.width) if px[i, j] > 100]
        if L: best = (max if right else min)(best if best is not None else (L[-1] if right else L[0]), L[-1] if right else L[0])
    if best is None: return x + (w if right else 0)
    return x + (best + 1 if right else best) * k


def say(im, x, y, kind, val, right):   # word + number in one line; right = text ends at x
    t = WORDS[kind] + (' ' + val if val else ''); ImageDraw.Draw(im).text((round(x), round(y)), t, font=WORD, fill=HUE[kind], anchor='rm' if right else 'lm', stroke_width=3, stroke_fill=DARK)


def words(im, u, where, foe_mirror):
    if u['down'] or not u['nums']: return
    out = foe_mirror and u['side'] == 1   # words on the right side of the unit
    if where == 'corner':
        top = u['box'][1] + 4
        if u['bar'][1] > 800: top = max(top, FRONT_Y)
        e = edge(u, top, top + 24 * len(u['nums']), out)
        for i, q in enumerate(u['nums']): say(im, e + (6 if out else -6), top + 12 + i * 24, q[0], q[1], not out)
    else:
        bx, by, bw, bh = u['bar']; n = len(u['nums'])
        for i, q in enumerate(u['nums']): say(im, bx - 9, by + bh / 2 + (i - (n - 1) / 2) * 24, q[0], q[1], True)


def title(d, x, y, t, s=''):
    d.text((x, y), t, font=TH, fill=GOLD)
    if s: d.text((x + d.textlength(t, font=TH) + 18, y + 7), s, font=THS, fill=(200, 208, 218))


def dot(d, x, y, n, col=(255, 214, 120)):   # numbered mark
    d.ellipse([x - 14, y - 14, x + 14, y + 14], fill=col, outline=(20, 24, 30), width=2); d.text((x, y - 1), str(n), font=T18, fill=(20, 24, 30), anchor='mm')


def ask():
    # sheet 1: what the old middle panel tells and the shop panel does not
    mid = Image.open(B + 'in1_pick.png').convert('RGB').crop((568, 918, 1354, 1052)); mid = mid.resize((mid.width * 3 // 2, mid.height * 3 // 2), Image.LANCZOS)
    a, b = Image.open(S + 'dp_own_tabs_k.png').convert('RGB'), Image.open(S + 'dp_own_tabs_w.png').convert('RGB'); box = (1300, 240, 1900, 850); a, b = a.crop(box), b.crop(box)
    lay = Image.new('RGBA', a.size); pa, pb, po = a.load(), b.load(), lay.load()
    for y in range(a.height):
        for x in range(a.width):
            p, q = pa[x, y], pb[x, y]; al = 255 - max(0, sum(q) - sum(p)) // 3
            if al > 3: po[x, y] = tuple(min(255, c * 255 // al) for c in p) + (al,)
    pan = base.crop(box); pan.alpha_composite(lay)
    o = Image.new('RGB', (1200, 926), (24, 27, 33)); d = ImageDraw.Draw(o)
    title(d, 14, 6, 'กล่องกลางเดิม', 'บอกค่าสด ณ ตอนนั้น'); o.paste(mid, (10, 50))
    for n, x, y in ((1, 318, 100), (2, 272, 126), (3, 396, 196), (4, 560, 70), (5, 905, 141), (6, 905, 200)): dot(d, x, y, n)
    y0 = 262; title(d, 14, y0, 'กล่องหน้าร้าน ถ้าเอามาใช้ตอนสู้เลย'); o.paste(pan.convert('RGB'), (10, y0 + 44))
    title(d, 640, y0, 'ที่ยังขาด')
    R = [('1', 'เลือดตอนนี้', 'ร้านบอกแค่เลือดเต็ม 800 (+61)'), ('2', 'เกราะที่เหลืออยู่ตอนนี้', 'โล่ในร้าน = เกราะที่สร้างต่อครั้ง คนละค่า'),
         ('3', 'คูลดาวน์ตอนนี้ + อีกกี่วิจะตี', 'ร้านบอกแค่ค่าเริ่ม 6 วิ'), ('4', 'ค่าพลัง 6 ช่องตอนนี้', 'ร้านบอกค่าเริ่ม ไม่ขยับตามบัฟในไฟต์'),
         ('5', 'เผา / ช็อต ที่ติดตัวอยู่', 'ร้านไม่มีเลย'), ('6', 'บัฟ / ดีบัฟ เป็นคำ + %', 'ร้านไม่มีเลย (รวมมึนงงเหลือกี่วิ)')]
    for i, (n, t, s) in enumerate(R):
        yy = y0 + 72 + i * 72; dot(d, 660, yy + 14, n); d.text((690, yy - 6), t, font=F('SemiBold', 24), fill=INK); d.text((690, yy + 26), s, font=THS, fill=MUTE)
    yy = y0 + 72 + 6 * 72 + 6; d.line([(646, yy), (1186, yy)], fill=(70, 78, 90), width=1)
    d.text((646, yy + 12), 'ร้านมีแต่กล่องเดิมไม่มี: ภาพการ์ด เผ่า ปุ่มดาว อาหารที่ใส่', font=THS, fill=MUTE)
    d.text((646, yy + 44), 'ปุ่มดาว = กดดูค่าตอนเป็นดาวอื่น ตอนสู้เปลี่ยนดาวไม่ได้แล้ว', font=THS, fill=MUTE)
    o.save(OUT + 's407d-0-missing.jpg', quality=93)
    # sheet 2: where is "upper left"
    CO, CF = (200, 500, 900, 915), (990, 500, 1900, 915); rows = []
    def pic(where, mirror, crop):
        im = base.copy()
        for u in U: words(im, u, where, mirror)
        return im.crop(crop).convert('RGB')
    w1, w2, h = CO[2] - CO[0], CF[2] - CF[0], CO[3] - CO[1]
    o = Image.new('RGB', (w1 + w2 + 30, 2 * (h + 50) + 10), (24, 27, 33)); d = ImageDraw.Draw(o)
    for x, y, t, s, im in ((10, 4, 'E1', 'มุมบนซ้ายของตัวละคร', pic('corner', False, CO)), (10, h + 54, 'E2', 'ซ้ายของหลอดเลือด', pic('bar', False, CO)),
                           (w1 + 20, 4, 'F1', 'ศัตรูก็อยู่ซ้ายเหมือนกัน', pic('corner', False, CF)), (w1 + 20, h + 54, 'F2', 'ศัตรูกลับด้าน อยู่ขวา (ด้านหลังตัว)', pic('corner', True, CF))):
        title(d, x + 4, y, t, s); o.paste(im, (x, y + 44))
    o.save(OUT + 's407d-0-corner.jpg', quality=93)


MONO = ImageFont.truetype(G + 'fonts/IBMPlexMono-Medium.ttf', 19)
PITCH, IC = 24, 20


def marks(im, u, inside):   # owner's rule: box round the creature, first row at its top edge, block at its BACK edge (own left, foe right); old symbols + number
    if u['down'] or not u['nums']: return
    d = ImageDraw.Draw(im); x, y, w, h = u['box']; bw = max(IC + 2 + d.textlength(q[1], font=MONO) for q in u['nums']); back = x if u['side'] == 0 else x + w
    bx = back if (u['side'] == 0) == inside else back - bw   # inside = grows into the box, outside = stands behind the back edge
    if not inside: bx += -4 if u['side'] == 0 else 4
    for i, q in enumerate(u['nums']):
        cy = round(y) + 11 + i * PITCH; im.alpha_composite(icon(q[0], IC, HUE[q[0]]), (round(bx) - 2, cy - 12))
        d.text((round(bx) + IC + 2, cy), q[1], font=MONO, fill=HUE[q[0]], anchor='lm', stroke_width=3, stroke_fill=DARK)


def chips(im, u, s=20, dy=0):   # touching the cooldown bar's underside, centred on the bar like the tags above it
    if u['down'] or not u['eff']: return
    bx, by, bw, bh = u['bar']; n = len(u['eff']); w = n * s + n - 1; x = round(bx + bw / 2 - w / 2)
    for k, e in enumerate(u['eff']): im.alpha_composite(chip(e, s), (x + k * (s + 1), round(by + bh) + 1 + dy))


def lifted(up):   # back row: tags + bars moved up (their own pixels = with minus without the bars)
    im = base.copy()
    for u in U:
        if u['bar'] and u['bar'][1] < 800:
            x, y = round(u['bar'][0]) - 34, round(u['bar'][1]) - 32; b = (x, y, x + 176, y + 50); a, c = full.crop(b), clean.crop(b)
            m = ImageChops.difference(a.convert('RGB'), c.convert('RGB')).convert('L').point(lambda v: 255 if v > 10 else 0); im.paste(c, b[:2]); u['_l'] = (a, m, x, y)
    for u in U:
        if '_l' in u: a, m, x, y = u.pop('_l'); im.paste(a, (x, y - up), m)
    return im


def mock():
    Y = (490, 912); A, B2 = base.copy(), base.copy(); Z = base.copy()
    for u in U:
        for im in (A, B2, Z): chips(im, u)
        marks(A, u, True); marks(B2, u, False); marks(Z, u, True)
        x, y, w, h = [round(v) for v in u['box']]; ImageDraw.Draw(Z).rectangle([x, y, x + w, y + h], outline=(255, 255, 255, 255), width=2)
    A.convert('RGB').save(OUT + 's407d-1-inside.jpg', quality=93); B2.convert('RGB').save(OUT + 's407d-2-outside.jpg', quality=93)
    h = Y[1] - Y[0]; o = Image.new('RGB', (W, 3 * (h + 46)), (24, 27, 33)); d = ImageDraw.Draw(o)
    for k, (t, s, im) in enumerate((('กรอบของแต่ละตัว', 'ขอบบน = จุดสูงสุด · ขอบหลัง = หลังสุดของตัว', Z), ('H1', 'เริ่มจากมุม เข้าหาตัว (อยู่ในกรอบ)', A), ('H2', 'ชิดขอบหลัง อยู่นอกกรอบ', B2))):
        title(d, 14, k * (h + 46) + 3, t, s); o.paste(im.crop((0, Y[0], W, Y[1])).convert('RGB'), (0, k * (h + 46) + 44))
    o.save(OUT + 's407d-0-marks.jpg', quality=92)
    # back unit over front unit, three ways for the chips
    V = []
    for size, up in ((20, 0), (16, 0), (20, 20)):
        im = lifted(up) if up else base.copy()
        for u in U: chips(im, u, size if u['bar'] and u['bar'][1] < 800 else 20, -up if u['bar'] and u['bar'][1] < 800 else 0); marks(im, u, True)
        V.append(im)
    L, R = (250, 500, 670, 800), (1270, 500, 1690, 800); o = Image.new('RGB', (3 * 640, 2 * 450 + 60), (24, 27, 33)); d = ImageDraw.Draw(o)
    for k, (t, s, im) in enumerate((('J1', 'ชิป 20 ทับหัวตัวหน้า', V[0]), ('J2', 'ชิปแถวหลังเล็กลง 16', V[1]), ('J3', 'ยกหลอดแถวหลังขึ้น 20', V[2]))):
        title(d, k * 640 + 14, 6, t, s)
        for j, c in enumerate((L, R)): o.paste(im.crop(c).convert('RGB').resize((630, 450), Image.LANCZOS), (k * 640 + 5, 48 + j * 456))
    o.save(OUT + 's407d-0-stack.jpg', quality=92)


ask() if MODE == 'ask' else mock()
