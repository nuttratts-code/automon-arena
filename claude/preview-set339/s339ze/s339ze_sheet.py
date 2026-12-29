# set 339ze: shop panel (N1 P1), odds line A1/A2, soft band (Q1), K2, judged beside the 339zc popups. Mock only.
# python s339ze_sheet.py <shots root> <s342h/g> <out dir> bake|sheet   (needs ../s339zb, ../s339zc)
import sys, os, re, glob
HERE = os.path.dirname(os.path.abspath(__file__))
PS = os.environ.get('PS339', os.path.join(HERE, '..'))
MODE = sys.argv.pop(4) if len(sys.argv) > 4 else 'sheet'
sys.path[:0] = [os.path.join(PS, 's339zc'), os.path.join(PS, 's339zb')]
import s339zc_mock as M
from s339zc_mock import *
RES = {'1920': '1920x1080', '1600': '1600x900'}
def rects(s, lang):
    d = {}
    for l in open(f'{R}/r-{RES[s]}-{lang}.log', encoding='utf8', errors='ignore'):
        m = re.match(r'RECT (\w+) (\S+) (.+)', l)
        if m and m[1] == lang: d[m[2]] = [float(v) for v in m[3].split()]
    return d
PANEL = dict(BODYC, **LINE)  # exactly the popup tip / message recipe (N1 P1)
SHP = (0, 5, 16, .55)
CUT_SRC = Image.open(UI + 'plate_d1_shop_border.png').convert('RGBA')

def bake(s):
    z = SC[s]['u'] / 2.2110; q = .22128 * SC[s]['u']; pd = f'{R}/{RES[s]}/plates'; os.makedirs(pd, exist_ok=True)
    a = np.asarray(CUT_SRC.getchannel('A')); ys, xs = np.where(a > 128)
    l, t, r, b = xs.min(), ys.min(), a.shape[1] - 1 - xs.max(), a.shape[0] - 1 - ys.max()
    cut = (xs[ys <= t + 1].min() - l)  # where the straight top edge starts
    x0, y0, x1, y1 = rects(s, 'th')['plate']; X0, Y0 = round(x0 + l * q), round(y0 + t * q); X1, Y1 = round(x1 - r * q), round(y1 - b * q)
    w, h = (X1 - X0) / z, (Y1 - Y0) / z; c = cut * q / z
    print(s, 'panel', X0, Y0, X1, Y1, 'cut', round(c, 1))
    pl = plate(w, h, c, z, PANEL); pad = 40; cv = Image.new('RGBA', (pl.width + 2 * pad, pl.height + 2 * pad))
    drop(cv, pl, pad, pad, z, SHP); cv.save(f'{pd}/panel.png')
    g = np.asarray(Image.open(UI + 'plate_d1_odds_border.png').convert('RGBA'), float).copy()
    lum = g[..., :3].max(-1, keepdims=True) / 255; g[..., :3] = np.clip(H('#6d8798') * lum * 1.15, 0, 255)  # same line, slate instead of gold
    Image.fromarray(g.astype('uint8'), 'RGBA').save(f'{pd}/oddsline.png')
    for lang in ('th', 'en'):
        d = rects(s, lang); top, bot = d['Div1'][1], d['Div1'][3]; full = d['LivesNum'][2]; end = d['n_0'][0] + 9 * z  # fades to 0 at the first card's painted edge (card rect - 9)
        py, fe = 16 * z, 12 * z; Y = round(top - py - fe); hh = round(bot - top + 2 * (py + fe)); W = round(end)
        y, x = np.mgrid[0:hh, 0:W].astype(float) + .5
        ss = lambda v: np.clip(v, 0, 1) ** 2 * (3 - 2 * np.clip(v, 0, 1))
        al = .66 * ss(np.minimum(y, hh - y) / (2 * fe)) * ss((W - x) / (W - full + 14 * z))
        al = al * 255 + np.random.default_rng(1).uniform(-.5, .5, al.shape)  # dither: no steps in the fade
        im = np.zeros((hh, W, 4)); im[..., :3] = H('#080d12'); im[..., 3] = np.clip(al, 0, 255)
        Image.fromarray(np.round(im).astype('uint8'), 'RGBA').save(f'{pd}/band-{lang}.png')
        open(f'{pd}/pos-{lang}.txt', 'w').write(f'{X0 - pad} {Y0 - pad} 0 {Y}')

