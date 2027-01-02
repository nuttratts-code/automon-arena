# set 418x: contrast of the small lines in the BUILT game. Run: python x-measure.py (shots + log of x-pages.gd.txt)
# ground = the same frame with the words hidden, colour = the brightest ink of the word itself in the shot; worst and mean px under each word
import re
import numpy as np
from PIL import Image
D = 'D:/GitHub/automon-scratch/s418-food/x/'
def lum(c):
    c = np.asarray(c, float) / 255; c = np.where(c <= .03928, c / 12.92, ((c + .055) / 1.055) ** 2.4); return c @ np.array([.2126, .7152, .0722])
def ratio(a, b): return (np.maximum(a, b) + .05) / (np.minimum(a, b) + .05)
rows, seen = {}, set()
for l in [x for f in ('pages.log', 'win.log') for x in open(D + f, encoding='utf-8', errors='replace')]:
    m = re.match(r'RECT (\w+) (\S+) \(([-\d.]+), ([-\d.]+)\) \(([-\d.]+), ([-\d.]+)\) (.*)', l)
    if m and l not in seen: seen.add(l); rows.setdefault(m[1], []).append((m[2], *map(float, m.group(3, 4, 5, 6)), m[7].strip()))
for tag, shot, bare in (('list', 'x-list', 'x-list-bare'), ('S8', 'x-one-S8', 'x-bare-S8'), ('D4', 'x-one-D4', 'x-bare-D4'), ('X7', 'x-one-X7', 'x-bare-X7')):
    a, b = (np.asarray(Image.open(D + 'out/%s.png' % n).convert('RGB')).astype(int) for n in (shot, bare)); item = ''
    for nm, x, y, w, h, t in rows[tag]:
        if nm.startswith('Rune_'): item = nm[5:]
        if not t or t == '›' or 'Label' not in nm or y + h > 1000: continue
        x0, y0, x1, y1 = int(x), int(y), int(x + w), int(y + h)
        d = np.abs(a[y0:y1, x0:x1] - b[y0:y1, x0:x1]).sum(2)
        if d.max() < 60: continue
        ys, xs = np.where(d > 60); box = (slice(y0 + ys.min(), y0 + ys.max() + 1), slice(x0 + xs.min(), x0 + xs.max() + 1))
        top = d >= np.percentile(d[d > 60], 90); ink = np.median(a[y0:y1, x0:x1][top], 0)
        r = ratio(lum(b[box]), lum(ink))
        print('%-4s %-3s worst %.1f mean %.1f  ink %s  %s' % (tag, item if tag == 'list' else '', r.min(), r.mean(), tuple(int(v) for v in ink), t))
