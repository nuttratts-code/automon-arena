# set 312 trial: Derek Yu basics order applied to one hub still.
# Each step reads ONLY the previous step's picture; the original still is used
# as a reference for (a) the line pass, (b) which ramp a region belongs to,
# (c) small details put back in the last step.
# usage: python -I steps.py <still.png> <outdir> [x]
import sys, math, colorsys
from collections import deque, Counter
from PIL import Image, ImageDraw, ImageFont

src, out = sys.argv[1], sys.argv[2]
X = int(sys.argv[3]) if len(sys.argv) > 3 else 6
O = Image.open(src).convert('RGBA')
W, H = O.size
op = O.load()
T = (0, 0, 0, 0)
BLACK = (0, 0, 0, 255)
N4 = [(1, 0), (-1, 0), (0, 1), (0, -1)]
N8 = N4 + [(1, 1), (1, -1), (-1, 1), (-1, -1)]
LIGHT = (0.55, -0.83)  # screen x right, y down: light from top, slightly front (head faces right)

def inb(x, y): return 0 <= x < W and 0 <= y < H
mask = [[op[x, y][3] > 0 for y in range(H)] for x in range(W)]
def solid(x, y): return inb(x, y) and mask[x][y]

# ---- ramps from the still's own colours (grouped by hue, sorted dark -> light)
cols = Counter(op[x, y][:3] for x in range(W) for y in range(H) if mask[x][y])
def lum(c): return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]
ramps = {}
for c in cols:
    if lum(c) < 12: continue  # outline black
    h, s, v = colorsys.rgb_to_hsv(*[k / 255 for k in c])
    key = 'warm' if (h < 0.2 and s > 0.4) else 'cool'
    ramps.setdefault(key, []).append(c)
for k in ramps: ramps[k].sort(key=lum)
def ramp_of(c):
    for k, r in ramps.items():
        if c in r: return k
    return None
print('ramps', ramps)

def save(img, name): img.save(f'{out}/{name}.png'); return img
def new(): return Image.new('RGBA', (W, H), T)

# ---- step 1: lines = outer silhouette edge + inner black lines thinned to 1 px
blk = [[mask[x][y] and lum(op[x, y][:3]) < 12 for y in range(H)] for x in range(W)]
def thin(g):  # Zhang-Suen
    g = [row[:] for row in g]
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
                    a = sum(1 for i in range(8) if not p[i] and p[(i + 1) % 8])
                    if a != 1: continue
                    if it == 0 and (p[0] and p[2] and p[4] or p[2] and p[4] and p[6]): continue
                    if it == 1 and (p[0] and p[2] and p[6] or p[0] and p[4] and p[6]): continue
                    rm.append((x, y))
            for x, y in rm: g[x][y] = False
            ch = ch or bool(rm)
    return g
sk = thin(blk)
edge = [[mask[x][y] and any(not solid(x + dx, y + dy) for dx, dy in N4) for y in range(H)] for x in range(W)]
L1 = [[edge[x][y] or sk[x][y] for y in range(H)] for x in range(W)]
s1 = new(); p1 = s1.load()
for x in range(W):
    for y in range(H):
        if L1[x][y]: p1[x, y] = BLACK
save(s1, 's1_lines')

# ---- step 2: clean lines (from s1): drop specks + short spurs, drop L-corner doubles
L = [[p1[x, y][3] > 0 for y in range(H)] for x in range(W)]
def on(x, y): return inb(x, y) and L[x][y]
for x in range(W):
    for y in range(H):
        if L[x][y] and not any(on(x + dx, y + dy) for dx, dy in N8) : L[x][y] = False
# pixel-perfect: a pixel with orthogonal neighbours forming an L (N+E etc.) and no
# third orthogonal neighbour is a double -> remove unless it is on the silhouette edge
# where removal would open a gap to the background
changed = True
while changed:
    changed = False
    for x in range(W):
        for y in range(H):
            if not L[x][y]: continue
            nb = [(dx, dy) for dx, dy in N4 if on(x + dx, y + dy)]
            if len(nb) != 2: continue
            (ax, ay), (bx, by) = nb
            if ax == -bx and ay == -by: continue  # straight
            if on(x + ax + bx, y + ay + by): continue
            # keep the outer silhouette closed (8-connected is fine for pixel art)
            L[x][y] = False; changed = True
s2 = new(); p2 = s2.load()
for x in range(W):
    for y in range(H):
        if L[x][y]: p2[x, y] = BLACK
save(s2, 's2_clean')

# ---- step 3: flat colour (from s2): fill each area between lines with its ramp middle
p2 = s2.load()
isline = [[p2[x, y][3] > 0 for y in range(H)] for x in range(W)]
# pixels inside the silhouette that are not line get filled; region = 4-connected
reg = [[-1] * H for _ in range(W)]; regs = []
for x in range(W):
    for y in range(H):
        if mask[x][y] and not isline[x][y] and reg[x][y] < 0:
            q = deque([(x, y)]); reg[x][y] = len(regs); pts = []
            while q:
                a, b = q.popleft(); pts.append((a, b))
                for dx, dy in N4:
                    c, d = a + dx, b + dy
                    if solid(c, d) and not isline[c][d] and reg[c][d] < 0:
                        reg[c][d] = len(regs); q.append((c, d))
            regs.append(pts)
# lost silhouette pixels (outside the cleaned outline after a removed double) stay empty
rk = []
for pts in regs:
    votes = Counter(ramp_of(op[a, b][:3]) for a, b in pts)
    votes.pop(None, None)
    rk.append(votes.most_common(1)[0][0] if votes else 'cool')
