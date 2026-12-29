"""set 365 sample: guess cut-out parts (legs / tail / head / body) on a still.
Usage: python -I guess.py <still.png> <out.json> [--flip]
Label map: 0 clear, 1 body, 2 head, 3 tail, 4.. legs (back to front).
"""
import sys, json
from PIL import Image

src, out = sys.argv[1], sys.argv[2]
flip = '--flip' in sys.argv
im = Image.open(src).convert('RGBA')
if flip:
    im = im.transpose(Image.FLIP_LEFT_RIGHT)
W, H = im.size
px = im.load()
M = [[px[x, y][3] > 0 for x in range(W)] for y in range(H)]
ys = [y for y in range(H) if any(M[y])]
xs = [x for x in range(W) if any(M[y][x] for y in range(H))]
x0, x1, y0, y1 = xs[0], xs[-1], ys[0], ys[-1]


def runs(y):
    n, prev = 0, False
    for x in range(W):
        if M[y][x] and not prev:
            n += 1
        prev = M[y][x]
    return n

# 1 leg band (set 364b fix): one foot may hang lower than the others, so the
# lowest rows can be a single run (HL-1 f3 rows 48-49). Skip those first (at most
# a quarter of the height), then take the rows above that split into >= 2 runs.
hgt = y1 - y0 + 1
y = y1
while y > y1 - hgt // 4 and runs(y) < 2:
    y -= 1
band = []
while y > y0 + hgt // 2 and runs(y) >= 2:
    band.append(y)
    y -= 1
legTop = band[-1] if band else y1 + 1          # top of the whole split band
maxRuns = max((runs(r) for r in band), default=0)
coreTop = y1 + 1                                # top of the rows with the most runs
for r in band:                                  # band goes bottom -> top
    if runs(r) >= maxRuns:
        coreTop = r
    else:
        break

L = [[0] * W for _ in range(H)]
for yy in range(H):
    for x in range(W):
        if M[yy][x]:
            L[yy][x] = 1

# legs = connected pieces from coreTop down to the very bottom, back (left) to front
seen = set()
legs = []
for yy in range(coreTop, y1 + 1):
    for x in range(W):
        if M[yy][x] and (x, yy) not in seen:
            st, comp = [(x, yy)], []
            seen.add((x, yy))
            while st:
                cx, cy = st.pop()
                comp.append((cx, cy))
                for nx, ny in ((cx+1, cy), (cx-1, cy), (cx, cy+1), (cx, cy-1)):
                    if 0 <= nx < W and coreTop <= ny <= y1 and M[ny][nx] and (nx, ny) not in seen:
                        seen.add((nx, ny)); st.append((nx, ny))
            if len(comp) >= 6:
                legs.append(comp)
legs.sort(key=lambda c: min(p[0] for p in c))
for i, comp in enumerate(legs):
    for x, yy in comp:
        L[yy][x] = 4 + i
# grow each leg up through the rest of the band, inside its own columns at coreTop
for i, comp in enumerate(legs):
    cols = [p[0] for p in comp if p[1] == coreTop]
    if not cols:
        continue
    a, b = min(cols), max(cols)
    for yy in range(legTop, coreTop):
        for x in range(a, b + 1):
            if M[yy][x] and L[yy][x] == 1:
                L[yy][x] = 4 + i

# column thickness above the leg band
t = [sum(1 for y in range(y0, legTop) if M[y][x]) for x in range(W)]
maxT = max(t)

# 2 tail: from the rear end, thin columns
tailEnd = x0 - 1
for x in range(x0, x0 + (x1 - x0) // 3):
    if t[x] <= 0.35 * maxT:
        tailEnd = x
    else:
        break
for y in range(y0, legTop):
    for x in range(x0, tailEnd + 1):
        if M[y][x]:
            L[y][x] = 3

# 3 head: the thinnest column (neck) in the front part, else the front 35 %
lo, hi = x0 + int(0.55 * (x1 - x0)), x1 - int(0.15 * (x1 - x0))
neck = min(range(lo, hi + 1), key=lambda x: (t[x], -x)) if hi > lo else x1 - int(0.35 * (x1 - x0))
# a neck needs a thicker head in front of it (set 364b: HL-1 picked the horn gap)
if t[neck] > 0.8 * maxT or max(t[neck + 1:x1 + 1] or [0]) <= 1.2 * t[neck]:
    neck = x1 - int(0.35 * (x1 - x0))
for y in range(y0, legTop):
    for x in range(neck, x1 + 1):
        if M[y][x]:
            L[y][x] = 2

if flip:
    L = [row[::-1] for row in L]
names = {1: 'ตัว', 2: 'หัว', 3: 'หาง'}
for i in range(len(legs)):
    names[4 + i] = 'ขา %d' % (i + 1)
json.dump({'w': W, 'h': H, 'labels': L, 'names': names,
           'info': {'legTop': legTop, 'coreTop': coreTop, 'tailEnd': tailEnd, 'neck': neck, 'legs': len(legs)}},
          open(out, 'w', encoding='utf-8'), ensure_ascii=False)
print('legTop', legTop, 'tailEnd', tailEnd, 'neck', neck, 'legs', len(legs), [len(c) for c in legs])
