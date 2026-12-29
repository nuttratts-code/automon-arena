# set 339zf: rule R on the shop: panel = the give-up window's thin gold (C1), odds strip = silver in 2 strengths (D1). Mock only.
# python s339zf_sheet.py <shots root> <s342h/g> <out dir> bake|sheet   (needs ../s339ze, ../s339zb, ../s339zc)
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__)); os.environ.setdefault('PS339', os.path.join(HERE, '..'))
sys.path.insert(0, os.path.join(os.environ['PS339'], 's339ze'))
import s339ze_sheet as Z
from s339ze_sheet import *
WIN = M.DS['win']
Z.PANEL = dict(BODYC, **{k: WIN[k] for k in ('out', 'line', 'lit', 'dim')})  # P1 body as picked, only the line = the window's
ODDS = dict(slate=('#6d8798', 1.15), silver=('#cfe3ee', 1.5))  # colour, brightness against the gold line it replaces
NOW, NEW = 'ตอนนี้', 'แบบใหม่'
V = dict(slate='เงินหม่น', silver='เงินสว่าง')
C = [('now', NOW), ('silver', 'C1 เส้นแบบหน้าต่างยอมแพ้ (ล่างจาง)'), ('round', 'C1b เส้นเดียวกัน แต่ทองครบรอบ')]
ROUND = '#a08243'  # C1b: the dim side of the line lifted to gold
def bake2(s):
    pd = f'{R}/{RES[s]}/plates'; keep = Z.PANEL
    Z.PANEL = dict(keep, dim=ROUND); Z.bake(s); os.replace(f'{pd}/panel.png', f'{pd}/panel-round.png'); Z.PANEL = keep; Z.bake(s)
    a = np.asarray(Image.open(UI + 'plate_d1_odds_border.png').convert('RGBA'), float)
    for n, (c, m) in ODDS.items():
        g = a.copy(); g[..., :3] = np.clip(H(c) * (a[..., :3].max(-1, keepdims=True) / 255) * m, 0, 255)
        Image.fromarray(g.astype('uint8'), 'RGBA').save(f'{R}/{RES[s]}/plates/odds-{n}.png')
def edge(s):
    # B4: the colour the panel's bottom edge really has above the strip, read from the rendered panel plate
    a = np.asarray(Image.open(UI + 'plate_d1_odds_border.png').convert('RGBA'), float); p = np.asarray(Image.open(f'{R}/{RES[s]}/plates/panel.png').convert('RGBA'), float)
    z = SC[s]['u'] / 2.2110; col = p[-40 - round(12 * z):-40, 40 + round(270 * z), :3]; c = col[col.sum(1).argmax()]
    lum = a[..., :3].max(-1, keepdims=True) / 255; g = a.copy(); g[..., :3] = np.round(c * np.clip(lum / np.median(lum[a[..., 3] > 120]), 0, 1))
    Image.fromarray(g.astype('uint8'), 'RGBA').save(f'{R}/{RES[s]}/plates/odds-edge.png'); print(s, 'edge colour', c)
def s_c(lang, box=(110, 5, 1810, 300)):
    w, h = box[2] - box[0], box[3] - box[1]; im = Image.new('RGB', (w + 40, 3 * (h + 50) + 10), (20, 23, 28))
    for i, (v, t) in enumerate(C): lab(im, (20, i * (h + 50) + 4), t); im.paste(shot('1920', lang, v, None).crop(box), (20, i * (h + 50) + 50))
    im.save(f'{O}/s339zf-3-gold-{lang}.png')
def full(lang, s, pop, v):
    a, b = shot(s, lang, 'now', pop), shot(s, lang, v, pop); im = Image.new('RGB', (a.width, 2 * (a.height + 50)), (20, 23, 28))
    lab(im, (16, 4), NOW); im.paste(a, (0, 50)); lab(im, (16, a.height + 54), NEW); im.paste(b, (0, a.height + 100))
    im.save(f'{O}/s339zf-full-{pop}-{lang}-{s}.png')
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if MODE == 'bake': bake2('1920'); bake2('1600'); edge('1920'); edge('1600'); sys.exit()
    J = [(full, (l, s, p, 'edge')) for l in ('th', 'en') for s in RES for p in ('tip', 'gu')]
    rows = [('now', NOW)] + [(k, NEW + ' · ' + t) for k, t in V.items()]
    J += [(s_crop, ('s339zf-5-strip', (120, 10, 720, 340), 1.6, [('now', NOW), ('edge', 'แบบที่เลือก (A1 B4)')], None)), (s_crop, ('s339zf-zoom5', (125, 235, 425, 345), 4, [('now', NOW), ('edge', NEW)], None)), (s_crop, ('s339zf-zoom6', (480, 235, 780, 345), 4, [('now', NOW), ('edge', NEW)], None))]
    J += [(s_c, ('th',)), (s_c, ('en',)), (s_crop, ('s339zf-zoom4', (1600, 160, 1800, 280), 4, C[1:], None))]
    J += [(s_crop, ('s339zf-2-odds', (120, 10, 720, 340), 1.6, rows, None)),
          (s_crop, ('s339zf-zoom', (125, 15, 325, 115), 4, [rows[0], rows[2]], None)), (s_crop, ('s339zf-zoom2', (1600, 160, 1800, 280), 4, [rows[0], rows[2]], None)),
          (s_crop, ('s339zf-zoom3', (125, 235, 425, 345), 4, rows, None))]
    with ProcessPoolExecutor(6) as ex:
        for f in [ex.submit(f, *a) for f, a in J]: f.result()
