# s339u-detail r4r cont. 3: PIL mock on the real G2 shots (s342h/out_s339u4r_t g<R>_*_real_*.png).
# Owner picks: I = tribe NAME baseline (bottom of the base letters) = the icon's bottom · A1 skill text moves down the same ·
# B1 below vowels (ุ) / descenders (p) hang under the line, TH + EN the same rule · C1 two icons: the line = the lower icon
# bottom, the other icon moves down onto it · D1 icon bottom = the white part (dark outline not counted) · J2 divider in a
# 12 UI gap (old header look). Divider height placement is new → two variants: Ja follows the name (old header relation to
# the text body) · Jb centred on the icon line (icon top .. line).
# Pieces are moved by an ink mask (text / icon pixels that differ from the box fill), the holes inpainted from the fill
# around them, so the box texture stays.
import numpy as np
from PIL import Image, ImageDraw, ImageFont
SRC = 'D:/GitHub/automon-scratch/s342h/out_s339u4r_t'
OUT = 'D:/GitHub/automon-scratch/main/claude/preview-set339/s339u-detail/r4/r4r'
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
CFG = {  # tribe line region · base-letter band (top, baseline row = measured bottom of เหล็กกล้า / Steel on the g shots) · old divider offsets from that band · px_s · icon max w ·
         # skill text region (below the tribe line, inside the skill box) · sheet view
  '1920x1061': dict(reg=(1338, 584, 1600, 619), body=(598, 607), dv=(-10, 11), s=2.2104, iw=28,
                    skill=(1340, 620, 1860, 800), view=(1334, 578, 1604, 672)),
  '1600x900': dict(reg=(1116, 493, 1330, 526), body=(507, 515), dv=(-8, 8), s=1.875, iw=24,
                   skill=(1118, 526, 1566, 685), view=(1112, 488, 1332, 566)),
}
RARE = (97, 151, 214)   # HL-5 frame colour (r-rare) = the old header divider px
FILL_THR = 40           # |px - box fill| summed over RGB above this = ink (text, outline, icon)

def items(im, c):   # bright ink runs on the tribe line → [icon, name, icon, name] as [a, b, top, bottom] (bright part only)
    x0, y0, x1, y1 = c['reg']; px = im.load()
    on = lambda x, y: sum(px[x, y]) / 3 > 110
    cols = [x for x in range(x0, x1) if any(on(x, y) for y in range(y0, y1))]
    runs, s, p = [], None, None
    for x in cols:
        if s is None: s = p = x
        elif x - p > 3: runs.append([s, p]); s = p = x
        else: p = x
    runs.append([s, p])
    out = []
    i = 0
    while i < len(runs):
        a = runs[i][0]; b = runs[i][1]; i += 1
        while i < len(runs) and runs[i][0] < a + c['iw'] and len(out) % 2 == 0: b = runs[i][1]; i += 1
        if len(out) % 2 == 1:
            while i < len(runs) and runs[i][0] - b < 9: b = runs[i][1]; i += 1
        ys = [y for y in range(y0, y1) if any(on(x, y) for x in range(a, b + 1))]
        out.append([a, b, min(ys), max(ys)])
    return out

def fill_of(A, c):   # box fill = median of the tribe line region's right part (no ink there)
    x0, y0, x1, y1 = c['reg']
    return np.median(A[y0:y1, x1 - 8:x1].reshape(-1, 3), axis=0)

def mask_in(A, box, F):
    x0, y0, x1, y1 = box
    m = np.zeros(A.shape[:2], bool)
    m[y0:y1, x0:x1] = np.abs(A[y0:y1, x0:x1] - F).sum(axis=2) > FILL_THR
    d = m.copy()   # grow 1 px (soft edges)
    for oy in (-1, 0, 1):
        for ox in (-1, 0, 1):
            d |= np.roll(np.roll(m, oy, 0), ox, 1)
    out = np.zeros_like(d); out[y0:y1, x0:x1] = d[y0:y1, x0:x1]
    return out

def inpaint(A, U):   # onion peel: each hole px = mean of its known 8-neighbours, ring by ring (only inside U's bbox + 2)
    ys, xs = np.nonzero(U)
    if len(ys) == 0: return A
    y0, y1, x0, x1 = max(ys.min() - 2, 0), ys.max() + 3, max(xs.min() - 2, 0), xs.max() + 3
    A = A.copy(); a_ = A[y0:y1, x0:x1]; u = U[y0:y1, x0:x1].copy()
    while u.any():
        acc = np.zeros_like(a_); n = np.zeros(u.shape)
        K = ~u
        for oy in (-1, 0, 1):
            for ox in (-1, 0, 1):
                if oy == 0 and ox == 0: continue
                k = np.roll(np.roll(K, oy, 0), ox, 1)
                acc += np.roll(np.roll(a_, oy, 0), ox, 1) * k[..., None]; n += k
        ring = u & (n > 0)
        a_[ring] = acc[ring] / n[ring][:, None]
        u &= ~ring
    return A

