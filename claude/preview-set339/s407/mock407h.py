# set 407g round 11: ONE outline width for flame, bolt, their digits, the chips (and the shield, should it come back) · shield + number off the HP bar · violet rune mark off (hidden in the shot). Pictures only.
# usage: python -I mock407h.py <folder of shot407h.gd> <out folder>      (runs mock407g.py's functions first; positions = rounds 9 + 10, untouched)
import math, os
SRCG = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mock407g.py'), encoding='utf-8').read()
exec(compile(SRCG[:SRCG.index("NEWB = {")], 'mock407g.py', 'exec'))
STICK = NEW


def grow(a, r):   # alpha mask made r px bigger all round (round corners), drawn at 4x
    z = 4; w, h = a.size; b = a.resize((w * z, h * z), Image.LANCZOS); o = b.copy()
    for k in range(32):
        t = 2 * math.pi * k / 32; o = ImageChops.lighter(o, ImageChops.offset(b, round(r * z * math.cos(t)), round(r * z * math.sin(t))))
    return o.resize((w, h), Image.LANCZOS)


def sym(im, name, size, col, x, y, r):   # symbol with its outline, x / y = the symbol's own cell
    a = Image.new('L', (size + 12, size + 12)); a.paste(Image.open(G + 'ui_icons/r35d/%s.png' % name).convert('RGBA').getchannel('A').resize((size, size), Image.LANCZOS), (6, 6))
    for m, c in ((grow(a, r), DARK[:3]), (a, col)): i = Image.new('RGBA', a.size, c + (255,)); i.putalpha(m); im.alpha_composite(i, (x - 6, y - 6))


def marks11(im, u, r):   # same places as round 10
    d = ImageDraw.Draw(im); y0 = top(u, 9); own = u['side'] == 0
    for i, q in enumerate(u['nums']):
        tw = IC + 2 + MONO.getlength(q[1]); cy = y0 + 11 + i * PITCH; bx = round(left(u, 'flip') - (0 if own else tw)); ix, tx = (bx, bx + IC + 2) if own else (round(bx + tw - IC), bx)
        sym(im, q[0], IC, HUE[q[0]], ix, cy - 10, r); d.text((tx, cy), q[1], font=MONO, fill=HUE[q[0]], anchor='lm', stroke_width=r, stroke_fill=DARK)


