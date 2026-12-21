# set 339zj: battle-screen frames with the 339zi plate recipe (rule R: something to press = gold, nothing = silver). Mock only.
# python s339zj_sheet.py <root> <s342h/g> <out> bake|sheet
#   root = folder with r-1920-<lang>.log (KEY lines from s339zj_shot.gd), 1920x1080/ + 1600x900/ shots; bake writes root/plates/<lang>/
#   (needs ../s339zc + ../s339zb beside this file, or PS339 = the preview-set339 folder)
import sys, os, re
HERE = os.path.dirname(os.path.abspath(__file__)); PS = os.environ.get('PS339', os.path.join(HERE, '..'))
sys.path[:0] = [os.path.join(PS, 's339zc'), os.path.join(PS, 's339zb')]
from s339zc_mock import *
from scipy import ndimage
MODE = sys.argv[4]
D, U = 4.5, 2.2110  # plate_bake density (texture px per UI) · 1920 screen px per UI
GOLD_ST = DS['win']; SILVER_ST = DS['tip']  # give-up window / lives popup, unchanged
def cut_for(hp): return 24 if hp > 300 else 17 if hp > 100 else 15  # window 296 → 24 · lives 136 → 17 · message 56 → 15 (1920 px)
def style(c, hp):
    st = dict(GOLD_ST if c.startswith('gold') else SILVER_ST)
    st['shade_w'] = min(st.get('shade_w', 12), hp * .2)  # small plates: the inner shade stays inside a fifth of the height
    if EVEN and hp <= 100:  # L1 (owner, r1): small plates lit all the way round, same line width
        st['dim'] = '#%02x%02x%02x' % tuple(np.round(H(st['dim']) + (H(st['lit']) - H(st['dim'])) * EVEN).astype(int))
    return st
EVEN = float(os.environ.get('EVEN', '0'))  # 0 = round 1 (fade) · 0.8 = L1
def keys(lang):
    out = {}
    for ln in open(f'{R}/r-1920-{lang}.log', encoding='utf-8', errors='ignore'):
        m = re.match(r'KEY \S+ (\S+) (\S+)$', ln.strip())
        if not m: continue
        c, k = m.groups(); p = k.split('|')
        if p[0].startswith('m338_lock') and p[2] == '140': c = 'silver-chip'  # result chips: every layout pass of them
        if not c.startswith('keep'): out[k] = c
    return out
def fname(k): return k.replace('|', '_').replace(',', '+')
def bake(lang):
    pd = f'{R}/plates/{lang}'; os.makedirs(pd, exist_ok=True)
    for k, c in keys(lang).items():
        tw, th = int(k.split('|')[1]), int(k.split('|')[2]); wp, hp = tw / D * U, th / D * U
        pl = plate(wp, hp, cut_for(hp), D / U, style(c, hp)).resize((tw, th), Image.LANCZOS)
        pl.save(f'{pd}/{fname(k)}.png'); print(lang, c, k.split('|')[0][:9], tw, th, f'{wp:.0f}x{hp:.0f}px cut {cut_for(hp)}')
SHC = dict(silver=SH['tip'], card=SH['win'], gold=SH['msg'])
def shadowed(s, lang, st, v='b'):
    """B + soft shadow: plates found in the key shot (magenta = silver, cyan = gold), shadow under each, never on a plate"""
    d = RES[s]; z = int(s) / 1920
    im = np.asarray(Image.open(f'{R}/{d}/{lang}-{st}-{v}.png').convert('RGB'), float)
    kk = np.asarray(Image.open(f'{R}/{d}/{lang}-{st}-key.png').convert('RGB')).astype(int)
    sh = np.zeros(im.shape[:2]); cover = np.zeros(im.shape[:2])
    for col, kind in (((255, 0, 255), 'silver'), ((0, 255, 255), 'gold')):
        m = (np.abs(kk - col).max(-1) < 40)
        lab, n = ndimage.label(m)
        for sl in ndimage.find_objects(lab):
            y0, y1, x0, x1 = sl[0].start, sl[0].stop, sl[1].start, sl[1].stop
            w, h = x1 - x0, y1 - y0
            if w < 12 or h < 12: continue
            hp = h / z; k2 = 'card' if hp > 300 else kind
            a = np.asarray(plate(w / z, hp, cut_for(hp), z, style(kind, hp)).getchannel('A').resize((w, h)), float) / 255
            ox, oy, bl, al = SHC[k2]; pad = int(bl * z * 2) + 4
            lay = Image.new('L', (w + 2 * pad, h + 2 * pad), 0); lay.paste(Image.fromarray((a * al * 255).astype('uint8')), (pad, pad))
            lay = np.asarray(lay.filter(ImageFilter.GaussianBlur(bl * z / 2)), float) / 255
            X0, Y0 = x0 - pad + round(ox * z), y0 - pad + round(oy * z)
            ys, xs = slice(max(Y0, 0), min(Y0 + lay.shape[0], im.shape[0])), slice(max(X0, 0), min(X0 + lay.shape[1], im.shape[1]))
            sh[ys, xs] = np.maximum(sh[ys, xs], lay[ys.start - Y0:ys.stop - Y0, xs.start - X0:xs.stop - X0])
            cover[y0:y1, x0:x1] = np.maximum(cover[y0:y1, x0:x1], a)
    f = (sh * (1 - cover))[..., None]
    return Image.fromarray(np.clip(im * (1 - f) + np.array([4, 8, 12]) * f, 0, 255).astype('uint8'))
