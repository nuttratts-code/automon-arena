import json, io
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd

B = 'D:/GitHub/automon-scratch/s339zzf/'
OUT = './'
SH = lambda n: Image.open(B + 'zzl_th/%s.png' % n).convert('RGB')
F = lambda s: ImageFont.truetype(B + 'g/data/fonts/IBMPlexSansThai-SemiBold.ttf', s)
CW, CH, CY = 198, 172, 843

held, rm, tm = SH('held-bench'), SH('ring-merge'), SH('tile-merge')

# card shape (2 cut corners) from the painted frame's outer alpha
fr = Image.open(B + 'g/data/ui_shop/card_frame_mute.png').convert('RGBA')
a = np.array(fr)[..., 3] > 40
a = nd.binary_fill_holes(a)
ys, xs = np.where(a)
MASK = Image.fromarray((a[ys.min():ys.max() + 1, xs.min():xs.max() + 1] * 255).astype('uint8')).resize((CW, CH), Image.LANCZOS)

def card(im, x):
    c = im.crop((x, CY, x + CW, CY + CH)).convert('RGBA'); c.putalpha(MASK); return c

C = {'rhino': card(rm, 519), 'rhino2': card(rm, 746), 'puff': card(rm, 973), 'crab': card(rm, 1200),
     'tower': card(held, 1316), 'cham': card(tm, 1316)}

base = held.copy()
# clean ground under the bench: the empty gap's own strip, mirrored
hb = SH('held-board')
base.paste(hb.crop((860, 600, 1230, 838)), (860, 600))   # same camera, without the held creature
gapbg = held.crop((966, 838, 1136, 1018))
X = [406 + round(i * 181.8) for i in range(6)]
for i in range(6): base.paste(gapbg, (X[i] + 14, 838))
base.paste(gapbg, (966, 838))

