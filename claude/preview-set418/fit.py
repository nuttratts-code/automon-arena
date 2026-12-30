# set 418c: does the dish still sit where Blender put it? Measures shift / size / angle, moves it back exactly, cuts the blue.
# python fit.py <raw picture> <bowl|plate> <out.png>   (canvas stays 1024 for every dish = same scale, never cropped to the dish)
import math, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.optimize import least_squares
D = "D:/GitHub/automon-scratch/s418-food/c/"
raw, dish, out = sys.argv[1:4]
src = Image.open(raw).convert("RGB")
a = np.asarray(src.resize((1024, 1024), Image.LANCZOS)).astype(np.float32)
key = np.median(np.concatenate([a[:12].reshape(-1, 3), a[-12:].reshape(-1, 3)]), axis=0)
exc = a[..., 2] - np.maximum(a[..., 0], a[..., 1])
al = np.clip((1 - np.clip(exc / (key[2] - max(key[0], key[1])), 0, 1) - 0.08) / 0.84, 0, 1)
lab, n = nd.label(al > 0.5)
big = nd.binary_fill_holes(lab == (1 + np.argmax(nd.sum(al > 0.5, lab, range(1, n + 1)))))
m = np.asarray(Image.open(D + "mask-%s.png" % dish)) > 127


def under(b):                      # lower outline: food never hangs over it
    xs = np.where(b.any(0))[0]
    return xs, np.array([np.where(b[:, x])[0].max() for x in xs])


mx, my = under(m); gx, gy = under(big)
cx, cy = (mx.min() + mx.max()) / 2, (np.where(m)[0].min() + np.where(m)[0].max()) / 2


def err(p):                        # dish = mask scaled (sx, sy) about its centre, then moved
    x = (mx - cx) * p[0] + cx + p[2]; y = (my - cy) * p[1] + cy + p[3]
    k = slice(len(mx) // 25, -len(mx) // 25)
    return np.concatenate([(np.interp(x[k], gx, gy) - y[k]), [3 * (x[0] - gx.min()), 3 * (x[-1] - gx.max())]])


p = least_squares(err, [1, 1, 0, 0], loss="soft_l1").x
rms = float(np.sqrt(np.mean(err(p) ** 2)))
ang = math.degrees(math.asin(min(1, math.sin(math.radians(35)) * p[1] / p[0])))
print("%s size %s key %s | width x%.3f height x%.3f shift %.1f %.1f px | camera about %.1f deg (Blender 35.0) | rest %.2f px" % (dish, src.size, key.round(), p[0], p[1], p[2], p[3], ang, rms))
al[nd.binary_erosion(big, iterations=4)] = 1
al[~nd.binary_dilation(big, iterations=3)] = 0
s = al[..., None]
c = np.where(s > 0.02, (a - (1 - s) * key) / np.maximum(s, 0.02), a)
c[..., 2] = np.minimum(c[..., 2], np.maximum(c[..., 0], c[..., 1]) * 1.04)
band = ~nd.binary_erosion(big, iterations=6)                 # outer edge = warm pottery: no violet left from the blue ground
c[..., 1] = np.where(band, np.maximum(c[..., 1], c[..., 0] * 0.80), c[..., 1])
c[..., 2] = np.where(band, np.minimum(c[..., 2], c[..., 1] * 0.80), c[..., 2])
pre = np.dstack([np.clip(c, 0, 255) * s, al * 255])
yy, xx = np.mgrid[0:1024, 0:1024].astype(np.float32)
u, v = (xx - cx) * p[0] + cx + p[2], (yy - cy) * p[1] + cy + p[3]
w = np.dstack([nd.map_coordinates(pre[..., i], [v, u], order=1) for i in range(4)])
rgb = np.where(w[..., 3:] > 1, w[..., :3] * 255 / np.maximum(w[..., 3:], 1), 0)
Image.fromarray(np.dstack([np.clip(rgb, 0, 255), w[..., 3]]).astype(np.uint8)).save(out)
b2 = w[..., 3] > 127
low = np.zeros_like(m); low[int(cy):] = True
print("after moving back: outline differs from the Blender dish by %.1f px at most, %.1f px on average (lower edge)" % (lambda d: (np.percentile(d, 98), d.mean()))(np.abs(np.interp(mx[20:-20], *under(b2)) - my[20:-20])))