def shot(s, lang, n, pop=None):
    im = Image.open(f'{R}/{RES[s]}/{lang}-{n}{"-gu" if pop == "gu" else ""}.png').convert('RGBA'); z = SC[s]['u'] / 2.2110; d = rects(s, lang)
    sc = dict(SC[s], heart=((d['Lives'][0] + d['Lives'][2]) / 2, d['Lives'][1]), bench=d['now_n_0' if n == 'now' else 'n_0'][0] + 9 * z)
    g = d['giveup']; sc['gu'] = (g[0], g[1], g[2] - g[0], g[3] - g[1])
    tx = dict(TX[lang]); tx['tt'] = tx['tt'].replace('5/5', '4/5')
    if pop == 'tip': d_tip(im, tx, sc, 1, z, (0, 0))
    if pop == 'gu': d_window(im, tx, sc, 1, z, (0, 0))
    return im.convert('RGB')
def lab(im, xy, s, sz=30): ImageDraw.Draw(im).text(xy, s, font=F(sz), fill=T(GOLD))
NOW, NEW = 'ตอนนี้', 'แบบใหม่ (N1 P1 Q1 K2)'
def s_full(lang, s, pop, v='a1'):
    a, b = shot(s, lang, 'now', pop), shot(s, lang, v, pop); im = Image.new('RGB', (a.width, 2 * (a.height + 50)), (20, 23, 28))
    lab(im, (16, 4), NOW); im.paste(a, (0, 50)); lab(im, (16, a.height + 54), NEW + ' · ' + v.upper()); im.paste(b, (0, a.height + 100))
    im.save(f'{O}/s339ze-full-{pop}-{lang}-{s}.png')
def s_crop(name, box, k, rows, pop):
    bw, bh = round((box[2] - box[0]) * k), round((box[3] - box[1]) * k); im = Image.new('RGB', (2 * bw + 60, len(rows) * (bh + 50) + 10), (20, 23, 28))
    for i, (v, t) in enumerate(rows):
        for j, lang in enumerate(('th', 'en')):
            y = i * (bh + 50); lab(im, (20 + j * (bw + 20), y + 4), t + (' · ไทย', ' · English')[j])
            im.paste(shot('1920', lang, v, pop).crop(box).resize((bw, bh), Image.LANCZOS), (20 + j * (bw + 20), y + 50))
    im.save(f'{O}/{name}.png')
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if MODE == 'bake': bake('1920'); bake('1600'); sys.exit()
    J = [(s_full, (l, s, 'tip')) for l in ('th', 'en') for s in RES] + [(s_full, (l, s, 'gu')) for l in ('th', 'en') for s in RES]
    J += [(s_crop, ('s339ze-2-odds', (120, 10, 720, 300), 1.6, [('now', NOW), ('a1', 'A1 เส้นสีเย็นจาง'), ('a2', 'A2 คงเส้นทอง')], None)),
          (s_crop, ('s339ze-3-band', (0, 740, 640, 1061), 1.5, [('now', NOW), ('a1', NEW)], 'tip')),
          (s_crop, ('s339ze-zoom', (125, 15, 325, 115), 4, [('now', NOW), ('a1', NEW)], None)), (s_crop, ('s339ze-zoom2', (1600, 160, 1800, 280), 4, [('now', NOW), ('a1', NEW)], None))]
    with ProcessPoolExecutor(6) as ex:
        for f in [ex.submit(f, *a) for f, a in J]: f.result()
