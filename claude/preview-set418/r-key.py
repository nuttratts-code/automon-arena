# set 418r: key r-raw-<v>.jpg (backpack, chest, skull, gear) -> r-<name>.png, the family texture size (skull = 76 px + 2 px line). python r-key.py <b|a>
# key / split / outline = claude/preview-set347/r3/s347r3_key.py. Side pockets of a backpack can stand apart: columns closer than 12 px are one icon.
import os, sys, numpy as np
from PIL import Image, ImageFilter
H = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/") + "/"
src = open(H + "../preview-set347/r3/s347r3_key.py", encoding="utf-8").read()
ns = {"np": np, "Image": Image, "ImageFilter": ImageFilter}; exec(src[src.index("def key"):src.index("for i, r in")], ns)
v = sys.argv[1]; k = ns["key"](Image.open(H + "r-raw-%s.jpg" % v)); al = np.asarray(k)[..., 3] > 40
ys = np.where(al.sum(1) > 3)[0]; cols = np.where(al.sum(0) > 2)[0]; parts = []; s = p = cols[0]
for x in list(cols[1:]) + [10 ** 6]:
    if x - p > 12:
        parts.append(k.crop((s, ys[0], p + 1, ys[-1] + 1))); s = x
    p = x
parts = [q.crop(q.split()[3].point(lambda a: 255 if a > 40 else 0).getbbox()) for q in parts]
print([q.size for q in parts]); assert len(parts) == 4
f = 76 / parts[2].height
for n, q in zip(("backpack", "chest", "skull", "gear"), parts):
    q.save(H + "r-big-%s-%s.png" % (n, v))
    t = ns["outline"](q.resize((round(q.width * f), round(q.height * f)), Image.LANCZOS), 2)
    if n in ("backpack", "chest"): t.save(H + "r-%s-%s.png" % (n, v)); print(n, t.size)
