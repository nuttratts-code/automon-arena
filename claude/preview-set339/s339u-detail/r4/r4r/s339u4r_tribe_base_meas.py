# r4r cont. 3: measure the tribe line on real shots (old g<R> vs new i<R>): icon white top/bottom rows, name rows, skill
# text first ink row, divider rows. Bright ink = RGB mean > 110 (same rule as the mocks); divider = rarity frame blue.
import sys
from PIL import Image
SRC = 'D:/GitHub/automon-scratch/s342h/out_s339u4r_t'
CF = {'1920x1061': dict(reg=(1338, 584, 1600, 632), skill=(1340, 620, 1860, 800), iw=28),
      '1600x900': dict(reg=(1116, 493, 1330, 538), skill=(1118, 526, 1566, 685), iw=24)}
def items(px, c, y1):
    x0, y0, x1, _ = c['reg']
    on = lambda x, y: sum(px[x, y][:3]) / 3 > 110 and not (px[x, y][2] > 150 and px[x, y][2] - px[x, y][0] > 70)   # not the divider
    cols = [x for x in range(x0, x1) if any(on(x, y) for y in range(y0, y1))]
    runs, s, p = [], None, None
    for x in cols:
        if s is None: s = p = x
        elif x - p > 3: runs.append([s, p]); s = p = x
        else: p = x
    if s is not None: runs.append([s, p])
    out = []; i = 0
    while i < len(runs):
        a = runs[i][0]; b = runs[i][1]; i += 1
        while i < len(runs) and runs[i][0] < a + c['iw'] and len(out) % 2 == 0: b = runs[i][1]; i += 1
        if len(out) % 2 == 1:
            while i < len(runs) and runs[i][0] - b < 9: b = runs[i][1]; i += 1
        ys = [y for y in range(y0, y1) if any(on(x, y) for x in range(a, b + 1))]
        out.append((a, b, min(ys), max(ys)))
    return out
def div(px, c):
    x0, y0, x1, y1 = c['reg']; got = {}
    for x in range(x0, x1):
        ys = [y for y in range(y0, y1) if (lambda p: p[2] > 150 and p[2] - p[0] > 70)(px[x, y])]
        if len(ys) > 15: got[x] = (min(ys), max(ys), len(ys))
    return got
def skill_top(px, c):
    x0, y0, x1, y1 = c['skill']
    for y in range(y0, y1):
        if any(sum(px[x, y][:3]) / 3 > 110 for x in range(x0, x1, 1)): return y
import numpy as np
def shift(a, b, box, rng):   # best dy so that b[y+dy] ≈ a[y] inside box (sum of abs diff)
    x0, y0, x1, y1 = box; A = np.asarray(a).astype(int)[y0:y1, x0:x1]; B = np.asarray(b).astype(int)
    return min(rng, key=lambda d: np.abs(B[y0 + d:y1 + d, x0:x1] - A).sum())
NEW = sys.argv[2] if len(sys.argv) > 2 else 'i'
BASE = {'1920x1061': 607, '1600x900': 515}
for R, c in CF.items():
    for st in sys.argv[1].split(','):
        for L in ('TH', 'EN'):
            try: im = Image.open(f'{SRC}/{NEW}{R}_{st}_real_{L}.png').convert('RGB')
            except FileNotFoundError: continue
            px = im.load()
            dn = 0   # the code's drop (log) → the tribe line ends above the moved skill text
            for ln in open(f"D:/GitHub/automon-scratch/s342h/s339u4r_tribe_base_{NEW}_{R}.log", encoding='utf-8', errors='replace'):
                if ln.startswith(f'S339U4R_BASE {st}_{L} '): dn = int(float(ln.split('"dn": ')[1].split(',')[0]))
            its = items(px, c, (625 if R.startswith('1920') else 530) + dn - 1)
            ic = its[0::2]; nm = its[1::2]
            sk = '-'
            try:
                g = Image.open(f'{SRC}/g{R}_{st}_real_{L}.png').convert('RGB')
                x0, y0, x1, y1 = c['skill']; sbox = (x0, y0 + 4, min(x1, x0 + 300), y0 + 30)
                sk = shift(g, im, sbox, range(0, 15))
            except FileNotFoundError: pass
            print(R, st, L, 'icons(top,bot)', [(t, b) for a, _, t, b in ic], 'names(bot)', [b for a, _, t, b in nm], 'skill_shift', sk, 'div', div(px, c))
