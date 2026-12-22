# set 339zz: the paw icon, drawn here (own work, no outside picture). Two shapes x two fills.
# soft = same two-tone as icon_lock / heart / trophy (one flat split, light band on top) · claw = same family as the tribe glyphs (sharp tips, dark outline)
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import distance_transform_edt as edt
N = 2048  # work size; the shape lives in -50..50 units
S = N / 116.0
IVORY = ((245, 240, 233), (214, 207, 201))      # icon_lock_s336t's own two colours
SLATE = ((74, 101, 116), (52, 76, 90))          # the old empty-slot line (51,78,91) and one step up
WHITE = (255, 255, 255)
INK = (14, 14, 16)

def P(x, y): return (N / 2 + x * S, N / 2 + y * S)
def bez(p0, p1, p2, p3, n=60):
    t = np.linspace(0, 1, n)[:, None]
    p0, p1, p2, p3 = map(np.array, (p0, p1, p2, p3))
    return (1 - t) ** 3 * p0 + 3 * (1 - t) ** 2 * t * p1 + 3 * (1 - t) * t ** 2 * p2 + t ** 3 * p3
def path(start, *segs):
    out, cur = [], start
    for s in segs: out.append(bez(cur, *s)); cur = s[-1]
    return np.concatenate(out)
def rot(pts, deg, c):
    a = np.radians(deg); R = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
    return pts @ R.T + np.array(c)
def mirror(p): return p * np.array([-1, 1])
def fill(d, pts): d.polygon([P(*q) for q in pts], fill=255)
def rounded(m, r):  # soften corners by r units, keep the size
    b = m.filter(ImageFilter.GaussianBlur(r * S)); return b.point(lambda v: 255 if v > 127 else 0)

def soft():
    m = Image.new('L', (N, N), 0); d = ImageDraw.Draw(m)
    h = path((0, -8), ((12, -8), (18, 0), (23, 8)), ((29, 17.6), (36, 22), (33, 33)), ((30, 43), (17, 40), (0, 36)))
    fill(d, np.concatenate([h, mirror(h)[::-1]]))
    t = np.linspace(0, 2 * np.pi, 200)
    for c, r, a in (((13.5, -29), (10.5, 15), 9), ((36.5, -8), (9.5, 13.5), 25)):
        e = rot(np.stack([r[0] * np.cos(t), r[1] * np.sin(t)], 1), a, c)
        fill(d, e); fill(d, mirror(e))
    return rounded(m, 1.6)

def claw():
    m = Image.new('L', (N, N), 0); d = ImageDraw.Draw(m)
    h = path((0, -9), ((9, -8), (15, 0), (20, 7)), ((25, 14), (35, 18), (33.5, 28)), ((32, 38), (22, 39), (16, 36)), ((10, 33), (5, 34), (0, 39)))
    fill(d, np.concatenate([h, mirror(h)[::-1]]))
    toe = path((0, 14), ((-8, 13), (-11, 4), (-8, -4)), ((-6, -10), (-1, -14), (3, -24)), ((5, -14), (10, -8), (10, 1)), ((10, 9), (6, 14), (0, 14)))
    for c, a, k in (((13.5, -26), 6, 1.0), ((37, -5), 26, .92)):
        e = rot(toe * k, a, c); fill(d, e); fill(d, mirror(e))
    return rounded(m, .55)

def render(shape, tone, outline=None):
    m = shape(); a = np.asarray(m) > 0
    ys = np.where(a.any(1))[0]; y0, y1 = ys[0], ys[-1]
    rgb = np.zeros((N, N, 3), float)
    if outline is None:                          # one flat split, light on top (lock 55 % down · heart 25 % · here below the toes: every toe light, the pad gets a light band)
        cut = y0 + (y1 - y0) * .62
        yy = np.arange(N)[:, None]
        rgb[:] = np.where((yy < cut)[..., None], np.array(tone[0], float), np.array(tone[1], float))
        al = a.astype(float)
    else:
        al = (edt(~a) <= outline * S).astype(float)
        rgb[:] = INK
        if isinstance(tone[0], tuple):  # owner's pick: claw shape in the two-tone of 1; split just under the outer toes
            cut = y0 + (y1 - y0) * .665; up = np.arange(N)[:, None] < cut
            rgb[a & up] = tone[0]; rgb[a & ~up] = tone[1]
        else: rgb[a] = tone
    im = Image.fromarray(np.dstack([rgb, al * 255]).round().astype('uint8'), 'RGBA')
    # premultiplied downscale so the edge keeps its own colour
    v = np.asarray(im, float); v[..., :3] *= v[..., 3:] / 255
    small = np.dstack([np.asarray(Image.fromarray(v[..., i].astype('float32')).resize((512, 512), Image.LANCZOS)) for i in range(4)])
    A = np.clip(small[..., 3:], 0, 255); C = np.where(A > .5, small[..., :3] / np.maximum(A, .5) * 255, np.array(INK if outline else tone[1], float))
    im = Image.fromarray(np.dstack([np.clip(C, 0, 255), A]).round().astype('uint8'), 'RGBA')
    return im.crop(im.getchannel('A').point(lambda v: 255 * (v > 4)).getbbox())

KINDS = {'1': (soft, SLATE, None), '2': (soft, IVORY, None), '3': (claw, SLATE[0], 3.4), '4': (claw, WHITE, 3.4), '31': (claw, SLATE, 3.4)}  # 31 = the owner's pick (22 Dec): 3 with the colour of 1
def icon(k): return render(*KINDS[k])
if __name__ == '__main__':
    import sys
    for k in KINDS: im = icon(k); im.save(f'{sys.argv[1]}/paw{k}.png'); print(k, im.size)
    im = icon('31'); im.resize((round(im.width * 168 / im.height), 168), Image.LANCZOS).save(f'{sys.argv[1]}/s339zz_paw.png')  # the game picture: 4.5 px per UI unit, 37.4 UI high
