# set 339zk: tribe strip (B1 gold) + old popups (A1 frame gold, C2 inner buttons gold) with the 339zi plate recipe. Mock only.
# python s339zk_sheet.py <root> <s342h/g> <out> bake|sheet
#   root = folder with r-<WxH>-<lang>[-2].log (T lines from s339zk_shot.gd) + 1920x1080/ 1600x900/ shots; bake writes root/plates/<lang>/
#   (needs ../s339zc + ../s339zb beside this file, or PS339 = the preview-set339 folder)
import sys, os, re
HERE = os.path.dirname(os.path.abspath(__file__)); PS = os.environ.get('PS339', os.path.join(HERE, '..'))
sys.path[:0] = [os.path.join(PS, 's339zc'), os.path.join(PS, 's339zb')]
from s339zc_mock import *
R, O, MODE = sys.argv[1], sys.argv[3], sys.argv[4]  # argv[2] = s342h/g (read by s339zb_mock)
D, U = 4.5, 2.2110  # texture px per UI (plate_bake) · 1920 screen px per UI
GOLD_ST = DS['win']  # give-up window line, unchanged (339zi)
EVEN = 0.8  # L1 (owner, 339zj r1b): small plates lit all the way round
def cut_for(hp): return 24 if hp > 300 else 17 if hp > 100 else 15  # as 339zj
def style(kind, hp, l1):
    st = dict(GOLD_ST); st['shade_w'] = min(st.get('shade_w', 12), hp * .2)
    if l1: st['dim'] = '#%02x%02x%02x' % tuple(np.round(H(st['dim']) + (H(st['lit']) - H(st['dim'])) * EVEN).astype(int))
    return st
def l1_for(kind, hp, sv=''):  # buttons = small plates → L1 · frames keep the fade · strip: '' fade, 'L' L1 (two rows for the owner)
    return kind == 'button' or (kind == 'strip' and sv == 'L') or hp <= 100
def tlines(log):
    out = []
    for ln in open(log, encoding='utf-8', errors='ignore'):
        p = ln.split()
        if len(p) >= 10 and p[0] == 'T': out.append(dict(st=p[1], kind=p[2], nm=p[3], w=float(p[4]), h=float(p[5]), px=tuple(map(float, p[6:10]))))
    return out
def bake(lang):
    pd = f'{R}/plates/{lang}'; os.makedirs(pd, exist_ok=True); seen = set()
    for t in tlines(f'{R}/r-1920x1080-{lang}.log'):
        for sv in (('', 'L') if t['kind'] == 'strip' else ('',)):
            nm = t['nm'] + sv
            if nm in seen: continue
            seen.add(nm); tw, th = max(round(t['w'] * D), 8), max(round(t['h'] * D), 8); wp, hp = t['w'] * U, t['h'] * U
            pl = plate(wp, hp, cut_for(hp), D / U, style(t['kind'], hp, l1_for(t['kind'], hp, sv))).resize((tw, th), Image.LANCZOS)
            if t['kind'] == 'strip': pl = with_shadow(pl)
            pl.save(f'{pd}/{nm}.png'); print(lang, nm, pl.size, f'{wp:.0f}x{hp:.0f}px cut {cut_for(hp)}')
SPAD = 16  # UI units around the strip plate for its shadow (= PAD in s339zk_shot.gd, which grows the NineFrame by it)
def with_shadow(pl):
    """strip: the soft shadow is baked into the texture, so in Godot it lies UNDER the tribe emblems (TribeChips draws above
    the Strip node); a PIL shadow on the shot darkened the emblems' right half (seen at ×3)"""
    s = D / U; p = int(SPAD * D); ox, oy, bl, al = SH['msg']
    a = np.asarray(pl.getchannel('A'), float) / 255
    lay = Image.new('L', (pl.width + 2 * p, pl.height + 2 * p), 0)
    lay.paste(Image.fromarray((a * al * 255).astype('uint8')), (p + round(ox * s), p + round(oy * s)))
    lay = lay.filter(ImageFilter.GaussianBlur(bl * s / 2))
    out = Image.new('RGBA', lay.size, (4, 8, 12, 0)); out.putalpha(lay); out.alpha_composite(pl, (p, p))
    return out
