# set 402f spot 4 sheets: PS339=<preview-set339> python s402f4_sheet.py <root> <s342h/g> <out> sheet   (bake = s339zk_sheet.py, same root)
import os, sys
PS = os.environ['PS339']; sys.path.insert(0, os.path.join(PS, 's339zk'))
from s339zk_sheet import *
sys.stdout.reconfigure(encoding='utf-8'); os.makedirs(O, exist_ok=True)
V = [('now', 'ตอนนี้ · ชื่อและระดับสีขาวเหมือนกัน'), ('a1', 'A1 · ระดับเป็นสีของมัน'), ('a2', 'A2 · ระดับเป็นสีเทา')]
TE = [('th', ' · ไทย'), ('en', ' · English')]
C = {(r, l, v): shadowed(r, l, 'pop-runes', v) for r in ('1920x1080', '1600x900') for l, _ in TE for v, _ in V}
def sheet(name, box, k, res='1920x1080', langs=TE, side=False):
    """rows = variants, columns = languages · side: variants side by side, languages stacked"""
    z = int(res.split('x')[0]) / 1920; b = tuple(round(v * z) for v in box); bw, bh = round((b[2] - b[0]) * k), round((b[3] - b[1]) * k)
    im = Image.new('RGB', (len(langs) * (bw + 20) + 20, len(V) * (bh + 54) + 10), (20, 23, 28)); q = ImageDraw.Draw(im)
    for i, (v, t) in enumerate(V):
        for j, (l, lab) in enumerate(langs):
            x, y = 20 + j * (bw + 20), i * (bh + 54); q.text((x, y + 8), t + lab, font=F(26), fill=T(GOLD))
            c = C[res, l, v].crop(b); im.paste(c if k == 1 else c.resize((bw, bh), Image.LANCZOS), (x, y + 54))
    im.save(f'{O}/{name}.png'); print(name, im.size)
for l in TE: sheet(f's402f-4-pop-{l[0]}', (310, 110, 1610, 950), 1, langs=[l])
sheet('s402f-4-rows-zoom', (371, 352, 860, 800), 2)
sheet('zz-1600', (371, 352, 860, 800), 3, '1600x900')
# checks: contrast of the rarity word on its row, and that only the word changes between variants
def lum(c):
    c = np.asarray(c, float) / 255; c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); return c @ [.2126, .7152, .0722]
for l, _ in TE:
    n = np.asarray(C['1920x1080', l, 'now'], float)
    for v in ('a1', 'a2'):
        a = np.asarray(C['1920x1080', l, v], float); d = np.abs(a - n).max(2) > 6
        for rid, y0 in (('T1', 356), ('T3', 469), ('X2', 581), ('S8', 694)):
            s = d[y0:y0 + 102, 372:1548]; ys, xs = np.nonzero(s); xs = xs + 372
            if not len(xs): print(l, v, rid, 'no change'); continue
            reg = lum(a[y0 + ys.min():y0 + ys.max() + 1, xs.min():xs.max() + 1]).ravel()
            fg, bg = np.percentile(reg, 98), np.percentile(reg, 10)
            print(l, v, rid, 'changed box x', xs.min(), xs.max(), 'y', y0 + ys.min(), y0 + ys.max(), 'contrast %.1f' % ((fg + .05) / (bg + .05)))
        d[356:796, 371:1549] = False; print(l, v, 'changed px in the popup outside rows', int(d[135:924, 341:1579].sum()))
