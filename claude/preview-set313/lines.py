# set 313 sample: line art from colour-region borders (not only black px).
# usage: python -I lines.py <still.png> <outdir> <tag>
import sys, colorsys
from collections import Counter
from PIL import Image, ImageDraw, ImageFont

src, out, tag = sys.argv[1], sys.argv[2], sys.argv[3]
O = Image.open(src).convert('RGBA'); W, H = O.size; op = O.load()
N4 = [(1, 0), (-1, 0), (0, 1), (0, -1)]
N8 = N4 + [(1, 1), (1, -1), (-1, 1), (-1, -1)]
def inb(x, y): return 0 <= x < W and 0 <= y < H
mask = [[op[x, y][3] > 0 for y in range(H)] for x in range(W)]
def solid(x, y): return inb(x, y) and mask[x][y]
def lum(c): return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]
def isblk(x, y): return mask[x][y] and lum(op[x, y][:3]) < 12

def thin(g):  # Zhang-Suen (same as set 312 steps.py)
    g = [r[:] for r in g]
    def P(x, y): return [g[x][y-1], g[x+1][y-1], g[x+1][y], g[x+1][y+1], g[x][y+1], g[x-1][y+1], g[x-1][y], g[x-1][y-1]]
    ch = True
    while ch:
        ch = False
        for it in (0, 1):
            rm = []
            for x in range(1, W - 1):
                for y in range(1, H - 1):
                    if not g[x][y]: continue
                    p = P(x, y); b = sum(p)
                    if not 2 <= b <= 6: continue
                    if sum(1 for i in range(8) if not p[i] and p[(i + 1) % 8]) != 1: continue
                    if it == 0 and (p[0] and p[2] and p[4] or p[2] and p[4] and p[6]): continue
                    if it == 1 and (p[0] and p[2] and p[6] or p[0] and p[4] and p[6]): continue
                    rm.append((x, y))
            for x, y in rm: g[x][y] = False
            ch = ch or bool(rm)
    return g

def contrast(a, b):
    ha, sa, va = colorsys.rgb_to_hsv(*[k / 255 for k in a]); hb, sb, vb = colorsys.rgb_to_hsv(*[k / 255 for k in b])
    dh = min(abs(ha - hb), 1 - abs(ha - hb)) * max(min(sa, sb), 0.15)
    return abs(lum(a) - lum(b)) / 255 + 2.0 * dh

edge = [[mask[x][y] and any(not solid(x + dx, y + dy) for dx, dy in N4) for y in range(H)] for x in range(W)]
blk = [[isblk(x, y) for y in range(H)] for x in range(W)]
old = [[edge[x][y] or v for y, v in enumerate(col)] for x, col in enumerate(thin(blk))]

pairs = Counter()
for x in range(W):
    for y in range(H):
        for dx, dy in ((1, 0), (0, 1)):
            if solid(x, y) and solid(x + dx, y + dy) and not isblk(x, y) and not isblk(x + dx, y + dy):
                a, b = op[x, y][:3], op[x + dx, y + dy][:3]
                if a != b: pairs[tuple(sorted((a, b)))] += 1
cs = sorted(contrast(a, b) for a, b in pairs)
print('pairs', len(cs), [round(c, 2) for c in cs])

def level(thr, minlen):
    ce = [[False] * H for _ in range(W)]
    for x in range(W):
        for y in range(H):
            for dx, dy in ((1, 0), (0, 1)):
                x2, y2 = x + dx, y + dy
                if not (solid(x, y) and solid(x2, y2)) or isblk(x, y) or isblk(x2, y2): continue
                a, b = op[x, y][:3], op[x2, y2][:3]
                if a == b or contrast(a, b) < thr: continue
                if lum(a) <= lum(b): ce[x][y] = True   # line sits on the darker side
                else: ce[x2][y2] = True
    inner = thin([[blk[x][y] or ce[x][y] for y in range(H)] for x in range(W)])
    L = [[edge[x][y] or inner[x][y] for y in range(H)] for x in range(W)]
    # drop small floating bits that do not touch the outline
    seen = [[False] * H for _ in range(W)]
    for x in range(W):
        for y in range(H):
            if not L[x][y] or seen[x][y]: continue
            comp, st, touch = [], [(x, y)], False
            seen[x][y] = True
            while st:
                cx, cy = st.pop(); comp.append((cx, cy)); touch |= edge[cx][cy]
                for dx, dy in N8:
                    nx, ny = cx + dx, cy + dy
                    if inb(nx, ny) and L[nx][ny] and not seen[nx][ny]: seen[nx][ny] = True; st.append((nx, ny))
            if not touch and len(comp) < minlen:
                for cx, cy in comp: L[cx][cy] = False
    return L

def img(L):
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); p = im.load()
    for x in range(W):
        for y in range(H):
            if L[x][y]: p[x, y] = (0, 0, 0, 255)
    return im

q = lambda f: cs[min(len(cs) - 1, int(f * len(cs)))] if cs else 1
levels = [('เส้นน้อย', q(0.66), 4), ('เส้นกลาง', q(0.33), 3), ('เส้นมาก', 0.0001, 2)]
shots = [('ภาพนิ่งที่ติดดาว', O), ('ขั้น 1 ตอนนี้', img(old))]
for name, thr, ml in levels:
    im = img(level(thr, ml)); im.save(f'{out}/{tag}_lines_{len(shots) - 1}.png'); shots.append((name, im))

X, PAD, TOP = 7, 16, 34
font = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
sheet = Image.new('RGB', (len(shots) * (W * X + PAD) + PAD, H * X + TOP + PAD), (255, 255, 255))
d = ImageDraw.Draw(sheet)
for i, (name, im) in enumerate(shots):
    x0 = PAD + i * (W * X + PAD)
    d.text((x0, 6), name, fill=(20, 20, 20), font=font)
    bg = Image.new('RGBA', (W * X, H * X), (236, 236, 236, 255))
    bg.alpha_composite(im.resize((W * X, H * X), Image.NEAREST))
    sheet.paste(bg.convert('RGB'), (x0, TOP))
sheet.save(f'{out}/{tag}_sheet.png')
print('saved', f'{out}/{tag}_sheet.png')