def chips11(im, u, r):   # r = 0: chips as they were
    y0 = top(u, 9) + 1 + len(u['nums']) * PITCH; own = u['side'] == 0; p = CH + max(1, r); X = [left(u, 'flip') + (FLAME + k * p if own else -FLAME - CH - k * p) for k in range(len(u['eff']))]
    if r:
        for x in X: im.alpha_composite(poly(CH + 2 * r, CH + 2 * r, 3 + r // 2, DARK), (x - r, y0 - r))
    for x, e in zip(X, u['eff']): im.alpha_composite(chip(e), (x, y0))


def bare():   # tags + bars without shields, as the game draws them (tb_k / tb_w of shot407h.gd)
    k, w = Image.open(S + 'tb_k.png').convert('RGB'), Image.open(S + 'tb_w.png').convert('RGB'); a = ImageChops.invert(ImageChops.difference(w, k).convert('L')); o = Image.new('RGBA', (W, H)); pk, pa, po = k.load(), a.load(), o.load()
    for y in range(480, FIELD):
        for x in range(W):
            v = pa[x, y]
            if v > 3: po[x, y] = tuple(min(255, c * 255 // v) for c in pk[x, y]) + (v,)
    return o


BARE = bare()


def bars11(r=0, white=False, how='in'):   # how: in = N1 · tight = N2 · out = all digits outside the shield · none = shield alone · r = 0: no shield at all · white = the old white part behind the HP (the look before set 299)
    o = BARE.copy()
    for u in ALL:
        if u['armor'] <= 0: continue
        bx, by = round(u['bar'][0]), round(u['bar'][1])
        if white:
            tot = max(u['maxHp'], u['hp'] + u['armor']); a, b = round(102 * u['hp'] / tot), round(102 * (u['hp'] + u['armor']) / tot); p = o.load(); s = BARE.load(); sx, sy = round(sf['bar'][0]), round(sf['bar'][1])
            for k in range(2, 102):
                for y in range(0, round(3 * SC)): p[bx + k, by + y] = s[bx + 20, by + y] if k < a else (237, 237, 230, 255) if k < b else s[sx + 95, sy + y]
        if r:
            cx, cy, ss = bx + 102 + 1.8 * SC, by + 1.5 * SC, round(12 * SC); x, y = round(cx - ss / 2), round(cy - ss / 2); sym(o, 'armor', ss, (169, 200, 238), x, y, r)
            b = Image.open(G + 'ui_icons/r35d/armor.png').convert('RGBA').getchannel('A').resize((ss, ss), Image.LANCZOS).point(lambda v: 255 if v > 100 else 0).getbbox(); edge = x + b[2]
            t = num(u['armor']); d = ImageDraw.Draw(o); px = {'in': cx - ADV / 2, 'tight': edge - ADV - 1, 'out': edge + 2, 'none': 0}[how]; pos = [(px, t[0])]; px = edge - 1 if how in ('in', 'tight') else px + ADV - 1
            for c in t[1:]:
                if c == '.': pos.append(((pos[0][0] + ADV - 1 if how != 'tight' else px) - (ADV - 5) / 2, c)); px = max(px, pos[0][0] + ADV + 4)
                else: pos.append((px, c)); px += ADV - 1
            for st in (1, 0) if how != 'none' else ():
                for q, c in pos: d.text((q, cy), c, font=AF, fill=DARK if st else (255, 255, 255), anchor='lm', stroke_width=r if st else 0, stroke_fill=DARK)
    return o


def screen(r, chipr, layer):
    global BARS
    BARS = layer; im = scene()
    for u in U: chips11(im, u, chipr); marks11(im, u, r)
    return im


BARS = NEWNOW = OLD.copy()   # round 10 with N1, the picture the owner judged: symbols 1, digits 3, chips 0, shield 2 with digits 1
for u in ALL:
    if u['armor'] > 0: bar_clean(NEWNOW, u); shield(NEWNOW, u, 'in')
NOW = scene()
for u in U: chips(NOW, u, 9, 'flip', FLAME); marks(NOW, u, 'half', 'flip', 9)
L0 = bars11(); LW = bars11(white=True); V = {r: screen(r, r, bars11(r)) for r in (1, 2, 3)}; FULL = {r: screen(r, r, L0) for r in (1, 2, 3)}; WH = screen(2, 2, LW)
FULL[2].convert('RGB').save(OUT + 's407g-1-full.jpg', quality=93)


def table(name, rows, cuts, z, heads):   # rows of (letter, words, picture) · cuts = the same places of every picture
    g = 14; lw = 250; ws = [round((c[2] - c[0]) * z) for c in cuts]; hs = max(round((c[3] - c[1]) * z) for c in cuts); o = Image.new('RGB', (lw + sum(ws) + g * len(ws) + 10, 56 + len(rows) * (hs + g)), (24, 27, 33)); d = ImageDraw.Draw(o); x = lw
    for w, h in zip(ws, heads): d.text((x, 12), h, font=THS, fill=(200, 208, 218)); x += w + g
    for i, (t, s, im) in enumerate(rows):
        y = 50 + i * (hs + g); d.text((16, y + 4), t, font=TH, fill=GOLD); x = lw
        for k, l in enumerate(s.split('|')): d.text((16, y + 48 + k * 30), l, font=THS, fill=(200, 208, 218))
        for c, w in zip(cuts, ws): o.paste(im.convert('RGB').crop(c).resize((w, round((c[3] - c[1]) * z)), Image.NEAREST), (x, y)); x += w + g
    o.save(OUT + name, quality=94); print(name, o.size)


table('s407g-0-edges.jpg', (('ภาพเดิม', 'สัญลักษณ์ 1 · เลข 3|บัฟ 0 · โล่ 2', NOW), ('E1  บาง', 'ทุกชิ้นหนา 1', V[1]), ('E2  กลาง', 'ทุกชิ้นหนา 2', V[2]), ('E3  หนา', 'ทุกชิ้นหนา 3', V[3])), ((664, 542, 772, 614), (1510, 572, 1604, 644), (812, 640, 872, 694)), 4, ('ฝั่งเรา บนหญ้า', 'ฝั่งศัตรู บนตัวละคร', 'โล่ (ถ้าเอากลับมา)'))
table('s407g-0-armour.jpg', (('F1', 'ไม่บอกเกราะ|บนสนามเลย', FULL[2]), ('F2', 'เกราะ = แถบขาว|ต่อท้ายเลือด', WH)), ((336, 640, 456, 690), (700, 640, 850, 690)), 4, ('เกราะ 70', 'เกราะ 1,250'))
sheet('s407g-1-zoom.jpg', (('ฝั่งเรา', 'E2 · ไม่มีเลขโล่ · ไม่มีเครื่องหมายม่วง', FULL[2]),), (own,), 2); sheet('s407g-1-zoom-foe.jpg', (('ฝั่งศัตรู', 'E2 · ไม่มีเลขโล่ · ไม่มีเครื่องหมายม่วง', FULL[2]),), (foe,), 2)

# checks: every mark / chip block with the wider edge against tags, bars and other creatures
BARS = L0; T = Image.new('L', (W, H)); T.paste(bw(BARS).crop((0, UP, W, H)), (0, 0)); LL = {}
for r in (1, 2, 3):
    for u in U:
        i = Image.new('RGBA', (W, H)); chips11(i, u, r); marks11(i, u, r); LL[r, u['uid']] = bw(i)
    print('edge', r, [(u['id'], 'tags %d' % area(ImageChops.multiply(LL[r, u['uid']], T)), 'other %d' % max(area(ImageChops.multiply(LL[r, u['uid']], solid(o))) for o in U if o is not u), 'marks %d' % max(area(ImageChops.multiply(LL[r, u['uid']], LL[r, o['uid']])) for o in U if o is not u)) for u in U if area(LL[r, u['uid']])])

# the owner after round 11: E1, and "when did I say to take it out?" -> the shield back with the E1 edge, four readings of "เอาออกไปก่อน"
R = [(a, b, screen(1, 1, bars11(1, how=h))) for a, b, h in (('S1', 'เลขอยู่นอกโล่|ทั้งหมด', 'out'), ('S2', 'N1 เดิม|ตัวแรกกลางโล่', 'in'), ('S3', 'N2 เดิม|ตัวแรกชิดขอบโล่', 'tight'), ('S4', 'มีแต่โล่|ไม่มีเลข', 'none'))]
table('s407g-2-shield.jpg', R, ((350, 636, 500, 692), (730, 636, 890, 692), (580, 836, 730, 886)), 3, ('เกราะ 70', 'เกราะ 1,250', 'เกราะ 42'))