def shadow_paste(im, c, x, y, blur=10, dy=8, op=150):
    s = Image.new('RGBA', im.size, (0, 0, 0, 0))
    k = Image.new('RGBA', c.size, (0, 0, 0, op)); k.putalpha(c.getchannel('A').point(lambda v: v * op // 255))
    s.paste(k, (x, y + dy), k); s = s.filter(ImageFilter.GaussianBlur(blur))
    im.paste(s, (0, 0), s); im.paste(c, (x, y), c)

def add(im, rgb):  # additive light
    return Image.fromarray(np.clip(np.array(im.convert('RGB')).astype(float) + rgb, 0, 255).astype('uint8'))

def bench(im, order):
    for i, k in enumerate(order):
        if k: im.paste(C[k], (X[i], CY), C[k])

def held_card(im, k, cx, cy):
    c = C[k].resize((CW, CH)).rotate(-3, Image.BICUBIC, expand=True)
    shadow_paste(im, c, cx - c.width // 2, cy - c.height // 2, 14, 20, 170)

def label(im, t, sub=''):
    w = Image.new('RGB', (im.width, im.height + 58), (22, 22, 26)); w.paste(im, (0, 58))
    d = ImageDraw.Draw(w); d.text((14, 8), t, font=F(28), fill=(255, 214, 90))
    if sub: d.text((14 + d.textlength(t, font=F(28)) + 18, 14), sub, font=F(22), fill=(225, 225, 225))
    return w

BOX = (380, 690, 1540, 1061)
def panel(kind):
    im = base.copy()
    if kind == 'now':
        bench(im, ['rhino', 'cham', 'puff', None, 'rhino2', 'tower'])
    elif kind == 'line':
        bench(im, ['rhino', 'cham', 'puff', None, 'rhino2', 'tower'])
        x = X[1]
        yy, xx = np.mgrid[0:im.height, 0:im.width]
        dy = np.maximum(0, np.maximum(CY - 6 - yy, yy - (CY + CH + 6)))
        dist = np.hypot(np.abs(xx - x), dy)
        core = np.clip(3.2 - dist, 0, 1); halo = np.exp(-(dist / 13.0) ** 2) * .75
        L = (core[..., None] * np.array([255, 250, 235]) + halo[..., None] * np.array([235, 215, 160]))
        arr = np.array(im).astype(float)
        im = Image.fromarray(np.clip(arr * (1 - core[..., None]) + L, 0, 255).astype('uint8'))
    else:
        bench(im, ['rhino', None, 'cham', 'puff', 'rhino2', 'tower'])
        if kind == 'slot':
            m = Image.new('L', im.size, 0); m.paste(MASK, (X[1], CY))
            mm = np.array(m) > 128
            edge = mm & ~nd.binary_erosion(mm, iterations=3)
            arr = np.array(im).astype(float)
            arr[mm] = arr[mm] * .55
            arr[edge] = arr[edge] * .35 + np.array([225, 222, 210]) * .65
            im = Image.fromarray(arr.astype('uint8'))
    held_card(im, 'crab', X[1] + CW // 2 + (0 if kind != 'line' else -8), CY - 28)
    return im.crop(BOX)

def sheet1():
    ps = [label(panel('now'), 'ตอนนี้', 'ไม่มีอะไรบอก ปล่อยแล้วสลับที่กับใบที่ทับ'),
          label(panel('gap'), 'A1 แหวกช่อง', 'ใบอื่นเลื่อนหลบ ช่องว่าง = ที่ที่จะลง'),
          label(panel('slot'), 'A2 แหวกช่อง + เงากรอบ', 'เหมือน A1 และมีกรอบจางในช่อง'),
          label(panel('line'), 'A3 เส้นแสงคั่น', 'ใบอื่นอยู่นิ่ง เส้นบอกจุดแทรก')]
    w, h = ps[0].size
    S = Image.new('RGB', (w * 2 + 12, h * 2 + 12), (22, 22, 26))
    for i, p in enumerate(ps): S.paste(p, ((i % 2) * (w + 12), (i // 2) * (h + 12)))
    S.save(OUT + 'bench-insert.png'); print(S.size)

# ---------- merge light ----------
COL = {'silver': (np.array([232, 238, 246.]), np.array([70, 78, 92.])), 'gold': (np.array([255, 214, 70.]), np.array([104, 62, 8.]))}

def ring_light(im, mask, col, w=4.0, halo=15.0, head=-0.9, inside=False):
    """light that runs round the outside of a shape: bright head, long tail into a dark tone of the same metal"""
    hi, lo = COL[col]
    m = mask > .5
    d = nd.distance_transform_edt(~m) if not inside else np.abs(nd.distance_transform_edt(~m) - nd.distance_transform_edt(m))
    ys, xs = np.where(m); cy, cx = (ys.min() + ys.max()) / 2, (xs.min() + xs.max()) / 2
    ry, rx = (np.ptp(ys) / 2 + 1), (np.ptp(xs) / 2 + 1)
    yy, xx = np.mgrid[0:m.shape[0], 0:m.shape[1]]
    ang = np.arctan2((yy - cy) / ry, (xx - cx) / rx)
    t = ((head - ang) / (2 * np.pi)) % 1.0           # 0 = head, grows along the tail
    b = np.exp(-(t / .30) ** 2) + np.exp(-((1 - t) / .045) ** 2)   # soft front, long tail
    b = np.clip(b, 0, 1)
    out = ~m if not inside else np.ones_like(m)
    core = np.clip(w + .5 - d, 0, 1) * out
    glow = np.exp(-(d / halo) ** 2) * out * (.10 + .80 * b)
    arr = np.array(im.convert('RGB')).astype(float)
    line = lo[None, None] * (1 - b[..., None]) + hi[None, None] * b[..., None]
    arr = arr * (1 - core[..., None] * .95) + line * core[..., None] * .95
    arr += glow[..., None] * hi * .62
    return Image.fromarray(np.clip(arr, 0, 255).astype('uint8'))

spr = Image.open(B + 'g/data/units_stage/WN-2.png').convert('RGBA')
meta = json.load(io.open(B + 'g/data/units_stage.json', encoding='utf-8')).get('WN-2', {})
print('WN-2', spr.size, meta)
fw = int(meta.get('fw', spr.height)); spr = spr.crop((0, 0, fw, spr.height)); spr = spr.crop(spr.getbbox())
BB = (810, 385, 985, 508)  # the board creature in the shot
def sil(flip):
    s = spr.transpose(Image.FLIP_LEFT_RIGHT) if flip else spr
    return s.resize((BB[2] - BB[0], BB[3] - BB[1]), Image.NEAREST)
ref = np.array(held.crop(BB)).astype(float)
best = min((False, True), key=lambda f: np.abs((np.array(sil(f))[..., :3] - ref)[np.array(sil(f))[..., 3] > 128]).mean())
S0 = sil(best); print('flip', best)

def floor_ring(im, col, c=(906, 526), r=(106, 17)):
    hi, lo = COL[col]
    yy, xx = np.mgrid[0:im.height, 0:im.width]
    e = np.hypot((xx - c[0]) / r[0], (yy - c[1]) / r[1])
    d = np.abs(e - 1) * r[1] * 1.7
    ang = np.arctan2((yy - c[1]) / r[1], (xx - c[0]) / r[0])
    t = ((-0.9 - ang) / (2 * np.pi)) % 1.0
    b = np.clip(np.exp(-(t / .30) ** 2) + np.exp(-((1 - t) / .045) ** 2), 0, 1)
    core = np.clip(6.0 - d, 0, 1); glow = np.exp(-(d / 13.0) ** 2) * (.10 + .8 * b)
    arr = np.array(im).astype(float); body = np.zeros(core.shape, bool)
    a = np.array(S0)[..., 3] > 128; body[BB[1]:BB[3], BB[0]:BB[2]] = a
    body[532:555, 838:974] = True
    core[body] = 0; glow[body] = 0
    line = lo * (1 - b[..., None]) + hi * b[..., None]
    arr = arr * (1 - core[..., None]) + line * core[..., None] + glow[..., None] * hi * .6
    return Image.fromarray(np.clip(arr, 0, 255).astype('uint8'))

def merge_panel(col, floor):
    im = base.copy()
    order = ['rhino', 'crab', 'puff', None, 'rhino2', 'cham']
    bench(im, order)
    m = np.zeros((im.height, im.width))
    cm = np.array(MASK) / 255.; m[CY:CY + CH, X[5]:X[5] + CW] = cm
    im = ring_light(im, m, col, w=3.5, halo=13)
    if floor: im = floor_ring(im, col)
    else:
        m = np.zeros((im.height, im.width)); m[BB[1]:BB[3], BB[0]:BB[2]] = np.array(S0)[..., 3] / 255.
        im = ring_light(im, m, col, w=3.5, halo=13)
    # held copy, on its way to the board creature
    big = S0.resize((int(S0.width * 1.15), int(S0.height * 1.15)), Image.NEAREST); hx, hy = 1040, 560
    shadow_paste(im, big, hx, hy, 12, 26, 130)
    m = np.zeros((im.height, im.width)); m[hy:hy + big.height, hx:hx + big.width] = np.array(big)[..., 3] / 255.
    im = ring_light(im, m, col, w=3.5, halo=13)
    return im.crop((620, 350, 1540, 1061))

def sheet2():
    ps = [label(merge_panel('silver', False), 'B1 เทา → 2 ดาว', 'แสงวิ่งรอบขอบตัว'),
          label(merge_panel('gold', False), 'B1 ทอง → 3 ดาว', 'แสงวิ่งรอบขอบตัว'),
          label(merge_panel('silver', True), 'B2 เทา → 2 ดาว', 'ตัวบนสนามแสงวิ่งที่วงพื้น'),
          label(merge_panel('gold', True), 'B2 ทอง → 3 ดาว', 'ตัวบนสนามแสงวิ่งที่วงพื้น')]
    w, h = ps[0].size
    S = Image.new('RGB', (w * 2 + 12, h * 2 + 12), (22, 22, 26))
    for i, p in enumerate(ps): S.paste(p, ((i % 2) * (w + 12), (i // 2) * (h + 12)))
    S.save(OUT + 'merge-light.png'); print(S.size)

sheet1(); sheet2()
