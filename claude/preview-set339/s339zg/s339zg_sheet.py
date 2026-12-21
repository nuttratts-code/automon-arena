# set 339zg: gold gradient at BOTH bottom corners of the shop panel (G1), line only (H1), the give-up window the same (I1). Mock only.
# python s339zg_sheet.py <shots root> <s342h/g> <out dir> bake|sheet   (needs ../s339zf ../s339ze ../s339zc ../s339zb)
import sys, os, inspect
HERE = os.path.dirname(os.path.abspath(__file__)); os.environ.setdefault('PS339', os.path.join(HERE, '..'))
sys.path.insert(0, os.path.join(os.environ['PS339'], 's339zf'))
import s339zf_sheet as ZF
from s339zf_sheet import *
import s339zb_mock as B
PEAK, ALONG, UP = .85, .30, .50  # gold at the corner (top-left = 1) · fade length along the bottom (part of the width) · up the sides (part of the height)
src = inspect.getsource(B.plate); mark = "    lc = dim + (lit - dim) * amt[..., None]\n"; assert src.count(mark) == 1
src = src.replace(mark, """    if st.get('corner'):  # G1: both bottom corners glow the same, the middle of the bottom edge stays dark
        p, al_, up = st['corner']; f = lambda u: p * np.clip(1 - u, 0, 1) ** 2
        amt = np.where(eid == 3, np.maximum(amt, f((h - y) / (h * up))), amt)
        amt = np.where(eid == 1, np.maximum(amt, f((h - cut - y) / (h * up))), amt)
        amt = np.where(eid == 2, np.maximum(amt, np.maximum(f(x / (w * al_)), f((w - cut - x) / (w * al_)))), amt)
        amt = np.where(eid == 5, np.maximum(amt, p), amt)
""" + mark)
exec(src, B.__dict__); M.plate = Z.plate = B.plate
CORNER = (PEAK, ALONG, UP); WIN_OLD = M.DS['win']; WIN_NEW = dict(WIN_OLD, corner=CORNER)
def bake3(s):
    pd = f'{R}/{RES[s]}/plates'; keep = Z.PANEL
    Z.PANEL = dict(keep, corner=CORNER); Z.bake(s); os.replace(f'{pd}/panel.png', f'{pd}/panel-g1.png'); Z.PANEL = keep; Z.bake(s); ZF.edge(s)
    # B4 followed column by column: the strip's line = the colour of the panel's bottom edge right above it
    p = np.asarray(Image.open(f'{pd}/panel-g1.png').convert('RGBA'), float); X0 = float(open(f'{pd}/pos-th.txt').read().split()[0]); z = SC[s]['u'] / 2.2110
    band = p[-40 - round(12 * z):-40, :, :3]; col = np.take_along_axis(band, band.sum(2).argmax(0)[None, :, None], 0)[0]
    a = np.asarray(Image.open(UI + 'plate_d1_odds_border.png').convert('RGBA'), float); r = rects(s, 'th')['oddstag']
    xs = np.clip(np.round(r[0] + (np.arange(a.shape[1]) + .5) / a.shape[1] * (r[2] - r[0]) - X0).astype(int), 40 + round(8 * z), len(col) - 41)
    lum = a[..., :3].max(-1, keepdims=True) / 255; g = a.copy(); g[..., :3] = np.round(col[xs][None] * np.clip(lum / np.median(lum[a[..., 3] > 120]), 0, 1))
    Image.fromarray(g.astype('uint8'), 'RGBA').save(f'{pd}/odds-fade.png')
    b = col[:, :].round(); print(s, 'bottom edge, left -> right:', [tuple(int(v) for v in b[40 + round(f * (len(b) - 81))]) for f in (.01, .05, .1, .2, .3, .5, .7, .9, .97)])
def shot2(s, lang, v, pop=None):
    M.DS['win'] = WIN_NEW if v.startswith('g1') else WIN_OLD
    return shot(s, lang, v, pop)
ROWS = dict(now='ตอนนี้ในเกม', edge='รอบก่อน (C1 B4)', g1='แบบใหม่ G1 · แถบโอกาสเส้นมืดเดิม', g1f='แบบใหม่ G1 · แถบโอกาสไล่สีตามแผง')
def stack(name, cells, box, k, langs=('th',), s='1920', pop=None):
    bw, bh = round((box[2] - box[0]) * k), round((box[3] - box[1]) * k); im = Image.new('RGB', (len(langs) * (bw + 20) + 20, len(cells) * (bh + 50) + 10), (20, 23, 28))
    for i, v in enumerate(cells):
        for j, l in enumerate(langs):
            x, y = 20 + j * (bw + 20), i * (bh + 50); lab(im, (x, y + 4), (dict(edge='รอบก่อน', g1='แบบใหม่')[v] if pop == 'gu' else ROWS[v]) + ('' if len(langs) == 1 else (' · ไทย', ' · English')[j]))
            c = shot2(s, l, v, pop).crop(box); im.paste(c if k == 1 else c.resize((bw, bh), Image.LANCZOS), (x, y + 50))
    im.save(f'{O}/{name}.png')
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if MODE == 'bake': bake3('1920'); bake3('1600'); sys.exit()
    TB = (110, 5, 1810, 340); full = (0, 0, 1920, 1061); J = []
    for l in ('th', 'en'):
        J += [(f's339zg-1-shop-{l}', ('now', 'edge', 'g1', 'g1f'), TB, 1, (l,)), (f's339zg-full-{l}', ('edge', 'g1'), full, 1, (l,), '1920', 'tip'),
              (f's339zg-full-{l}-1600', ('edge', 'g1f'), (0, 0, 1600, 900), 1, (l,), '1600', 'tip')]
    J += [('s339zg-2-window', ('edge', 'g1'), (600, 495, 1320, 825), 1.3, ('th', 'en'), '1920', 'gu'),
          ('s339zg-3-corner', ('edge', 'g1', 'g1f'), (120, 180, 700, 345), 1.6, ('th', 'en')),
          ('zoom-bl', ('edge', 'g1', 'g1f'), (125, 195, 425, 345), 4, ('th',)), ('zoom-br', ('edge', 'g1'), (1500, 150, 1800, 275), 4, ('th',)),
          ('zoom-1600', ('edge', 'g1', 'g1f'), (92, 165, 392, 290), 4, ('th',), '1600'), ('zoom-1600r', ('edge', 'g1'), (1250, 125, 1510, 235), 4, ('th',), '1600'),
          ('zoom-end', ('g1', 'g1f'), (500, 235, 800, 345), 4, ('th',))]
    with ProcessPoolExecutor(6) as ex:
        for f in [ex.submit(stack, *a) for a in J]: f.result()
