# set 418h: raw-<tag>.png (objects on magenta) -> px-<ID>.png, one real pixel per dot. python cut5.py <tag> <id> [<id> <id>]
import sys, numpy as np
from PIL import Image
tag, ids = sys.argv[1], sys.argv[2:]
a = np.asarray(Image.open("raw-%s.png" % tag).convert("RGB")).astype(float)
mag = lambda p: np.minimum(p[..., 0], p[..., 2]) - p[..., 1]        # 255 = magenta, <= ~60 = object
fg = mag(a) < 110
cols = np.where(fg.sum(0) > 3)[0]
cuts = [c for c in np.split(cols, np.where(np.diff(cols) > 6)[0] + 1) if len(c) > 5]
while len(cuts) > len(ids):                                          # an object in two pieces: join over the smallest gap
    k = min(range(len(cuts) - 1), key=lambda i: cuts[i + 1][0] - cuts[i][-1]); cuts[k:k + 2] = [np.concatenate(cuts[k:k + 2])]
assert len(cuts) == len(ids), "%s: %d objects found" % (tag, len(cuts))
gx = np.abs(np.diff(a, axis=1)).sum(2); gy = np.abs(np.diff(a, axis=0)).sum(2)
def line(g, p):                                                      # best offset + share of edges that sit on the grid
    k = np.arange(len(g)) + 1; best = (0, 0)
    for o in np.arange(0, p, .5):
        d = (k - o) / p; on = np.abs(d - np.round(d)) * p < .9
        s = g[on].sum() / g.sum() / on.mean()
        if s > best[0]: best = (s, o)
    return best
def boxgrad(c):
    r = np.where(fg[:, c[0]:c[-1] + 1].sum(1) > 3)[0]; x0, x1, y0, y1 = c[0] - 3, c[-1] + 4, r[0] - 3, r[-1] + 4
    return gx[y0:y1, x0:x1].sum(0), gy[y0:y1, x0:x1].sum(1), x0, y0, x1, y1
B = [boxgrad(c) for c in cuts]
p = max(np.arange(9, 18, .05), key=lambda p: sum(line(b[0], p)[0] + line(b[1], p)[0] for b in B))
for i, (g1, g2, x0, y0, x1, y1) in zip(ids, B):
    (sx, ox), (sy, oy) = line(g1, p), line(g2, p)
    W = int((x1 - x0) / p) + 3; H = int((y1 - y0) / p) + 3; out = np.zeros((H, W, 4), np.uint8); dirty = 0
    for j in range(H):
        for q in range(W):
            cx = x0 + ox + (q - .5) * p; cy = y0 + oy + (j - .5) * p; r = p * .28
            c = a[max(0, int(cy - r)):int(cy + r) + 1, max(0, int(cx - r)):int(cx + r) + 1].reshape(-1, 3)
            if not len(c): continue
            m = np.median(c, 0)
            if mag(m) < 90: out[j, q] = (*m, 255); dirty += np.abs(c - m).sum(1).mean() > 45
    m = out[..., 3] > 0                                              # near colours joined, as in 418e
    cs, ct = np.unique(out[m][:, :3], axis=0, return_counts=True); keep = []
    for c in cs[np.argsort(-ct)].astype(int):
        if all(np.abs(c - k).sum() > 44 for k in keep): keep.append(c)
    keep = np.array(keep); out[m, :3] = keep[np.abs(out[m][:, None, :3].astype(int) - keep[None]).sum(2).argmin(1)]
    im = Image.fromarray(out); im = im.crop(im.getbbox()); im.save("px-%s%s.png" % (i, tag[-1]))
    v = np.asarray(im); o = v[v[..., 3] > 0][:, :3].astype(float)
    print("%-4s %2dx%2d pitch %.2f grid %.1f/%.1f dirty %d%% colours %d violet %d%s" % (i, *im.size, p, sx, sy, 100 * dirty / m.sum(), len(keep), (mag(o) > 40).sum(),
        "  << SIZE" if max(im.size) > 36 or max(im.size) < 30 else ""))
