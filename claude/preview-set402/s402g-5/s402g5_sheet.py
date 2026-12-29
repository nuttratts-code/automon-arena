# set 402g spot 5 sheets: PS339=<preview-set339> python s402g5_sheet.py <root> <s342h/g> <out> sheet   (bake = s339zk_sheet.py, same root)
import os, sys
PS = os.environ['PS339']; sys.path.insert(0, os.path.join(PS, 's339zk'))
from s339zk_sheet import *
sys.stdout.reconfigure(encoding='utf-8'); os.makedirs(O, exist_ok=True)
V = [('now', 'ตอนนี้'), ('a1', 'A1 · ไอคอนเผ่าจริง + กรอบการ์ดจริง + แก้ข้อความ'), ('a2', 'A2 · แก้ข้อความอย่างเดียว')]
TE = [('th', ' · ไทย'), ('en', ' · English')]
C = {(r, l, v): shadowed(r, l, 'pop-legend-' + v, 'x') for r in ('1920x1080', '1600x900') for l, _ in TE for v, _ in V}
def lum(c):
    c = np.asarray(c, float) / 255; c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); return c @ [.2126, .7152, .0722]
def col(name, lang, lab, box=(310, 10, 1610, 1060)):
    """one language, variants stacked, 1:1"""
    bw, bh = box[2] - box[0], box[3] - box[1]
    im = Image.new('RGB', (bw + 40, 3 * (bh + 60)), (20, 23, 28)); q = ImageDraw.Draw(im)
    for i, (v, t) in enumerate(V):
        q.text((20, i * (bh + 60) + 12), t + lab, font=F(28), fill=T(GOLD)); im.paste(C['1920x1080', lang, v].crop(box), (20, i * (bh + 60) + 56))
    im.save(f'{O}/{name}.png'); print(name, im.size)
for l, lab in TE: col(f's402g-5-pop-{l}', l, lab)
# side by side at .72: the three variants, one language per row
k = .72; box = (330, 10, 1590, 1060); bw, bh = round(1260 * k), round(1050 * k)
im = Image.new('RGB', (3 * (bw + 16) + 16, 2 * (bh + 54) + 10), (20, 23, 28)); q = ImageDraw.Draw(im)
for j, (l, lab) in enumerate(TE):
    for i, (v, t) in enumerate(V):
        x, y = 16 + i * (bw + 16), j * (bh + 54); q.text((x, y + 10), t + lab, font=F(24), fill=T(GOLD))
        im.paste(C['1920x1080', l, v].crop(box).resize((bw, bh), Image.LANCZOS), (x, y + 50))
im.save(f'{O}/s402g-5-compare.png'); print('compare', im.size)
# x3 zoom of A1 (tribe icons + first two cards), both sizes, for the check
for r in ('1920x1080', '1600x900'):
    z = int(r.split('x')[0]) / 1920; b = tuple(round(n * z) for n in (360, 170, 860, 620))
    c = C[r, 'th', 'a1'].crop(b); c.resize((c.width * 3, c.height * 3), Image.LANCZOS).save(f'{O}/zz-zoom-{r}.png')
# contrast of the hint / label text on the popup ground
a = C['1920x1080', 'th', 'a1']
g = lum(np.asarray(a.crop((800, 800, 1300, 900)))).ravel(); print('hint contrast %.1f' % ((np.percentile(g, 99.5) + .05) / (np.median(g) + .05)))
