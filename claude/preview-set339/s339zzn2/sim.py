# set 339zzn-2: PIL list sheet for the pixel bubbles (ui-preview 3b). Same formulas as liquid_fill.gdshader, drawn on a real shot.
# python sim.py <clean.png> <game folder> <out folder>
import sys, math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

CLEAN, G, OUT = sys.argv[1:4]
S = 1061 / 480.0
base = np.asarray(Image.open(CLEAN).convert('RGB')).astype(float) / 255
PAD, N = 0.03, 16
EMPTY = np.array([.30, .31, .32]); OUTL = np.array([.024, .031, .039])


def fract(v): return v - math.floor(v)
def rnd(n): return fract(math.sin(n * 12.9898 + 4.1) * 43758.5453)
def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


class Icon:
    def __init__(s, name, x, y, w, h, tint, level):
        im = Image.open(f'{G}/data/ui_shop/s339zs_{name}.png').convert('RGBA')
        s.x0, s.y0 = x * S, y * S; s.w, s.h = w * S, h * S
        s.tint, s.level = np.array(tint), level
        s.X0, s.Y0 = int(s.x0) - 1, int(s.y0) - 1
        s.W, s.H = int(s.w) + 4, int(s.h) + 4
        # texture sampled 1:1 at screen pixel centres
        iw, ih = s.w * (1 - 2 * PAD), s.h * (1 - 2 * PAD)
        a = np.asarray(im).astype(float) / 255
        pm = a.copy(); pm[..., :3] *= a[..., 3:]
        big = Image.new('RGBA', im.size)
        s.asp = im.size[0] / im.size[1]
        yy, xx = np.mgrid[0:s.H, 0:s.W]
        s.u = ((xx + .5 + s.X0 - s.x0) / s.w - PAD) / (1 - 2 * PAD)
        s.v = ((yy + .5 + s.Y0 - s.y0) / s.h - PAD) / (1 - 2 * PAD)
        s.pm = pm
        smp = s.samp(s.u, s.v)
        s.a = smp[..., 3]; s.rgb = smp[..., :3] / np.maximum(s.a, 1e-4)[..., None]
        o = np.zeros_like(s.a)
        for i in range(8):
            t = i * .7854
            o = np.maximum(o, s.samp(s.u + math.cos(t) * .012, s.v + math.sin(t) * .012)[..., 3])
        s.o = o
        s.pxh = ih

    def samp(s, u, v):
        h, w = s.pm.shape[:2]
        x, y = np.asarray(u) * w - .5, np.asarray(v) * h - .5
        out = 0
        xi, yi = np.floor(x).astype(int), np.floor(y).astype(int)
        for dx in (0, 1):
            for dy in (0, 1):
                X, Y = xi + dx, yi + dy
                ok = (X >= 0) & (Y >= 0) & (X < w) & (Y < h)
                k = (1 - np.abs(x - X)) * (1 - np.abs(y - Y)) * ok
                out = out + s.pm[np.clip(Y, 0, h - 1), np.clip(X, 0, w - 1)] * k[..., None]
        return out

    def draw(s, dst, t, look, cell, fizz=.4, stir=0., tilt=0., smooth=False, light='now', water='now'):
        lv = s.level; calm = min(1, max(0, min(lv, 1 - lv) * 6))
        c = max(cell, 1)
        yy, xx = np.mgrid[0:s.H, 0:s.W]
        cu = (((xx // c + .5) * c + s.X0 - s.x0) / s.w - PAD) / (1 - 2 * PAD)
        cv = (((yy // c + .5) * c + s.Y0 - s.y0) / s.h - PAD) / (1 - 2 * PAD)
        U, V = (cu, cv) if water == 'px' else (s.u, s.v)
        surf = 1 - lv - tilt * calm * (U - .5) + .004 * calm * np.sin(U * 6.2832 * 2.2 + t * 7)
        wet = (V > surf).astype(float) if water == 'px' else ss(surf - .004, surf + .004, V)
        col = EMPTY * (1 - wet)[..., None] + s.rgb * s.tint * wet[..., None]
        gh = .035 if water != 'px' else c / s.pxh
        band = wet * ((V < surf + gh) if water == 'px' else 1 - ss(surf, surf + gh, V))
        k = (band * .22 * calm)[..., None]; col = col * (1 - k) + k
        if light != 'none':
            U, V = (cu, cv) if light == 'px' else (s.u, s.v)
            ly = V + tilt * 1.6 * (U - .5) + .02 * np.sin(U * 7 + t * 1.7)
            if light == 'px': lit = ((ly > .35) & (ly < .45)) | ((ly > .51) & (ly < .55)); lit = lit.astype(float)
            else: lit = ss(.34, .36, ly) * (1 - ss(.44, .46, ly)) + ss(.50, .52, ly) * (1 - ss(.54, .56, ly))
            k = (lit * wet * stir * .16)[..., None]; col = col * (1 - k) + k
        W = np.zeros((s.H, s.W)); s.count = 0
        for i in range(N):
            tt = t * (.15 + .10 * rnd(i + 1)) + rnd(i + 40)
            kk = fract(tt); sd = i * 7.0 + math.fmod(math.floor(tt), 64) * 3.7
            y = 1.04 - 1.08 * kk ** 1.2
            x = .06 + .88 * rnd(sd) + .012 * math.sin(kk * 16 + i) + tilt * .6 * kk
            grow = float(ss(i / N, (i + 1) / N, fizz))
            if look == 'now': s.round_bub(W, x, y, kk, grow, sd, tilt, calm); continue
            if grow < .5: continue
            pats = {'dot': ['L'], 'ring': ['.RR.', 'RLbR', 'RbbR', '.RR.']}
            big = rnd(sd + 2) > .5
            pat = pats['dot'] if look == 'A1' or (look == 'A3' and not big) else pats['ring']
            n = len(pat)
            px = (x * (1 - 2 * PAD) + PAD) * s.w + s.x0 - s.X0; py = (y * (1 - 2 * PAD) + PAD) * s.h + s.y0 - s.Y0
            if smooth: ox, oy = round(px - n * c / 2), round(py - n * c / 2)
            else: ox, oy = round((px - n * c / 2) / c) * c, round((py - n * c / 2) / c) * c
            m = 1
            x1, y1, x2, y2 = ox - m, oy - m, ox + n * c + m, oy + n * c + m
            if x1 < 0 or y1 < 0 or x2 > s.W or y2 > s.H: continue
            blk = s.a[y1:y2, x1:x2].copy()
            if n > 1:  # cut corners do not need ink
                q = c + m
                for sl in [(slice(0, q), slice(0, q)), (slice(0, q), slice(-q, None)), (slice(-q, None), slice(0, q)), (slice(-q, None), slice(-q, None))]: blk[sl] = 1
            if blk.min() < .9: continue
            sy = 1 - lv - tilt * calm * (x - .5)
            top = ((oy + s.Y0 - s.y0) / s.h - PAD) / (1 - 2 * PAD)
            if top < sy + .02: continue
            s.count += 1
            for r, row in enumerate(pat):
                for q, ch in enumerate(row):
                    v = {'.': 0, 'b': .20, 'R': .62, 'L': .92 if n > 1 else .74}[ch]
                    sl = (slice(oy + r * c, oy + r * c + c), slice(ox + q * c, ox + q * c + c))
                    W[sl] = np.maximum(W[sl], v)
        k = (W * wet)[..., None]; col = col * (1 - k) + k
        a = s.a[..., None]; o = s.o[..., None]
        res = OUTL * (1 - a) + col * a; al = o * (1 - a) + a * a
        sl = (slice(s.Y0 - OY, s.Y0 - OY + s.H), slice(s.X0, s.X0 + s.W))
        dst[sl] = dst[sl] * (1 - al) + res * al

    def round_bub(s, W, x, y, kk, grow, sd, tilt, calm):
        r = (.03 + .036 * rnd(sd + 2)) * (.6 + .4 * kk) * grow; p = 1 / s.pxh
        if r < p: return
        qx, qy = s.u * s.asp, s.v; cx, cy = x * s.asp, y
        d = np.hypot(qx - cx, qy - cy); ins = 0
        for j in range(8):
            a = j * .7854; dx, dy = math.cos(a) / s.asp, math.sin(a)
            for e in (.015, .05): ins += float(s.samp(np.array(x + dx * (r + e)), np.array(y + dy * (r + e)))[..., 3])
        sy = 1 - s.level - tilt * calm * (x - .5)
        vis = float(ss(.7, 1, ins / 16) * ss(0, .05, y - r - sy + .05 * (1 - calm)) * ss(0, .08, kk))
        disc = 1 - ss(r - .5 * p, r + .5 * p, d); rim = disc * ss(r - 1.8 * p, r - .8 * p, d)
        gl = 1 - ss(.22 * r, .22 * r + p, np.hypot(qx - cx + .32 * r, qy - cy + .36 * r))
        np.maximum(W, vis * np.maximum(np.maximum(disc * .24, rim * .62), gl * .9), out=W)


TRO = Icon('trophy', 45.90516, 428.5213, 36.49456, 30.95745, (1, 1, 1), .7)
HEA = Icon('heart', 96.22755, 428.5213, 35.91064, 30.95745, (1, 1, 1), 1.)
BOX = (92, 940, 302, 1024)  # trophy + heart
OY = 920; small = base[OY:1040, :330]


def frame(t=0.0, icons=(TRO, HEA), **k):
    d = small.copy()
    for ic, dt in zip((TRO, HEA), (T_TRO, T_HEA)):
        if ic in icons: ic.draw(d, t + dt, **k)
    return Image.fromarray((np.clip(d, 0, 1) * 255 + .5).astype(np.uint8))


def crop(im, z, box=BOX):
    c = im.crop((box[0], box[1] - OY, box[2], box[3] - OY)); return c.resize((c.width * z, c.height * z), 0)


def font(n, b=False): return ImageFont.truetype(f'{G}/data/fonts/IBMPlexSansThai-{"Bold" if b else "Regular"}.ttf', n)
T_TRO = T_HEA = 0.0
def pick(ic, want):  # one moment that shows bubbles in every look (same moment for all)
    best = (-1, 0)
    for q in range(160):
        t = 5 + q * .25; n = []
        for a, c in want:
            ic.draw(small.copy(), t, look=a, cell=c); n.append(ic.count)
        best = max(best, (min(n) * 10 + sum(n), t))
    return best[1]
BG, FG, DIM = (24, 28, 33), (236, 238, 240), (168, 176, 184)


def sheet_look():
    z = 3; cw, ch = (BOX[2] - BOX[0]) * z, (BOX[3] - BOX[1]) * z; rw, rh = cw // z, ch // z
    L, T, gx, gy = 250, 150, 24, 30
    rowh = ch + 12 + rh + gy
    shot = Image.open(CLEAN).convert('RGB')
    W = L + 3 * (cw + gx); H = T + (rh * z + 40) + 3 * rowh + 10
    im = Image.new('RGB', (W, H), BG); d = ImageDraw.Draw(im)
    d.text((24, 14), 'ฟองเป็นเม็ดพิกเซล: เลือกหน้าตา (แถว) กับขนาดเม็ด (คอลัมน์)', font=font(34, True), fill=FG)
    d.text((24, 62), 'ภาพใหญ่ = ขยาย 3 เท่า   ภาพเล็กใต้ภาพใหญ่ = ขนาดจริงในเกมที่จอ 1920', font=font(22), fill=DIM)
    y = 104
    d.text((24, y + 40), 'ตอนนี้', font=font(30, True), fill=FG); d.text((24, y + 80), 'ฟองกลม', font=font(22), fill=DIM)
    f = frame(look='now', cell=1); im.paste(crop(f, z), (L, y)); im.paste(crop(f, 1), (L + cw + gx, y))
    d.text((L + cw + gx, y + rh + 8), 'ขนาดจริง', font=font(20), fill=DIM)
    d.text((L + cw + gx + rw + 40, y), 'พิกเซลตัวละครบนการ์ดม้านั่ง ขยาย 3 เท่าเท่ากัน', font=font(20), fill=DIM)
    im.paste(shot.crop((742, 870, 822, 938)).resize((240, 204), 0), (L + cw + gx + rw + 40, y + 34))
    im.paste(shot.crop((950, 870, 1030, 938)).resize((240, 204), 0), (L + cw + gx + rw + 300, y + 34))
    y += rh * z + 14
    for j, (c, s) in enumerate([(2, 'B1  เม็ด 2 จุดจอ'), (3, 'B2  เม็ด 3 จุดจอ'), (5, 'B3  เม็ด 5 จุดจอ')]):
        d.text((L + j * (cw + gx), y), s, font=font(28, True), fill=FG)
    y += 44
    for a, s1, s2 in [('A1', 'เม็ดสี่เหลี่ยมล้วน', ''), ('A2', 'ฟองพิกเซล', 'มีขอบ + จุดแสง'), ('A3', 'ผสมสองขนาด', 'เม็ดเล็ก + ฟองใหญ่')]:
        d.text((24, y + 60), a, font=font(40, True), fill=FG); d.text((24, y + 112), s1, font=font(24), fill=FG); d.text((24, y + 144), s2, font=font(22), fill=DIM)
        for j, c in enumerate((2, 3, 5)):
            f = frame(look=a, cell=c); x = L + j * (cw + gx)
            im.paste(crop(f, z), (x, y)); im.paste(crop(f, 1), (x, y + ch + 12))
        y += rowh
    im = im.crop((0, 0, W, y)); im.save(OUT + '/s339zzn2-1-look.png'); print(im.size)


def sheet_light():
    z = 4; cw, ch = (BOX[2] - BOX[0]) * z, (BOX[3] - BOX[1]) * z; g = 24
    im = Image.new('RGB', (2 * cw + 3 * g, 2 * (ch + 170) + 90), BG); d = ImageDraw.Draw(im)
    d.text((g, 14), 'แสงตอนชี้: เมาส์ลากไปทางขวา น้ำเอียง (ตัวอย่างใช้เม็ดแบบ A3 ขนาด 3 จุด)', font=font(32, True), fill=FG)
    V = [('D1  แถบแสงเรียบเหมือนตอนนี้', 'now', 'now'), ('D2  แถบแสงเป็นขั้นพิกเซล ผิวน้ำเรียบ', 'px', 'now'),
         ('D3  แถบแสงกับผิวน้ำเป็นขั้นพิกเซลทั้งคู่', 'px', 'px'), ('D4  ไม่มีแถบแสง มีแต่เม็ดเยอะขึ้น', 'none', 'now')]
    for i, (s, l, w) in enumerate(V):
        x, y = g + (i % 2) * (cw + g), 80 + (i // 2) * (ch + 170)
        d.text((x, y), s, font=font(28, True), fill=FG)
        f = frame(look='A3', cell=3, fizz=1., stir=1., tilt=.28, light=l, water=w)
        im.paste(crop(f, z), (x, y + 46)); im.paste(crop(f, 1), (x, y + 46 + ch + 10))
        d.text((x + 224, y + 46 + ch + 34), 'ขนาดจริง', font=font(20), fill=DIM)
    im.save(OUT + '/s339zzn2-2-light.png'); print(im.size)


def move_gif():
    z, box, fps = 5, (206, 940, 302, 1024), 25
    cw, ch = (box[2] - box[0]) * z, (box[3] - box[1]) * z; fr = []
    for k in range(fps * 6):
        im = Image.new('RGB', (2 * cw + 60, ch + 170), BG); d = ImageDraw.Draw(im)
        for i, (s, sm) in enumerate([('C1  ขยับทีละช่อง', False), ('C2  ลื่น', True)]):
            f = frame(t=k / fps, icons=(HEA,), look='A3', cell=3, smooth=sm); x = 20 + i * (cw + 20)
            d.text((x, 10), s, font=font(30, True), fill=FG)
            im.paste(crop(f, z, box), (x, 60)); im.paste(crop(f, 1, box), (x, 60 + ch + 12))
        fr.append(im)
    pal = fr[0].quantize(200, dither=0)
    q = [f.quantize(palette=pal, dither=0) for f in fr]
    q[0].save(OUT + '/s339zzn2-3-move.gif', save_all=True, append_images=q[1:], duration=1000 // fps, loop=0); print(fr[0].size)


which = sys.argv[4]
if which == 'pick':
    print('T_TRO', pick(TRO, [('A2', 2), ('A2', 3), ('A3', 3), ('A1', 5)])); print('T_HEA', pick(HEA, [('A2', 2), ('A2', 3), ('A3', 3), ('A2', 5)])); sys.exit()
T_TRO, T_HEA = float(sys.argv[5]), float(sys.argv[6])
{'look': sheet_look, 'light': sheet_light, 'move': move_gif}[which]()
