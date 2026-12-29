# set 339zb: 3 popup families (message / tip / window) drawn on fresh shots of s342h/g. Mock only, no game file touched.
# python s339zb_mock.py <shots root holding b1920x1080 + b1600x900> <s342h/g> <out dir>
import sys, os
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R, G, O = sys.argv[1:4]
os.makedirs(O, exist_ok=True)
UI = G + '/data/ui_shop/'
FD = G + '/data/fonts/IBMPlexSansThai-'
_f = {}
def F(s, w='SemiBold'):
    k = (round(s), w)
    if k not in _f: _f[k] = ImageFont.truetype(FD + w + '.ttf', k[0], layout_engine=ImageFont.Layout.RAQM)
    return _f[k]
def H(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
def T(h): return tuple(int(v) for v in H(h))
INK, BODY, GOLD, RED, INFO = '#f5f4ed', '#b7c3cc', '#f0c860', '#eb6064', '#7fb6cf'
# screens: base file, unit scale (px per UI unit), rects from the Godot run
SC = {'1920': dict(d='b1920x1080', u=2.2110, fight=(1547.9, 887.9, 340.6, 145.9), gu=(628.2, 512.8, 663.6, 294.0), heart=(281, 948), bench=406),
      '1600': dict(d='b1600x900', u=1.8743, fight=(1284.9, 753.2, 288.5, 123.8), gu=(519.0, 435.0, 562.1, 249.4), heart=(238, 804), bench=344)}
TX = {'th': dict(warn='บอร์ดว่าง จะแพ้ทันที', tt='ชีวิต 5/5', tb=['แพ้หนึ่งรอบ เสีย 1 ดวง', 'หมดครั้งแรก ได้คืน 1 ดวง'],
                 wt='ยอมแพ้ run นี้?', wb=['run จะจบทันที แล้วไปหน้าสรุปผล', 'ย้อนกลับไม่ได้'], yes='ยอมแพ้', no='ยกเลิก'),
      'en': dict(warn='Empty board = loss', tt='Lives 5/5', tb=['A lost round costs 1 life', 'First time at 0: get 1 back'],
                 wt='Give up this run?', wb=['The run ends now and goes to the results', "This can't be undone"], yes='Give up', no='Cancel')}
PAINT = np.asarray(Image.open(UI + 'm338_info_fill.png').convert('L').crop((60, 40, 840, 165)), float)
PAINT = PAINT - np.asarray(Image.fromarray(PAINT.astype('uint8')).filter(ImageFilter.GaussianBlur(14)), float)  # the painted grain only

def plate(w, h, cut, k, st):
    """RGBA of one plate (w,h,cut at 1x px; k = output scale), 3x supersampled, light from the upper left."""
    ss = 1 if k >= 3 else 2; s = k * ss  # edges are anti-aliased by formula, so 2x is enough
    W, Hh = round(w * k) * ss, round(h * k) * ss
    y, x = np.mgrid[0:Hh, 0:W].astype('float32'); x = (x + .5) / s; y = (y + .5) / s
    w, h = W / s, Hh / s; r2 = 2 ** .5
    e = np.stack([y, w - x, h - y, x, (x + y - cut) / r2, (w - x + h - y - cut) / r2])  # top right bottom left cutTL cutBR
    d = e.min(0); eid = e.argmin(0)
    t = y / h
    top, bot = H(st['top']), H(st['bot'])
    if st.get('head'):  # header zone: lighter band, then the recessed body
        hh = st['head']; m = np.clip((y - hh) / 1.0, 0, 1)[..., None]
        a = top + (H(st['top2']) - top) * np.clip(y / hh, 0, 1)[..., None]
        b = H(st['mid']) + (bot - H(st['mid'])) * np.clip((y - hh) / max(h - hh, 1), 0, 1)[..., None]
        c = a * (1 - m) + b * m
    else:
        c = top + (bot - top) * (t ** .8)[..., None]
    gx = np.exp(-(((x / w) ** 2) * 3.2 + (y / h) ** 2 * 2.2))[..., None]  # soft light entering from the upper left
    c = c + H(st.get('lightc', '#5d7a8d')) * gx * st.get('light', .10)
    g = np.asarray(Image.fromarray(PAINT + 128).convert('L').resize((W, Hh), Image.BICUBIC), float) - 128
    c = c + g[..., None] * st.get('grain', .8)
    o, l = st['out'], st['line']
    inn = np.clip((d - o - l) / st.get('shade_w', 12), 0, 1)
    side = np.isin(eid, [1, 2, 5]) * 1.0
    c = c * (1 - (1 - inn) ** 2 * (st.get('shade', .30) * (.45 + .55 * side)))[..., None]
    # edge line: colour per edge (lit = top, left, cut TL · quiet = right, bottom · cut BR catches a little)
    lit, dim = H(st['lit']), H(st['dim'])
    amt = np.choose(eid, [np.ones_like(x), 0 * x + .18, 0 * x + .12, np.ones_like(x), np.ones_like(x), 0 * x + .55])
    if st.get('fade'):
        amt = np.where(eid == 0, np.clip(1 - x / (w * st['fade']), 0, 1) ** 1.2, amt)
        amt = np.where(eid == 3, np.clip(1 - y / (h * st['fade']), 0, 1) ** 1.2, amt)
        amt = np.where(eid == 1, np.clip(1 - (h - cut - y) / (h * .5), 0, 1) ** 2 * .45, amt)
        amt = np.where(eid == 2, np.clip(1 - (w - cut - x) / (w * .3), 0, 1) ** 2 * .45, amt)
    else:
        amt = np.where(eid == 0, 1 - .45 * x / w, amt); amt = np.where(eid == 3, 1 - .55 * y / h, amt)
    lc = dim + (lit - dim) * amt[..., None]
    lw = np.full_like(x, l)
    if st.get('key'):  # the two cut corners carry the kind colour, wider than the line
        kc = eid >= 4; key = H(st['key'])
        kk = np.where(eid == 4, 1.0, .72)[..., None]
        lc = np.where(kc[..., None], key * kk, lc); lw = np.where(kc, st['keyw'], lw)
    on = (np.clip((d - o) * s + .5, 0, 1) * np.clip((o + lw - d) * s + .5, 0, 1))[..., None]
    hi = np.clip(1 - np.abs(d - o - lw * .35) / (lw * .35 + 1e-3), 0, 1)[..., None] * on
    c = c * (1 - on) + lc * on * (1 - .28 * (1 - hi))
    om = np.clip((o - d) * s + .5, 0, 1)[..., None]
    c = c * (1 - om) + H('#070c11') * om
    al = np.clip(d * s + .5, 0, 1) * (st.get('alpha', .97) + (1 - st.get('alpha', .97)) * (d < o + l))
    im = np.dstack([np.clip(c, 0, 255), al * 255]).astype('uint8')
    return Image.fromarray(im, 'RGBA').resize((W // ss, Hh // ss), Image.LANCZOS)

def drop(cv, pl, x, y, k, sh):
    ox, oy, bl, a = sh
    pad = int(bl * k * 2)
    m = Image.new('L', (pl.width + 2 * pad, pl.height + 2 * pad), 0)
    m.paste(pl.getchannel('A').point(lambda v: int(v * a)), (pad, pad))
    m = m.filter(ImageFilter.GaussianBlur(bl * k / 2))
    lay = Image.new('RGBA', m.size, (4, 8, 12, 0)); lay.putalpha(m)
    put(cv, lay, x + round(ox * k) - pad, y + round(oy * k) - pad); put(cv, pl, x, y)
def put(cv, im, x, y):
    x, y = int(round(x)), int(round(y)); cx, cy = max(0, -x), max(0, -y)
    if x >= cv.width or y >= cv.height or cx >= im.width or cy >= im.height: return
    cv.alpha_composite(im.crop((cx, cy, min(im.width, cv.width - x), min(im.height, cv.height - y))), (x + cx, y + cy))
def text(cv, x, cy, s, size, col, k, w='SemiBold', anchor='l', sh=.55):
    """vertical centre by the font's own box, so Thai marks never move the line"""
    f = F(size * k, w); a, de = f.getmetrics(); W = f.getlength(s)
    x = x - (W / 2 if anchor == 'm' else W if anchor == 'r' else 0); y = cy - (a + de) / 2
    lay = Image.new('RGBA', (int(W) + 24, a + de + 24), (0, 0, 0, 0)); q = ImageDraw.Draw(lay)
    q.text((12, 12 + 1.6 * k), s, font=f, fill=(0, 0, 0, int(255 * sh)))
    lay = lay.filter(ImageFilter.GaussianBlur(.9 * k)); ImageDraw.Draw(lay).text((12, 12), s, font=f, fill=T(col))
    put(cv, lay, x - 12, y - 12); return W
def tw(s, size, w='SemiBold'): return F(size * 4, w).getlength(s) / 4

def warn_icon(sz, k, col):
    """the warning mark in our own shape: a small plate with 2 cut corners + a bar and a dot"""
    s = 4; n = round(sz * k) * s; im = Image.new('RGBA', (n, n)); q = ImageDraw.Draw(im); c = n * .27
    P = lambda i, cc: [(cc + i, i), (n - i, i), (n - i, n - cc - i), (n - cc - i, n - i), (i, n - i), (i, cc + i)]
    q.polygon(P(0, c), fill=(7, 12, 17, 255)); i = n * .06; q.polygon(P(i, c * .96), fill=T(col) + (255,))
    lo = tuple(int(v * .78) for v in T(col)); q.polygon([(n - i, n * .5), (n - i, n - c), (n - c, n - i), (i, n - i), (i, n * .72)], fill=lo + (255,))
    ink = (24, 10, 12, 255); bw = n * .075
    q.polygon([(n / 2 - bw * 1.15, n * .20), (n / 2 + bw * 1.15, n * .20), (n / 2 + bw * .75, n * .60), (n / 2 - bw * .75, n * .60)], fill=ink)
    q.rectangle((n / 2 - bw, n * .68, n / 2 + bw, n * .68 + 2 * bw), fill=ink)
    return im.resize((n // s, n // s), Image.LANCZOS)
HEART = Image.open(UI + 'icon_heart_s336t.png').convert('RGBA'); HEART = HEART.crop(HEART.getchannel('A').point(lambda v: 255 * (v > 20)).getbbox())

def nine(name, w, h, k, tint=None, gain=1.0):
    """a painted button plate from the game (m338_lock / m338_reroll), 9-sliced like sys_menu.gd"""
    W, Hh = round(w * k), round(h * k); m = 40; md = max(1, round(40 * .2222 * 2.211 * k)); out = Image.new('RGBA', (W, Hh))
    for part in ('fill', 'border'):
        src = Image.open(UI + f'{name}_{part}.png').convert('RGBA')
        if part == 'fill' and (tint or gain != 1):
            a = np.asarray(src, float).copy(); l = a[..., :3].mean(-1, keepdims=True)
            a[..., :3] = np.clip((H(tint) * (l / 38.0) if tint else a[..., :3]) * gain, 0, 255); src = Image.fromarray(a.astype('uint8'), 'RGBA')
        t = Image.new('RGBA', (W, Hh)); sw, sh = src.size
        for a0, a1, b0, b1 in ((0, m, 0, md), (m, sw - m, md, W - md), (sw - m, sw, W - md, W)):
            for c0, c1, e0, e1 in ((0, m, 0, md), (m, sh - m, md, Hh - md), (sh - m, sh, Hh - md, Hh)):
                t.paste(src.crop((a0, c0, a1, c1)).resize((b1 - b0, e1 - e0), Image.LANCZOS), (b0, e0))
        if part == 'fill':  # the painted shine is one straight streak: scale the fill whole, keep the 9-slice outline as its mask
            f = src.crop((m // 2, m // 2, sw - m // 2, sh - m // 2)).convert('RGB').resize((W, Hh), Image.LANCZOS).convert('RGBA'); f.putalpha(t.getchannel('A')); t = f
        out.alpha_composite(t)
    return out

SL = dict(lit='#6d8798', dim='#2b3c48', out=2, line=1.4)  # slate line = read only
GL = dict(lit='#f3d27a', dim='#6b5220', out=2, line=1.8)  # gold line = asks for a press
ST = {
 'A': dict(msg=dict(top='#1c2a34', bot='#0f1820', shade=.28, light=.10, **SL), tip=dict(top='#1c2a34', bot='#0f1820', shade=.32, light=.12, **SL),
           win=dict(top='#1d2c36', bot='#0e171f', shade=.38, shade_w=22, light=.14, **GL)),
 'B': dict(msg=dict(top='#141d25', bot='#080d12', shade=.2, light=.16, fade=.75, out=2, line=1.6, lit='#cfe3ee', dim='#1d2831'),
           tip=dict(top='#22323d', top2='#1a2731', mid='#0c1319', bot='#080d12', shade=.2, light=.12, fade=.7, out=2, line=1.6, lit='#cfe3ee', dim='#1d2831'),
           win=dict(top='#263742', top2='#1b2832', mid='#0c1319', bot='#070b10', shade=.25, shade_w=22, light=.13, fade=.8, out=2, line=2.2, lit='#ffdf8c', dim='#2a2a24')),
 'C': dict(msg=dict(top='#182631', bot='#0a1118', shade=.3, light=.08, keyw=4, key=RED, out=2, line=1.2, lit='#48606f', dim='#26343f'),
           tip=dict(top='#182631', bot='#0a1118', shade=.35, light=.08, keyw=4, key=INFO, out=2, line=1.2, lit='#48606f', dim='#26343f'),
           win=dict(top='#1a2935', bot='#080f16', shade=.42, shade_w=26, light=.09, keyw=6, key=RED, out=2, line=1.4, lit='#48606f', dim='#26343f')),
}
SH = dict(msg=(0, 5, 14, .60), tip=(3, 8, 20, .62), win=(0, 16, 38, .75))
GAP = 10

def hair(cv, x0, x1, y, k, col='#2f404c'):
    q = ImageDraw.Draw(cv); n = max(1, round(1.2 * k)); q.rectangle((round(x0), round(y), round(x1), round(y) + n - 1), fill=T(col))

def message(cv, v, tx, sc, k, z, off):
    """z = screen size against 1920 (type and plates shrink together); off = crop origin in 1x px"""
    q = k * z; fx, fy, fw, fh = sc['fight']; fs = 27; ic = 30; th = tw(tx['warn'], fs)
    cut, h = {'A': (13, 54), 'B': (15, 56), 'C': (16, 56)}[v]
    if v == 'B': w = fw / z  # as wide as the Fight button: same left and right edges
    else: w = 18 + ic + 11 + th + 22
    x = (fx + fw / 2 - w * z / 2 - off[0]) * k; y = (fy - GAP * z - h * z - off[1]) * k
    drop(cv, plate(w, h, cut, q, ST[v]['msg']), round(x), round(y), q, SH['msg'])
    cx = x + (w - (ic + 11 + th)) / 2 * q
    if v == 'C': cx = x + 18 * q
    put(cv, warn_icon(ic, q, RED), cx, y + (h - ic) / 2 * q)
    text(cv, cx + (ic + 11) * q, y + h / 2 * q, tx['warn'], fs, INK, q)

def tip(cv, v, tx, sc, k, z, off):
    q = k * z; hx, hy = sc['heart']; fs, bs, lh = 28, 23, 33; bw = max(tw(s, bs, 'Regular') for s in tx['tb'])
    pad = 20; ic = 32; cut = {'A': 15, 'B': 17, 'C': 18}[v]
    if v == 'C': w = 16 + 44 + 14 + max(bw, tw(tx['tt'], fs)) + 22; h = 16 + 38 + 2 * lh + 16
    else: w = pad + max(bw, ic + 10 + tw(tx['tt'], fs)) + pad + 4; h = 12 + 40 + 11 + 2 * lh + 13
    st = dict(ST[v]['tip']);
    if v == 'B': st['head'] = 53
    x0 = max(24.0 * z, min(hx - w * z / 2, sc['bench'] - GAP * z - w * z)); y0 = hy - GAP * z - h * z  # never over the first bench card
    x = (x0 - off[0]) * k; y = (y0 - off[1]) * k
    drop(cv, plate(w, h, cut, q, st), round(x), round(y), q, SH['tip'])
    hs = 44 if v == 'C' else ic; he = HEART.resize((round(hs * q), round(hs * q * HEART.height / HEART.width)), Image.LANCZOS)
    if v == 'C':
        put(cv, he, x + 16 * q, y + (h / 2) * q - he.height / 2)
        tx0 = x + (16 + 44 + 14) * q; text(cv, tx0, y + (16 + 18) * q, tx['tt'], fs, INK, q)
        for i, s in enumerate(tx['tb']): text(cv, tx0, y + (16 + 38 + lh * (i + .5)) * q, s, bs, BODY, q, 'Regular')
        return
    mid = 26.5 if v == 'B' else 12 + 20
    put(cv, he, x + pad * q, y + mid * q - he.height / 2); text(cv, x + (pad + ic + 10) * q, y + mid * q, tx['tt'], fs, INK, q)
    if v == 'A': hair(cv, x + pad * q, x + (w - pad) * q, y + 56 * q, q)
    for i, s in enumerate(tx['tb']): text(cv, x + pad * q, y + (63 + lh * (i + .5)) * q, s, bs, BODY, q, 'Regular')

def button(cv, x, y, w, h, s, q, name, col, tint=None, gain=1.0):
    put(cv, nine(name, w, h, q, tint, gain), round(x), round(y)); text(cv, x + w / 2 * q, y + h / 2 * q, s, 31, col, q, anchor='m')
def window(cv, v, tx, sc, k, z, off):
    q = k * z; gx, gy, gw, gh = sc['gu']; cx = gx + gw / 2; cy = gy + gh / 2
    w = 664; pad = 32; h = {'A': 300, 'B': 296, 'C': 296}[v]; cut = {'A': 20, 'B': 24, 'C': 28}[v]
    st = dict(ST[v]['win'])
    if v == 'B': st['head'] = 76
    x = (cx - w * z / 2 - off[0]) * k; y = (cy - h * z / 2 - off[1]) * k
    drop(cv, plate(w, h, cut, q, st), round(x), round(y), q, SH['win'])
    P = lambda a, b: (x + a * q, y + b * q)
    if v == 'A':
        text(cv, *P(w / 2, 58), tx['wt'], 42, INK, q, anchor='m')
        for i, s in enumerate(tx['wb']): text(cv, *P(w / 2, 116 + i * 40), s, 30, BODY, q, 'Regular', 'm')
        bw = (w - 2 * pad - 14) / 2
        button(cv, *P(pad, 206), bw, 62, tx['yes'], q, 'm338_lock', RED); button(cv, *P(pad + bw + 14, 206), bw, 62, tx['no'], q, 'm338_lock', INK)
    if v == 'B':
        text(cv, *P(pad, 39), tx['wt'], 38, INK, q)
        for i, s in enumerate(tx['wb']): text(cv, *P(pad, 110 + i * 40), s, 30, BODY, q, 'Regular')
        bw = 206
        button(cv, *P(w - pad - 2 * bw - 14, 202), bw, 62, tx['no'], q, 'm338_lock', INK)
        button(cv, *P(w - pad - bw, 202), bw, 62, tx['yes'], q, 'm338_lock', '#ffe9e4', '#6e1f26')
    if v == 'C':
        put(cv, warn_icon(76, q, RED), *P(pad + 4, 40))
        text(cv, *P(pad + 104, 54), tx['wt'], 40, INK, q)
        for i, s in enumerate(tx['wb']): text(cv, *P(pad + 104, 106 + i * 38), s, 29 if tx is TX['th'] else 27, BODY, q, 'Regular')
        bw = (w - 2 * pad - 14) / 2
        button(cv, *P(pad, 202), bw, 62, tx['yes'], q, 'm338_lock', RED); button(cv, *P(pad + bw + 14, 202), bw, 62, tx['no'], q, 'm338_reroll', INK, None, 1.35)

def base(s, lang, name, box, k):
    im = Image.open(f"{R}/{SC[s]['d']}/{lang}-{name}.png").convert('RGBA')
    box = box or (0, 0) + im.size
    im = im.crop(box); return im if k == 1 else im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
def full(v, lang, s):
    z = SC[s]['u'] / 2.2110; tx = TX[lang]; a = base(s, lang, 'warn', None, 1); b = base(s, lang, 'gu', None, 1)
    message(a, v, tx, SC[s], 1, z, (0, 0)); tip(a, v, tx, SC[s], 1, z, (0, 0)); window(b, v, tx, SC[s], 1, z, (0, 0))
    im = Image.new('RGB', (a.width, a.height * 2 + 12), (12, 14, 18)); im.paste(a.convert('RGB'), (0, 0)); im.paste(b.convert('RGB'), (0, a.height + 12))
    im.save(f'{O}/s339zb-full-{v}-{lang}-{s}.png')
NAME = {'A': 'A  แผ่นเรียบ เส้นเทา', 'B': 'B  แสงจับขอบ พื้นเกือบดำ', 'C': 'C  มุมตัดบอกชนิด'}
CR = {'warn': (1420, 790, 1920, 1061), 'tip': (24, 740, 400, 1061), 'gu': (580, 465, 1340, 855)}
def sheet(lang, k=1.5):
    s = '1920'; tx = TX[lang]; cw = round(760 * k); g = 24; rows = [round((c[3] - c[1]) * k) for c in (CR['warn'], CR['gu'])]
    im = Image.new('RGB', (g + 3 * (cw + g), 90 + sum(rows) + 2 * g), (20, 23, 28)); q = ImageDraw.Draw(im)
    for i, v in enumerate('ABC'):
        x = g + i * (cw + g); q.text((x, 14), NAME[v], font=F(44), fill=T(GOLD)); y = 90
        half = (cw - 12) // 2
        for j, (n, fn) in enumerate((('tip', tip), ('warn', message))):  # same row: tip left, message right, shown at k
            c = CR[n]; kk = k; p = base(s, lang, 'warn', c, kk); fn(p, v, tx, SC[s], kk, 1.0, c[:2])
            need = half; ox = 0 if n == 'tip' else p.width - need
            im.paste(p.convert('RGB').crop((ox, p.height - rows[0] if p.height > rows[0] else 0, ox + need, p.height)), (x + j * (half + 12), y))
        y += rows[0] + g; p = base(s, lang, 'gu', CR['gu'], k); window(p, v, tx, SC[s], k, 1.0, CR['gu'][:2]); im.paste(p.convert('RGB'), (x, y))
    im.save(f'{O}/s339zb-1-compare-{lang}.png')
def zoom(_):
    """x4 look at corners and edges: window top-left + bottom-right, message, per variant"""
    k = 4; s = '1920'; im = Image.new('RGB', (3 * 1010, 3 * 610), (20, 23, 28))
    for i, v in enumerate('ABC'):
        for j, (n, fn, c) in enumerate((('gu', window, (620, 500, 870, 650)), ('gu', window, (1060, 670, 1310, 820)), ('warn', message, (1540, 815, 1790, 965)))):
            p = base(s, 'th', n, c, k); fn(p, v, TX['th'], SC[s], k, 1.0, c[:2]); im.paste(p.convert('RGB'), (i * 1010, j * 610))
    im.save(f'{O}/s339zb-zoom.png')
if __name__ == '__main__':
    jobs = [(sheet, ('th',)), (sheet, ('en',)), (zoom, (0,))] + [(full, (v, l, s)) for v in 'ABC' for l in ('th', 'en') for s in ('1920', '1600')]
    if len(sys.argv) > 4: jobs = [j for j in jobs if j[0].__name__ in sys.argv[4]]
    with ProcessPoolExecutor(6) as ex:
        for f in [ex.submit(f, *a) for f, a in jobs]: f.result()
    print('ok', len(jobs))
