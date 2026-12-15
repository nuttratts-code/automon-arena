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

# 1 leg band: rows at the bottom where the silhouette splits into >= 2 runs
legTop = y1 + 1
for y in range(y1, y0 + (y1 - y0) // 2, -1):
    if runs(y) >= 2:
        legTop = y
    else:
        break

L = [[0] * W for _ in range(H)]
for y in range(H):
    for x in range(W):
        if M[y][x]:
            L[y][x] = 1

# legs = connected pieces inside the leg band, sorted back (left) to front
seen = set()
legs = []
for y in range(legTop, y1 + 1):
    for x in range(W):
        if M[y][x] and (x, y) not in seen:
            st, comp = [(x, y)], []
            seen.add((x, y))
            while st:
                cx, cy = st.pop()
                comp.append((cx, cy))
                for nx, ny in ((cx+1, cy), (cx-1, cy), (cx, cy+1), (cx, cy-1)):
                    if 0 <= nx < W and legTop <= ny <= y1 and M[ny][nx] and (nx, ny) not in seen:
                        seen.add((nx, ny)); st.append((nx, ny))
            if len(comp) >= 6:
                legs.append(comp)
legs.sort(key=lambda c: min(p[0] for p in c))
for i, comp in enumerate(legs):
    for x, y in comp:
        L[y][x] = 4 + i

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
if t[neck] > 0.8 * maxT:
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
           'info': {'legTop': legTop, 'tailEnd': tailEnd, 'neck': neck, 'legs': len(legs)}},
          open(out, 'w', encoding='utf-8'), ensure_ascii=False)
print('legTop', legTop, 'tailEnd', tailEnd, 'neck', neck, 'legs', len(legs), [len(c) for c in legs])
