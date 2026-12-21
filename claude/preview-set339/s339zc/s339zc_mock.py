# set 339zc: the mix = frame of B + display (layout) of C, picks E1 F1 G1. Mock only, no game file touched.
# python s339zc_mock.py <shots root> <s342h/g> <out dir>   (needs s339zb_mock.py beside it or in ../s339zb)
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 's339zb')]
from s339zb_mock import *

LINE = dict(out=2, line=1.6, lit='#cfe3ee', dim='#1d2831')
BODYC = dict(top='#141d25', bot='#080d12', shade=.2, light=.16, fade=.75)  # B's near-black body, no header zone (E1), no kind colour on the cuts (F1)
DS = dict(msg=dict(BODYC, **LINE), tip=dict(BODYC, **LINE),
          win=dict(BODYC, shade=.25, shade_w=22, out=2, line=2.2, lit='#ffdf8c', dim='#2a2a24'))
P_M, P_T, P_W = 20, 20, 32  # one side padding per size, the same left and right

def d_message(cv, tx, sc, k, z, off):
    q = k * z; fx, fy, fw, _ = sc['fight']; fs, ic, h = 27, 30, 56
    w = P_M + ic + 11 + tw(tx['warn'], fs) + P_M
    x = (fx + fw / 2 - w * z / 2 - off[0]) * k; y = (fy - GAP * z - h * z - off[1]) * k
    drop(cv, plate(w, h, 15, q, DS['msg']), round(x), round(y), q, SH['msg'])
    put(cv, warn_icon(ic, q, RED), x + P_M * q, y + (h - ic) / 2 * q)
    text(cv, x + (P_M + ic + 11) * q, y + h / 2 * q, tx['warn'], fs, INK, q)

def d_tip(cv, tx, sc, k, z, off):
    q = k * z; hx, hy = sc['heart']; fs, bs, lh, ic, g = 28, 23, 33, 44, 14
    w = P_T + ic + g + max([tw(s, bs, 'Regular') for s in tx['tb']] + [tw(tx['tt'], fs)]) + P_T; h = 16 + 38 + 2 * lh + 16
    x0 = max(24.0 * z, min(hx - w * z / 2, sc['bench'] - GAP * z - w * z)); y0 = hy - GAP * z - h * z
    x = (x0 - off[0]) * k; y = (y0 - off[1]) * k
    drop(cv, plate(w, h, 17, q, DS['tip']), round(x), round(y), q, SH['tip'])
    he = HEART.resize((round(ic * q), round(ic * q * HEART.height / HEART.width)), Image.LANCZOS)
    put(cv, he, x + P_T * q, y + h / 2 * q - he.height / 2)
    tx0 = x + (P_T + ic + g) * q; text(cv, tx0, y + 34 * q, tx['tt'], fs, INK, q)
    for i, s in enumerate(tx['tb']): text(cv, tx0, y + (54 + lh * (i + .5)) * q, s, bs, BODY, q, 'Regular')

def d_window(cv, tx, sc, k, z, off):
    q = k * z; gx, gy, gw, gh = sc['gu']; w, h, ic, g = 664, 296, 76, 24
    x = (gx + gw / 2 - w * z / 2 - off[0]) * k; y = (gy + gh / 2 - h * z / 2 - off[1]) * k
    drop(cv, plate(w, h, 24, q, DS['win']), round(x), round(y), q, SH['win'])
    P = lambda a, b: (x + a * q, y + b * q); t0 = P_W + ic + g; bs = 29 if tx is TX['th'] else 27
    assert t0 + max(tw(s, bs, 'Regular') for s in tx['wb']) <= w - P_W, 'window text too wide'
    put(cv, warn_icon(ic, q, RED), *P(P_W, 40)); text(cv, *P(t0, 54), tx['wt'], 40, INK, q)
    for i, s in enumerate(tx['wb']): text(cv, *P(t0, 106 + i * 38), s, bs, BODY, q, 'Regular')
    bw = (w - 2 * P_W - 14) / 2
    button(cv, *P(P_W, 202), bw, 62, tx['yes'], q, 'm338_lock', RED)
    button(cv, *P(P_W + bw + 14, 202), bw, 62, tx['no'], q, 'm338_reroll', INK, None, 1.35)

FN = dict(warn=d_message, tip=d_tip, gu=d_window)
def crop(lang, n, c, k):
    p = base('1920', lang, 'gu' if n == 'gu' else 'warn', c, k); FN[n](p, TX[lang], SC['1920'], k, 1.0, c[:2]); return p.convert('RGB')

def d_sheet(k=1.5):
    """TH left, EN right: tip + message on top, window below"""
    cw, g = round(760 * k), 24; half = (cw - 12) // 2; r0, r1 = round(271 * k), round(390 * k)
    im = Image.new('RGB', (g + 2 * (cw + g), 74 + r0 + r1 + 2 * g), (20, 23, 28)); q = ImageDraw.Draw(im)
    for i, lang in enumerate(('th', 'en')):
        x = g + i * (cw + g); q.text((x, 8), ('ไทย', 'English')[i], font=F(40), fill=T(GOLD))
        a = crop(lang, 'tip', CR['tip'], k); b = crop(lang, 'warn', CR['warn'], k)
        im.paste(a.crop((0, a.height - r0, half, a.height)), (x, 74)); im.paste(b.crop((b.width - half, b.height - r0, b.width, b.height)), (x + half + 12, 74))
        im.paste(crop(lang, 'gu', CR['gu'], k), (x, 74 + r0 + g))
    im.save(f'{O}/s339zc-1-mix.png'); return im