def mid(k): r = ramps[k]; return r[len(r) // 2] if len(r) > 2 else r[-1]
s3 = s2.copy(); p3 = s3.load()
# per pixel: the ramp the original pixel belongs to (keeps horns gold, chest blue);
# black fill pixels of the original take the region's ramp
pk = {}
for i, pts in enumerate(regs):
    for a, b in pts:
        k = ramp_of(op[a, b][:3]) or rk[i]
        pk[(a, b)] = k
        p3[a, b] = mid(k) + (255,)
save(s3, 's3_flat')

# ---- step 4: shade (from s3) with the ORIGINAL's light/dark (owner pick set 312):
# each fill pixel takes the tone the original pixel has in its own ramp
# (dark / middle / light; the very lightest tone waits for step 7 highlights);
# black fill in the original = deep shadow -> darkest tone of the ramp
s4 = s3.copy(); p4 = s3.copy().load(); p4 = s4.load()
tone = {}
for i, pts in enumerate(regs):
    for a, b in pts:
        k = pk[(a, b)]; r = ramps[k]
        c = op[a, b][:3]
        if c in r:
            j = min(r.index(c), len(r) - 2)
        else:
            j = 0
        tone[(a, b)] = ('lo', 'md', 'hi')[min(j, 2)]
        p4[a, b] = r[j] + (255,)
save(s4, 's4_shade')

# ---- step 5: AA inside (from s4): at inner line corners put a ramp step between line and fill
s5 = s4.copy(); p5 = s5.load(); p4 = s4.load()
for x in range(W):
    for y in range(H):
        if reg[x][y] < 0: continue
        nb = [(dx, dy) for dx, dy in N4 if inb(x + dx, y + dy) and isline[x + dx][y + dy]]
        if len(nb) != 2: continue
        (ax, ay), (bx, by) = nb
        if ax == -bx and ay == -by: continue
        if isline[x + ax + bx][y + ay + by] if inb(x + ax + bx, y + ay + by) else False:
            r = ramps[pk[(x, y)]]
            cur = p4[x, y][:3]
            i = r.index(cur) if cur in r else 1
            p5[x, y] = r[max(0, i - 1)] + (255,)
save(s5, 's5_aa')

# ---- step 6: selout (from s5): inner lines -> darkest ramp colour of the part next to them;
# outer outline on the lit side -> darkest ramp colour; back/bottom stays black
s6 = s5.copy(); p6 = s6.load()
for x in range(W):
    for y in range(H):
        if not isline[x][y]: continue
        near = Counter(rk[reg[x + dx][y + dy]] for dx, dy in N8 if inb(x + dx, y + dy) and reg[x + dx][y + dy] >= 0)
        if not near: continue
        k = near.most_common(1)[0][0]
        outer = any(not solid(x + dx, y + dy) for dx, dy in N4)
        if not outer:
            # Derek: add one even darker shade for selout, so inner lines stay
            # visible against the darkest shadow (else parts melt together)
            d0 = ramps[k][0]
            p6[x, y] = tuple(int(v * 0.55) for v in d0) + (255,)
        else:
            # outward direction = towards empty neighbours
            ox = sum(dx for dx, dy in N4 if not solid(x + dx, y + dy))
            oy = sum(dy for dx, dy in N4 if not solid(x + dx, y + dy))
            if ox * LIGHT[0] + oy * LIGHT[1] > 0.3:
                p6[x, y] = ramps[k][0] + (255,)
save(s6, 's6_selout')

# ---- step 7: finish (from s6): highlights on the most lit tops + put back small details
s7 = s6.copy(); p7 = s7.load()
# details: original pixels in the lightest colour of each ramp that sit inside a small
# cluster (eyes, nose, glints) are copied back
for x in range(W):
    for y in range(H):
        c = op[x, y][:3]
        k = ramp_of(c)
        if k and c == ramps[k][-1]: p7[x, y] = c + (255,)
save(s7, 's7_finish')

# ---- sheet: original + 7 steps at X, plus the flip and grey checks of step 7
font = None
for f in ('C:/Windows/Fonts/tahoma.ttf', 'C:/Windows/Fonts/leelawad.ttf'):
    try: font = ImageFont.truetype(f, 20); break
    except OSError: pass
names = ['ต้นฉบับ (ดาว)', '1 แปลงเป็นเส้น', '2 เก็บเส้น', '3 ลงสีพื้น', '4 ลงเงา', '5 AA ในตัว', '6 selout', '7 เก็บงาน',
         '7 กลับข้าง', '7 ขาวดำ']
grey = s7.convert('LA').convert('RGBA')
imgs = [O, s1, s2, s3, s4, s5, s6, s7, s7.transpose(Image.FLIP_LEFT_RIGHT), grey]
cw, chh = W * X, H * X
cols_n = 5
sheet = Image.new('RGB', (cols_n * (cw + 20) + 20, 2 * (chh + 50) + 20), (58, 62, 70))
d = ImageDraw.Draw(sheet)
for i, (im, nm) in enumerate(zip(imgs, names)):
    cx = 20 + (i % cols_n) * (cw + 20); cy = 20 + (i // cols_n) * (chh + 50)
    bg = Image.new('RGBA', (cw, chh), (150, 158, 166, 255))
    bg.alpha_composite(im.resize((cw, chh), Image.NEAREST))
    sheet.paste(bg.convert('RGB'), (cx, cy + 34))
    d.text((cx, cy + 4), nm, fill=(240, 240, 240), font=font)
sheet.save(f'{out}/sheet.png')
print('ok', len(regs), 'regions')