RES = {'1920': '1920x1080', '1600': '1600x900'}
ROWS = [('now', 'ตอนนี้ในเกม'), ('a', 'A · เฉพาะ 3 ชิ้นเป็นเงิน (การ์ด/ปุ่มคงทองเก่า)'), ('b', 'B · ทุกกรอบสูตรใหม่ (การ์ด+ปุ่มทองใหม่)'), ('bs', 'B + เงานุ่ม')]
def pic(s, lang, st, v):
    if v in ('bs', 'b0s'): return shadowed(s, lang, st, v[:-1])
    return Image.open(f'{R}/{RES[s]}/{lang}-{st}-{v}.png').convert('RGB')
def stack(name, st, box, k, s='1920', langs=('th', 'en'), rows=ROWS):
    z = int(s) / 1920; box = tuple(round(v * z) for v in box)
    bw, bh = round((box[2] - box[0]) * k), round((box[3] - box[1]) * k)
    im = Image.new('RGB', (len(langs) * (bw + 20) + 20, len(rows) * (bh + 50) + 10), (20, 23, 28)); q = ImageDraw.Draw(im)
    for i, (v, t) in enumerate(rows):
        for j, l in enumerate(langs):
            x, y = 20 + j * (bw + 20), i * (bh + 50); q.text((x, y + 6), t + ('' if len(langs) == 1 else (' · ไทย', ' · English')[j]), font=F(28), fill=T(GOLD))
            c = pic(s, l, st, v).crop(box); im.paste(c if k == 1 else c.resize((bw, bh), Image.LANCZOS), (x, y + 50))
    im.save(f'{O}/{name}.png'); print('sheet', name, im.size)
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if MODE == 'bake':
        for l in ('th', 'en'): bake(l)
        sys.exit()
    J = [('s339zj-1-result', 'result', (270, 240, 1650, 1080), 1, '1920', ('th',)),
         ('s339zj-2-top', 'battle', (1460, 30, 1910, 240), 1.6, '1920'),
         ('s339zj-3-tap', 'tap', (20, 920, 1900, 1080), 1, '1920', ('th',)),
         ('s339zj-4-result-en', 'result', (270, 240, 1650, 1080), 1, '1920', ('en',)),
         ('s339zj-5-1600', 'result', (270, 240, 1650, 1080), 1, '1600', ('th',)),
         ('s339zj-zoom', 'result', (320, 470, 960, 580), 3, '1920', ('th',)), ('s339zj-zoom-btn', 'result', (1100, 650, 1660, 780), 3, '1920', ('th',)),
         ('s339zj-zoom-tap', 'tap', (550, 1000, 900, 1075), 3, '1920', ('th',)),
         ('s339zj-zoom-top', 'battle', (1520, 50, 1890, 230), 3, '1920', ('th',))]
    if os.environ.get('L1'):
        RL = [('b0s', 'รอบ 1 · B + เงา (เส้นจางไปทางขวา/ล่าง)'), ('bs', 'L1 · แผ่นเล็กเส้นสว่างครบรอบ + เงา')]
        J = [('s339zj-r2-result-1600', 'result', (270, 240, 1650, 1080), 1, '1600', ('th',), RL),
             ('s339zj-r2-result-1920', 'result', (270, 240, 1650, 1080), 1, '1920', ('en',), RL),
             ('s339zj-r2-top', 'battle', (1460, 30, 1910, 240), 1.6, '1600', ('th', 'en'), RL),
             ('s339zj-r2-tap-1600', 'tap', (20, 920, 1900, 1080), 1, '1600', ('th',), RL),
             ('s339zj-r2-zoom-1600', 'result', (320, 470, 1660, 780), 2, '1600', ('th',), RL)]
    for a in J: stack(*a)
