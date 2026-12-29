# set 339zh: gold gradient at the odds strip's bottom-right cut; panel C1 + give-up window as in 339zf. Mock only.
# python s339zh_sheet.py <shots root> <s342h/g> <out dir> bake|sheet   (needs ../s339zf ../s339ze ../s339zc ../s339zb)
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__)); os.environ.setdefault('PS339', os.path.join(HERE, '..'))
sys.path.insert(0, os.path.join(os.environ['PS339'], 's339zf'))
import s339zf_sheet as ZF
from s339zf_sheet import *
AMT = dict(s1=.55, s2=.85)  # gold at the cut: s1 = the C1 panel's own bottom-right cut · s2 = stronger
def bake4(s):
    Z.bake(s); ZF.edge(s); pd = f'{R}/{RES[s]}/plates'
    a = np.asarray(Image.open(UI + 'plate_d1_odds_border.png').convert('RGBA'), float); al = a[..., 3] > 120; ys, xs = np.where(al)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max(); xc = xs[ys >= y1 - 1].max(); yc = ys[xs >= x1 - 1].max()  # where the cut starts on the bottom / right edge
    y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    u = np.maximum((xc - x) / ((x1 - x0) * .30), (yc - y) / max(yc - y0, 1))  # bottom: 30 % of the width like the panel · right: gone where the strip meets the panel
    f = np.clip(1 - np.clip(u, 0, 1), 0, 1)[..., None] ** 2
    e = np.asarray(Image.open(f'{pd}/odds-edge.png').convert('RGBA'), float); lit, dim = H(WIN['lit']), H(WIN['dim'])
    lum = a[..., :3].max(-1, keepdims=True) / 255; n = np.clip(lum / np.median(lum[al]), 0, 1); k = e[..., :3][al].max() / dim.max()  # k = how the plate renders its line
    for v, m in AMT.items():
        g = e.copy(); g[..., :3] = np.clip(e[..., :3] + (lit - dim) * m * k * n * f, 0, 255)
        Image.fromarray(np.round(g).astype('uint8'), 'RGBA').save(f'{pd}/odds-{v}.png')
    print(s, 'strip tex', a.shape, 'box', x0, y0, x1, y1, 'cut from', xc, yc, 'gold', [tuple(np.round((dim + (lit - dim) * m) * k).astype(int).tolist()) for m in AMT.values()])
ROWS = dict(now='ตอนนี้ในเกม', edge='รอบก่อน (C1 B4)', s1='แบบใหม่ S1 · สว่างเท่ามุมล่างขวาของแผง', s2='แบบใหม่ S2 · สว่างกว่า')
def stack(name, cells, box, k, langs=('th',), s='1920', pop=None):
    bw, bh = round((box[2] - box[0]) * k), round((box[3] - box[1]) * k); im = Image.new('RGB', (len(langs) * (bw + 20) + 20, len(cells) * (bh + 50) + 10), (20, 23, 28))
    for i, v in enumerate(cells):
        for j, l in enumerate(langs):
            x, y = 20 + j * (bw + 20), i * (bh + 50); lab(im, (x, y + 4), ROWS[v] + ('' if len(langs) == 1 else (' · ไทย', ' · English')[j]))
            c = shot(s, l, v, pop).crop(box); im.paste(c if k == 1 else c.resize((bw, bh), Image.LANCZOS), (x, y + 50))
    im.save(f'{O}/{name}.png')
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if MODE == 'bake': bake4('1920'); bake4('1600'); sys.exit()
    J = [(f's339zh-1-shop-{l}', ('edge', 's1', 's2'), (110, 5, 1810, 340), 1, (l,)) for l in ('th', 'en')]
    J += [('s339zh-2-strip', ('now', 'edge', 's1', 's2'), (140, 225, 700, 310), 1.6, ('th', 'en')), ('zoom', ('edge', 's1', 's2'), (440, 235, 690, 300), 4),
          ('zoom-1600', ('edge', 's1', 's2'), (330, 200, 580, 265), 4, ('th',), '1600')]
    with ProcessPoolExecutor(5) as ex:
        for f in [ex.submit(stack, *a) for a in J]: f.result()