def apply(A, pieces, F):   # pieces: (box, dx, dy) → erase all, then paste each piece's ink at its new place
    src = A.copy(); U = np.zeros(A.shape[:2], bool); ms = []
    for box, dx, dy in pieces:
        m = mask_in(src, box, F); ms.append((m, dx, dy)); U |= m
    A = inpaint(A, U)
    for m, dx, dy in ms:
        ys, xs = np.nonzero(m)
        A[ys + dy, xs + dx] = src[ys, xs]
    return A

def variant(R, st, L, v):
    c = CFG[R]
    im = Image.open(f'{SRC}/g{R}_{st}_real_{L}.png').convert('RGB')
    if v == 'now': return im, ''
    A = np.asarray(im).astype(float); F = fill_of(A, c)
    its = items(im, c)
    icons = its[0::2]; names = its[1::2]
    line = max(ic[3] for ic in icons)          # C1: the lower icon's white bottom row
    dyn = line - c['body'][1]                  # name: baseline row → the line (B1: ุ / p hang below)
    sh = round(4 * c['s']) if (v in ('Ja', 'Jb') and len(its) == 4) else 0   # J2: gap 8 → 12 UI
    # piece boxes: bright extents + 3 px, cut halfway to the neighbour so no piece grabs its neighbour's outline
    x0, y0, x1, y1 = c['reg']
    edges = [x0] + [(its[k][1] + its[k + 1][0]) // 2 for k in range(len(its) - 1)] + [x1]
    pieces = [(c['skill'], 0, dyn)]           # A1: skill text down the same
    note = [f'ชื่อ+สกิล +{dyn}px']
    for k, it in enumerate(its):
        box = (max(edges[k], it[0] - 3), max(y0, it[2] - 4), min(edges[k + 1] + 1, it[1] + 4), min(y1, it[3] + 5))   # own height ± 4: never the box's top edge
        dx = sh if k >= 2 else 0
        dy = (line - it[3]) if k % 2 == 0 else dyn
        pieces.append((box, dx, dy))
        if k % 2 == 0 and dy: note.append(f'ไอคอน{k // 2 + 1} +{dy}')
    if sh: note.append(f'ช่อง12 +{sh}')
    A = apply(A, pieces, F)
    im = Image.fromarray(np.clip(A + 0.5, 0, 255).astype(np.uint8))
    if sh:
        t1_end = its[2][0] + sh - 12 * c['s']
        x = int(round(t1_end + 6 * c['s'] - 0.5))
        if v == 'Ja':   # old header relation to the text body, moved with the name
            ya, yb = c['body'][0] + c['dv'][0] + dyn, c['body'][1] + c['dv'][1] + dyn
        else:           # same length, centred on the icons' white span (top of the taller .. the line)
            ln = c['dv'][1] - c['dv'][0] + (c['body'][1] - c['body'][0])
            top = min(ic[2] + (line - ic[3]) for ic in icons)
            mid = (top + line) / 2.0
            ya = int(round(mid - ln / 2.0)); yb = ya + ln
        ImageDraw.Draw(im).line([(x, ya), (x, yb)], fill=RARE)
        note.append(f'เส้น y{ya}–{yb}')
    return im, ' · '.join(note)

for R, c in CFG.items():
    rows = [('2_hl5', 'TH', 'HL-5 ไทย'), ('2_hl5', 'EN', 'HL-5 อังกฤษ'), ('1_board1', 'TH', 'วายุ ไทย'),
            ('1_board1', 'EN', 'วายุ อังกฤษ'), ('3_shop', 'TH', 'ภูติ ไทย'), ('3_shop', 'EN', 'ภูติ อังกฤษ')]
    cols = [('now', 'ตอนนี้ (ของจริง G2)'), ('I', 'I ชื่อบนขอบล่างไอคอน + A1'),
            ('Ja', 'I + J2 · เส้นตามชื่อ (Ja)'), ('Jb', 'I + J2 · เส้นกลางไอคอน (Jb)')]
    vx0, vy0, vx1, vy1 = c['view']; Z = 2
    cw, ch = (vx1 - vx0) * Z, (vy1 - vy0) * Z
    sheet = Image.new('RGB', (10 + len(cols) * (cw + 12), 10 + len(rows) * (ch + 52)), (24, 26, 30))
    dr = ImageDraw.Draw(sheet)
    for ri, (st, L, rl) in enumerate(rows):
        for ci, (v, cl) in enumerate(cols):
            x, y = 10 + ci * (cw + 12), 10 + ri * (ch + 52)
            if v in ('Ja', 'Jb') and st != '2_hl5':
                continue
            im, note = variant(R, st, L, v)
            dr.text((x, y), f'{R} · {rl} · {cl}' if ci == 0 else cl, fill=(255, 220, 120), font=T)
            dr.text((x, y + 22), note, fill=(200, 210, 220), font=T)
            sheet.paste(im.crop(c['view']).resize((cw, ch), Image.NEAREST), (x, y + 46))
    sheet.save(f'{OUT}/s339u4r-{R}-tribe-base-I-J2.png'); print(R, sheet.size)