SHK = dict(frame=SH['win'])  # buttons sit on the frame → no shadow (as the result card's plates, 339zj) · strip: baked, see with_shadow
def shadowed(res, lang, st, v):
    """new plates + soft shadow under the frame / strip (rects from the run's T lines), never drawn on a plate"""
    z = int(res.split('x')[0]) / 1920; sv = 'L' if v == 'bL' else ''
    im = np.asarray(Image.open(f'{R}/{res}/{lang}-{st}-{v}.png').convert('RGB'), float)
    sh = np.zeros(im.shape[:2]); cover = np.zeros(im.shape[:2])
    for t in tlines(f'{R}/r-{res}-{lang}-2.log'):
        if t['st'] != st or t['kind'] not in SHK: continue
        x0, y0, w, h = t['px']; X, Y, W, Hh = round(x0), round(y0), round(w), round(h)
        hp = t['h'] * U
        a = np.asarray(plate(t['w'] * U, hp, cut_for(hp), z, style(t['kind'], hp, l1_for(t['kind'], hp, sv))).getchannel('A').resize((W, Hh)), float) / 255
        ox, oy, bl, al = SHK[t['kind']]; pad = int(bl * z * 2) + 4
        lay = Image.new('L', (W + 2 * pad, Hh + 2 * pad), 0); lay.paste(Image.fromarray((a * al * 255).astype('uint8')), (pad, pad))
        lay = np.asarray(lay.filter(ImageFilter.GaussianBlur(bl * z / 2)), float) / 255
        X0, Y0 = X - pad + round(ox * z), Y - pad + round(oy * z)
        ys, xs = slice(max(Y0, 0), min(Y0 + lay.shape[0], im.shape[0])), slice(max(X0, 0), min(X0 + lay.shape[1], im.shape[1]))
        sh[ys, xs] = np.maximum(sh[ys, xs], lay[ys.start - Y0:ys.stop - Y0, xs.start - X0:xs.stop - X0])
        cys, cxs = slice(max(Y, 0), min(Y + Hh, im.shape[0])), slice(max(X, 0), min(X + W, im.shape[1]))
        cover[cys, cxs] = np.maximum(cover[cys, cxs], a[cys.start - Y:cys.stop - Y, cxs.start - X:cxs.stop - X])
    f = (sh * (1 - cover))[..., None]
    return Image.fromarray(np.clip(im * (1 - f) + np.array([4, 8, 12]) * f, 0, 255).astype('uint8'))
def pic(res, lang, st, v):
    if v in ('bs', 'bLs'): return shadowed(res, lang, st, v[:-1])
    return Image.open(f'{R}/{res}/{lang}-{st}-{v}.png').convert('RGB')
POP = [('now', 'ตอนนี้ในเกม'), ('bs', 'ใหม่ · กรอบทอง + ปุ่มทอง (L1) + เงานุ่ม')]
STRIP = [('now', 'ตอนนี้'), ('b', 'ก · ทองจาง + เงา'), ('bL', 'ข · ทอง L1 + เงา')]
def stack(name, cols, box, k, res='1920x1080', rows=POP):
    """cols = [(lang, state, label)] side by side, rows = variants"""
    z = int(res.split('x')[0]) / 1920; box = tuple(round(v * z) for v in box)
    bw, bh = round((box[2] - box[0]) * k), round((box[3] - box[1]) * k)
    im = Image.new('RGB', (len(cols) * (bw + 20) + 20, len(rows) * (bh + 50) + 10), (20, 23, 28)); q = ImageDraw.Draw(im)
    for i, (v, t) in enumerate(rows):
        for j, (l, st, lab) in enumerate(cols):
            x, y = 20 + j * (bw + 20), i * (bh + 50); q.text((x, y + 6), (t if j == 0 else '') + lab, font=F(26), fill=T(GOLD))
            c = pic(res, l, st, v).crop(box); im.paste(c if k == 1 else c.resize((bw, bh), Image.LANCZOS), (x, y + 50))
    im.save(f'{O}/{name}.png'); print('sheet', name, im.size)
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if MODE == 'bake':
        for l in ('th', 'en'): bake(l)
        sys.exit()
    os.makedirs(O, exist_ok=True)
    TE = (' · ไทย', ' · English')
    stack('s339zk-1-strip', [('th', 'strip', ' · ปิด'), ('th', 'strip-open', ' · กาง'), ('en', 'strip-open', ' · กาง EN')], (0, 270, 330, 560), 1.4, rows=STRIP)
    for n, (p, box) in enumerate((('diff', (300, 250, 1620, 810)), ('runes', (300, 150, 1620, 910)), ('log', (300, 250, 1620, 810)), ('legend', (300, 90, 1620, 970)))):
        stack(f's339zk-{n + 2}-pop-{p}', [('th', 'pop-' + p, TE[0]), ('en', 'pop-' + p, TE[1])], box, .75)
    stack('s339zk-6-pop-1600', [('th', 'pop-runes', ' · 1600 ไทย'), ('en', 'pop-runes', ' · 1600 English')], (300, 150, 1620, 910), .9, '1600x900')
    stack('s339zk-7-zoom', [('th', 'pop-runes', ' · ×3 มุมกรอบ + ปุ่มรูน + ปิด')], (1240, 560, 1600, 870), 3)
    stack('s339zk-8-zoom-1600', [('th', 'pop-runes', ' · 1600 ×3')], (1240, 560, 1600, 870), 3, '1600x900')
    stack('s339zk-9-zoom-strip', [('th', 'strip', ' · ×3')], (0, 280, 90, 540), 3, rows=STRIP)