def d_full(lang, s):
    z = SC[s]['u'] / 2.2110; tx = TX[lang]
    a = base(s, lang, 'warn', None, 1); b = base(s, lang, 'gu', None, 1)
    d_message(a, tx, SC[s], 1, z, (0, 0)); d_tip(a, tx, SC[s], 1, z, (0, 0)); d_window(b, tx, SC[s], 1, z, (0, 0))
    im = Image.new('RGB', (a.width, a.height * 2 + 12), (12, 14, 18)); im.paste(a.convert('RGB'), (0, 0)); im.paste(b.convert('RGB'), (0, a.height + 12))
    im.save(f'{O}/s339zc-full-{lang}-{s}.png')

def d_zoom():
    k = 4; cs = [('gu', (620, 500, 870, 650)), ('gu', (1060, 670, 1310, 820)), ('gu', (640, 690, 890, 800)),
                 ('warn', (1590, 810, 1840, 960)), ('tip', (110, 770, 360, 920)), ('gu', (950, 690, 1200, 800))]
    im = Image.new('RGB', (3 * 1010, 2 * 610), (20, 23, 28))
    for i, (n, c) in enumerate(cs): im.paste(crop('th', n, c, k), (i % 3 * 1010, i // 3 * 610))
    im.save(f'{O}/s339zc-zoom.png')

# colour-blind simulation: Machado et al. 2009, severity 1.0, applied in linear RGB; last = no colour at all
CB = {'ปกติ': None,
      'ตาบอดสีแดง (protan)': [[.152286, 1.052583, -.204868], [.114503, .786281, .099216], [-.003882, -.048116, 1.051998]],
      'ตาบอดสีเขียว (deutan)': [[.367322, .860646, -.227968], [.280085, .672501, .047413], [-.011820, .042940, .968881]],
      'ตาบอดสีน้ำเงิน (tritan)': [[1.255528, -.076749, -.178779], [-.078411, .930809, .147602], [.004733, .691367, .303900]],
      'ขาวดำ': [[.2126, .7152, .0722]] * 3}
def lin(v): v = np.asarray(v, float) / 255; return np.where(v <= .04045, v / 12.92, ((v + .055) / 1.055) ** 2.4)
def unlin(v): v = np.clip(v, 0, 1); return np.where(v <= .0031308, v * 12.92, 1.055 * v ** (1 / 2.4) - .055) * 255
def sim(a, m): return np.asarray(a, float) if m is None else unlin(lin(a) @ np.array(m).T)
def lum(c): return float(lin(c) @ [.2126, .7152, .0722])
def cr(a, b): a, b = sorted((lum(a), lum(b)), reverse=True); return (a + .05) / (b + .05)

def d_cb():
    k = 1.0; g = 16; im = Image.new('RGB', (g + 5 * (760 + g), 50 + 271 + 390 + 2 * g), (20, 23, 28)); q = ImageDraw.Draw(im)
    src = [(crop('th', 'tip', CR['tip'], k), 0, 50), (crop('th', 'warn', CR['warn'], k).crop((126, 0, 500, 271)), 386, 50), (crop('th', 'gu', CR['gu'], k), 0, 50 + 271 + g)]
    for i, (n, m) in enumerate(CB.items()):
        x = g + i * (760 + g); q.text((x, 4), n, font=F(28), fill=T(GOLD))
        for p, dx, y in src: im.paste(Image.fromarray(sim(p, m).round().astype('uint8')), (x + dx, y))
    im.save(f'{O}/s339zc-colourblind.png')
    # numbers: measured on the drawn plates, brightest spot under the text (worst case)
    bw, q1 = 293, 2
    def spot(im, y0, y1, x0=.25, x1=.75):
        a = np.asarray(im.convert('RGB'), float); H_, W_ = a.shape[:2]; p = a[int(H_ * y0):int(H_ * y1), int(W_ * x0):int(W_ * x1)].reshape(-1, 3)
        return p[np.argsort(p @ [.2126, .7152, .0722])[int(len(p) * .99)]], p.mean(0)
    lock, rer = nine('m338_lock', bw, 62, q1), nine('m338_reroll', bw, 62, q1, None, 1.35); win = plate(664, 296, 24, q1, DS['win'])
    L, R_, B_ = spot(lock, .25, .75), spot(rer, .25, .75), spot(win, .1, .55, .05, .95)
    print('contrast (worst spot / mean)')
    for n, m in CB.items():
        c = lambda f, bg: '/'.join(f'{cr(sim(T(f), m), sim(b, m)):.1f}' for b in bg)
        print(f'{n:26s} title {c(INK, B_)} · body {c(BODY, B_)} · icon {c(RED, B_)} · give-up text {c(RED, L)} · cancel text {c(INK, R_)} · plates apart {cr(sim(L[1], m), sim(R_[1], m)):.2f}')

if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    jobs = [(d_sheet, ()), (d_zoom, ()), (d_cb, ())] + [(d_full, (l, r)) for l in ('th', 'en') for r in ('1920', '1600')]
    with ProcessPoolExecutor(6) as ex:
        for f in [ex.submit(f, *a) for f, a in jobs]: f.result()
