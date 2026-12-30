# set 418b: blue ground -> see-through, cropped to the dish, square. python cut.py <raw picture> <out.png>
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
a = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
key = np.median(np.concatenate([a[:12].reshape(-1, 3), a[-12:].reshape(-1, 3)]), axis=0)
exc = a[..., 2] - np.maximum(a[..., 0], a[..., 1])            # how much bluer than anything else
al = 1 - np.clip(exc / (key[2] - max(key[0], key[1])), 0, 1)
al = np.clip((al - 0.08) / 0.84, 0, 1)
lab, n = nd.label(al > 0.5)                                    # keep the dish only, fill holes inside it
big = lab == (1 + np.argmax(nd.sum(al > 0.5, lab, range(1, n + 1))))
inside = nd.binary_erosion(nd.binary_fill_holes(big), iterations=4)
al[inside] = 1
al[~nd.binary_dilation(big, iterations=3)] = 0
s = al[..., None]
c = np.where(s > 0.02, (a - (1 - s) * key) / np.maximum(s, 0.02), a)
c[..., 2] = np.minimum(c[..., 2], np.maximum(c[..., 0], c[..., 1]) * 1.04)  # no blue left on the rim
ys, xs = np.where(al > 0.02)
im = Image.fromarray(np.dstack([np.clip(c, 0, 255), al * 255]).astype(np.uint8)).crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
w = int(max(im.size) * 1.02)
sq = Image.new("RGBA", (w, w)); sq.paste(im, ((w - im.width) // 2, (w - im.height) // 2))
sq.resize((1024, 1024), Image.LANCZOS).save(sys.argv[2])
print("key", key, "dish", im.size, "of", a.shape[:2], "touches edge", bool(xs.min() == 0 or ys.min() == 0 or xs.max() == a.shape[1] - 1 or ys.max() == a.shape[0] - 1))
