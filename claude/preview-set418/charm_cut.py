# set 418e: raw-<tag>.png (three charms on magenta) -> cut-outs. px = one real pixel per cell. python charm_cut.py <tag> <px|3d>
import sys, numpy as np
from PIL import Image
tag, kind = sys.argv[1:3]
D = "D:/GitHub/automon-scratch/s418-food/f1/"
N = ["pouch", "lantern", "shield"]
a = np.asarray(Image.open(D + "raw-%s.png" % tag).convert("RGB")).astype(float)
def mag(p): return np.minimum(p[..., 0], p[..., 2]) - p[..., 1]           # 255 = pure magenta, <= ~60 = object
fg = mag(a) < 110
cols = np.where(fg.sum(0) > 3)[0]
cuts = [c for c in np.split(cols, np.where(np.diff(cols) > 15)[0] + 1) if len(c) > 40]
assert len(cuts) == 3, [len(c) for c in cuts]
boxes = []
for c in cuts:
    r = np.where(fg[:, c[0]:c[-1] + 1].sum(1) > 3)[0]; boxes.append((c[0], r[0], c[-1] + 1, r[-1] + 1))
def err(sub, p, ox, oy):
    h, w = sub.shape[:2]
    X = ((np.arange(w) - ox) / p); Y = ((np.arange(h) - oy) / p)
    ex = np.abs(X - np.round(X)) * p < 0.75; ey = np.abs(Y - np.round(Y)) * p < 0.75   # near a grid line
    gx = np.abs(np.diff(sub, axis=1)).sum(2).sum(0); gy = np.abs(np.diff(sub, axis=0)).sum(2).sum(1)
    return gx[ex[1:]].sum() / gx.sum() / ex.mean() + gy[ey[1:]].sum() / gy.sum() / ey.mean()
if kind == "px":
    best = (0,)
    for p in np.arange(5, 13, 0.05):
        tot = sum(max(err(a[y0:y1, x0:x1], p, o, o2) for o in np.arange(0, 2, .5) for o2 in np.arange(0, 2, .5)) for x0, y0, x1, y1 in boxes)
        if tot > best[0]: best = (tot, p)
    p = best[1]; print(tag, "pitch %.2f score %.2f" % (p, best[0]))
for n, (x0, y0, x1, y1) in zip(N, boxes):
    if kind == "px":
        x0 -= 4; y0 -= 4; x1 += 4; y1 += 4
        sub = a[y0:y1, x0:x1]
        o, o2 = max(((o, o2) for o in np.arange(0, p, .5) for o2 in np.arange(0, p, .5)), key=lambda q: err(sub, p, *q))
        W = int((x1 - x0 - o) / p) + 2; H = int((y1 - y0 - o2) / p) + 2
        out = np.zeros((H, W, 4), np.uint8)
        for j in range(H):
            for i in range(W):
                cx = x0 + o + (i - .5) * p; cy = y0 + o2 + (j - .5) * p; r = p * .28
                c = a[int(cy - r):int(cy + r) + 1, int(cx - r):int(cx + r) + 1].reshape(-1, 3)
                m = np.median(c, 0)
                if mag(m) < 90: out[j, i] = (*m, 255)
        im = Image.fromarray(out); im = im.crop(im.getbbox())
        v = np.asarray(im).copy(); keep = []                              # merge near colours only: a palette pass turned the brown strap end red
        cs, ct = np.unique(v[v[..., 3] > 0][:, :3], axis=0, return_counts=True)
        for c in cs[np.argsort(-ct)].astype(int):
            if all(np.abs(c - q).sum() > 44 for q in keep): keep.append(c)
        keep = np.array(keep); m = v[..., 3] > 0
        v[m, :3] = keep[np.abs(v[m][:, None, :3].astype(int) - keep[None]).sum(2).argmin(1)]
        im = Image.fromarray(v)
    else:
        sub = a[y0 - 6:y1 + 6, x0 - 6:x1 + 6]
        al = np.clip((200 - mag(sub)) / 130, 0, 1)                         # soft edge
        rgb = np.clip((sub - (1 - al[..., None]) * np.array([255, 0, 255])) / np.maximum(al[..., None], .05), 0, 255)
        sp = np.maximum(0, np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1] - 25) * (al < 1)   # violet rim
        rgb[..., 0] -= sp; rgb[..., 2] -= sp
        im = Image.fromarray(np.dstack([rgb, al * 255]).clip(0, 255).astype(np.uint8)); im = im.crop(im.getbbox())
    im.save(D + "%s-%s.png" % (tag, n))
    v = np.asarray(im); o_ = v[v[..., 3] > 0][:, :3]
    print(n, im.size, "colours", len(np.unique(o_, axis=0)), "magenta left", int((mag(o_.astype(float)) > 40).sum()))
